#!/usr/bin/env python3
"""Validate the JSON-compatible YAML configuration."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "paths.yml"


def main() -> int:
    data = json.loads(CONFIG.read_text(encoding="utf-8"))
    assert isinstance(data, dict), "top level must be an object"
    assert data.get("require_directory") is True, "require_directory must be true"
    candidates = data.get("candidates")
    assert isinstance(candidates, list), "candidates must be a list"
    assert candidates, "candidates must not be empty"
    for item in candidates:
        assert isinstance(item, str), "candidate must be a string"
        assert item.startswith("~") or item.startswith("/"), item
        assert " " not in item, item
    print(f"validated {len(candidates)} candidates")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
