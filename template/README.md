---
spec: 1
id: replace-with-folder-name
title: Replace with the guide title
summary: One or two sentences for a listing page: what this sets up and on which machines.
status: draft
created: 2026-01-01
updated: 2026-01-01
tags: [example]
platforms: [ubuntu]
sections:
  - n: 1
    title: First section title
    platform: ubuntu
    scripts: [01-first-section.sh]
  - n: 2
    title: Second section title
    platform: ubuntu
    scripts: []
---

# Replace with the guide title

## Overview

One paragraph: what the setup does, then which machine does what.

- **Machine A:** its role.
- **Machine B:** its role.

Every numbered section that is commands has a script in [scripts/](scripts/). Scripts take IPs, usernames and keys as parameters and store none of them.

## 1. First section title

**Script:** [scripts/01-first-section.sh](scripts/01-first-section.sh) does the steps below.

One sentence on what this section achieves and where it runs.

1. First step: `command --flag <placeholder>`.
2. Second step.

## 2. Second section title

Steps that need a person (a settings screen, a cable) and have no script.

## Security notes

- Only if the setup opens anything up.

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| What you see | Why | What to do |

## Sources

- [Page title](https://example.com): what it supports
