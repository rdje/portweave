# INTERACTION — Views, browser rendering, and native jobs

## Metadata

- Tree ID: `INTERACTION`
- Status: `pending`
- Roadmap lane: WP-04F, WP-04A, WP-04B, WP-05A, WP-05B
- Implementation owner: PORTWEAVE implementation session
- Review owner: PORTWEAVE maintainer and qualified host operators

## View contracts and projections (§9, §14, §15)

- ID: `INTERACTION.1`
  Status: `pending`
  Goal: WP-04F after WP-01. Qualify a view descriptor, immutable asset/data contract, typed action and permission path, windowed data and structured fallback with an independent fixture.
- ID: `INTERACTION.2`
  Status: `pending`
  Goal: WP-04A after WP-04F, the WP-02A-R UI serving subset and the relevant wire. Pin Apps negotiation and resource linkage. Verify the bridge in a reference client, including malformed messages, fallback, permission parity and cleanup.
- ID: `INTERACTION.3`
  Status: `pending`
  Goal: WP-04A. Qualify rendered windowed data, accessibility, and authorized actions on one real supporting Apps host. Record the actual host, configuration and limitations.
- ID: `INTERACTION.4`
  Status: `pending`
  Goal: WP-04B after WP-04F. Identify a genuine non-Apps journey and qualify independent browser identity, authorized links/assets/actions, origin isolation, expiry, revocation and reduced fallback.
- ID: `INTERACTION.5`
  Status: `pending`
  Goal: WP-04B. Verify accessibility, bounded data retrieval and reachability in the chosen non-Apps journey without a native Apps dependency.

## Jobs (§8.3, §14, §15)

- ID: `INTERACTION.6`
  Status: `pending`
  Goal: WP-05A after WP-01. Implement PW-JOB-01 state, independent canonical outcome/effect receipts, bounded queues, authorized start/status/result/cancel, progress and input handling.
- ID: `INTERACTION.7`
  Status: `pending`
  Goal: WP-05A. Qualify selected volatile, durable, or application-owned modes with restart, fencing, reconciliation, cancellation, failure, uncertainty and unrelated-tool responsiveness.
- ID: `INTERACTION.8`
  Status: `pending`
  Goal: WP-05B after a qualifying durable job mode and compatible wire. Verify the PW-TASK-01 projection with an independent compatible client, including domain/protocol errors, input, completion, cancellation and fallback. Record separate actual host evidence before host claims.

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| After WP-01 | `INTERACTION.1` | `pending` | Shared view contract precedes rendering branches. |
| After WP-01 | `INTERACTION.6` | `pending` | Jobs have an independent prerequisite path. |
