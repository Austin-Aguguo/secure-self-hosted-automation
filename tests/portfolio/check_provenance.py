#!/usr/bin/env python3
# Provenance: illustrative. Written for this repository.
"""Fail unless every code and configuration file says where it came from, and agrees with
the register in docs/provenance.md.

Classes:
  reconstructed  rebuilt from the written record of the deployed system; not a copy of it
  adapted        derived from source text in that record, with names generalised
  illustrative   written for this repository to show a pattern, test or demo

Files that cannot carry a comment (JSON) are covered by the register alone.
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CODE_DIRS = ["compose", "postgres", "host", "backup", "deploy", "tests", "demo/sandbox",
             "architecture", ".github"]
SKIP_EXT = {".md", ".mmd", ".svg", ".png"}
NO_COMMENT_EXT = {".json"}
HEADER = re.compile(r"Provenance:\s*(reconstructed|adapted|illustrative)\b")
ROW = re.compile(r"^\|\s*`([^`]+)`\s*\|\s*(reconstructed|adapted|illustrative)\s*\|")


def register():
    rows = {}
    with open(os.path.join(ROOT, "docs", "provenance.md"), encoding="utf-8") as fh:
        for line in fh:
            m = ROW.match(line)
            if m:
                rows[m.group(1)] = m.group(2)
    return rows


def code_files():
    for d in CODE_DIRS:
        for base, _, files in os.walk(os.path.join(ROOT, d)):
            for name in files:
                rel = os.path.relpath(os.path.join(base, name), ROOT)
                if os.path.splitext(name)[1] not in SKIP_EXT:
                    yield rel


def main():
    reg = register()
    problems = 0
    seen = set()
    for rel in sorted(code_files()):
        seen.add(rel)
        ext = os.path.splitext(rel)[1]
        declared = None
        if ext not in NO_COMMENT_EXT:
            with open(os.path.join(ROOT, rel), encoding="utf-8") as fh:
                head = "".join(fh.readline() for _ in range(15))
            m = HEADER.search(head)
            if not m:
                print(f"{rel}: no provenance header in its first 15 lines")
                problems += 1
            else:
                declared = m.group(1)
        if rel not in reg:
            print(f"{rel}: not listed in docs/provenance.md")
            problems += 1
        elif declared and reg[rel] != declared:
            print(f"{rel}: header says {declared}, register says {reg[rel]}")
            problems += 1
    for rel in sorted(set(reg) - seen):
        if not os.path.exists(os.path.join(ROOT, rel)):
            print(f"docs/provenance.md lists {rel}, which does not exist")
            problems += 1
    print(f"checked {len(seen)} files against {len(reg)} register entries: {problems} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
