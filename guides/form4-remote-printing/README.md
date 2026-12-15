---
spec: 1
id: form4-remote-printing
title: Form 4 remote printing setup guide
summary: Send print jobs from an Ubuntu machine to a Formlabs Form 4 through PreFormServer on a Windows laptop, over an SSH tunnel so the unauthenticated Local API is never exposed.
status: draft
created: 2026-12-14
updated: 2026-12-15
tags: [formlabs, form-4, preformserver, ssh, solidcraft, 3d-printing]
platforms: [windows, ubuntu]
sections:
  - n: 1
    title: Laptop prerequisites and PreFormServer install
    platform: windows
    scripts: [01-check-prereqs.ps1]
  - n: 2
    title: Start PreFormServer on the laptop
    platform: windows
    scripts: [02-start-preformserver.ps1]
  - n: 3
    title: Set up SSH on the laptop
    platform: windows
    scripts: [03-setup-ssh-server.ps1, 03-install-ssh-key.ps1]
  - n: 4
    title: Set up the Ubuntu side
    platform: ubuntu
    scripts: [04-setup-ssh-client.sh, 04-open-tunnel.sh]
  - n: 5
    title: Verify it works
    platform: ubuntu
    scripts: [05-verify.sh]
  - n: 6
    title: Connect solidcraft and Claude
    platform: ubuntu
    scripts: [06-connect-solidcraft.sh]
---

# Form 4 remote printing setup guide

## Overview

The Ubuntu machine (running your design software, such as solidcraft) sends print jobs over an encrypted SSH tunnel to PreFormServer on the Windows laptop, which slices them and sends them to the Form 4. PreFormServer is Formlabs' headless version of PreForm, and it exposes the Formlabs Local API over plain HTTP on port 44388.

- **Ubuntu computer:** designs the part (for example in solidcraft), exports the STL, and calls the API at `http://127.0.0.1:44388` through the tunnel.
- **Windows laptop:** runs PreFormServer (load, auto-orient, supports, slice, send) and OpenSSH Server.
- **Form 4:** on the same network as the laptop; receives the sliced job from PreFormServer.

The API itself has no login and no encryption, so the SSH tunnel is what keeps it private. The port is never opened on the laptop's firewall; only SSH (port 22) is.

Every numbered section has a script in [scripts/](scripts/) that does the same steps. Scripts take your IPs, usernames and keys as parameters and store none of them. Run any script with `-?` (PowerShell) or `--help` (bash) to see its options.

## 1. Laptop prerequisites and PreFormServer install

**Script:** [scripts/01-check-prereqs.ps1](scripts/01-check-prereqs.ps1) checks the items below and reports what is missing.

This section is the checklist to confirm the install, and to reinstall later. The current release is **PreFormServer 3.66.0 (December 10, 2026)**, which matches PreForm 3.66.

- [ ] Windows laptop and Form 4 on the **same home network** (Wi-Fi or Ethernet). Note the printer's IP address from its touchscreen network settings.
- [ ] Laptop network profile set to **Private**, not Public (Settings > Network & internet > your connection).
- [ ] DHCP reservations on your router for the laptop and the Form 4, so their IPs don't change.
- [ ] Laptop power settings: sleep off (or long) while print jobs are being sent, since a sleeping laptop drops the server.
- [ ] PreFormServer installed, by either route:
    1. **Direct download (official):** get the Windows zip from [Formlabs API downloads and release notes](https://formlabs.com/support/Formlabs-API-downloads-and-release-notes/) and unzip it to a simple folder such as `C:\PreFormServer`.
    2. **Via the connector's installer:** with [Node.js](https://nodejs.org) 20 or newer, run `npx -y formlabs-local-mcp@1.1.3 install-preform` in PowerShell. It downloads PreFormServer from Formlabs, checks its signature and puts it in a folder in your user profile. Add `--force` to reinstall.
- [ ] Know where `PreFormServer.exe` lives. If you used the installer, `npx -y formlabs-local-mcp@1.1.3 doctor` checks the setup and should show where it is.

Update PreFormServer when you update PreForm, so slicing behaves the same in both.

## 2. Start PreFormServer on the laptop

**Script:** [scripts/02-start-preformserver.ps1](scripts/02-start-preformserver.ps1) starts it in the current window, or registers the logon task with `-RegisterLogonTask`.

Run it from PowerShell in its own folder, and leave that window open: closing it stops the server.

1. Open PowerShell and go to the folder: `cd "C:\PreFormServer"` (use your actual folder).
2. Start it: `.\PreFormServer.exe --port 44388`. In PowerShell the `.\` prefix is required; in cmd you can leave it out. `--port` is required, and 44388 is the port Formlabs uses in all its examples.
3. Wait for the line **`READY FOR INPUT`**. The first start can take a minute.
4. In a second PowerShell window, check it locally: `curl.exe http://127.0.0.1:44388/devices/`. It should return JSON (an empty list is fine at this point).

PreFormServer listens on **localhost only** and has no API keys, per the [Formlabs API reference](https://developer.formlabs.com/api-reference). That is why the SSH tunnel below is needed: other machines can't reach port 44388 directly, which is what you want.

**Optional: start it automatically at login.** In Task Scheduler, choose Create Basic Task > trigger "When I log on" > action "Start a program", with program `C:\PreFormServer\PreFormServer.exe`, arguments `--port 44388` and "Start in" `C:\PreFormServer`. Leave this until the manual setup works end to end.

Scenes are kept in memory only, so anything not saved as a `.form` file is lost when the server stops.

## 3. Set up SSH on the laptop

**Scripts:** [scripts/03-setup-ssh-server.ps1](scripts/03-setup-ssh-server.ps1) installs and starts OpenSSH Server and sets the network to Private. [scripts/03-install-ssh-key.ps1](scripts/03-install-ssh-key.ps1) installs your Ubuntu public key in the right file with the right permissions. Both need admin PowerShell.

The laptop runs OpenSSH Server and accepts only your Ubuntu machine's SSH key. If you log in to Windows with a PIN, that doesn't work over SSH. You don't need a password either: the key replaces it.

**Install and start OpenSSH Server** (admin PowerShell: right-click PowerShell > Run as administrator)

1. Settings > System > Optional features > View features > add **OpenSSH Server**. Or in admin PowerShell: `Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0`
2. Start it and make it start with Windows:
    - `Start-Service sshd`
    - `Set-Service -Name sshd -StartupType Automatic`
3. Check the firewall rule the installer creates: `Get-NetFirewallRule -Name *OpenSSH-Server*`. It should be Enabled. To limit it to home networks, run `Set-NetFirewallRule -Name OpenSSH-Server-In-TCP -Profile Private`.
4. Find your SSH username: run `whoami` (normal PowerShell). The part after the backslash is the username. **This Windows account name is the user you SSH in as from Ubuntu, not your Ubuntu username.** Using the Ubuntu name fails with `Permission denied (publickey,keyboard-interactive)` even when the key is installed correctly.

**Make sure the laptop's network is Private.** The SSH firewall rule only applies on the Private profile, so on a Public network `ssh` just times out. In admin PowerShell, run `Get-NetConnectionProfile` and look at `NetworkCategory`. If it says `Public`, fix it with:

```powershell
Set-NetConnectionProfile -InterfaceAlias "Wi-Fi" -NetworkCategory Private
```

Use the `InterfaceAlias` that `Get-NetConnectionProfile` shows (for example `Ethernet` on a wired connection). Windows can flip a network back to Public after a reset or when you join it again, so check this first whenever SSH suddenly stops working.

**Install your Ubuntu key** (create the key first, in section 4, step 1)

Where the key goes depends on whether your Windows account is an administrator (most home laptops are). First, check two things in admin PowerShell:

- `net localgroup administrators`: if your username is in the list, you're an administrator and use the first row below.
- `Test-Path C:\ProgramData\ssh`: if it says `False`, run `Start-Service sshd` once. The service creates that folder on its first start.

| Account type | Key file | Extra step |
| --- | --- | --- |
| Administrator | `C:\ProgramData\ssh\administrators_authorized_keys` | Lock the file down (below) |
| Standard user | `C:\Users\<you>\.ssh\authorized_keys` | None |

**Neither key file exists yet: you create it.** `C:\ProgramData` is also hidden in File Explorer, so the files won't show up there. Don't make the file in Notepad, which can add `.txt` or save it in an encoding sshd can't read. Use PowerShell instead, pasting the whole one-line contents of your Ubuntu public key (the `.pub` file, for example `~/.ssh/id_ed25519.pub`) between the quotes.

**Administrator account** (admin PowerShell):

```powershell
Set-Content -Path C:\ProgramData\ssh\administrators_authorized_keys -Value "ssh-ed25519 AAAA...your-key... you@ubuntu" -Encoding ascii
icacls C:\ProgramData\ssh\administrators_authorized_keys /inheritance:r /grant "Administrators:F" /grant "SYSTEM:F"
```

**Standard account** (normal PowerShell):

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.ssh"
Set-Content -Path "$env:USERPROFILE\.ssh\authorized_keys" -Value "ssh-ed25519 AAAA...your-key... you@ubuntu" -Encoding ascii
```

Check it with `Get-Content` on the same path: it should print your key as one unbroken line. Without the `icacls` permission fix, Windows silently ignores an administrator's key and asks for a password instead.

**Optional hardening** (after key login works): in `C:\ProgramData\ssh\sshd_config`, add the line `PasswordAuthentication no` **uncommented** (no `#` in front) and **above** the `Match Group administrators` block near the end of the file. Anything below a `Match` line only applies inside that match, so the setting is ignored there. Then run `Restart-Service sshd`. The key script does this with `-DisablePasswordAuth`, and keeps a backup as `sshd_config.bak`. If you ever need password login instead, it's your Microsoft account password, not the PIN.

## 4. Set up the Ubuntu side

**Scripts:** [scripts/04-setup-ssh-client.sh](scripts/04-setup-ssh-client.sh) uses your existing key (or creates one if you have none), adds the `laptop` shortcut and tests the login. [scripts/04-open-tunnel.sh](scripts/04-open-tunnel.sh) opens the tunnel (add `--autossh` to keep it up).

Ubuntu holds the SSH key and opens the tunnel; nothing else needs installing for the first test.

1. **Use or create a key.** If you already made one for the laptop, use it; don't make a second. Otherwise run `ssh-keygen -t ed25519` (a passphrase is optional). Copy the contents of the key's `.pub` file into the laptop's key file (section 3).
2. **Add a shortcut** to `~/.ssh/config`. This is required if your key has a non-default name (for example `~/.ssh/printer`): ssh only offers `id_ed25519`, `id_rsa` and similar names on its own, so another key needs `IdentityFile`. `<windows-user>` is the name from `whoami` on the laptop.

    ```
    Host laptop
        HostName <laptop-ip>
        User <windows-user>
        IdentityFile ~/.ssh/<your-key>
        IdentitiesOnly yes
        LocalForward 44388 127.0.0.1:44388
        ServerAliveInterval 30
        ExitOnForwardFailure yes
    ```

3. **Test the login:** `ssh laptop`. It should log you in with no password prompt and land in a Windows `cmd` prompt. Type `exit`.

4. **Open the tunnel:** `ssh -N laptop` (the long form is `ssh -N -L 44388:127.0.0.1:44388 laptop`). It prints nothing and keeps running; leave that terminal open. Ubuntu's `http://127.0.0.1:44388` now reaches PreFormServer on the laptop, encrypted.

**Forward to `127.0.0.1`, not `localhost`.** On the laptop, Windows can resolve `localhost` to the IPv6 address `::1`, where PreFormServer isn't listening. The tunnel then opens fine, but every request gets `curl: (52) Empty reply from server`.

**Optional: keep the tunnel up automatically.** Install `autossh` (`sudo apt install autossh`) and run `autossh -M 0 -N laptop` instead. It reconnects after the laptop sleeps or the Wi-Fi drops. It can later become a systemd user service once everything works.

## 5. Verify it works

**Script:** [scripts/05-verify.sh](scripts/05-verify.sh) runs checks 1 to 4 and prints PASS or FAIL for each (add `--printer-ip <printer-ip>` if discovery finds nothing).

Run these on Ubuntu with the tunnel open and PreFormServer showing `READY FOR INPUT`. Each step should pass before the next.

1. **Server answers:** `curl http://127.0.0.1:44388/devices/` returns JSON (a list of printers, possibly empty before discovery). Use a real endpoint like this one: the bare `/` isn't a reliable check.
2. **API paths:** if step 1 returns 404, try `curl http://127.0.0.1:44388/v1/devices/`. If that one answers, your server uses the `/v1/` paths from the [current API reference](https://developer.formlabs.com/api-reference); add `/v1` to the paths below.
3. **Find the printer:**

    ```bash
    curl -X POST http://127.0.0.1:44388/discover-devices/ \
      -H "Content-Type: application/json" \
      -d '{"timeout_seconds": 10}'
    ```

    If it finds nothing, discover at the printer's IP instead by sending `{"ip_address": "<printer-ip>", "timeout_seconds": 10}`.

4. **List printers:** `curl "http://127.0.0.1:44388/devices/?can_print=true"` should show the Form 4 with its serial name.
5. **Dry run without printing:** create a scene, import a small STL from a folder on the laptop, auto-orient, auto-support, and save a `.form` file. Open that `.form` in PreForm on the laptop and check the supports by eye before sending a real print.

Printing to the Form 4 by its IP or serial name on your network needs no Formlabs login. A login (`/login/`) is only needed for Dashboard-registered printers, Fleet Control queues or printing from outside your network.

## 6. Connect solidcraft and Claude

**Script:** [scripts/06-connect-solidcraft.sh](scripts/06-connect-solidcraft.sh) mounts the jobs folder and registers the connector. Not tested yet.

Once section 5 passes, the plan is to add the [formlabs-local-mcp](https://github.com/mkebiclioglu/formlabs-local-mcp) connector to Claude Code on Ubuntu, pointed at the tunnel, so a session can go from a solidcraft model to a print.

**The one catch is file paths.** PreFormServer opens STL files on the laptop, not on Ubuntu, and the connector's own SSH mode doesn't support Windows hosts. The plan is a shared jobs folder over the same SSH connection:

1. On the laptop, create `C:\PreFormJobs`.
2. On Ubuntu, mount it: `sudo apt install sshfs`, `mkdir ~/preform-jobs`, then `sshfs laptop:/C:/PreFormJobs ~/preform-jobs`.
3. Add the connector with the tunnel and the folder mapping:

    ```bash
    claude mcp add --scope user --transport stdio \
      --env PREFORM_SERVER_URL=http://127.0.0.1:44388 \
      --env PREFORM_SPAWN=0 \
      --env PREFORM_SERVER_PATH_STYLE=native \
      --env PREFORM_PATH_MAP=/home/<you>/preform-jobs=C:/PreFormJobs \
      --env FORMLABS_ALLOWED_PATHS=/home/<you>/preform-jobs \
      --env FORMLABS_TOOLS=prep \
      formlabs -- npx -y formlabs-local-mcp@1.1.3
    ```

`FORMLABS_TOOLS=prep` starts with preparation tools only (import, orient, support, layout, checks, save `.form`) and no printing. Switch it to `all` once you trust the flow.

**The workflow it enables:**

1. solidcraft exports the STL into `~/preform-jobs`.
2. Claude creates a Form 4 scene with your resin and layer height.
3. Import, auto-orient, auto-support and auto-layout, then run the printability checks (thin walls, cups, minima).
4. Save a `.form` for review in PreForm on the laptop.
5. Once approved, send it to the Form 4 by IP or serial name.

If SSHFS turns out to be flaky, the fallback is copying each STL with `scp file.stl laptop:/C:/PreFormJobs/` before importing.

## Security notes

The Local API has no authentication and no encryption, so the only thing protecting it is who can reach port 44388. Anyone who reaches it can upload files, start or cancel prints, and read or write files on the laptop through the paths they send.

- **Never port-forward** 44388 or 22 on your router, and never put the laptop in a DMZ.
- **Don't open 44388** in Windows Firewall. With the tunnel it isn't needed, and PreFormServer only listens on localhost anyway.
- **SSH by key only.** Once key login works, set `PasswordAuthentication no`. Keep the private key (`~/.ssh/<your-key>`, without `.pub`) private on Ubuntu; if that machine is ever compromised, delete its line from the laptop's key file.
- **Private networks only.** Keep the laptop's network on Private and SSH limited to the Private profile, so the setup is closed on café or hotel Wi-Fi.
- **Stop it when idle.** Close the PreFormServer window and the tunnel when you're not printing.
- **Check before a real print.** Save a `.form` and look at it in PreForm first, at least until the automated flow has proven itself on a few parts.

## Troubleshooting

**Script:** [scripts/troubleshoot-ssh.ps1](scripts/troubleshoot-ssh.ps1) runs the laptop-side SSH checks below in order.

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `.\PreFormServer.exe` not recognized | Wrong folder, or missing `.\` | `cd` into the folder holding the exe; in PowerShell keep the `.\` prefix |
| Server never prints `READY FOR INPUT` | First start still unpacking, or port 44388 in use | Wait a minute; check with `netstat -ano \| findstr 44388` and close the other program (often a second PreForm or PreFormServer) |
| `ssh` says Connection refused or times out | Network set to Public, sshd not running, firewall blocking 22, or wrong IP | Run the checks below |
| `Permission denied (publickey,keyboard-interactive)` | Wrong username, or the key isn't offered | Use the Windows account name from `whoami` on the laptop, not your Ubuntu name; a key with a non-default name needs `IdentityFile` + `IdentitiesOnly yes` in `~/.ssh/config` (section 4) |
| `ssh` asks for a password | Key not accepted | Admin account: key must be in `administrators_authorized_keys` with the `icacls` fix; check the key is one unbroken line |
| `PasswordAuthentication no` has no effect | Line still commented, or below the `Match` block | Uncomment it and move it above `Match Group administrators` in `sshd_config`, then `Restart-Service sshd` |
| `curl: (52) Empty reply from server` through the tunnel | Tunnel forwards to `localhost`, which Windows resolves to IPv6 | Forward to `127.0.0.1`: `ssh -N -L 44388:127.0.0.1:44388 laptop`, and fix `LocalForward` in `~/.ssh/config` |
| Tunnel opens but `curl 127.0.0.1:44388/devices/` fails | PreFormServer not running, or something on Ubuntu already uses 44388 | Check the laptop window; on Ubuntu run `ss -ltnp \| grep 44388` |
| `bind: Address already in use` when opening the tunnel | An old tunnel is still running | `pkill -f "ssh -N"` (or close that terminal) and reopen |
| Discover finds no printer | Printer asleep, on another network, or discovery blocked | Wake the Form 4; confirm it's on the same network; discover by `ip_address` |
| Tunnel drops after a while | Laptop sleep or Wi-Fi drop | Turn off sleep while printing; use `autossh` |
| Import fails with a path error | Path is an Ubuntu path, not a laptop path | The server opens files on the laptop; put STLs in the shared jobs folder (section 6) |
| 404 on an endpoint | API path version mismatch | Try the same path with or without `/v1/` |

**If `ssh` times out, check in this order:**

1. On the laptop, `Get-NetConnectionProfile` should say `Private`. If it says `Public`, run `Set-NetConnectionProfile -InterfaceAlias "Wi-Fi" -NetworkCategory Private`. This is the most common cause.
2. `Get-Service sshd` should say `Running`.
3. `Get-NetFirewallRule -Name OpenSSH-Server-In-TCP | Select Enabled, Profile` should show `True` and a profile that includes `Private`.
4. From Ubuntu, `nc -zv <laptop-ip> 22` should report that the connection succeeded. If it does, the network path is fine and any remaining problem is the key or the username.

## Sources

- [Formlabs API downloads and release notes](https://formlabs.com/support/Formlabs-API-downloads-and-release-notes/): PreFormServer 3.66.0 download, December 10, 2026
- [Formlabs Local API reference](https://developer.formlabs.com/api-reference): localhost binding, `--port`, `/v1/` endpoints, login
- [Formlabs Local API 0.9.1 reference](https://formlabs-dashboard-api-resources.s3.us-east-1.amazonaws.com/formlabs-local-api-v0.9.1.html): `READY FOR INPUT`, discover, devices, scene and print endpoints
- [formlabs-local-mcp](https://glama.ai/mcp/servers/mkebiclioglu/formlabs-local-mcp): connector install, environment variables, tools
