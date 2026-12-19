#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
source src/app/tooling/git/check_paths.sh

git diff --cached --check
scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/paths" "$scratch/blocked"; rmdir -- "$scratch"' EXIT
git diff --cached --no-renames --diff-filter=ACMT --name-only -z > "$scratch/paths"
check_paths "$scratch/paths" "$scratch/blocked"

if ! git diff --cached --quiet --diff-filter=ACMT -- config.tar.gpg; then
  check_config_archive :config.tar.gpg
fi

if ! scanner=$(git config --local --get app.gitleaksPath); then
  scanner=gitleaks
fi
if ! command -v "$scanner" >/dev/null; then
  printf 'Commit blocked. Install Gitleaks or set git config --local app.gitleaksPath.\n' >&2
  exit 1
fi
"$scanner" git --staged --redact=100 --no-banner
