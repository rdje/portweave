# MEMORY — resume pointer (layer A; overwrite-only)

> Answers ONE question: **what is next?** Nothing else belongs in it — see
> `MEMORY_ARCHITECTURE.md` §6. If this file grows, something is being written into it
> that belongs in another layer.

## Current state (OVERWRITE this block each update — do not append)

- next_action: Adopt the requested reference policies and record the initial artifact cleanup, then start the WP-00 probe.
- active_work_unit: `SETUP` → `SETUP.2`
- latest_commit: `PORTWEAVE-SETUP-0001` (latest governed: `PORTWEAVE-BOOTSTRAP-0001`)
- in_flight_uncommitted: none.
- blockers: none.
