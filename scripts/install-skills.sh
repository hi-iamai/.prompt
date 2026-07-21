#!/usr/bin/env bash
set -euo pipefail

dry_run=false
if [[ "${1:-}" == "--dry-run" ]]; then
  dry_run=true
  shift
fi

skill="${1:-all}"
target_dir="${2:-${CURSOR_SKILLS_DIR:-"$HOME/.cursor/skills"}}"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
skills_root="$(cd -- "$script_dir/.." && pwd)/skills"

if [[ ! -d "$skills_root" ]]; then
  printf 'Skills directory does not exist: %s\n' "$skills_root" >&2
  exit 1
fi

available=()
while IFS= read -r -d '' directory; do
  [[ -f "$directory/SKILL.md" ]] && available+=("$directory")
done < <(find "$skills_root" -mindepth 1 -maxdepth 1 -type d -print0)

if [[ "$skill" == "all" ]]; then
  selected=("${available[@]}")
else
  selected=()
  for directory in "${available[@]}"; do
    [[ "$(basename -- "$directory")" == "$skill" ]] && selected+=("$directory")
  done
  if (( ${#selected[@]} == 0 )); then
    printf "Unknown skill '%s'. Available skills:" "$skill" >&2
    printf ' %s' "${available[@]##*/}" >&2
    printf '\n' >&2
    exit 1
  fi
fi

if (( ${#selected[@]} == 0 )); then
  printf 'No installable skills found in %s\n' "$skills_root" >&2
  exit 1
fi

for directory in "${selected[@]}"; do
  destination="$target_dir/$(basename -- "$directory")"
  if [[ -e "$destination" || -L "$destination" ]]; then
    printf 'Destination already exists: %s. No skills were installed.\n' "$destination" >&2
    exit 1
  fi
done

if [[ "$dry_run" == false ]]; then
  mkdir -p -- "$target_dir"
fi

for directory in "${selected[@]}"; do
  destination="$target_dir/$(basename -- "$directory")"
  if [[ "$dry_run" == true ]]; then
    printf 'Would install %s -> %s\n' "$(basename -- "$directory")" "$destination"
  else
    ln -s -- "$directory" "$destination"
    printf 'Installed %s -> %s\n' "$(basename -- "$directory")" "$destination"
  fi
done
