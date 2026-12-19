# EVENTS — Event store, scenarios, and host delivery

## Metadata

- Tree ID: `EVENTS`
- Status: `pending`
- Roadmap lane: WP-06A, WP-06B, WP-07A, WP-07B, WP-07C
- Implementation owner: PORTWEAVE implementation session
- Review owner: PORTWEAVE maintainer and qualified host operators

## Event core and integrations (§10, §14, §15)

- ID: `EVENTS.1`
  Status: `pending`
  Goal: WP-06A after WP-01. Implement canonical envelope, validation and typed publication, append receipts, authorized query/replay, cursor epochs and retention. Verify the memory-mode semantics.
- ID: `EVENTS.2`
  Status: `pending`
  Goal: WP-06A. Qualify SQLite or selected local durable store with deduplication, recovery, disk-full, corruption, backups and bounded subscriber pressure. Verify PW-REPLAY-01 historical visibility under current authority.
- ID: `EVENTS.3`
  Status: `pending`
  Goal: WP-06B after WP-06A and the selected WP-03 route. Verify actual non-Rust typed publication, authority, recovery, receipt and identity.
- ID: `EVENTS.4`
  Status: `pending`
  Goal: WP-06B after WP-06A and WP-05A. Verify job-completion publication and deduplication independently of job success.
- ID: `EVENTS.5`
  Status: `pending`
  Goal: WP-06B after WP-06A and the selected WP-04 renderer. Verify authorized event dashboard querying, refresh, fallback and data limits.
- ID: `EVENTS.6`
  Status: `pending`
  Goal: WP-06B. Qualify selected external notification, webhook or internal stream extensions with scoped receipts, retries, bounded feedback and actionable diagnostics.
- ID: `EVENTS.7`
  Status: `pending`
  Goal: WP-07A after WP-06A and compatible wire. Pin official Beta Events and qualify the chosen mode and exact occurrence, filter, cursor, restart, replay, revocation and fallback behavior with independent client fixtures.
- ID: `EVENTS.8`
  Status: `pending`
  Goal: WP-07B after WP-06A and qualified ChatGPT connection. Verify the approved draft webhook lifecycle on an eligible real account. Record receipt and observed host reaction independently, including failure and unsubscribe.
- ID: `EVENTS.9`
  Status: `pending`
  Goal: WP-07C after WP-06A and the qualifying host connection. Verify Claude Code opt-in beta session behavior, actual subscription/delivery/cleanup and separate observed reaction. Repeat per additional documented native host profile.

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| After WP-01 | `EVENTS.1` | `pending` | Store and authority semantics precede delivery profiles. |
