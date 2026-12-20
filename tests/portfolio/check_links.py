#!/usr/bin/env python3
# Provenance: illustrative. Written for this repository.
"""Fail if any Markdown file links to a repository path that does not exist, or to a heading
anchor that does not exist. External http(s) links are not fetched (CI must not depend on
the network or on third-party sites)."""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
LINK = re.compile(r"(?<!!)\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
IMAGE = re.compile(r"!\[[^\]]*\]\(([^)\s]+)\)")
HTML_SRC = re.compile(r"""(?:src|srcset|href)=["']([^"']+)["']""")
HEADING = re.compile(r"^(#{1,6})\s+(.*?)\s*#*\s*$")
FENCE = re.compile(r"^\s*(```|~~~)")


def slug(text):
    text = re.sub(r"`([^`]*)`", r"\1", text)
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = text.strip().lower()
    text = re.sub(r"[^\w\- ]", "", text)
    return text.replace(" ", "-")


def anchors(path):
    found, counts, in_code = set(), {}, False
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            if FENCE.match(line):
                in_code = not in_code
                continue
            m = None if in_code else HEADING.match(line)
            if m:
                s = slug(m.group(2))
                n = counts.get(s, 0)
                found.add(s if n == 0 else f"{s}-{n}")
                counts[s] = n + 1
    return found


def targets(path):
    in_code = False
    with open(path, encoding="utf-8") as fh:
        for n, line in enumerate(fh, 1):
            if FENCE.match(line):
                in_code = not in_code
                continue
            if in_code:
                continue
            line = re.sub(r"`[^`]*`", "", line)
            for rx in (LINK, IMAGE, HTML_SRC):
                for m in rx.finditer(line):
                    yield n, m.group(1)


def main():
    broken = checked = 0
    for base, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in {".git", "node_modules"}]
        for name in files:
            if not name.endswith(".md"):
                continue
            src = os.path.join(base, name)
            rel_src = os.path.relpath(src, ROOT)
            for n, target in targets(src):
                if re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I):
                    continue  # http:, https:, mailto: and the like
                checked += 1
                path_part, _, frag = target.partition("#")
                dest = src if not path_part else os.path.normpath(os.path.join(base, path_part))
                if not os.path.exists(dest):
                    print(f"{rel_src}:{n}: missing path {target}")
                    broken += 1
                elif frag and dest.endswith(".md") and frag not in anchors(dest):
                    print(f"{rel_src}:{n}: missing anchor {target}")
                    broken += 1
    print(f"checked {checked} repository links: {broken} broken")
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main())
