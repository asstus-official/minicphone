#!/usr/bin/env bash

# Read changed paths as NUL-delimited records. The caller validates archives.
check_paths() (
  local result path blocked=0
  shopt -s nocasematch
  while IFS= read -r -d '' path; do
    case "$path" in
      config|config/*|config.tar|.toolchains/windows|.toolchains/windows/*|.toolchains/downloads|.toolchains/downloads/*|src/*/build|src/*/build/*|src/*/logs|src/*/logs/*)
        printf 'Blocked private or generated path: %q\n' "$path" >&2
        blocked=1
        ;;
    esac
  done < "$1"

  result=0
  git check-ignore --no-index -z --stdin < "$1" > "$2" || result=$?
  if (( result > 1 )); then
    return "$result"
  fi
  while IFS= read -r -d '' path; do
    if [ "$path" != config.tar.gpg ]; then
      printf 'Blocked ignored path: %q\n' "$path" >&2
      blocked=1
    fi
  done < "$2"
  return "$blocked"
)

check_config_archive() {
  local object=$1 packets
  if ! git cat-file -e "$object" 2>/dev/null; then
    return 0
  fi
  # Inspect packet metadata without decrypting, prompting or printing its contents.
  if ! packets=$(git cat-file blob "$object" |
      LC_ALL=C gpg --no-options --batch --no-tty --list-only --list-packets 2>/dev/null) ||
    ! grep -q '^:symkey enc packet:' <<< "$packets" ||
    ! grep -q '^:encrypted data packet:' <<< "$packets" ||
    grep -E '^:[^:]+' <<< "$packets" |
      grep -qvE '^:(symkey enc|encrypted data) packet:'; then
    printf 'Blocked config.tar.gpg. Provide a passphrase-encrypted GPG archive.\n' >&2
    return 1
  fi
}
