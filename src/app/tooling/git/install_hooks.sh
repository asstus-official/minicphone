#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
if git config --get core.hooksPath >/dev/null; then
  printf 'Preserve the existing core.hooksPath and add the project checks there.\n' >&2
  exit 1
fi

# Check both destinations before installing either hook.
for name in pre-commit pre-push; do
  hook=$(git rev-parse --git-path "hooks/$name")
  if [[ -L "$hook" ]] ||
    { [[ -e "$hook" ]] &&
      ! grep -Fxq "# Minicphone app $name dispatcher" "$hook"; }; then
    printf 'Preserve the existing hook at %s and add the project check there.\n' "$hook" >&2
    exit 1
  fi
done

for name in pre-commit pre-push; do
  hook=$(git rev-parse --git-path "hooks/$name")
  mkdir -p -- "$(dirname -- "$hook")"
  printf '#!/bin/sh\n# Minicphone app %s dispatcher\nexec bash src/app/tooling/git/%s.sh "$@"\n' \
    "$name" "${name//-/_}" > "$hook"
  chmod +x -- "$hook"
  printf 'Installed %s\n' "$hook"
done
