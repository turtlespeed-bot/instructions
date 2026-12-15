# Instruction set format (spec v1)

Every instruction set in this repo is one folder under `guides/`, and every folder has the same three parts. Each part serves one reader.

```
guides/<id>/
├── README.md      human guide: YAML frontmatter + Markdown body
├── state.yaml     AI handoff: where the person is now, what is next
└── scripts/       runnable steps, one or more per numbered section
    ├── 02-start-server.ps1
    └── 04-open-tunnel.sh
```

| Reader | Reads | Why this format |
| --- | --- | --- |
| Human | `README.md` body | Renders on GitHub, prints cleanly, copy-pastes into a doc. |
| Script runner | `scripts/` | Each numbered section that is just commands becomes a script, so nobody retypes them. |
| AI (Claude or another agent) | `state.yaml`, then `README.md` | Small, structured and current. An agent knows what is done, what is next and what went wrong before, without re-asking. |
| Website | `README.md` frontmatter + body, and `/index.json` | Markdown with YAML frontmatter is what Astro, Hugo, Eleventy and Next content loaders ingest directly. `index.json` is the catalogue for listing pages. |

The guide (`README.md`) changes rarely. `state.yaml` changes every time the person makes progress. Keeping them apart means progress updates never touch the published page.

## 1. `README.md`: the guide

### Frontmatter

```yaml
---
spec: 1                       # this spec's version
id: form4-remote-printing     # same as the folder name: lowercase, digits, hyphens
title: Form 4 remote printing setup guide
summary: One or two sentences for a listing page or a search result.
status: draft                 # draft | stable | deprecated
created: 2026-12-14
updated: 2026-12-14
tags: [formlabs, ssh]
platforms: [windows, ubuntu]  # windows | ubuntu | linux | macos | raspberry-pi | any
source: https://...           # optional: where it was first written (Claude Doc, issue, ...)
sections:                     # every numbered section, in order
  - n: 1
    title: Laptop prerequisites
    platform: windows
    scripts: [01-check-prereqs.ps1]
  - n: 2
    title: Start the server
    platform: windows
    scripts: []               # empty when the section has no commands to automate
---
```

`schema/guide.schema.json` is the exact contract. `tools/build_index.py` checks every guide against it.

### Body

Write it like the Form 4 guide, which is the reference example:

- `# <title>` first, then a one-paragraph **Overview** that says what the setup does and which machine does what.
- Numbered sections as `## <n>. <title>`, matching `sections` in the frontmatter exactly. Each is a short run of steps the reader does in one sitting on one machine.
- Under a section that has scripts, one line straight after the heading (`**Scripts:**` when there are several): `**Script:** [scripts/02-start-server.ps1](scripts/02-start-server.ps1)`. Then the manual steps, so the reader can do it either way.
- Commands in fenced code blocks with a language (`powershell`, `bash`), or inline code for one-liners.
- Unnumbered sections after the steps, when needed and in this order: **Security notes**, **Troubleshooting** (a Symptom / Likely cause / Fix table), **Next steps**, **Sources** (links actually used, with what each one supports).
- Plain sentences, no emoji. Placeholders in angle brackets: `<laptop-ip>`, `<user>`.

## 2. `scripts/`: runnable sections

- Name: `<nn>-<slug>.<ext>`, where `<nn>` is the two-digit section number. Extension sets the platform: `.ps1` for Windows PowerShell, `.sh` for bash (Ubuntu, Raspberry Pi OS, macOS). A section may have several scripts. A helper not tied to one section uses `00-` or a plain name (`troubleshoot-ssh.ps1`).
- **No secrets and no personal values.** IPs, usernames, hostnames, keys, serial numbers and paths that identify the person come in as parameters (`param(...)` in PowerShell, flags in bash). Defaults are only generic values such as a port number or `C:\PreFormServer`.
- Safe to run twice: check before you create, append only if missing.
- Say what is happening, stop on the first error (`$ErrorActionPreference = 'Stop'`, `set -euo pipefail`), and end with a clear PASS/FAIL or next-step line.
- A header comment that names the guide and section, lists the parameters with an example, and says whether it needs admin or sudo.
- Bash scripts pass `shellcheck`. Each script starts with `--help` / `Get-Help` support.
- Anything destructive or that changes security settings is behind an explicit switch, not the default.

## 3. `state.yaml`: AI handoff

Short and factual, so an agent can read it first and continue. Exact contract: `schema/state.schema.json`.

```yaml
spec: 1
guide: form4-remote-printing
updated: 2026-12-14T05:00:00Z
overall: in-progress            # not-started | in-progress | blocked | done
summary: One or two sentences on where things stand right now.
sections:                       # one entry per numbered section
  - n: 1
    status: done                # todo | in-progress | done | unverified | skipped | blocked
    note: optional one line
next:                           # the next concrete actions, in order
  - Run scripts/05-verify.sh on Ubuntu with the tunnel open.
decisions:                      # choices made, so nobody reopens them
  - Use an SSH tunnel rather than opening port 44388.
gotchas:                        # things that went wrong and the fix
  - SSH timed out until the laptop's Wi-Fi was switched from Public to Private.
open_questions: []
environment:                    # facts about the person's setup, never IPs or secrets
  printer: Formlabs Form 4
```

Rules for agents updating it:

- Change `state.yaml` and `updated` whenever the person reports progress. Change `README.md` only when the instructions themselves are wrong or missing a step.
- Record only what the person confirmed. A step you suggested but nobody ran stays `todo`; a step that seems done but was not checked is `unverified`.
- Never write IPs, usernames, keys, passwords, serial numbers or emails into any file.

## 4. `index.json`: website catalogue

Generated, never edited by hand: `python3 tools/build_index.py` validates every guide and rewrites `/index.json` with each guide's frontmatter, its path, its script list and its current `overall` status. CI fails if `index.json` is out of date or a guide breaks the schema.

A site can either read `index.json` for listing pages and fetch each `README.md`, or point its content loader at `guides/*/README.md` directly.

## Adding a guide

1. Copy `template/` to `guides/<id>/`.
2. Fill in the frontmatter and body; add scripts for sections that are commands.
3. Fill in `state.yaml` with where the person is.
4. Run `python3 tools/build_index.py` and commit `index.json` with the guide.

## Asking another project for a guide

Paste this into the other project or chat:

> Write these instructions in the format of https://github.com/turtlespeed-bot/instructions/blob/main/SPEC.md: a `guides/<id>/` folder with `README.md` (YAML frontmatter + numbered `## <n>. <title>` sections), a `scripts/` folder with one PowerShell or bash script per section that is commands (parameters for IPs, users and keys, no secrets), and a `state.yaml` saying what is done and what is next. Use `template/` as the starting point and open a pull request to turtlespeed-bot/instructions, or give me the folder.

## Changing the spec

Bump `spec` in this file, the schemas and the template together, and update existing guides in the same pull request.
