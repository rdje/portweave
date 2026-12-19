# MEMORY — resume pointer (layer A; overwrite-only)

> Answers ONE question: **what is next?** Nothing else belongs in it — see
> `MEMORY_ARCHITECTURE.md` §6. If this file grows, something is being written into it
> that belongs in another layer.

## Current state (OVERWRITE this block each update — do not append)

- next_action: Run the WP-00 fit and reachability probe against one available MCP host.
- active_work_unit: `CORE` → `CORE.1`
- latest_commit: `PORTWEAVE-SETUP-0003`
- in_flight_uncommitted: none.
- blockers: none.
