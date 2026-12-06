# shellcheck shell=bash
# Shared helpers for existence-checked PATH assembly.

expand_home_path() {
  # Expand only a leading ~/ or a bare ~.
  local input=${1:-}
  case "$input" in
    "~") printf '%s\n' "${HOME:-}" ;;
    "~/"*) printf '%s\n' "${HOME:-}/${input#\~/}" ;;
    *) printf '%s\n' "$input" ;;
  esac
}

path_has_dir() {
  local needle=${1:-}
  [ -n "$needle" ] || return 1
  case ":${PATH:-}:" in
    *":$needle:"*) return 0 ;;
  esac
  return 1
}

add_path_dir() {
  local candidate=${1:-}
  [ -n "$candidate" ] || return 1
  [ -d "$candidate" ] || return 0
  if path_has_dir "$candidate"; then
    return 0
  fi
  if [ -n "${PATH:-}" ]; then
    PATH="$candidate:$PATH"
  else
    PATH="$candidate"
  fi
  export PATH
}

read_path_candidates() {
  local config=${1:-}
  [ -r "$config" ] || return 1
  sed -n 's/^[[:space:]]*"\([^"]*\)",\{0,1\}[[:space:]]*$/\1/p' "$config"
}

load_profile_paths() {
  local config=${1:-}
  local raw
  local expanded
  local candidates
  local old_ifs

  [ -r "$config" ] || return 1
  candidates=$(read_path_candidates "$config") || return 1
  [ -n "$candidates" ] || return 1

  old_ifs=$IFS
  IFS='
'
  # shellcheck disable=SC2086
  for raw in $candidates; do
    expanded=$(expand_home_path "$raw")
    add_path_dir "$expanded"
  done
  IFS=$old_ifs
  export PATH
  return 0
}
