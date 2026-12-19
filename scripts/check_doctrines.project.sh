#!/usr/bin/env bash
# scripts/check_doctrines.project.sh — THE PROJECT-SPECIFIC DOCTRINE SLOT.
# SPDX-License-Identifier: LGPL-2.1-or-later
#
# This is where a project instantiated from the template adds ITS OWN mechanizable doctrine
# checks: its build gates, format checks, invariant proofs, source-of-truth rules.
#
# It runs LAST in scripts/check_doctrines.sh, through bash (its executable bit does not matter).
# Exit 0 = every project doctrine holds; 1 (with a message on stderr) = a breach that blocks the
# commit; 2 = cannot evaluate (REFUSED — the driver fails on it; never report green on an error).
#
# Portweave's artifact gate uses the same root ignore rules as Git.
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib/spine.sh"
spine_init PROJECT-SPECIFIC
scratch="$(spine_tmp)"

# Populate a private index from the commit tree when CI supplies a revision.
if [ "$SPINE_AFTER_SHA" != ":" ]; then
  export GIT_INDEX_FILE="$scratch/artifact-index"
  git read-tree "$SPINE_AFTER_SHA" || spine_refuse "cannot index $SPINE_AFTER_SHA"
fi

spine_read .gitignore > "$scratch/after.ignore" || spine_refuse "cannot read staged .gitignore"
if spine_before_has .gitignore; then
  spine_read_before .gitignore > "$scratch/before.ignore" || spine_refuse "cannot read parent .gitignore"
fi

blocked=0
for rules in "$scratch/"*.ignore; do
  # -ci enumerates even forced additions. Avoid --exclude-standard so unstaged
  # ignore rules and the contributor's personal excludes cannot change the verdict.
  git ls-files --cached --ignored --exclude-from="$rules" -z > "$scratch/blocked" ||
    spine_refuse "cannot inspect tracked paths against the ignore policy"
  while IFS= read -r -d '' path; do
    printf 'PROJECT-SPECIFIC: ignored artifact in snapshot: %q\n' "$path" >&2
    blocked=1
  done < "$scratch/blocked"
done

exit "$blocked"
