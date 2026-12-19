# Claim verification

PORTWEAVE adopts the three verification legs and publication contract from the shared Claim Verification policy. Apply them to compatibility, conformance, published counts, performance, and other measurements that a reader may act on.

1. **Re-derive.** Run the producer or check on the stated inputs and exact build. Match the evidence granularity to the claim. Enumerate the relevant population for claims about all, none, or only one, and classify search hits before counting defects. When attributing a regression, verify the before and after cases under equivalent conditions.
2. **Falsify.** State a competing explanation and select evidence that distinguishes it. Prefer an independent client, fixture, existing source of truth, or historical sibling case. Show that a known-bad input fails the check. Derive a classifier from what the producer emits.
3. **Make durable.** Keep authored producers, fixtures and commands in Git. Regenerate outputs under the artifact policy. Derive repository-dependent numbers on read or give them a repeatable freshness check. Cover every input that can change the evidence, including the instrument and its relevant settings.

State the observed claim, the checked legs, and any missing leg. Attribute benchmark measures to their hardware and environment, use intervals and repeated runs for stochastic results, and preserve the declared population for deterministic counts. On challenge, assess the prose, the measured number and each named case independently. Named cases and contract values must be exact. Establish any tolerance for judgment metrics before measuring.

For example, one successful native tool call supports an observed claim about the exact host, build, revision, transport, configuration and method used. A release capability claim also needs the applicable negative cases, independent verification, and a tracked replay recipe. Scope a claim to the dimensions actually observed and use the release qualification task for outstanding checks.

The local adoption follows the upstream policy read on 2026-12-19. The [artifact policy](ARTIFACT_POLICY.md) defines storage for generated evidence.
