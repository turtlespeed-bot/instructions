# Working in this repo

- Follow [SPEC.md](SPEC.md) exactly. Start new guides from `template/`.
- To pick up where the person is on a guide, read `guides/<id>/state.yaml` first, then that guide's `README.md`.
- When the person reports progress, update only `state.yaml` (and its `updated` time). Record only what they confirmed; untested steps stay `todo` or `unverified`.
- Edit a guide's `README.md` or scripts only when the instructions are wrong or missing a step, and bump `updated` in its frontmatter.
- Never commit IPs, usernames, hostnames of the person's machines, keys, passwords, serial numbers or email addresses. Scripts take them as parameters.
- Before committing: `python3 tools/build_index.py` (commit the regenerated `index.json`) and `shellcheck` on any `.sh` you changed.
- Keep the repo clean: no other top-level folders or files without updating SPEC.md and README.md.
