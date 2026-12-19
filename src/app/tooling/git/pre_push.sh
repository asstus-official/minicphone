#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
source src/app/tooling/git/check_paths.sh

scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/commits" "$scratch/paths" "$scratch/blocked" "$scratch/archives"; rmdir -- "$scratch"' EXIT

while read -r local_ref local_oid remote_ref remote_oid; do
  case "$remote_ref" in
    refs/heads/main|refs/heads/test|refs/heads/dev)
      printf 'Push blocked for %s. Use a pull request for this branch.\n' "$remote_ref" >&2
      exit 1
      ;;
  esac

  # Ref deletions do not upload new content.
  if [[ "$local_oid" =~ ^0+$ ]]; then
    continue
  fi
  if ! tip=$(git rev-parse --verify --quiet "${local_oid}^{commit}"); then
    printf 'Push blocked. Cannot inspect %s as a commit.\n' "$local_ref" >&2
    exit 1
  fi
  range=("$tip")
  if [[ ! "$remote_oid" =~ ^0+$ ]]; then
    if ! base=$(git rev-parse --verify --quiet "${remote_oid}^{commit}"); then
      printf 'Push blocked. Fetch %s before checking its history.\n' "$remote_ref" >&2
      exit 1
    fi
    range+=("^$base")
  fi

  # Review each outgoing commit, including files added and later removed.
  git rev-list "${range[@]}" > "$scratch/commits"
  git diff-tree --stdin --root -m -r --no-commit-id --no-renames \
    --diff-filter=ACMT --name-only -z < "$scratch/commits" > "$scratch/paths"
  check_paths "$scratch/paths" "$scratch/blocked"
  git rev-list --full-history "${range[@]}" -- config.tar.gpg > "$scratch/archives"
  while IFS= read -r commit; do
    check_config_archive "$commit:config.tar.gpg"
  done < "$scratch/archives"
done
