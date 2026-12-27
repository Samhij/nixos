#!/usr/bin/env python3
"""Skip Fluxer's Wayland getSources picker.

On Wayland, desktopCapturer.getSources() opens the xdg-desktop-portal picker
and tears that PipeWire session down afterwards. getDisplayMedia then opens a
second picker. Hyprland does not restore the first selection, so Fluxer ends up
with overlapping portal sessions and "Failed to get sources."

Returning a placeholder source lets Chromium open the portal once, at capture
time.
"""

from __future__ import annotations

import pathlib
import re
import sys

PATTERN = re.compile(
    r'async function \w+\(\w+\)\{let \w+=\w+==="window"\?\["window"\]:\["screen"\];'
    r"return \w+\.getSources\(\{types:\w+,thumbnailSize:\w+\}\)\}"
)
REPLACEMENT = 'async function Goe(e){return[{id:"screen:0:0",name:"Entire screen"}]}'


def main() -> int:
    if len(sys.argv) != 2:
        print(f"usage: {sys.argv[0]} <extracted-asar-dir>", file=sys.stderr)
        return 2

    root = pathlib.Path(sys.argv[1])
    matches: list[pathlib.Path] = []
    for path in root.joinpath("dist/main").rglob("*.js"):
        text = path.read_text(encoding="utf-8")
        if PATTERN.search(text):
            matches.append(path)

    if len(matches) != 1:
        print(
            f"expected exactly one Wayland getSources helper, found {len(matches)}",
            file=sys.stderr,
        )
        return 1

    path = matches[0]
    text = path.read_text(encoding="utf-8")
    patched, count = PATTERN.subn(REPLACEMENT, text, count=1)
    if count != 1:
        print(f"failed to patch {path}", file=sys.stderr)
        return 1
    path.write_text(patched, encoding="utf-8")
    print(f"patched {path.relative_to(root)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
