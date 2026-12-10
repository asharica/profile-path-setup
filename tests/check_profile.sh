#!/usr/bin/env bash
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../modules/path.sh
. "$ROOT/modules/path.sh"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

assert_contains() {
  local needle=$1
  case ":${PATH:-}:" in
    *":$needle:"*) ;;
    *) fail "PATH is missing $needle" ;;
  esac
}

assert_missing() {
  local needle=$1
  case ":${PATH:-}:" in
    *":$needle:"*) fail "PATH unexpectedly contains $needle" ;;
  esac
}

assert_once() {
  local needle=$1
  local count
  count=$(printf '%s\n' "$PATH" | tr ':' '\n' | grep -c -F -x "$needle" || true)
  [ "$count" -eq 1 ] || fail "$needle appears $count times"
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

HOME="$tmp/home"
PATH="/usr/bin:/bin"
export HOME PATH

mkdir -p "$HOME/.local/bin" "$HOME/bin" "$HOME/.cargo/bin"

load_profile_paths "$ROOT/config/paths.yml"

assert_contains "$HOME/.local/bin"
assert_contains "$HOME/bin"
assert_once "$HOME/.local/bin"

cat > "$tmp/custom.yml" <<'YAML'
{
  "candidates": [
    "~/missing",
    "~/bin",
    "~/missing"
  ],
  "require_directory": true
}
YAML

PATH="/usr/bin:/bin"
load_profile_paths "$tmp/custom.yml"

assert_missing "$HOME/missing"
assert_contains "$HOME/bin"
assert_once "$HOME/bin"

PATH="$HOME/bin:/usr/bin:/bin"
load_profile_paths "$tmp/custom.yml"
assert_once "$HOME/bin"

printf 'profile path checks passed\n'
