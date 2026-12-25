#!/usr/bin/env python3
"""Fail if required Sparklore design tokens are missing from a CSS :root block."""

from __future__ import annotations

import pathlib
import sys

REQUIRED = [
    "--space-0",
    "--space-2",
    "--space-4",
    "--space-6",
    "--space-8",
    "--space-12",
    "--space-16",
    "--space-20",
    "--space-24",
    "--space-32",
    "--space-40",
    "--space-48",
    "--space-64",
    "--fs-16",
    "--r",
    "--r-sm",
    "--r-pill",
]


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: check_tokens.py <css-file>", file=sys.stderr)
        return 2
    path = pathlib.Path(sys.argv[1])
    text = path.read_text(encoding="utf-8")
    missing = [name for name in REQUIRED if name not in text]
    if missing:
        print(f"FAIL {path}: missing {', '.join(missing)}")
        return 1
    print(f"PASS {path}: {len(REQUIRED)} required tokens present")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
