# instructions

Setup guides that a person can follow, a script can run, an AI agent can pick up, and a website can publish. Every guide uses the same layout, described in [SPEC.md](SPEC.md).

## Guides

| Guide | Platforms | Progress |
| --- | --- | --- |
| [Form 4 remote printing setup guide](guides/form4-remote-printing/README.md) | Windows, Ubuntu | In progress |
| [Starting a small woodworking business in Florida](guides/florida-small-business-startup/README.md) | Any | Not started |
| [Website setup with Claude, GitHub and Cloudflare Pages](guides/claude-github-cloudflare-website/README.md) | Any | In progress |
| [AI communication shorthand](guides/ai-communication-shorthand/README.md) | Any | In progress |

## Layout

```
guides/<id>/README.md     the guide: YAML frontmatter + Markdown, numbered sections
guides/<id>/scripts/      PowerShell (.ps1) and bash (.sh) scripts, one or more per section
guides/<id>/state.yaml    where the person is: done, next, decisions, gotchas
template/                 copy this to start a new guide
schema/                   JSON Schemas for the frontmatter and state.yaml
index.json                generated catalogue of all guides, for a website
tools/build_index.py      validates every guide and regenerates index.json
```

## For each reader

- **People:** open a guide's `README.md`. Each numbered section links the script that does the same steps; run it with `-?` (PowerShell) or `--help` (bash) first. Scripts ask for your IPs, usernames and keys as parameters and never store them.
- **AI agents:** read `guides/<id>/state.yaml` first, then the guide. Update `state.yaml` as the person makes progress. Rules are in [SPEC.md](SPEC.md#3-stateyaml-ai-handoff) and [CLAUDE.md](CLAUDE.md).
- **Websites:** read [index.json](index.json) for the list, and each guide's `README.md` (frontmatter + Markdown) for the page. Content loaders in Astro, Hugo, Eleventy or Next can point straight at `guides/*/README.md`.

## Adding a guide

Copy `template/` to `guides/<id>/`, fill it in, then:

```bash
pip install pyyaml jsonschema
python3 tools/build_index.py
```

That validates every guide (schema, section headings, script links, no private IPs or emails) and rewrites `index.json`. CI runs the same check plus `shellcheck` on every pull request.

To have another project write a guide in this format, give it the prompt in [SPEC.md](SPEC.md#asking-another-project-for-a-guide).
