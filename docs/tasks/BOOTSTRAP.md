# BOOTSTRAP: this project's bootstrap from the bedrock template

## Metadata

- Tree ID: `BOOTSTRAP`
- Status: `done`
- Roadmap lane: project setup
- Created: `2026-12-19`
- Owner: repo-local workflow

## Goal

Record the one-time initialisation of this copy of bedrock (bedrock-scaffold 1.1.2) into project `portweave`
(title "portweave", work-unit prefix `PORTWEAVE`), performed by `scripts/bootstrap.sh portweave`, with the
evidence that run measured — so the first commit of this project passes the same gates every later
commit will.

## Non-Goals

- This tree does not describe the project's roadmap. Seed that tree from `ROADMAP.md`.

## Task Tree

- ID: `BOOTSTRAP.1`
  Status: `done`
  Goal: de-template, install the selected packs (rust,mdbook), record the identity, install the hooks, configure local artifact regeneration, and judge the staged first commit.

  ### Acceptance Checklist (enforced by `TASK-ACCEPTANCE`)

  - [x] **ROOT CAUSE (WHY + WHERE)** — the published template contained `MAINTAINING.md`, `Cargo.lock`, and `KNOWLEDGE_MAP.md` (`git ls-tree origin/main -- MAINTAINING.md Cargo.lock KNOWLEDGE_MAP.md → 3 paths, rc=0`). GitHub Actions refused the uninitialized template.
  - [x] **ADDRESSED (verified)** — the bootstrap records the PORTWEAVE identity and installs the Rust and mdBook packs. This reconstruction retains the authored bootstrap changes. `git ls-files -- Cargo.lock KNOWLEDGE_MAP.md → no paths (rc=0)`. The original bootstrap's generated map is omitted.
  - [x] **NO REGRESSION** — `scripts/run check → 1 passed; 0 failed (rc=0)` on the reconstructed scaffold. The hooks judge the staged snapshot against the published template before committing.

The original bootstrap gate was observed during initialization. Its generated map and the original gate output are unavailable for historical replay from this commit. The reconstruction was checked with the current gate.

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| — | `BOOTSTRAP.1` | `done` | the bootstrap itself; nothing further belongs here — seed your first real tree from `ROADMAP.md` |

## Commit Log

| Leaf | Commit subject or reference | Notes |
| --- | --- | --- |
| `BOOTSTRAP.1` | `PORTWEAVE-BOOTSTRAP-0001 (leaf BOOTSTRAP.1): bootstrapped from bedrock` | the first commit |
