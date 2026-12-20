#!/usr/bin/env python3
# Provenance: illustrative. Written for this repository.
"""Fail if the repository contains anything that looks like a credential or a live identifier.

Complements a general-purpose scanner (gitleaks in CI) with rules specific to this platform:
overlay-network node names, home-network addresses, hardware addresses, monitoring ping URLs
and personal e-mail addresses. Matches are reported by file, line and rule, never printed.

Optional private deny-list: PRIVATE_DENYLIST=/path/outside/the/repo, one literal string per
line (real hostnames, usernames and so on). Keep that file out of the repository: a committed
deny-list would publish the very values it hunts for.
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SKIP_DIRS = {".git", "node_modules"}
SKIP_FILES = {os.path.join("tests", "portfolio", "scan_secrets.py")}

RULES = [
    ("private key block", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("age secret key", re.compile(r"AGE-SECRET-KEY-1[0-9A-Z]{20,}")),
    ("Anthropic API key", re.compile(r"sk-ant-[A-Za-z0-9_-]{20,}")),
    ("Google API key (AIza)", re.compile(r"AIza[0-9A-Za-z_-]{35}")),
    ("Google API key (AQ.)", re.compile(r"\bAQ\.[A-Za-z0-9_-]{20,}")),
    ("Telegram bot token", re.compile(r"\b\d{8,10}:[A-Za-z0-9_-]{35}\b")),
    ("healthchecks ping URL", re.compile(r"hc-ping\.com/[0-9a-f-]{20,}", re.I)),
    ("Tailscale node name", re.compile(r"\b[a-z0-9-]+\.tail[0-9a-f]{4,}\.ts\.net\b", re.I)),
    ("home-network address", re.compile(r"\b192\.168\.\d{1,3}\.\d{1,3}\b")),
    ("hardware (MAC) address", re.compile(r"\b(?:[0-9a-f]{2}:){5}[0-9a-f]{2}\b", re.I)),
    ("MAC-derived interface name", re.compile(r"\bwlx[0-9a-f]{12}\b", re.I)),
    ("JWT", re.compile(r"\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}")),
]
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@([A-Za-z0-9.-]+\.[A-Za-z]{2,})")
ALLOWED_EMAIL_DOMAINS = ("example.com", "example.org", "example.invalid", "localhost",
                         "users.noreply.github.com")


def text_files():
    for base, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            path = os.path.join(base, name)
            rel = os.path.relpath(path, ROOT)
            if rel in SKIP_FILES:
                continue
            try:
                with open(path, encoding="utf-8") as fh:
                    yield rel, fh.read().splitlines()
            except (UnicodeDecodeError, OSError):
                continue


def main():
    deny = []
    if os.environ.get("PRIVATE_DENYLIST"):
        with open(os.environ["PRIVATE_DENYLIST"], encoding="utf-8") as fh:
            deny = [l.strip().lower() for l in fh if l.strip() and not l.startswith("#")]
    findings = 0
    scanned = 0
    for rel, lines in text_files():
        scanned += 1
        for n, line in enumerate(lines, 1):
            for name, rx in RULES:
                if rx.search(line):
                    print(f"{rel}:{n}: {name}")
                    findings += 1
            for m in EMAIL.finditer(line):
                if not m.group(1).lower().endswith(ALLOWED_EMAIL_DOMAINS):
                    print(f"{rel}:{n}: e-mail address outside the example domains")
                    findings += 1
            low = line.lower()
            for i, entry in enumerate(deny, 1):
                if entry in low:
                    print(f"{rel}:{n}: private deny-list entry #{i}")
                    findings += 1
    print(f"scanned {scanned} text files, {len(deny)} deny-list entries: {findings} finding(s)")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
