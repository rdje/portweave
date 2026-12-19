# CORE — SDK contract, runtime, and interoperability

## Metadata

- Tree ID: `CORE`
- Status: `pending`
- Roadmap lane: WP-00, WP-01, WP-02A, WP-02B, WP-03A, WP-03B, WP-03C
- Implementation owner: PORTWEAVE implementation session
- Review owner: PORTWEAVE maintainer, with independent developers for J-A and J-B

## WP-00 — Feasibility (§3, §5.5, §6, §13, §14, Appendix A/C)

- ID: `CORE.1`
  Status: `pending`
  Goal: Run PW-WIRE-01 against one available real host and independently exercise initialize, tools/list, and tools/call. Pin exact rmcp, specification, schema generator, and validator versions. Record the observed host/build, revision, stdio or HTTP transport, auth, and fit gaps in ADR-01 and ADR-04.
- ID: `CORE.2`
  Status: `pending`
  Goal: Build a minimal workspace with the public portweave facade and meaningful core/runtime/protocol boundaries. Verify the default dependency and feature graph as a tools-only build.
- ID: `CORE.3`
  Status: `pending`
  Goal: Implement compilable Contract v0 and hand-authored read and controlled-write fixtures. Capture ADR-03, the local authority preset, threat sketch, and negative-test plan. Prove the fixture types express outcome, effect, retry, and fresh input independently.
- ID: `CORE.4`
  Status: `pending`
  Goal: Set up the fair direct-rmcp/J-A comparison, named evidence ownership, and plain certification/release templates with one unverified example. Close Decision A only when the observed tuple and the v0 contract justify the skeleton.

## WP-01 — Native local tools (§5.5, §6, §8.1, §14, §15)

- ID: `CORE.5`
  Status: `pending`
  Goal: Register typed report.read and controlled report.annotate handlers on synthetic data. Enforce schema limits, separately classified outcome, effect and retry, authority and missing-input checks, and idempotent annotation verified by effect count.
- ID: `CORE.6`
  Status: `pending`
  Goal: Serve the selected tuple through the public SDK entry point. Prove immutable discovery, explicit local write grants, rejection of stale or unauthorized calls, and separate transport and domain errors.
- ID: `CORE.7`
  Status: `pending`
  Goal: Bound input, concurrency and execution duration, propagate cancellation, and verify redacted diagnostics and uncertain-effect behavior. Qualify through the independent client and real host.
- ID: `CORE.8`
  Status: `pending`
  Goal: Publish the exact local quickstart, arrange uncoached J-A, and measure startup, idle and dispatch against the direct SDK on comparable workloads. Record the WP-01 gate and Decision B1 from observed results.

## WP-02A — Core optional capabilities (§6, §8, §12, §14, §15)

- ID: `CORE.9`
  Status: `pending`
  Goal: WP-02A-R. Qualify resource IDs, authorized read/link handling, bounded serving, private caching and stale handles. Qualify the UI serving MIME subset independently when selected.
- ID: `CORE.10`
  Status: `pending`
  Goal: WP-02A-T. Add resource template enumeration and validate, authorize, and bound expansion and resolution over a qualified resource profile.
- ID: `CORE.11`
  Status: `pending`
  Goal: WP-02A-P. Qualify typed prompt discovery and retrieval with parameterized data boundaries. Scope completions separately.
- ID: `CORE.12`
  Status: `pending`
  Goal: WP-02A-C. Qualify PW-CONT-01 expiry, approval binding, authorization, concurrency, and replay for each applicable route. Gate native elicitation/MRTR separately by exact negotiated profile.
- ID: `CORE.13`
  Status: `pending`
  Goal: WP-02A-H. Qualify resource budgets, lifecycle, scoped caching and projection concurrency for selected runtime deployments.

## WP-02B — Additional revisions and transports (§3, §4, §12, §14)

- ID: `CORE.14`
  Status: `pending`
  Goal: Qualify the remaining targeted MCP revision using independent pinned fixtures and client. Exercise version mismatch, revision-specific metadata, results, notifications and cache scoping.
- ID: `CORE.15`
  Status: `pending`
  Goal: Qualify Streamable HTTP and stdio as separate deployment profiles. For remote HTTP exercise the supported auth, reachability, origin and TLS controls. Require independent client evidence and specific host observation for host claims.

## WP-03 — Sidecar, providers, and ABI (§7, §13, §14, §15)

- ID: `CORE.16`
  Status: `pending`
  Goal: WP-03A. Implement strict static sidecar manifests and configured CLI mappings with bounded output, cancellation, provider trust, and native/CLI effect parity.
- ID: `CORE.17`
  Status: `pending`
  Goal: WP-03A. Add configured HTTP route with typed mapping and bounds. Prove denial, uncertainty and controlled-write effect parity across native, CLI, and HTTP.
- ID: `CORE.18`
  Status: `pending`
  Goal: WP-03A. Qualify the independent non-Rust example and J-B quickstart without integration-specific provider rewrites. Record Decision B2 after onboarding and available second-host proof.
- ID: `CORE.19`
  Status: `pending`
  Goal: WP-03B. Validate a supported remote need and qualify a scoped authenticated provider protocol with response, cancellation, health, delegation, restart and isolation. Qualify dynamic leases separately if justified.
- ID: `CORE.20`
  Status: `pending`
  Goal: WP-03C experimental. Qualify separately packaged opaque handle and owned-value ABI, bounded worker, callbacks, shutdown and cancellation with independent C/C++ and Python consumers.
- ID: `CORE.21`
  Status: `pending`
  Goal: WP-03C stable. Name a real embedding owner and qualify binary upgrades, supported toolchains/platforms, compatibility policy and each advertised wrapper.

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| 1 | `CORE.1` | `pending` | The observed first tuple determines which protocol adapter WP-01 needs. |

## Commit Log

| Leaf | Commit subject or reference | Notes |
| --- | --- | --- |
