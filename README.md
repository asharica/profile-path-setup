# profile-path-setup

`profile-path-setup` is a small POSIX shell entry point for constructing a predictable `PATH` from local binary directories. It is intended for junior shell users who want a readable `.profile` fragment rather than an opaque framework. The implementation checks directory existence before each addition and avoids duplicate entries.

## Quick start

1. Copy `.profile` into your home directory or source it from an existing profile.
2. Install the module and configuration under `~/.config/profile-path`:
```
mkdir -p ~/.config/profile-path
cp -R modules config ~/.config/profile-path/
```
3. Start a new login shell.

If the module is absent, `.profile` applies a two-directory fallback.

## Configuration

`config/paths.yml` is a YAML document written in JSON syntax so it can be parsed by Python's standard `json` module. Candidate entries are expanded for a leading `~/` and tested with `[ -d ... ]`.

```json
{
  "candidates": [
    "~/.local/bin",
    "~/bin"
  ],
  "require_directory": true
}
```

| Flag or variable | Default | Effect |
| --- | --- | --- |
| `PROFILE_PATH_ROOT` | `$HOME/.config/profile-path` | Root containing `modules/path.sh` and `config/paths.yml`. |
| `PROFILE_PATH_CONFIG` | `$PROFILE_PATH_ROOT/config/paths.yml` | Alternate candidate list. |
| `PATH` | inherited | Modified only when a candidate directory exists and is not already present. |

Exit codes are relevant only to the test helpers:

| Code | Meaning |
| --- | --- |
| `0` | Configuration loaded or assertion passed. |
| `1` | Missing configuration, failed assertion, or invalid fixture. |

## Example

Input configuration:

```json
{"candidates": ["~/missing", "~/bin"], "require_directory": true}
```

Given that `~/bin` exists and `~/missing` does not, the resulting prefix is:

```text
/home/user/bin:/usr/local/bin:/usr/bin:/bin
```

The missing directory is skipped. A directory already present later in `PATH` is not moved.

## Tests

```sh
sh tests/check_profile.sh
python3 tests/check_config.py
```

The shell test creates temporary directories, sources `modules/path.sh`, and checks ordering and duplicate suppression. The Python test validates the JSON-compatible YAML document and candidate shape.

## Limitations

The loader handles a deliberately small configuration subset: a `candidates` array of strings and a `require_directory` boolean. It does not implement general YAML parsing, glob expansion, or shell-specific path rewriting.
