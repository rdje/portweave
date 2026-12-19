#!/usr/bin/env bash
# knowledge-map/scripts/gen_knowledge_map.sh
# SPDX-License-Identifier: LGPL-2.1-or-later
# Derive KNOWLEDGE_MAP.md from its sources and print it to STDOUT (deterministic).
# Sources come from the index by default. Set SPINE_AFTER to render a committed revision.
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib/spine.sh"; spine_init KNOWLEDGE-MAP

cat <<'HDR'
# KNOWLEDGE_MAP — derived orientation map

<!-- Rendered by scripts/run map. Sources: knowledge-map/subsystems.md, docs/tasks/, docs/decisions/. -->

## Key subsystems
HDR
if spine_after_has knowledge-map/subsystems.md; then
  # embed the curated section with every HTML comment removed — same-line, multi-line, and one
  # left open at end of file. ⛔ Not `sed '/^<!--/,/-->/d'`: a range looks for its END on the lines
  # AFTER its start, so a one-line comment deleted everything down to the next `-->` (BK-12).
  spine_read knowledge-map/subsystems.md | awk '
    { line = $0; out = ""; marker = inc
      while (1) {
        if (inc) { j = index(line, "-->"); if (j == 0) { line = ""; break } line = substr(line, j + 3); inc = 0; marker = 1 }
        i = index(line, "<!--"); if (i == 0) { out = out line; break }
        out = out substr(line, 1, i - 1); line = substr(line, i + 4); inc = 1; marker = 1
      }
      # a line that carried a comment boundary and nothing else disappears entirely (no blank left)
      if (!marker || out ~ /[^[:space:]]/) print out
    }'
fi

echo
echo "## Task-trees"
echo
found=0
for f in $(spine_after_ls 'docs/tasks/*.md' | grep -E '^docs/tasks/[^/]+\.md$' | LC_ALL=C sort); do
  b="$(basename "$f")"; [ "$b" = "TEMPLATE.md" ] && continue
  # read the file WHOLE before `grep -m1`: piping spine_read into a reader that stops early made `git show`
  # die of EPIPE past the pipe buffer, and spine_refuse inside the `$( )` printed a false REFUSED (.4.1.1)
  spine_read "$f" > "$SPINE_TMP/src.md" || spine_refuse "cannot read $f"
  st="$(grep -m1 -oE '^- Status: `[^`]+`' "$SPINE_TMP/src.md" | sed 's/^- Status: `//; s/`$//')"
  echo "- [\`$b\`](docs/tasks/$b) — \`${st:-unknown}\`"; found=1
done
if [ "$found" = 0 ]; then echo "- _none yet_"; fi

echo
echo "## Knowledge (question-shaped, promoted lessons)"
echo
found=0
for f in $(spine_after_ls 'docs/knowledge/*.md' | LC_ALL=C sort); do
  b="$(basename "$f")"
  spine_read "$f" > "$SPINE_TMP/src.md" || spine_refuse "cannot read $f"
  q="$(grep -m1 -E '^answers:' "$SPINE_TMP/src.md" | sed 's/^answers:[[:space:]]*//')"
  echo "- [\`$b\`](docs/knowledge/$b)${q:+ — $q}"; found=1
done
if [ "$found" = 0 ]; then echo "- _none yet_"; fi

echo
echo "## Decision records"
echo
found=0
for f in $(spine_after_ls 'docs/decisions/*.md' | LC_ALL=C sort); do
  b="$(basename "$f")"; case "$b" in INDEX.md|TEMPLATE.md) continue;; esac
  echo "- [\`$b\`](docs/decisions/$b)"; found=1
done
if [ "$found" = 0 ]; then echo "- _none yet_"; fi
