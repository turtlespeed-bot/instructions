---
spec: 1
id: claude-github-cloudflare-website
title: Website setup with Claude, GitHub and Cloudflare Pages
summary: Set up a plain HTML website so that asking Claude for a change in a project thread edits the GitHub repository, and Cloudflare Pages publishes every push to main on your own domain within a minute or two.
status: draft
created: 2026-12-14
updated: 2026-12-23
tags: [website, claude, github, cloudflare-pages, static-site, cloudflare-access, cloudflare-d1]
platforms: [any]
sections:
  - n: 1
    title: Create the GitHub repository and the site folder
    platform: any
    scripts: [01-scaffold-site.sh]
  - n: 2
    title: Put the domain on Cloudflare
    platform: any
    scripts: []
  - n: 3
    title: Create the Cloudflare Pages project
    platform: any
    scripts: []
  - n: 4
    title: Attach the custom domain
    platform: any
    scripts: []
  - n: 5
    title: Connect Claude to GitHub and the repository
    platform: any
    scripts: []
  - n: 6
    title: Write the project instructions
    platform: any
    scripts: []
  - n: 7
    title: Ask for a change and check it is live
    platform: any
    scripts: [07-check-live.sh]
  - n: 8
    title: Undo changes and keep save points
    platform: any
    scripts: []
  - n: 9
    title: Add a private area behind a login
    platform: any
    scripts: [09-check-private.sh]
  - n: 10
    title: Keep costs out of the public files
    platform: any
    scripts: []
  - n: 11
    title: Add a database for the private area
    platform: any
    scripts: []
---

# Website setup with Claude, GitHub and Cloudflare Pages

## Overview

This setup lets you change a website by describing the change in everyday words. Three services each do one job, and nothing runs on your own computer.

- **GitHub:** holds every file of the site in one repository, and keeps the full history of changes.
- **Claude (a project on claude.ai):** each request gets its own thread. Claude clones the repository in a cloud session, edits the files, checks the result, commits and pushes.
- **Cloudflare:** holds the domain's DNS, and Cloudflare Pages watches the repository's `main` branch and publishes the `site` folder on every push.

The site is plain HTML, CSS and a little JavaScript with **no build step**: the files in `site/` are exactly what visitors receive. That keeps it fast, free or nearly free to host, and easy for a person or an agent to read.

```
you, in a Claude thread  ->  commit on main (GitHub)  ->  Cloudflare Pages deploy  ->  https://<domain>
```

Sections 1 to 6 are done once. Sections 7 and 8 are the everyday loop. Sections 9 to 11 are optional: a private area for the owner, with a login and a database, on the same site. Angle brackets are placeholders: `<owner>/<repo>` is your repository and `<domain>` your domain.

## 1. Create the GitHub repository and the site folder

**Script:** [scripts/01-scaffold-site.sh](scripts/01-scaffold-site.sh) creates the starter files below inside a clone of the repository, skipping any that already exist.

1. On GitHub, create a new repository. Private is fine: Cloudflare Pages and Claude both work with private repositories.
2. Keep everything that is published in one folder named `site/`, one folder per address: `site/index.html` is `/`, and `site/shop/index.html` is `/shop/`. Design files, notes and tools live elsewhere in the repository and are never served.
3. Add these starter files (the script writes them):
    - `site/index.html`: the home page.
    - `site/404.html`: shown for any address that does not exist.
    - `site/_headers`: tells browsers to re-check pages, styles and scripts on every visit, so a push shows up on the next page load.
    - `README.md`: what the site is and how it deploys.
4. Commit and push to `main`. Cloudflare can only offer `main` as the production branch once it exists on GitHub.

A starting `_headers`:

```
/*
  X-Content-Type-Options: nosniff
  Referrer-Policy: strict-origin-when-cross-origin

/assets/css/*
  Cache-Control: public, max-age=0, must-revalidate
/assets/js/*
  Cache-Control: public, max-age=0, must-revalidate
/assets/img/*
  Cache-Control: public, max-age=3600
```

## 2. Put the domain on Cloudflare

Using the root of a domain (`<domain>` rather than `www.<domain>`) with Pages requires the domain's DNS to be on the same Cloudflare account as the Pages project.

1. If you buy the domain through Cloudflare Registrar, it is already on your account and there is nothing more to do here.
2. If the domain is registered elsewhere, add it in the Cloudflare dashboard as a new domain, then change the nameservers at your registrar to the two Cloudflare gives you. Wait until Cloudflare shows the domain as active.
3. If you own a second spelling of the domain, put it on the same account too. Section 4 redirects it to the main one.
4. Turn on two-step sign-in for the Cloudflare account. Whoever controls it controls the domain.

## 3. Create the Cloudflare Pages project

Done once, by hand, in the Cloudflare dashboard.

1. Go to **Workers & Pages**, choose **Create application**, then **Pages**, then **Import an existing Git repository**.
2. Choose **GitHub** and sign in when asked. When GitHub asks which repositories Cloudflare may access, choose **Only select repositories** and pick the website repository.
3. Select the repository and choose **Begin setup**. Use these settings:

    | Setting | Value |
    | --- | --- |
    | Production branch | `main` |
    | Framework preset | None |
    | Build command | *(empty)* |
    | Build output directory | `site` |

4. Choose **Save and Deploy**. The first deployment takes about a minute and gives you an address ending in `.pages.dev`. Open it and check the home page loads.

From now on every push to `main` is published automatically. A push to any other branch gets its own **preview deployment** with its own link, which is what makes pull request reviews possible later (section 7).

## 4. Attach the custom domain

1. In the Pages project, open **Custom domains** and choose **Set up a custom domain**.
2. Enter `<domain>` and continue. Because the domain is on the same account, Cloudflare creates the DNS record and the certificate itself. Add the domain here first; creating the DNS record by hand without this step gives a 522 error.
3. Decide what `www.<domain>` does. Either add it as a second custom domain, or redirect it to the root with a Bulk Redirect as described in Cloudflare's "Redirecting www to domain apex" page.
4. For a second spelling of the domain, redirect the whole domain to the main one with a Redirect Rule or Bulk Redirect on that domain, so there is one address for search engines and customers.
5. Open `https://<domain>` and check it shows the same page as the `.pages.dev` address.

## 5. Connect Claude to GitHub and the repository

1. In Claude, connect your GitHub account at `https://claude.ai/connect-github`.
2. Install the **Claude GitHub App** on the website repository (from the same page, or from the app's page on GitHub). Choose **Only select repositories** here as well. Project threads need the app installed on each repository they clone.
3. Create a project in Claude for the business or the site, and add the repository to it in the project's settings under repositories.
4. Start a thread and ask something harmless, such as "list the pages of the site". If Claude answers from the files, access works.

Each thread runs in its own temporary cloud session: it clones the repository fresh, works there, and pushes its commits back. Nothing is kept in the session afterwards, so anything not pushed is lost. That is also why the repository, not the chat, is the record of what the site is.

## 6. Write the project instructions

Project instructions are standing rules every thread in the project follows. Write down the things you would otherwise repeat in every request. A working set for a website:

- **What the business is** and what the site is for, in two or three sentences.
- **How to publish.** Either "push straight to `main` so changes go live" or "open a pull request for every change". See the trade-off in section 7.
- **The words for parts of the site.** Keep a glossary file in the repository (for example `docs/glossary.md`) that names each part of a page, and tell Claude to use it and add new terms to it. Requests like "make the item cards smaller" then mean the same thing every time.
- **Defaults for recurring work**, such as what every new product page must include.

Also keep three short documents in the repository, so a new thread or a new person can pick up without asking:

- `README.md` at the top: what each folder is.
- `site/README.md`: a table of each address and the file behind it, what is still a placeholder, and how caching works.
- A process page that explains this publishing flow in plain language.

Never put passwords, API tokens or customer data in the repository or the project instructions. This setup needs no secrets at all: Cloudflare and Claude each reach GitHub through their own app.

## 7. Ask for a change and check it is live

**Script:** [scripts/07-check-live.sh](scripts/07-check-live.sh) checks that the site answers and, optionally, that a phrase from your change is on the page.

1. In a project thread, describe the change using the glossary's words, for example "move the Shop section above the CNC section". Claude reads the current files, makes the edit, checks it (often with a screenshot), and commits with a message that says what changed and why.
2. With **straight to main**, the commit is pushed to `main` and Cloudflare Pages publishes it within a minute or two. This is the fast choice while the site is young and one person decides everything.
3. With **pull requests**, Claude pushes to its own branch and opens a pull request. Cloudflare builds a preview link for the branch, you look at it, and merging the pull request publishes it. Switch to this when more than one person needs a say, or the site is taking real orders.
4. Check the result: open the page, or run `./07-check-live.sh --url https://<domain>/ --expect "<a phrase from the change>"`.
5. If the page looks unchanged, reload once. Shared style and script files are linked with a short version code (`site.css?v=<hash>`); when one changes, the code in the pages that link it has to change too, so browsers fetch the new copy.

Data that changes often, such as prices, can live in JSON files under `site/data/` instead of in the pages. A scheduled task or a GitHub Actions workflow can then update a file and commit it to `main`, and the site updates with no page edited.

## 8. Undo changes and keep save points

Every change is a commit, and GitHub keeps all of them, so nothing is ever lost.

1. **Undo one change:** ask Claude to revert that commit. The undo is itself a new commit, so it can be undone too.
2. **Roll back a bad deployment quickly:** in the Pages project's **Deployments** list, pick an earlier production deployment and choose **Rollback**. Then fix or revert the commit in the repository, or the next push will publish the problem again.
3. **Save points:** keep a `SAVEPOINTS.md` file at the top of the repository listing known-good states of the whole site: a number, the date, the commit, and what the site had. Ask Claude to "make a save point" after any milestone.
4. **Go back to a save point:** ask Claude to "revert the site to save point N". By hand it is:

    ```bash
    git checkout <commit> -- site
    git commit -m "Revert site to save point <n>"
    git push origin main
    ```

    Only `site/` is restored, in a new commit, so the history stays and the rewind is published like any other change.

## 9. Add a private area behind a login

**Script:** [scripts/09-check-private.sh](scripts/09-check-private.sh) checks, without signing in, that each private address asks for the login.

A static site has no accounts, but Cloudflare Access can put a login in front of one folder. The owner types an email address, gets a one-time code by email, and only approved addresses get in. It is free for a small team. Use it for owner-only pages such as cost calculators. Customers need no login.

1. Pick one folder for everything private, for example `site/office/`, so one rule covers every page and file added later. Give its pages their own plain header: no cart, no customer menu.
2. Mark it as not for search engines: `<meta name="robots" content="noindex, nofollow">` in each page and `Disallow: /office/` in `robots.txt`. This is only a courtesy to search engines. The login is what protects it.
3. In the Cloudflare dashboard, open **Zero Trust**. The first time, it asks for a team name and a plan; choose Free.
4. Go to **Access**, **Applications**, **Add an application**, and choose **Self-hosted**.
5. Under **Public hostnames**, add one row per domain the site answers on: leave the subdomain empty, pick the domain from the list, and type the path `office` (no leading slash).
6. Add a policy: action **Allow**, selector **Emails**, and the owner's email address. Leave the login method as **One-time PIN**.
7. Go through to the last screen and press the final **Create** or **Save** button. The application protects nothing until it appears in the Applications list.
8. Test in a private browser window: the page must ask for an email and send a code. Then run the script against every domain and against a data file in the folder.

Two more doors need closing, because Cloudflare Pages serves the same files at other addresses:

- **The `.pages.dev` address.** It is not offered in the Access domain list. Make the folder not exist there with a small Pages Function, saved as `functions/office/_middleware.js` at the top of the repository (next to `site/`, not inside it):

    ```js
    export async function onRequest(context) {
      const host = new URL(context.request.url).hostname;
      if (host.endsWith('.pages.dev')) return new Response('Not found', { status: 404 });
      return context.next();
    }
    ```

- **Old versions of the site.** Every past deployment stays reachable at its own `<code>.<project>.pages.dev` address, including versions from before a file was made private. In the Pages project, open **Settings**, **General**, and turn on the **Access policy** for preview deployments. It then reads "Preview deployments are restricted by a Cloudflare Access policy".

Once the lock is on, Claude's cloud sessions cannot open the private pages on the live site either. They test them on a local copy and confirm only that the live address asks for the login.

## 10. Keep costs out of the public files

A calculator that runs in the visitor's browser needs its numbers in a file the browser can fetch, and anyone can open that file. Hiding the page does not hide the file.

1. Keep the real costs, hours, hourly rate and markup in one file inside the private folder, for example `site/office/costs.json`.
2. Have a small script in the repository work out a **selling-price table** from it, with the rate and markup already multiplied in, and write that to a public file such as `site/data/prices.json`. The public page reads only this table. A visitor can see prices, which are public anyway, but cannot work back to the costs.
3. Give the private area its own copy of the calculator that reads the cost file and shows the breakdown.
4. Check both sides agree: run the public and the private calculation on a few hundred random sizes and compare the totals.
5. After moving a file from public to private, expect Cloudflare to serve the saved copy of the old address for a few hours. Clear it at once with **Caching**, **Configuration**, **Purge Everything**.
6. Rerun the script after every rate change, so the public prices follow.

## 11. Add a database for the private area

Without a database, numbers typed into a page are gone on reload, and every saved change has to go through the repository. Cloudflare D1 is a small SQL database in the same account. Its free plan is far more than a one-person business uses.

1. In the Cloudflare dashboard, open **Storage & Databases**, **D1**, and create a database. Copy its name and its **Database ID**. The ID is an identifier, not a password.
2. Link it to the site in the repository's `wrangler.toml`. When that file holds the Pages settings, Cloudflare reads database links from it and the dashboard's Bindings screen is managed by the file:

    ```toml
    name = "<project>"
    pages_build_output_dir = "site"

    [[d1_databases]]
    binding = "DB"
    database_name = "<database-name>"
    database_id = "<database-id>"
    ```

3. Put the scripts that use the database under the private folder's path, for example `functions/office/api/`, so the login from section 9 covers them. A first script that proves the link works:

    ```js
    // functions/office/api/db-check.js  ->  /office/api/db-check
    export async function onRequestGet({ env }) {
      if (!env.DB) return Response.json({ ok: false, problem: 'No DB binding' }, { status: 500 });
      const { results } = await env.DB.prepare("SELECT name FROM sqlite_master WHERE type = 'table'").all();
      return Response.json({ ok: true, tables: results.map((r) => r.name) });
    }
    ```

4. Push, wait for the deployment, sign in and open `/office/api/db-check`. It should answer `"ok": true`.
5. Never let a public page call a script that writes to the database. Anything outside the private path is open to everyone.
6. The repository no longer records every change once data lives in the database. Export the database back to the repository on a schedule, so there is still a history and a backup.

## Security notes

- A push to `main` publishes immediately. Keep write access to the repository limited, and give both GitHub apps (Cloudflare Pages and Claude) access to selected repositories only.
- Turn on two-step sign-in for GitHub, Cloudflare and Claude. Any one of them can change the live site.
- Everything in `site/` is public the moment it is pushed, even if the repository is private. Keep cut lists, costs, supplier prices and customer details out of that folder, or inside a private area locked as in section 9. A private area has three doors: each domain, the `.pages.dev` address and the old deployments. Close all three.
- Forms on a static site have no server. Until a form service is connected, say so on the page, and never collect card details on a page you built yourself.

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| The repository is not listed when creating the Pages project | The Cloudflare GitHub app has no access to it | In GitHub, open Settings, Applications, Cloudflare Workers and Pages, Configure, and add the repository. |
| `main` is not offered as the production branch | Nothing has been pushed yet | Push a first commit to `main`, then reload. |
| The deployment succeeds but the site shows a 404 | Build output directory is not `site`, or `site/index.html` is missing | Fix the setting under the project's build configuration and retry the deployment. |
| The custom domain shows a 522 error | A DNS record was made by hand before the domain was added to the Pages project | Remove the record, add the domain under Custom domains, and let Cloudflare create it. |
| The custom domain stays "verifying" | Nameservers not yet switched, or CAA records block Cloudflare's certificate | Wait for the domain to show active; remove or widen the CAA records. |
| A change is pushed but the old page still shows | Browser cache, or a stylesheet's version code was not updated | Reload; check the deployment finished; update the `?v=` code on the changed file. |
| The private page still opens without a login | The Access application was never saved, or its path is wrong | Check it is in the Applications list; the path is `office` with no leading slash; try `office/*`. Test in a private window. |
| A file that was made private still opens at its old public address | Cloudflare is serving a saved copy | Purge the cache (section 10, step 5), or wait a few hours. |
| The dashboard will not let you add a database binding | The repository's `wrangler.toml` manages the project's settings | Add the binding to that file (section 11, step 2) and push. |
| Claude says it cannot read or push to the repository | GitHub not connected, or the Claude GitHub App is not installed on that repository | Redo section 5, steps 1 and 2. |
| A thread's work is missing later | The session ended before the commit was pushed | Ask Claude to commit and push before you leave a thread; check the repository's commit list. |

## Next steps

- Add a `sitemap.xml` and `robots.txt` once the real pages exist.
- Switch to pull requests with preview links when the site starts taking orders.
- Connect a payment or form service when you are ready to replace email orders.
- Move saved rates and stock counts into the database, with pages in the private area to edit them.

## Sources

- [Git integration guide, Cloudflare Pages docs](https://developers.cloudflare.com/pages/get-started/git-integration/): creating the project from a GitHub repository, build settings, production and preview deployments
- [Custom domains, Cloudflare Pages docs](https://developers.cloudflare.com/pages/configuration/custom-domains/): root domains need the zone on Cloudflare, the 522 warning, CAA records
- [Redirecting www to domain apex, Cloudflare Pages docs](https://developers.cloudflare.com/pages/how-to/www-redirect/): the Bulk Redirect for `www`
- [Use Claude Code in the cloud, Claude Code docs](https://code.claude.com/docs/en/claude-code-on-the-web): cloud sessions clone from GitHub and push branches; projects need the Claude GitHub App on each repository
- [Self-hosted applications, Cloudflare One docs](https://developers.cloudflare.com/cloudflare-one/applications/configure-apps/self-hosted-public-app/): adding an application with a domain and path, and an Allow policy
- [One-time PIN login, Cloudflare One docs](https://developers.cloudflare.com/cloudflare-one/identity/one-time-pin): the emailed code
- [D1 pricing, Cloudflare docs](https://developers.cloudflare.com/d1/platform/pricing/): the free plan's daily limits
