#!/usr/bin/env bash
# Provenance: illustrative. Written for this repository.
# Render every architecture/*.mmd to a light SVG (<name>.svg) and a dark SVG (<name>-dark.svg).
# The .mmd files hold structure only; colours come from themes/, so one source serves both modes.
# Requires: @mermaid-js/mermaid-cli (mmdc). Usage: architecture/render.sh
set -euo pipefail
cd "$(dirname "$0")"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
printf '{"args":["--no-sandbox"]}\n' > "$work/puppeteer.json"

for src in *.mmd; do
  name="${src%.mmd}"
  for theme in light dark; do
    if [ "$theme" = light ]; then out="$name.svg"; bg="#ffffff"; else out="$name-dark.svg"; bg="#0d1117"; fi
    cat "$src" "themes/$theme.classdefs" > "$work/$name.mmd"
    mmdc --quiet -p "$work/puppeteer.json" -c "themes/$theme.json" -b "$bg" \
      -i "$work/$name.mmd" -o "$out"
    # Give the SVG its real pixel size (mmdc emits width="100%"), so an <img> shows it at
    # natural size or scaled down to the column, never stretched.
    # shellcheck disable=SC2016  # the JavaScript below is meant to be single-quoted
    node -e '
      const fs = require("fs"); const f = process.argv[1];
      let s = fs.readFileSync(f, "utf8");
      const m = s.match(/viewBox="[-\d.]+ [-\d.]+ ([\d.]+) ([\d.]+)"/);
      s = s.replace(/<svg id="my-svg" width="100%"/,
        `<svg id="my-svg" width="${Math.ceil(m[1])}" height="${Math.ceil(m[2])}"`)
       .replace(/style="max-width: [\d.]+px; /, "style=\"");
      fs.writeFileSync(f, s);' "$out"
    echo "rendered $out"
  done
done
