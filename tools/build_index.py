#!/usr/bin/env python3
"""Validate every guide in guides/ and write index.json.

Usage:
  python3 tools/build_index.py           validate and rewrite index.json
  python3 tools/build_index.py --check   validate; fail if index.json is out of date (CI)

Needs: pip install pyyaml jsonschema
"""
import datetime as dt
import json
import re
import sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator, FormatChecker

ROOT = Path(__file__).resolve().parent.parent
GUIDES = ROOT / "guides"
INDEX = ROOT / "index.json"
REPO_URL = "https://github.com/turtlespeed-bot/instructions"

# Values that should never be committed: private IPv4 addresses and email addresses.
LEAK_PATTERNS = [
    re.compile(r"\b(?:(?:10|127)\.\d{1,3}|192\.168|172\.(?:1[6-9]|2\d|3[01]))(?:\.\d{1,3}){2}\b"),
    re.compile(r"\b[\w.+-]+@[\w-]+(?:\.[\w-]+)*\.[A-Za-z]{2,}\b"),
]
LEAK_ALLOW = {"127.0.0.1"}


def load_schema(name):
    return Draft202012Validator(
        json.loads((ROOT / "schema" / name).read_text()), format_checker=FormatChecker()
    )


def jsonable(value):
    """YAML turns dates into date objects; turn them back into ISO strings."""
    if isinstance(value, dict):
        return {k: jsonable(v) for k, v in value.items()}
    if isinstance(value, list):
        return [jsonable(v) for v in value]
    if isinstance(value, (dt.date, dt.datetime)):
        return value.isoformat().replace("+00:00", "Z")
    return value


def split_frontmatter(text, path, errors):
    match = re.match(r"^---\n(.*?)\n---\n(.*)$", text, re.S)
    if not match:
        errors.append(f"{path}: missing YAML frontmatter between --- lines")
        return None, ""
    return jsonable(yaml.safe_load(match.group(1))), match.group(2)


def check_leaks(path, errors):
    text = path.read_text(errors="replace")
    for pattern in LEAK_PATTERNS:
        for hit in pattern.findall(text):
            if hit not in LEAK_ALLOW:
                errors.append(f"{path.relative_to(ROOT)}: looks like a private value: {hit!r}")


def check_guide(folder, guide_schema, state_schema, errors):
    rel = folder.relative_to(ROOT)
    readme, state_file, scripts_dir = folder / "README.md", folder / "state.yaml", folder / "scripts"
    if not readme.exists():
        errors.append(f"{rel}: missing README.md")
        return None
    meta, body = split_frontmatter(readme.read_text(), rel / "README.md", errors)
    if meta is None:
        return None
    for err in guide_schema.iter_errors(meta):
        errors.append(f"{rel}/README.md frontmatter: {'/'.join(map(str, err.path))}: {err.message}")
    if meta.get("id") != folder.name:
        errors.append(f"{rel}: frontmatter id {meta.get('id')!r} must equal the folder name")

    headings = re.findall(r"^## (\d+)\. (.+?)\s*$", body, re.M)
    want = [(str(s.get("n")), s.get("title")) for s in meta.get("sections", [])]
    if headings != want:
        errors.append(f"{rel}/README.md: numbered '## n. title' headings {headings} do not match frontmatter sections {want}")

    listed = set()
    for section in meta.get("sections", []):
        for script in section.get("scripts", []):
            listed.add(script)
            if not (scripts_dir / script).exists():
                errors.append(f"{rel}: section {section.get('n')} lists missing script scripts/{script}")
            elif not re.match(rf"^0*{section.get('n')}-", script):
                errors.append(f"{rel}: scripts/{script} should start with section number {section.get('n'):02d}-")
            if f"scripts/{script}" not in body:
                errors.append(f"{rel}/README.md: section {section.get('n')} should link scripts/{script}")
    on_disk = {p.name for p in scripts_dir.glob("*") if p.is_file()} if scripts_dir.exists() else set()
    for extra in sorted(on_disk - listed):
        if re.match(r"^\d{2}-", extra) and not extra.startswith("00-"):
            errors.append(f"{rel}: scripts/{extra} is numbered but not listed in any section")

    for path in [readme, state_file, *sorted(scripts_dir.glob("*"))]:
        if path.exists() and path.is_file():
            check_leaks(path, errors)

    state = None
    if not state_file.exists():
        errors.append(f"{rel}: missing state.yaml")
    else:
        state = jsonable(yaml.safe_load(state_file.read_text()))
        for err in state_schema.iter_errors(state):
            errors.append(f"{rel}/state.yaml: {'/'.join(map(str, err.path))}: {err.message}")
        if state.get("guide") != folder.name:
            errors.append(f"{rel}/state.yaml: guide must be {folder.name!r}")
        state_ns = [s.get("n") for s in state.get("sections", [])]
        meta_ns = [s.get("n") for s in meta.get("sections", [])]
        if state_ns != meta_ns:
            errors.append(f"{rel}/state.yaml: sections {state_ns} must match the guide's {meta_ns}")

    entry = dict(meta)
    entry["path"] = f"guides/{folder.name}/README.md"
    entry["url"] = f"{REPO_URL}/blob/main/guides/{folder.name}/README.md"
    entry["progress"] = state.get("overall") if state else None
    entry["progress_updated"] = state.get("updated") if state else None
    entry["scripts"] = sorted(on_disk)
    return entry


def main():
    check_only = "--check" in sys.argv[1:]
    guide_schema, state_schema = load_schema("guide.schema.json"), load_schema("state.schema.json")
    errors, entries = [], []
    for folder in sorted(p for p in GUIDES.iterdir() if p.is_dir()) if GUIDES.exists() else []:
        entry = check_guide(folder, guide_schema, state_schema, errors)
        if entry:
            entries.append(entry)
    entries.sort(key=lambda e: (e.get("updated", ""), e["id"]), reverse=True)
    index = json.dumps({"spec": 1, "guides": entries}, indent=2, ensure_ascii=False) + "\n"

    if errors:
        print("\n".join(f"ERROR {e}" for e in errors))
        sys.exit(1)
    if check_only:
        if not INDEX.exists() or INDEX.read_text() != index:
            print("ERROR index.json is out of date: run python3 tools/build_index.py and commit it")
            sys.exit(1)
        print(f"OK {len(entries)} guide(s) valid, index.json up to date")
    else:
        INDEX.write_text(index)
        print(f"OK {len(entries)} guide(s) valid, wrote index.json")


if __name__ == "__main__":
    main()
