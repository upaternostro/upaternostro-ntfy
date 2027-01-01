#!/usr/bin/env bash
# Opens an issue when ntfy publishes a release newer than the tested one.
# Requires git and an authenticated GitHub CLI (GH_TOKEN).
set -euo pipefail

upstream=binwiederhier/ntfy
tested=v$(sed -n "s/^ *\$package_version *= *'\([^']*\)'.*/\1/p" manifests/params.pp)
latest=$(gh api "repos/$upstream/releases/latest" --jq .tag_name)

if [ "$tested" = "$latest" ]; then
  echo "Up to date: $tested"
  exit 0
fi

# Closed issues count too: closing one means the release has been reviewed
title="ntfy $latest: review upstream changes"
found=$(gh issue list --state all --search "\"$title\" in:title" --json title --jq '.[].title')
if grep -qxF "$title" <<<"$found"; then
  echo "Issue already exists: $title"
  exit 0
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone --quiet --filter=blob:none "https://github.com/$upstream" "$work/ntfy"

# GitHub limits an issue body to 65536 characters
section() {
  local heading=$1 limit=$2
  shift 2
  git -C "$work/ntfy" diff "$tested" "$latest" -- "$@" >"$work/diff"
  printf '\n## %s\n\n' "$heading"
  if [ ! -s "$work/diff" ]; then
    echo "No changes."
    return
  fi
  echo '````diff'
  head -c "$limit" "$work/diff"
  printf '\n````\n'
  if [ "$(wc -c <"$work/diff")" -gt "$limit" ]; then
    echo "Truncated: see the full comparison."
  fi
}

{
  echo "Tested: $tested, latest: $latest."
  echo
  echo "https://github.com/$upstream/compare/$tested...$latest"
  section 'Server configuration' 30000 server/server.yml
  section 'CLI (users, ACLs, tokens, tiers)' 30000 cmd/user.go cmd/access.go cmd/token.go cmd/tier.go
} >"$work/body.md"

gh issue create --title "$title" --body-file "$work/body.md"
