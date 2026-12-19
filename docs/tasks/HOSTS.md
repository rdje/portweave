# HOSTS — Host and gateway implementations

## Metadata

- Tree ID: `HOSTS`
- Status: `pending`
- Roadmap lane: WP-08A, WP-08B, WP-09A, WP-09B, WP-10A, WP-10B
- Implementation owner: PORTWEAVE implementation session
- Review owner: PORTWEAVE maintainer and qualified host operators

## Host setup, packaging, and optional capability profiles (§4, §11, §14)

- ID: `HOSTS.1`
  Status: `pending`
  Goal: WP-08A. Qualify actual Codex CLI/Desktop, ChatGPT Web/Desktop configurations per surface and transport. Produce operator-reviewable config/export with setup, refresh, teardown and diagnostics.
- ID: `HOSTS.2`
  Status: `pending`
  Goal: WP-08A. Qualify Claude Code CLI, Claude Web/Desktop per surface and transport, with applicable host-packaged Skills/hooks separately tested. Verify package trust and credential exclusion.
- ID: `HOSTS.3`
  Status: `pending`
  Goal: WP-08B after applicable WP-04A and connection. Verify standard Apps rendering and actions for each target, then qualify optional vendor display, file, widget or context enhancements individually with fallback and authorization evidence.
- ID: `HOSTS.4`
  Status: `pending`
  Goal: WP-09A. Qualify Kimi Work personal plugin/export and Kimi Web/Code workspace profiles. Test deferred discovery, catalog refresh/reconnect and explicit operator trust.
- ID: `HOSTS.5`
  Status: `pending`
  Goal: WP-09A. Qualify the documented DeepSeek Harness MCP connection by desktop, web or CLI surface and exact version/OS. Verify installation and calls on each advertised surface.
- ID: `HOSTS.6`
  Status: `pending`
  Goal: WP-09B after WP-09A and enabled capability. Verify documented Kimi and DSH native feature mechanisms and separately qualify structured, browser or event-query fallback. Check DSH community plugin provenance, license and maintenance before qualification.

## Gateway (§5, §7.4, §12, §14)

- ID: `HOSTS.7`
  Status: `pending`
  Goal: WP-10A after the scoped provider path and applicable HTTP profile. Qualify tenant/project authority, namespacing, readiness, bounded concurrency and failure isolation across heterogeneous providers and clients.
- ID: `HOSTS.8`
  Status: `pending`
  Goal: WP-10B after WP-10A and WP-06A. Qualify source identity, scoped replay, fan-out and subscriber isolation under pressure. Gate any server database, migration or multi-instance mode on measured need and explicit storage/order semantics.

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| After WP-01 and applicable wire | `HOSTS.1` | `pending` | Local host packaging can start independently of the GUI and event branches. |
| After WP-01 and applicable wire | `HOSTS.4` | `pending` | Kimi and DSH ordinary tools have independent host qualifications. |
