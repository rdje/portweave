# SETUP — Adopt the PORTWEAVE implementation baseline

## Metadata

- Tree ID: `SETUP`
- Status: `active`
- Roadmap lane: proposed v1.2 baseline and development prerequisites
- Owner: PORTWEAVE implementation session

## Task Tree

- ID: `SETUP.1`
  Status: `done`
  Goal: Preserve the supplied roadmap, assign all work packages to traceable leaves, and make the landing page and mdBook describe PORTWEAVE. Remove generated files from the index and replace the scaffold flow that automatically stages the Knowledge Map, so the baseline commit can comply with the artifact rule.

  ### Acceptance Checklist

  - [x] **REPRODUCE / ISSUE** — the startup checkout contained the product roadmap and a template-only book. The index included a derived map and the template Cargo resolution.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `git ls-files Cargo.lock KNOWLEDGE_MAP.md → 2 paths (rc=0)`. The pre-commit hook staged the derived map and the Rust pack inherited Cargo's generated file from the initial template tree.
  - [x] **FIX** — retain the roadmap, map generator and Cargo declarations. Regenerate outputs locally, prevent the hook and CI from accepting forced additions, and log the remaining publication check.
  - [x] **ADDRESSED (verified)** — `Roadmap package coverage: 25/25 (rc=0)`; `scripts/run docs → HTML book written (rc=0)`; `SPINE_AFTER=HEAD scripts/run map → BOOTSTRAP.md (rc=0)`.
  - [x] **NO REGRESSION** — `artifact guard probe: clean index passed, forced addition refused, removal passed (rc=0)`; `scripts/run check → 1 passed; 0 failed (rc=0)`. The guard probe inserted an existing object at an ignored path with a space using a private index.
  - [x] **LOCKSTEP** — aligned the README, mdBook, live status, task index, changelog, developer notes, and resume pointer.

- ID: `SETUP.2`
  Status: `done`
  Goal: Adopt the requested claim verification policy, check the adopted README and live document size policies against their reference sources, and complete the initial safe artifact cleanup census.

  ### Acceptance Checklist

  - [x] **ROOT CAUSE (WHY + WHERE)** — `git status --ignored --short → target/ ignored (rc=0)`. Cargo incremental files were present under `target/debug/incremental`, and the repository had no cleanup record.
  - [x] **ADDRESSED (verified)** — `removed 9 ignored Cargo incremental artifacts (rc=0)`. The project owns the claim policy, README routing rules, and documentation containment decision. The roadmap remains a scoped read. The narrow policy controls cover present usage.
  - [x] **NO REGRESSION** — `git ls-files -ci --exclude-from=.gitignore → no matches (rc=0)`. Each removed path passed `git check-ignore` before deletion.

- ID: `SETUP.3`
  Status: `active`
  Goal: Fix the initial GitHub Actions failures, rebuild unpublished commits without generated blobs, and qualify the outgoing history and CI. Coordinate any changes to already-published history explicitly.

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| 1 | `SETUP.3` | `active` | Repair and verify the first publication. |

## Commit Log

| Leaf | Commit subject or reference | Notes |
| --- | --- | --- |
| `SETUP.1` | `PORTWEAVE-SETUP-0001 (leaf SETUP.1): adopt the roadmap and keep generated output local` | 25 work packages, current docs and artifact enforcement. |
| `SETUP.2` | `PORTWEAVE-SETUP-0002 (leaf SETUP.2): adopt claim verification and record artifact cleanup` | Local policy adoption and first cleanup. |
