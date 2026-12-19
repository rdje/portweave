# Generated artifact policy

Keep authored source, canonical documents, generators, build and test recipes, dependency declarations, and hand-authored inputs in Git. Regenerate build products, caches, generated code, test and benchmark outputs, logs, traces, snapshots, diagnostics, reports, proof archives, recovery payloads, and derived indexes. Encoding, compression, size, and prior tracking do not change this rule.

Store project outputs on the repository volume. Declare output destinations in the root `.gitignore` before using them. Prefer `generated/` for project scratch, caches, and diagnostics. Toolchain dependencies outside the repository are external inputs. Document any necessary cross-volume access and keep it read-only where possible.

| Output | Regeneration |
| --- | --- |
| Rust build outputs and Cargo's local resolution | `scripts/run build` |
| mdBook HTML under `docs/book/book/` | `scripts/run docs` |
| Knowledge Map from the Git index | `scripts/run map > KNOWLEDGE_MAP.md` |
| Knowledge Map from a commit | `SPINE_AFTER=HEAD scripts/run map > KNOWLEDGE_MAP.md` |

The Git hook and CI compare the tracked snapshot against the root ignore rules, including forced additions. They use both parent and candidate rules so that changing an ignore rule cannot exempt a path in the same commit. Before committing, review the staged diff for generated content at paths the ignore rules do not recognize.

If an output is tracked, assign the repair to a task leaf, remove its tracking, fix its producer, and verify regeneration from the preserved inputs. Inspect unpublished commits before pushing. Coordinate any published history rewrite explicitly. Record concise outcomes and commands in the task leaf, and name any historical replay that could not be verified.
