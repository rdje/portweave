# DEV_NOTES.md

Detailed technical notes — root cause, implementation, validation — per slice. The
engineering-continuity surface (not the public docs). Newest first. A NEW dated lesson heading
here must be promoted to `docs/decisions/` (or `docs/knowledge/`) or explicitly declined in its
leaf — the `LESSON-PROMOTION` doctrine.

## First publication

The initial template push triggered two workflow failures. The doctrine check required PORTWEAVE to be bootstrapped. The book build passed, then the inherited Pages deployment returned 404. The PORTWEAVE book workflow runs the declared docs build in CI. The clean outgoing history preserves each authored work unit and excludes the original unpublished generated map. See `SETUP.3` for the checks and run links.

## PORTWEAVE roadmap baseline

The scaffold hook regenerated and tracked the Knowledge Map, and the template carried a generated Cargo resolution. The map now renders from a chosen Git snapshot on demand. The project gate checks all indexed paths against the parent and candidate ignore rules. `SETUP.1` records the validation and `SETUP.3` owns the publication check.

## _(bootstrap)_ — project created from bedrock

Repo created from the `bedrock` template (bedrock-scaffold 1.1.2) by `scripts/bootstrap.sh portweave`.
