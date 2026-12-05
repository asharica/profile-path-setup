# shellcheck shell=bash
# Login-shell entry point for local PATH candidates.
# Source from ~/.profile or copy this file to ~/.profile.

PROFILE_PATH_ROOT=${PROFILE_PATH_ROOT:-"$HOME/.config/profile-path"}
PROFILE_PATH_CONFIG=${PROFILE_PATH_CONFIG:-"$PROFILE_PATH_ROOT/config/paths.yml"}

if [ -r "$PROFILE_PATH_ROOT/modules/path.sh" ]; then
  # shellcheck source=modules/path.sh
  . "$PROFILE_PATH_ROOT/modules/path.sh"
  if ! load_profile_paths "$PROFILE_PATH_CONFIG"; then
    printf '%s\n' "profile-path: could not load $PROFILE_PATH_CONFIG" >&2
  fi
else
  # Minimal fallback for machines without the module installed.
  for profile_dir in "$HOME/.local/bin" "$HOME/bin"; do
    [ -d "$profile_dir" ] || continue
    case ":$PATH:" in
      *":$profile_dir:"*) ;;
      *)
        if [ -n "${PATH:-}" ]; then
          PATH="$profile_dir:$PATH"
        else
          PATH="$profile_dir"
        fi
        ;;
    esac
  done
  export PATH
fi
