#!/usr/bin/env bash
# Website setup with Claude, GitHub and Cloudflare Pages, section 1:
# create the starter files for a plain HTML site.
#
# Run it inside a clone of the website repository. It writes site/index.html,
# site/404.html and site/_headers, and skips any file that already exists, so it
# is safe to run twice. It does not commit or push. No sudo needed.
#
# Usage:
#   ./01-scaffold-site.sh [--repo <path-to-clone>] [--title "<site title>"]
#     --repo    folder of the cloned repository (default: current folder)
#     --title   text for the page title and heading (default: "My site")
#
# Example:
#   ./01-scaffold-site.sh --repo ~/code/<repo> --title "<business name>"
set -euo pipefail

repo="." title="My site"
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo) repo="$2"; shift 2 ;;
    --title) title="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

if [[ ! -d "$repo/.git" ]]; then
  echo "FAIL  $repo is not a git repository. Clone the website repository first."
  exit 1
fi

# The title goes into HTML, so escape the characters that matter there.
amp='&amp;' lt='&lt;' gt='&gt;'
safe_title=${title//&/"$amp"}
safe_title=${safe_title//</"$lt"}
safe_title=${safe_title//>/"$gt"}

site="$repo/site"
mkdir -p "$site"

write_if_missing() {
  local path="$1"
  if [[ -e "$path" ]]; then
    echo "SKIP  $path already exists"
    cat >/dev/null
  else
    cat >"$path"
    echo "MADE  $path"
  fi
}

write_if_missing "$site/index.html" <<HTML
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$safe_title</title>
</head>
<body>
  <h1>$safe_title</h1>
  <p>Coming soon.</p>
</body>
</html>
HTML

write_if_missing "$site/404.html" <<HTML
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Page not found | $safe_title</title>
</head>
<body>
  <h1>Page not found</h1>
  <p><a href="/">Back to the home page</a></p>
</body>
</html>
HTML

write_if_missing "$site/_headers" <<'HEADERS'
/*
  X-Content-Type-Options: nosniff
  Referrer-Policy: strict-origin-when-cross-origin

# Styles and scripts: always check for a newer copy, so a push shows on the next visit.
/assets/css/*
  Cache-Control: public, max-age=0, must-revalidate
/assets/js/*
  Cache-Control: public, max-age=0, must-revalidate

/assets/img/*
  Cache-Control: public, max-age=3600
HEADERS

echo "PASS  starter files are in $site"
echo "NEXT  review them, then: git -C \"$repo\" add site && git -C \"$repo\" commit -m \"Add starter site\" && git -C \"$repo\" push origin main"
