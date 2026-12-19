# PORTWEAVE — MCP-based Universal AI Integration SDK: Architecture and Implementation Roadmap

**Version:** v1.2  
**Author:** ChatGPT  
**Status:** Proposed implementation baseline; corrected after second round of independent technical review  
**Baseline:** PORTWEAVE Roadmap v1.1 and second-round reviews by Grok, Gemini, DeepSeek, Kimi and Copilot. v1.0 and v1.1 remain immutable historical baselines.  
**Project name:** PORTWEAVE  
**Proposed Rust crate name:** `portweave` (package namespace availability not yet verified)  
**Implementation language:** Rust  
**Primary interoperability protocol:** Model Context Protocol (MCP)  
**Planning model:** Capability-, dependency-, and evidence-driven; no calendar schedule, duration estimates, or delivery dates.

---

## 0. Executive summary

Develop PORTWEAVE, a reusable, production-grade Rust integration SDK that enables applications, libraries, command-line tools, services, and existing software systems to expose their capabilities to AI hosts without implementing the integration separately for each AI product.

The developer shall be able to describe a capability once, register an implementation once, provide an optional graphical interface once, and publish application events once. The SDK shall project the capability onto the appropriate combination of MCP Tools, MCP Resources, MCP Prompts, MCP Apps, MCP Events, and supported task mechanisms. It shall negotiate host functionality and preserve a usable, truthful fallback whenever a client lacks an optional protocol extension.

The product shall target ChatGPT and Codex, Claude and Claude Code, Kimi Work and Kimi Code, and DeepSeek Harness (DSH Desktop, Web, and relevant CLI profiles). It shall also work with generic conforming MCP clients, and be open to new hosts. Compatibility is a property of a *specific host, version, surface, deployment mode, and capability*. No vendor-specific GUI or event delivery capability may be claimed merely because a vendor implements ordinary MCP tools.

The main implementation shall present one reusable public Rust crate, `portweave`, backed by a Cargo workspace with narrowly scoped internal implementation packages and a deliberately small mandatory dependency surface. It shall support native Rust embedding, a standalone executable/sidecar, authenticated service-to-service registration, and stable foreign-language bindings. The same domain model, validation rules, permission checks, dispatch machinery, event semantics, and resource lifecycle shall be reused across all these modes. Companion browser assets, language bindings, and host-native plugin packages may use the languages/build systems required by their platforms; they shall not constitute independent implementations of the product core.

The work shall be driven by demonstrated interoperability, semantic correctness, fault tolerance, and realistic end-to-end integrations—not by the number of scaffolds, modules, or claimed integrations. The broad product vision is binding; individual release profiles are independently qualified, deliberately narrow, and must not wait for unrelated host capabilities or optional modules. The roadmap does not impose a deadline. Unsupported host features are to be identified, documented, and handled through legitimate alternatives, not simulated as successful native integrations.

### 0.1 Key design commitments

- Model/API-provider-neutral core without AI account dependency; standards-first exact wire projections.
- One language-neutral contract and Rust facade; optional embedded, local, remote and gateway deployments.
- Common typed dispatch/policy across native, foreign, GUI, job and event operations; host-independent event storage with modular delivery.
- No mandatory gateway, browser runtime, database or proprietary SDK for tools-only embedding.
- Legitimate reduced modes, honest per-profile evidence and optional host-native packaging.
- Product-first execution with measurable correctness, performance and maintainability.

### 0.2 Changes from v1.1 and fixed decisions

This revision freezes the product direction as a proposed implementation baseline, not a released SDK or a certification. Both review rounds endorse the product vision. The five latest reviews differ mainly over whether to revise the document before implementation and when to automate governance. v1.2 resolves the genuine semantic and dependency defects while rejecting another expansion of upfront requirements.

**Changes:** lean WP-00 and a separate evidence-based product decision; executable Contract v0 requirements and independent error/effect/idempotency/retry classifications; provenance-specific authority and safe local defaults; explicit continuation and approval binding; exact job/receipt and Tasks mapping; independent UI branches; mode-specific event state/replay and guarantees; predicate-level compatibility claims; and evidence schemas validated against real records rather than built in anticipation of every host.

**Settled unless implementation evidence falsifies them:** one public Rust facade; upstream rmcp behind an adapter; one host/revision/transport skeleton; static sidecar before generalized providers or stable ABI; standard Apps support without making it a browser prerequisite; ordinary jobs before native Tasks; domain event storage/query before native Events; separate official/vendor projections; optional Skills; capability-scoped releases; user-facing fallback without fabricated native support. The eventual target remains all four vendor families, broad cross-language integration, UI, jobs, events, and optional gateway.

**How to read:** developers beginning implementation: §1.5, §3.1, §5.5, §6, WP-00/01 in §14 and the selected portions of §§15–16. Implementers of each optional module: its owning contract and gate, not all other modules. Reviewers: §14.1 DAG, §16 requirements, §17 risks and §20 decision ledger. Appendices are draft supporting blueprints, not extra prerequisites. The normative requirements are in §§3–13, with work-package applicability and acceptance in §§14–16; historical dispositions/rationale are not additional requirements. When a repeated description differs, the named owning contract and its gate control; resolve inconsistencies before qualification rather than relying on section order. Use stable existing R-/E2E IDs and the focused contract IDs below, not a second blanket requirements bureaucracy.

All work is dependency- and evidence-driven, without a calendar, elapsed delivery estimates, or deadline. Review of working artifacts should replace further wholesale roadmap rewrites. Preserve prior review traceability in v1.1 §20 and retain a concise current disposition in this document's §20.

## 1. Product vision and use cases

### 1.1 Developer proposition

The developer should be able to integrate a new application through the following conceptual workflow:

1. Define application capabilities, descriptions, input/output schemas, resource types, event types, permissions, and optional GUI assets.
2. Bind each capability to a native function, foreign-language callback, configured executable, existing HTTP/IPC API, or registered remote provider.
3. Start an embedded server, a local sidecar, or a network service.
4. Discover and exercise the same capability through all compatible AI hosts.
5. Produce host-specific configuration or plugin packages when installation requires them.
6. Monitor, diagnose, version, and update the integration without duplicating application logic.

A host without MCP Apps shall still be able to use tools and consume structured results. A host without native MCP Events shall still be able to query events or use a separately authorized notification or dashboard workflow. Native asynchronous model execution shall not be promised by a fallback that only stores an event.

### 1.2 Representative application families

| Application | Tool examples | GUI examples | Application events |
|---|---|---|---|
| RTL simulation / NEXSIM | Run simulation, inspect signals, retrieve results, cancel job | Waveform viewer, assertion dashboard, simulation controls | Simulation completed/failed, assertion failure, artifact ready |
| PGEN / parser tooling | Parse source, validate grammar, inspect diagnostics, retrieve AST | Parse-tree viewer, grammar browser, coverage dashboard | Parse completed, grammar regression failed |
| RTL synthesis and place & route | Run a named flow, inspect QoR, retrieve timing reports | Netlist/floorplan view, timing charts, QoR comparison | Job completed, timing target missed, report ready |
| Semulith / system modeling | Reset or step a simulated system, inspect architectural state | Register/memory views, execution traces | Validation result, modeled-system milestone |
| ARCHWRIGHT / ARCHOGEN | Validate specification, generate artifacts, compare configurations | Specification and generated artifact inspection | Generation completed, validation failed |
| REASONBRAID | Submit a bounded review request, inspect agent/task status, retrieve deliberation artifacts | Agent status and deliberation dashboard | Message received, task changed, review ready |
| Existing C/C++, Perl, Tcl, Java or Python tool | Invoke documented functions or fixed application commands | Existing web UI adapted to a portable app, or a purpose-built view | Existing application notifications mapped to typed event definitions |
| Remote developer infrastructure | Read a named project's status, retrieve approved artifacts | Build and resource monitoring dashboard | Build completed, resource threshold exceeded |

These examples are representative, not prerequisites to modify any named project. Provide independent test applications first. Integration with actual existing projects shall require their owners' explicit cooperation; do not assume authority to edit their codebases.

### 1.3 Relationship to REASONBRAID

REASONBRAID remains a separate multi-agent collaboration/orchestration product. This SDK is an application integration substrate. It may expose a REASONBRAID interface to compatible AI hosts, but it does not replace REASONBRAID's coordination, peer identity, conversation semantics, task ownership, consensus, or message routing.

The SDK shall not become an agent framework, autonomous deliberation engine, model router, or executor of arbitrary model-generated commands. The application's own domain and workflow policies remain authoritative.

### 1.4 Users and deployment contexts

- Rust library and application authors.
- Authors of existing non-Rust tools that cannot easily embed a new protocol stack.
- Local desktop users connecting a tool on the same machine.
- Operators hosting private tools on persistent Linux servers.
- Teams sharing services across several projects or workstations.
- Plugin authors preparing private installations or public directory submissions.

No deployment should require all other projects to be running, or mandate a common central database.

---

### 1.5 Differentiation hypothesis and falsification

PORTWEAVE is not a replacement for `rmcp` and is not justified merely by offering another Rust MCP server builder. Its distinctive value shall be **one typed and policy-governed application capability reused across host surfaces, existing non-Rust programs, GUI actions and optional application events without repeating provider-domain logic**. For one tiny tool used by one local host, direct `rmcp` may be simpler.

Choose two initial independent developer journeys (J-A and J-B), with J-C as a separate interactive proof:

- **J-A Native:** a Rust report/simulation-like app with a typed read operation and a bounded idempotent update. Register both, inspect permitted and denied calls, connect one real host, then add a second certified host without changing the domain handlers.
- **J-B Existing software:** a non-Rust developer exposes a pre-existing, bounded structured CLI and an existing HTTP API through manifest mappings. The MCP client sees comparable schema/domain outcomes without embedding an MCP stack into either provider.
- **J-C Interactive:** an application with a large generated EDA-style artifact, a windowed view and a long-running job; add event subscription and retrieval when those modules exist. This is a separate, later capability proof rather than a prerequisite for the walking skeleton.

Compare behavior-equivalent direct `rmcp` implementations with the same validation, permission, error and lifecycle controls; do not weaken the baseline. Before the trials, record the functional brief, restrictions, tooling/environment, observation method, independent developer selection, no-author-coaching rule and criteria for acceptable effort/footprint/correctness. Retain both implementations, instructions, command logs, setup steps, integration glue and observed effort, schema/policy duplication, host-specific changes, compile/runtime overhead and failures. Give comparable attempts a documented bounded trial budget; this is a measurement procedure, not a delivery schedule. Make results and sanitized artifacts available within the project for replication. Apply a meaningful benefit threshold derived from representative baseline data, not invented marketing numbers.

The portability criterion is **zero provider-domain code changes for a second compatible host**; adapter/config changes are allowed. Decision A (WP-00) authorizes the narrow walking-skeleton experiment on feasibility, not product value. Decision B1 (after WP-01) evaluates actual J-A and direct-SDK evidence; B2 (after WP-03A and a second compatible host when available) evaluates reuse, J-B, actual provider-portability and overhead before scaling broader abstraction. An unavailable second host is a limitation of the portability evidence, not a reason to block a useful single-host profile. If evidence shows no benefit, narrow or simplify the abstraction or reconsider further investment with the product owner; do not silently cancel the long-term vision or require optional features merely to justify it. Record decisions and evidence briefly.

No named existing repository is a prerequisite. Use original fixture applications and generated data; obtain cooperation before touching an existing project.

## 2. Scope, terminology, and boundaries

### 2.1 Capability taxonomy

| Term | Meaning in this roadmap |
|---|---|
| Host | An AI-facing application or client environment, e.g. ChatGPT web, Claude Desktop, Kimi Code Desktop, DSH Web |
| MCP client | Host-side protocol participant connecting to an MCP server; multiple clients may live in a host |
| SDK runtime | Application-side implementation of registry, dispatch, resource management, events, jobs, and policy |
| Provider | Application component supplying a declared capability through a native or external integration |
| Capability | Versioned application contract for an operation, resource, prompt, event, or UI |
| MCP Tool | Model-discoverable operation invoked through the MCP server |
| MCP Resource | Identifiable data/content exposed by the MCP server, subject to access control |
| MCP Prompt | Parameterized reusable prompt template where the MCP client supports prompts |
| MCP App | Optional interactive web view associated with a tool/resource via the open MCP Apps extension |
| Application event | Domain fact emitted by a provider independently of an AI conversation |
| MCP Events | Official extension (SEP-3415 Final, extension Beta) for discovery and delivery of application events; deployed host dialects vary |
| Progress/notification | Tool/job or protocol lifecycle update; not synonymous with an MCP Events subscription |
| Job | SDK-managed asynchronous application operation with explicit identity, status, result, and cancellation semantics |
| MCP Tasks | Version-dependent protocol feature/extension for projecting qualifying jobs; optional, not the SDK's sole execution model |
| Host-packaged Skill | Reusable host-side instructions/resources teaching an agent how to use tools for a workflow |
| Skills over MCP | Official extension (SEP-2640 Final, extension Beta) for discovery and authorized retrieval of Agent Skills from MCP servers; host activation and permission remain separate |
| Lifecycle hook | Host/runtime-specific command or callback triggered at a lifecycle transition; distinct from external events |
| Host adapter | Optional presentation, compatibility, packaging, or integration component for a particular host/surface |
| Fallback | A documented reduced-capability mode; not equivalent to native host support |

### 2.2 In scope

- MCP server functionality: discovery, invocation, resources, prompts, protocol-version-aware extension support, errors, transport lifecycle, and security.
- MCP Apps resources, portable view integration and optional host-specific enhancements.
- Typed domain events, durable storage, subscriber lifecycle, replay, delivery adapters and operational controls.
- Native Rust API, stable cross-language contracts, non-invasive executable/service bridges, standalone runtime.
- Extensible host adapters and host-native packaging configuration, including Skills where supported, plus separately qualified optional Skills over MCP.
- Optional host lifecycle hooks in local supported environments, with explicit user trust and host policy; not required for universal operation.
- Long-running job support with native Tasks projection when compatible, otherwise application-level job tools.
- Capability negotiation and explicit fallback behavior; interoperability testing across target hosts.
- Authentication, authorization, privacy, resource budgets, observability, packaging, and release engineering.

### 2.3 Non-goals

- Reimplement ChatGPT, Claude, Kimi or DeepSeek Harness or clone their proprietary interfaces.
- Guarantee arbitrary model-initiated actions, unrestricted session access, arbitrary unsolicited messages, or continuous AI execution when a host does not support them.
- Create a new universally mandatory model protocol, proprietary replacement for MCP, or proprietary UI framework required by all integrations.
- Replace operating-system scheduling, general application logic, domain databases, workflow engines, message brokers or REASONBRAID.
- Build a generic remote shell, grant unrestricted filesystem access, implicitly grant approval, or bypass a host's account/workspace permission controls.
- Promise every host can use every MCP capability, especially beta, experimental or vendor-specific features. An MCP revision claim shall name the supported subset. General-purpose server-initiated model sampling and client roots access are outside the initial SDK roadmap; see §3.5 for client-offered features and conditional completions.
- Require public marketplace publishing for private or internal integrations.
- Treat the PORTWEAVE name, proposed crate namespace, license, or distribution channel as legally cleared without review.

---

## 3. Standards baseline and compatibility strategy

### 3.1 Version-aware MCP core

The implementation shall separate a canonical domain representation from wire-version projections. MCP evolves, and compatible clients can use substantially different wire protocols.

The target compatibility baseline remains 2025-11-25 and 2026-07-28 subject to interoperability. **PW-WIRE-01:** select the first profile tuple independently: host product/surface, observed build or rollout, OS, deployment, actual MCP revision, actual transport, authentication mode, and observed methods/extensions. Prefer local stdio for the local journey if feasible, and prefer the newer revision among revisions supported by the selected host on the selected practical transport. If the combination is not available, select another observed compatible tuple; record rationale/rejected probes. WP-00 needs only one feasible tuple and a pinned upstream/spec snapshot for it; other revision, transport, Apps and extension probes belong to consuming work packages. Do not infer transport from revision support. Meet the 2025-11-25 and 2026-07-28 targets independently in WP-02B; earlier documented revisions only on demonstrated need. Pin applicable spec and SDK snapshots and publish the exact qualified subset.

| Area | Older handshake-based revisions | 2026-07-28 revision |
|---|---|---|
| Discovery | `initialize` plus applicable initialization notification | `server/discover` implemented by server; clients may negotiate using per-request metadata |
| Capability state | Negotiated connection/session capabilities | Request-specific version and capabilities; no protocol-level session identity |
| HTTP routing | Revision-specific Streamable HTTP behavior, including legacy session handling where applicable | Stateless protocol requests, required version/routing headers and per-request metadata |
| Results | Revision-specific tool results and errors | Explicit complete/input-required result envelopes; negotiated extensions may add an additional result type |
| Additional input | Version-specific client requests where supported | Multi-round-trip request protocol (MRTR) where applicable |
| Long-running tasks | Older experimental task mechanism only if the negotiated revision supports it | Optional Tasks extension; revised operation set and lifecycle |
| Change notification | Revision-specific notifications/subscriptions | Version-specific subscription streams; do not assume old SSE resumption semantics |
| Authentication | Revision-specific MCP auth behavior | Current MCP authorization profile, including transition from DCR to CIMD where supported |

Sources: [S1], [S2], [S3].

Application state shall be independent of protocol sessions: use explicit authorized application handles for jobs, resources, and UI state. Do not equate transport connections with users, or assume session affinity is available on stateless HTTP. Registration listing/caching must follow the actual revision's visibility and cache-scope rules. Never return session-specific private data through shared caches.

The implementation shall not force older clients onto new wire features, silently reinterpret incompatible revisions, or advertise unsupported functionality. Unsupported protocol or extension combinations return the appropriate standardized error and a useful diagnostic where possible.

### 3.2 Transport baseline

- **stdio:** launch or embed a local executable using a host's supported configuration; protocol traffic on stdout only, diagnostics on stderr or an explicitly configured sink. Handle EOF, bounded reads, cancellation where available and orderly shutdown.
- **Streamable HTTP:** primary remote transport; local loopback and authenticated HTTPS deployment; implement revision-appropriate content negotiation and response semantics. Validate transport origin/authentication where required by the specification.
- **Legacy HTTP+SSE:** not a baseline requirement for new applications; add a separate compatibility component only for demonstrated client need. Do not confuse it with SSE responses within Streamable HTTP or newer subscription streams.
- **Private tunnels/proxies:** consume documented provider-supported connectors, e.g. OpenAI Secure MCP Tunnel. Do not implement proprietary tunneling or expose local services by default.
- **Internal provider IPC/HTTP:** separate from MCP wire transport. It shall be an explicitly versioned language-neutral integration contract.

### 3.3 MCP extensions and vendor facilities

| Feature | Standards status / design policy |
|---|---|
| Tools, Resources, Prompts | Implement the supported core protocol revisions and discoverability rules; actual host UI exposure varies |
| MCP Apps | Open extension, SEP-1865; use standard UI capability advertisement, resource linkage, and bridge. Isolate historical/vendor aliases |
| MCP Events | Official extension `io.modelcontextprotocol/events` (SEP-3415 Final, extension Beta). Pin the official specification; independently pin vendor/draft-compatible adapters. Preserve domain event semantics across changes |
| MCP Tasks | Optional extension in 2026-07-28; do not use as a universal requirement. Maintain ordinary application job interface |
| MCP notification/subscription streams | Follow version-specific core or extension specifications; do not conflate with external event-triggered execution |
| Skills over MCP | Official `io.modelcontextprotocol/skills` extension (SEP-2640 Final, extension Beta; evolving adoption). Optional server projection with scoped discovery/retrieval, independently qualified |
| Host-packaged Skills, hooks and commands | Package target-specific formats using opt-in capabilities; distinct from Skills over MCP and MCP Prompts |
| Vendor sidebar, fullscreen, PiP, file picker, modals | Enhance the portable GUI only where supported and appropriate |
| Authentication | Standard MCP/OAuth profile, platform requirements, and local deployment policy; no one-size-fits-all assumption |

### 3.4 Rust protocol implementation decision

Use the official Rust MCP SDK (`rmcp`) as the default candidate for the standard transport, type system, and protocol handling. The upstream project documents 2026-07-28 and earlier compatibility [S3]; select a released version or pinned commit only after executing the fit-gap probes. Validate the first selected release against the first tuple; qualify additional revisions and extensions in their consuming packages. Keep an internal adapter boundary so that SDK upgrades, unsupported extension methods, or behavioral corrections do not break the public application API.

The SDK shall not claim support for functionality solely because an upstream type exists. Conduct a narrow fit-gap for the selected profile, extending it when optional extensions are undertaken. Implement only missing functionality in owned modules or appropriately isolated upstream contributions; do not fork or duplicate a working protocol stack by default. Deliberately assess license compatibility, maintenance risk, and dependency size.

The canonical public API must not leak unstable third-party SDK types throughout application registrations. Employ narrow conversion boundaries and offer optional ecosystem adapters where valuable.

---

### 3.5 Explicit capability coverage and client-offered features

Coverage, not the revision number alone, determines what may be advertised. Status below is product policy, not implementation evidence.

| Capability | Initial tool profile | Target/optional profile | Unsupported/fallback behavior |
|---|---|---|---|
| Tools discovery/invocation, structured results/errors | Required for selected revision | Additional version/host combinations | Appropriate version-specific error for invalid schema/request |
| Resources/Templates/Prompts | Selected only if initial journey requires them | Qualified core-resource/prompt modules | Scoped tool returning concise summary/reference when useful |
| Completion suggestions for prompts/resources | Not initial | Optional server capability only for an authorized bounded use case | No completion capability advertised; do not disclose names through suggestion |
| Schema/cache/list lifecycle | Required insofar as selected revision/capability requires | Extend per revision; notifications/subscription behavior independently verified | Explicit reconnect/refresh if host cannot observe changes |
| Structured user input / elicitation / MRTR | Typed fresh-call InputRequired result; no persisted continuation required | Revision-specific older elicitation and newer MRTR if negotiated; no assumed arbitrary dialog | Explicit input-required result or unsupported capability, fresh authorization before action |
| Approval/consent | Runtime policy always enforced; host confirmation separately respected | Host-mediated approval where trusted and supported; canonical continuation binds to operation | No write when permission/input unresolved; user may retry legitimately |
| Sampling / server-initiated model generation | Not supported by PORTWEAVE | A 2025-11-25 facility; assess revision-specific status independently; future demand requires separate review and explicit cost/data/authority model | Do not advertise/request model generation; provider-owned behavior is distinct |
| Roots / client filesystem discovery | Not supported by PORTWEAVE | A 2025-11-25 facility; assess revision-specific status independently; future demand requires explicit resource-scope model | Operator-configured resources or authorized opaque references, never broad ambient filesystem access |
| Cancellation, timeout and progress | Local bounded execution/cancellation where semantically possible | Protocol-supported cancellation/progress separately projected; progress informational unless guaranteed | Ordinary status/operation results; no false cancel claim |
| MCP Tasks | Not required | Optional `io.modelcontextprotocol/tasks` pinned protocol projection; durable handles and status mapping per §8.3 | Ordinary job tools; do not supply unsupported task result envelope |
| MCP Apps | Not required | Optional SEP-1865 view projection and independent browser renderer | Structured/text result or legitimate existing UI |
| MCP Events | Not required | Core event store separate; official Beta extension plus independently pinned deployed dialects (§10.3–10.5.1) | Event query/dashboard/authorized notification, not simulated AI reaction |
| Skills over MCP | Not required | Optional `io.modelcontextprotocol/skills`, separate certification | Host-packaged skills or ordinary resources; retrieving instructions does not activate or authorize |
| Vendor hooks / commands / native UI facilities | Not required | Verified documented host feature only | Explicit unavailability; no bypass |
| M2M/client-credentials and enterprise-managed authorization extensions | Not assumed | Evaluate standard extensions [S23] only if deployment requires them | Approved auth profile; remote provider identity without implicit user delegation |
| MCP logging | Not required | 2025-11-25 defines logging; assess exact newer-revision status separately | Local structured redacted diagnostics |
| Legacy HTTP+SSE | Not baseline | Older transport compatibility only for evidenced clients; not Streamable HTTP SSE | Supported modern transport |

Complete a machine-checkable capability coverage record per protocol projection. Include extension identifiers, specification maturity, SDK maturity, implementation support subset, actual host negotiation and effective availability. Unknown fields in extensible metadata are handled according to the pinned specification; unknown required discriminants or semantics are not downgraded silently. Distinguish unsupported in PORTWEAVE, unavailable in the negotiated host, and denied by policy.

### 3.6 `rmcp` fit-gap evidence

In WP-00 pin the smallest workable SDK release/commit and compatible schema-generator/validator dependency set (including actual schemars version, feature unification and selected dialect). Reproduce the first tuple's discovery, invocation, schema, error and cancellation requirements with an independent fixture/client and a feasible real-host probe. Record source, behavior, gap, ownership (upstream/local/unsupported) and relevant test. Extend the matrix for additional transport/revision, authorization, custom method and extension metadata, notifications, MRTR, Tasks, cache and resource behavior only as those profiles are implemented. Prefer upstream contributions for generic defects. Do not block a working honest subset on unrelated upstream features or duplicate a working protocol stack. Keep rmcp and other third-party wire types outside the canonical facade.

### 3.7 Evidence manifest and source status

The live references in §18 are the starting source inventory, not pinned build inputs or proof of host availability. For each normative protocol/host assertion used by an advertised profile require a source record containing URL, observation timestamp, exact specification revision/SEP and extension maturity, repository tag/commit or archived digest when available, relevant section, derived requirement/fixture IDs and evidence classification. For Beta extensions pin the exact specification commit and schema digest; an extension identifier alone is not a fixed snapshot. Version official generic extension adapters and vendor-specific compatibility dialects separately. Validate both with independently authored fixtures. Permit source-version updates only with affected regression evidence; a vendor may retain a pre-final implementation even after an SEP becomes Final.

## 4. Host compatibility: targets, evidence, and fallback

### 4.1 Documented starting point

The following matrix represents **documented capabilities to investigate and certify**, not executed conformance tests for this project. Product documentation reviewed for this proposal is current to the reference snapshot (19 December 2026); plan eligibility, enterprise policy, software version, and rollout can change. DSH denotes DeepSeek Harness.

| Host and surface | External MCP tools | Embedded MCP Apps GUI | Native event-triggered workflow | Project target / evidence |
|---|---|---|---|---|
| ChatGPT Web | Documented | Documented | Documented for eligible cloud conversations | First-class adapter; [S4–S8] |
| ChatGPT Desktop | Documented on supported surfaces/configurations | Documented, surface-specific | Eligible cloud execution; not arbitrary local chat | First-class adapter; separate desktop certification |
| Codex CLI | Documented MCP support | No native rich embedded GUI assumed | Not verified | Tools, eligible tasks/other extensions, text/browser fallback; test host versions |
| Codex Desktop | Documented MCP/Plugins | Surface-dependent; verify actual app rendering | Not verified | Desktop-specific certification; package optional trusted hooks where supported |
| Claude Web / Desktop | Documented | Documented interactive connectors; expanded views are surface/rollout dependent | Not verified for these chat surfaces | First-class standard MCP Apps adapter; [S9–S10] |
| Claude Code CLI | Documented | Not assumed in terminal | Public opt-in beta for eligible local interactive sessions and MCP 2026-07-28 | Separate event conformance; [S11–S12] |
| Kimi Work Desktop | Documented plugin/MCP support | Not verified for open MCP Apps | Not verified for MCP Events | Kimi package and ordinary tools first, explicit fallbacks; [S13–S14] |
| Kimi Web | Documented plugins in eligible modes | Not verified | Not verified | Conditional remote integration; independently certify |
| Kimi Code Desktop | Documented shared MCP configuration | Not verified for MCP Apps | Not verified for MCP Events | Local/remote tool path and packaging; [S15–S16] |
| Kimi Code CLI | Documented stdio/HTTP | No native rich embedded GUI assumed | Not verified | Ordinary tools and external view; [S16] |
| DSH Web profile | Documented MCP client/plugin | Community MCP Apps host plugin; optional compatibility candidate | Not verified | Native tools adapter, audited optional UI adapter; [S17–S19] |
| DSH Desktop | DSH MCP client ecosystem documented; specific Desktop profile/configuration must be certified | Web-profile community plugin is **not proof** of native Desktop compatibility | Not verified | Test Desktop integration separately; browser fallback is acceptable |
| DSH CLI | Profile-dependent MCP configuration | No native rich embedded GUI assumed | Not verified | Test documented client profile and local/remote tools |
| Other MCP clients | Depends on implementation | Depends on extension support | Depends on extension support | Generic standards path; explicit conformance evidence |

The word "documented" does not guarantee availability to every account, version, workspace, operating system, or installation. In particular:

- OpenAI: ChatGPT MCP Events supports webhook delivery/verification, not the vendor-documented draft polling, streaming, gap, or terminated control modes in that integration; this is narrower than the official Beta extension. Cloud conversation eligibility and user subscription are prerequisites. Secure MCP Tunnel is intended for private connections, not public marketplace submission.
- Anthropic: Claude interactive connectors are based on MCP Apps. Expanded/sidebar or fullscreen experiences require the relevant host feature and are not universally interchangeable with ChatGPT presentation modes. Claude Code's Events beta is separate; its documented local interactive-session, plan, protocol, model, and permission requirements must be verified before certification.
- Moonshot: Kimi Work, Kimi web and Kimi Code Desktop/CLI are distinct products/surfaces. Plugin hooks or support for local MCP tools are not evidence of standardized MCP Apps or MCP Events support.
- DSH: the official MCP client exists and exposes stdio and Streamable HTTP connectivity. The community UI plugin is a candidate for the Web profile, not a vendor guarantee of GUI support on Desktop. Inspect its maintenance, license, and security properties before relying on it; permit a replacement adapter.
- Never circumvent vendor approvals, plan restrictions, workspace controls, or platform terms to fill a compatibility gap.

### 4.2 Capability negotiation model

Represent support along independent axes, rather than a single "host supports MCP" boolean:

| Axis | Examples |
|---|---|
| Protocol | Supported revisions, chosen revision, discovery method |
| Transport | stdio, Streamable HTTP, supported compatibility transport |
| Core | Tools, Resources, Prompts, list/change subscriptions |
| UI | MCP Apps extension, bridge/format support, display modes, metadata/size limits, host features |
| Events | Discovery, subscribe/unsubscribe, delivery modes, renewal/replay semantics, host availability |
| Jobs | Tasks extension version, job fallback, progress/cancellation features |
| Authorization | Credential flow, supported scopes, private endpoint reachability |
| Packaging | Native package schema, installation/distribution modes, local hooks |
| Deployment | Web/cloud, local desktop, remote workspace, CLI/terminal |

Discover protocol/extension capabilities using standardized signals where available; use explicitly configured, versioned host profiles only for undocumented or vendor-specific presentation constraints. Claims about a host name or client-supplied identity are hints, not security credentials. Do not infer native extension support simply from a product name. Treat unknown capabilities conservatively. For stateless protocol revisions, evaluate negotiation per request rather than retaining stale session capability assumptions.

Maintain a runtime negotiation result and a test certification record. Record reasons for fallback (extension absent, host policy, incompatible format, local/cloud reachability, disabled feature, etc.). Never silently drop an error or pretend an event was delivered or a UI was embedded.

### 4.3 Graceful degradation contract

| Missing or restricted capability | Required behavior |
|---|---|
| Embedded GUI | Provide meaningful structured/text tool result; optional authorized browser link to the same application data or an equivalent view |
| Vendor fullscreen/PiP/modal | Use standard inline view, or remain in browser fallback if the host does not render embedded views |
| Native MCP Events | Store events; expose authorized query/cursor tools, dashboard or independently configured notification channel. No claim of automatically waking an AI session |
| Native Tasks | Return an explicit job handle from an ordinary tool; provide status/result/cancel operations |
| Prompts/Resources not surfaced by UI | Provide narrowly scoped alternative tool operations where useful, with equivalent access control |
| Optional host file API | Provide standard resource/file workflow or host-independent authorized artifact links, not unrestricted file access |
| Missing transport | Offer a supported configured transport or clearly report incompatibility |
| Unavailable or denied write permission | Refuse the action cleanly; do not use an alternate route to bypass approval |
| Incompatible Events extension or vendor dialect | Disable only that projection; retain the durable event subsystem and query tools |

### 4.4 Host certification record

Every claim must satisfy PW-EVIDENCE-01 (§4.5) on its exact predicate and profile; source and conformance evidence are distinct. Generate user-facing compatibility status from those records, not an aggregate vendor checkbox.

### 4.5 Evidence dimensions, support tiers and recertification

Use separate axes so that protocol maturity is not confused with coverage or test status.

| Axis | Allowed meanings |
|---|---|
| Source | Documented, observed by project, or unverified |
| Conformance | Automated deterministic independent-client fixture, real-host manual/automated test, stochastic model evaluation, not run or failed |
| Delivery mode | Native, adapter-assisted, fallback-only, none |
| Lifecycle/support | Certified (release-supported exact profile), compatible (tested standard path not part of every release gate), experimental (opt-in limited contract), unverified, unsupported/unavailable |
| Standard maturity | Final SEP versus maturity of extension/spec snapshot versus maturity of the vendor implementation |

Every claim binds to an exact profile: product, surface, build/channel and OS, transport, MCP revision and extension/dialect version, local/cloud/remote deployment, eligible plan/workspace/trust configuration and required permissions. Native Apps render, Apps actions, Events transport receipt, actual host reaction, ordinary tools, Resources, Prompts, Skills, job fallback and Tasks are separately certified capabilities. A host may be certified for tools, fallback-only for UI and unverified for events. Official documentation or an upstream support matrix alone is not certification.

Use public reproducible fixtures, sanitized private host evidence where necessary, and replication instructions for an authorized reviewer. Preserve skipped/failed tests distinctly. Web hosts may only expose a channel and observation snapshot rather than selectable builds; re-certify on observed rollout changes. For CLI/Desktop, document exact tested versions and retained support range. Recertify on spec/SDK/adapter change, host build/rollout/config changes, regressions, or maintainer review of stale evidence; withdraw/qualify claims when evidence is invalid. No universal cross-product of every OS, host and feature is required: choose risk-based profiles and pairwise combinations, but directly test every advertised feature and host profile.

**PW-EVIDENCE-01:** claim predicates, not vendor-wide booleans. Distinguish tools.protocol, tools.host_install, tools.host_discovery, tools.host_execution, tools.model_selection (stochastic), apps.render, apps.action, events.callback_receipt, events.host_reaction, jobs.ordinary, tasks.native, skills.retrieval and other capability-specific predicates. A successful package build can prove packaging only; independent client protocol fixtures cannot establish named host execution; native rendering/interaction and host reaction need their own real-host evidence. Documentation, fallback-only, reference-host and stochastic evidence cannot substitute for a deterministic or native claim. Account/rollout obstacles are blocked/not-run, never passed. Appendix A specifies minimal evidence fields. WP-00 drafts simple YAML/Markdown records; WP-01 exercises them; first WP-12 validates the versioned schema and applicability using real records. Automate human matrix generation as records accumulate, never maintain conflicting claims. Maintain a small living Current Skeleton Status record in the implementation task tree with selected tuple, source pins, applicable checklist, open blockers and actual evidence; no separate status-reporting bureaucracy. The profile owner specifies a freshness/recertification policy (including evaluation age appropriate for mutable web hosts), marks stale/changed evidence invalid until requalified, and does not invent a supported build range.

Initial target selection emphasizes feasible local tool host and a separate real supporting UI host; ChatGPT/Claude are high-value standard UI candidates. Add Kimi Work/Code and DSH surface evidence independently, not as inferior non-targets. All four vendor ecosystems and each originally named relevant surface remain product integration targets.

## 5. System architecture

### 5.1 Logical architecture

```mermaid
flowchart TB
    H["AI hosts: ChatGPT/Codex · Claude · Kimi · DSH · generic"]
    HA["Host adapters and package generators"]
    MCP["MCP projection: versioned core and extensions"]
    B["Browser fallback"]
    API["Application API and canonical capability registry"]
    R["Shared runtime: policy, dispatch, jobs, resources, events"]
    N["Native Rust registration"]
    F["Foreign language interface"]
    S["Sidecar / external service provider"]
    P["Application engines and existing tools"]
    H <--> MCP
    HA -. optional host-specific enhancements .-> MCP
    H -. authorized link .-> B
    B <--> R
    MCP <--> API
    API <--> R
    N <--> API
    F <--> API
    S <--> API
    P <--> N
    P <--> F
    P <--> S
```

Arrows indicate logical communication and dependency boundaries, not unrestricted network access. Host adapters do not get a separate privileged path to application logic. The browser fallback uses the same policy and capability dispatcher with its own authenticated web session.

### 5.2 Subsystem boundaries

| Subsystem | Owns | Must not own |
|---|---|---|
| Canonical model | Capability IDs, versioned schemas, structured results, error taxonomy, application handles | Host-specific wire hacks or application business logic |
| Registry | Registration, aliases, collisions, catalog changes, atomic replacement/draining, provider leases | Tool implementation logic or credential distribution |
| Protocol projections | Wire serialization, revision mapping, metadata, discovery and standardized errors | Direct execution or policy bypass |
| Application API | Public builders, strongly typed registration, dynamic schema registration, callbacks | Host-specific plugin manifests |
| Dispatch/runtime | Execution, policy invocation, typed validation, quotas, cancellation, lifecycle | Model-choice reasoning or arbitrary orchestration |
| Resources | Access-scoped references, content metadata, retrieval, traversal limits, pagination/cache | Arbitrary filesystem reads |
| GUI | UI resources and bridge, assets, presentation adapters, standalone renderer | Secrets or authoritative permission decisions in the UI |
| Events | Publication, durable log, subscriber state, delivery/acknowledgment, replay, retention | Agent autonomy or undocumented host session injection |
| Jobs | Long-running handles, bounded scheduling, status/results, cancellation, recovery | Application-specific recovery guarantees that were not declared |
| Providers | Native callbacks, FFI callbacks, fixed command wrappers, authenticated service mapping | Protocol-specific host branching |
| Auth/policy | Identity, authorization, consent policy, isolation, credential references, audit | Trusting unverified client labels or GUI controls |
| Packaging | Manifest templates, schema validation, host setup/export packages | Approval or marketplace publishing guarantees |
| Observability | Redacted metrics/traces/logs, diagnostics, health and resource reporting | Logging secrets or private payloads by default |
| Testkit | Fixtures, fake host/provider, contracts, extension/version tests, fault injection | Substituting mocks for real host certification |

Dependencies flow toward canonical types, registry and runtime interfaces. The runtime depends on provider abstractions, not concrete child processes or host adapters. App and event projections access runtime through authorized operations. Host packages may include a host-side component (e.g. configuration or a reviewed extension in the host's supported language), but are not part of the server trust boundary.

### 5.3 Deployment topologies

**Embedded library.** A Rust application owns the runtime and registers native handlers in process. Select stdio and/or remote HTTP serving explicitly. The application supplies state and lifecycle; no default background service or network listener. Embedded non-Rust operation is possible through the stable ABI.

**Local sidecar.** A standalone Rust executable loads a validated configuration and exposes the declared capabilities of external programs/services. The host can launch a stdio process, connect to loopback, or connect through an approved private transport. Each integration has an independent working directory and narrowly bounded resources.

**Remote standalone service.** Persistent endpoint owned by an application or operator. TLS/authentication, service lifecycle, durable jobs and event subscriptions are configured for that deployment. Cloud AI hosts require a reachable supported endpoint; a localhost URL on the user's desktop is not implicitly reachable from a cloud host.

**Optional multi-project gateway.** An operator may aggregate multiple application providers into a logical service. Map canonical namespace and provider identity to deterministic host-compatible names; authorize per project, resource, action, and tenant. Provider absence or crash must not disable unrelated providers. The gateway may fan in catalogs and event streams, but should not proxy arbitrary network destinations or expose a general command runner.

```text
Independent integrations:             Optional shared gateway:

Host A ---> PGEN runtime ---> PGEN     ChatGPT -----+
Host B ---> NEXSIM runtime --> NEXSIM  Claude ------+---> gateway
Host C ---> legacy sidecar --> tool    Kimi --------+      |-> PGEN provider
                                      DSH ---------+      |-> NEXSIM provider
                                                          |-> legacy provider
                                                          '-> REASONBRAID provider
```

The same registration contract should work in local and remote deployments. The SDK shall not move a project's data out of its trust boundary by default. Choose topology according to reachability, latency, resource requirements, and policy.

### 5.4 Configuration and lifecycle

Configuration shall be strongly validated before activation, support a documented precedence (compiled defaults, deployment configuration, explicit overrides), and distinguish settings from secret references. Provide a dry-run or validation-only mode, diagnostics with actionable paths, and an effective configuration view with secrets redacted.

Runtime lifecycle: construct → validate → register → start → ready → serve → drain → stop. Readiness is distinct from liveness. A provider may be starting, ready, degraded, draining, or unavailable; tools must not report a provider as ready while calls cannot be accepted. Registration updates use an atomically published catalog; active invocations retain a consistent handler/version snapshot. Replacing a provider must not rebind in-flight handles to another provider accidentally.

For embedding, define ownership of async runtime handles and worker pools; avoid creating nested runtimes or background executors unexpectedly. Support synchronous interfaces where needed through explicit adapters. Shutdown shall bound waiting, request cancellation, flush durable records according to policy, and report unfinished work.

---

### 5.5 Principal, delegation and enforcement contract (normative)

**PW-AUTH-01.** The policy entry point is common; identity sources are not. Only trusted boundary constructors can create AuthorityContext. Handlers receive verified, narrowly scoped authority rather than credentials or unchecked caller identifiers. Use closed provenance variants, including:

| Variant | Trust basis and required claims | Restrictions |
|---|---|---|
| LocalOperator | Operator explicitly selected local process/OS/application trust scope; local principal and permitted operations | No invented remote human, OAuth user, tenant or delegated-user claim |
| AuthenticatedService | Verified service/process principal, configured audience/scope, expiry or authenticated channel and operator mapping | No implicit end-user delegation |
| DelegatedUser | Verified caller/service plus independently verified end-user and authorized delegation scope, audience, expiry and provenance | Never derive user from model text or provider self-claim |

Tenant/project are required when the deployment establishes them; single-user local scopes may use deterministic local DEFAULT namespace values (e.g. local/default) solely as configuration partition labels, not as verified identities. A verified host-application identity is a separate optional dimension: require it only when policy/protocol relies on a verified registered client or app grant, e.g. an authenticated OAuth client bound to an issuer, with documented verification; a host name/build string or conversation ID alone is not proof. Otherwise omit it. Normalize effective permitted scopes for policy comparison, preserving provenance and required identity distinctions. Require real end-user delegation where the operation demands it. No forwarding raw upstream bearer tokens to handlers, foreign code or providers; down-scope or use explicitly mapped service authority. Record scope, capability/action, resource/subject selection, credential reference (not secret), consent and correlation; selectors remain untrusted.

**LocalSingleUser preset:** opt-in local stdio/embedded configuration bound to approved operator/process scope; default declared read-only tools in that explicitly selected local catalog require no manual tenant/scope boilerplate, but resource visibility and validation still apply. Read-only classification must be true; state-changing, starts-job and notification operations require explicit write/scope policy and any mandated verified confirmation. No listener or remote elevation. The preset constructs this same type and calls the same central policy; switching to HTTP/OAuth requires a new trusted boundary/configuration, not domain-handler changes. Local trust is not a sandbox and does not protect against a hostile process already possessing equivalent OS privileges; document assumptions and test deny/allow in the actual deployment.

| Boundary | Accepted authority and containment |
|---|---|
| Embedded Rust/FFI | Operator-approved local scope or trusted host application verified context; caller owns lifecycle |
| Host-launch stdio | Explicit configured process/operator trust; protocol metadata not identity; no public listening |
| Remote MCP HTTP | Authenticated issuer, audience, expiry, scopes; explicit service/user mapping independent of transport identity |
| Apps bridge | Verified host-mediated caller and operation-specific permission; view inputs are untrusted |
| Browser | Separate authenticated session or validated local trust (§9.4); independent origin/session controls |
| External provider | Authenticated configured service, explicit publication permission, scoped delegated request; provider-generation fencing |
| Gateway | Per-request principal, mapping and bounded delegation; policy at both boundaries |
| Administration | Separate operator role; disclosure-controlled logs/diagnostics |

Publication, discovery, dispatch, resource fetch/output reference, job and continuation, subscription/replay and delivery all require applicable policy decisions. A denial cannot be bypassed by changed route, alias, cached response or provider. Revocation blocks new effects and reads; already-running/committed effects require explicit reconciliation (§6.3, §8.3). Discovery visibility rules are in §6.4; trusted consent and cross-route continuation in §6.3. See §12.5 for threats and §15 for negative tests. The minimal local variant is sufficient for WP-01: no remote OAuth implementation, multi-tenant identity source or opaque continuation persistence is required to begin.

## 6. Public developer contract and API design

The snippets in this document are design sketches, not an available crate/API or guaranteed compilable code. The eventual implementation may improve naming and ergonomics without violating the contract.

### 6.1 Canonical identifiers and capability descriptors

Use qualified, stable application-level IDs with namespace, capability kind, name, and version; project them deterministically into host-facing names that comply with actual limits. Store an explicit mapping and collision checks; do not silently truncate into ambiguous names. Preserve a stable logical ID when display names or packaging labels change. Resource, job, subscription, event IDs and continuation references must be scoped and opaque where necessary; callers must not be able to infer authorization from a known ID.

Minimum descriptor fields:

- Qualified logical ID, kind, schema version, display title and precise description.
- Input and output contract (or type-appropriate resource/event definition).
- Ownership/provider identity and version.
- Independent effect kind, idempotency support, durability/reconciliation capability level (§6.3), concurrency and confirmation classes.
- Required scopes, resource access policy, visibility and user-confirmation policy.
- Maximum payload/resource characteristics and execution budget class.
- Optional UI association, event definitions, artifact/link behavior, and fallback description.
- Deprecation/replacement metadata and lifecycle constraints.

**PW-SCHEMA-01:** use JSON Schema, draft 2020-12 as candidate, subject to the selected host, rmcp and validator/generator fit-gap. Pin actual schemars dependency and dialect. WP-01 safe portable subset: object root, explicit properties/required, bounded strings/numbers/booleans/arrays, primitive enums, finite nested objects, and deliberate additionalProperties treatment supported by the host; no recursive refs, complex unions/oneOf, unevaluatedProperties or unusual dialect features in the initial subset. Local definitions may be resolved/flattened by a tested projection; preserve true input/output validation at the server. Defaults are annotations unless the versioned domain contract specifies filling them. Evaluate more expressive schemas in consuming profiles through explicit lossless projection, documented reduced presentation with unchanged server enforcement, or refusal before invocation. Never silently weaken provider validation, infer unsupported host schema behavior or equate input and output schema support. Compare generated and manual schemas and test unknown/extra fields, required members, limits, enum values, numeric boundary, Unicode and output/reference validation. Freeze the v0 subset only against actual fixture/host results.

### 6.2 Native Rust API

An ergonomic builder API shall be available without writing JSON-RPC, protocol metadata, or host-specific UI declarations. The user shall choose async or explicitly adapted synchronous handlers. Handler context shall supply the server-constructed AuthorityContext (§5.5), authorized resource/project scope, request/correlation ID, cancellation/budget context and applicable negotiated capability information. It must not expose unfiltered ambient credentials or unrelated project state. Native async applications supply an executor/runtime handle; do not silently create nested/global executors. The smallest handler may return a typed result directly; handlers requiring additional input return typed missing-input or authorization-required results; full persisted continuation (§6.3) is optional and releases any future, lock or transport resources before waiting.

```rust
// Conceptual PORTWEAVE API: proposed crate name portweave;
// implementation version and exact Rust signatures remain undecided.
let runtime = IntegrationRuntime::builder("example.simulator")
    .register_tool(
        ToolDescriptor::new("simulation_run", "Run a named simulation")
            .input_schema::<RunRequest>()
            .output_schema::<JobReceipt>()
            .effect(Effect::StartsJob)
            .required_scope("simulation:run"),
        simulator.run_handler(),
    )?
    .register_resource(simulator.report_resource())?
    .register_prompt(simulator.summary_prompt())?
    .register_app(simulator.waveform_view())?
    .register_event::<SimulationCompleted>("simulation.completed")?
    .build()?;

runtime.serve(configured_transport).await?;
```

The application can explicitly publish events and query job state, without needing to know which AI client is connected:

```rust
runtime.events().publish(SimulationCompleted {
    job_id: job.id(),
    outcome: SimulationOutcome::Passed,
    report_id: authorized_report_id,
}).await?;
```

The real public API shall cover:

| Concern | Required developer functionality |
|---|---|
| Runtime creation | Construct with config, caller-owned state, executors, policies and selected feature implementations |
| Registration | Typed/dynamic handlers, resources/templates, prompts, UI descriptors, events, jobs, provider lifecycle |
| Invocation | Validated dispatch, consistent domain error mapping, cancellation and tracing |
| Events | Typed schema registration/publication, subscriber/retention policy, durable receipt, local subscriptions |
| Resources | Registration and access-scoped lookup, attachment of authorized artifact references |
| UI | Register versioned assets and tool association; optional standard/vendor capability extensions |
| Jobs | Start, retrieve status, result, cancel; explicit ownership and recoverability |
| Inspection | Capability catalog, health, compatibility, effective settings, diagnostics |
| Testing | Invoke a handler using controlled context; fake transports/providers; protocol record and validation |

API design shall make safe defaults convenient. Avoid requiring derive/procedural macros for simple use; optional derives may reduce boilerplate. Feature flags shall not change the meaning of registered tools. Prefer immutable descriptors and explicit version updates.

### 6.3 Canonical outcomes, continuations, failures, and retry semantics

**PW-OUTCOME-01 / Contract v0.** The canonical application contract is independent of wire revision and language. This is the normative semantic contract; Rust names and the example encoding are proposed, not frozen or compiled code. An implementation must produce shared machine-readable fixtures before qualifying API semantics; do not build a generic dispatcher around untyped string errors.

| Outcome | Meaning / corrective action |
|---|---|
| Completed | Validated domain success; report declared effect status |
| InvalidInput | Structurally invalid arguments or semantic input validation independent of authority policy; correct input |
| DomainRejected | Authorized valid request rejected by provider domain rules; report actual effect |
| Denied | Policy refusal or missing privilege not currently resolvable in the advertised flow; no bypass |
| AuthorizationRequired | A legitimate explicit grant/confirmation flow is available but gated effect is not permitted yet |
| InputRequired | Required typed input missing; fresh fully authorized call or optional qualified continuation |
| JobAccepted | Admission receipt (§8.3), not a terminal result or provider acceptance |
| Unsupported | Distinguish SDK/host/deployment/projection limitations, fallback only where applicable |
| ResourceLimit / Unavailable / Conflict | Capacity, availability or logical conflict; inspect separate effect and retry facts |
| CancelledConfirmed | Verified cessation of execution eligibility/work; no automatic rollback claim |
| DeadlineExceeded | Distinguish before admission from after possible effect; report actual effect status |
| Indeterminate | Completion/effect cannot be established; reconciliation before repeating a potentially non-idempotent effect |
| ProviderContractViolation | Malformed provider output or incompatible provider result/invalid reference; reject unsafe output, preserve real effect evidence |
| InternalFailure | Sanitized runtime fault distinct from a domain rejection; appropriate stable code |

Malformed protocol envelope/version/decode is a **protocol error**, not an application outcome. A failed operation does not imply no effect; a completed outcome does not prove a stronger durability property. Orthogonal dimensions:

| Dimension | Representative closed values / requirements |
|---|---|
| Effect kind (descriptor) | ReadOnly, StateChanging, StartsJob, ExternalNotification, Mixed |
| Idempotency support (descriptor) | None, Natural, RuntimeKeyedAtomic, ProviderKeyedVerified, ApplicationReconciled; no key guarantee after expiration or mismatched fingerprint |
| Durability/recovery capability (descriptor/profile) | VolatileOnly, RuntimeDurableAdmission, ProviderDurableLookup, ApplicationOwnedAuthoritative, TransactionalOutbox (only where relevant); exact fact/owner/configuration documented, combinable if proven |
| Effect status (result) | NotApplicable for reads; ConfirmedAbsent, ConfirmedPresent (with known partial/full scope), Unknown for effects. No evidence is not absence |
| Retry class (result) | SafeFresh, SameValidKeyOnly, ReconcileFirst, Forbidden; derived per outcome, effect and current key/provider/policy |
| Completion authority (result/receipt) | Runtime, Provider, ApplicationOwnedJobSystem, Unknown; exact source and protected reference |
| Execution boundary | Before admission, admitted/not invoked, invoked, provider acceptance known/unknown, authoritative terminal; do not infer from timeout |

**Precedence and projections.** Parse/size/version/metadata validation at wire boundary; authenticate; resolve visible authorized descriptor (including caller/policy checks); verify arguments and resource selectors; obtain required trusted approval; enforce quota and atomically admit where applicable; invoke bounded provider; classify effect; validate and authorize output; project and audit. Hidden names/handles indistinguishable from unavailable to an unauthorized caller according to pinned wire policy. Schema validation on a visible permitted operation is not denial. Semantic pre-handler validation also maps to InvalidInput; application logic may produce DomainRejected. An authorization requirement is emitted only where a legitimate resolvable flow exists without leaking inaccessible data. Denied never runs handler. Invalid provider output or unauthorized output handle is not returned; emit safe contract/access diagnostic and preserve known/unknown effect. Wire errors vs tool result errors follow each pinned revision and extension (not identical byte encodings). Stable error code, safe text, boundary, effect status, retry class and correlation must survive projections where possible; preserve richer authorized diagnostic via fallback, reject misleading projection. Cancellation request, confirmation, deadline before admission, and deadline/disconnect after possible effect remain distinct; a potentially committed write is not safe to repeat simply because a response was lost.

**PW-CONT-01.** WP-01 only needs fresh-call typed InputRequired (named fields/schema) or AuthorizationRequired followed by a fresh independently authorized invocation; no durable opaque resume, native MRTR/elicitation, or suspended handler required. Qualify full continuation in WP-02A/WP-05A as selected. Continuation references are opaque, expiry-bounded, versioned and not grants. Bind to the original principal/provenance/effective authority, deployment namespace/tenant/project, capability/schema version, provider generation, fingerprint, pending input/approval specification and relevant effect/admission record. References are logically transport-independent, but cross-session or cross-transport resume (including browser) is permitted only with independently verified equivalent authority, same bound request/version, and a profile explicitly supporting it; a session-bound wire projection must not pretend to support portable native resume. If equivalence, provider generation or pinned wire cannot be established, deny resume or require a fresh authorized operation after explicit reconciliation of prior effects. Recheck current policy, grants, expiry and changed parameters; enforce atomic single-consumption/concurrent duplicate handling and effect-key fencing.

A host-mediated approval is accepted only from an authenticated approved caller on a documented verified approval path, bound to the exact pending action, continuation/request fingerprint, principal/project, capability/version, scope and expiry; confirmation cannot be delegated to another action. For MRTR/elicitation, typed data alone is not consent. If origin, semantics or operation binding cannot be verified, treat response as data and require application-owned confirmation or reauthorization; ordinary user/model text and hidden UI state never suffice. No gated effect starts until authority is established. Earlier legitimate effects remain recorded. Release execution/transport capacity while awaiting input; test expiry, revocation, provider replacement, duplicate concurrent resume, mismatched inputs and unsupported-host paths. Use negotiated MRTR/older elicitation or explicit ordinary resume only where qualified.

**Idempotency and ownership.** Scope key separately from request ID, job ID and continuation (principal/authority scope, logical capability/version and project). Bind canonical normalized effect-relevant request fingerprint, lifetime, provider generation or compatible contract, and atomic duplicate/effect mechanism. Same key/different fingerprint conflicts; same valid key/same fingerprint yields original receipt/result or in-progress status only with verified authority and atomicity. Unknown non-idempotent effect, expired key or incompatible version requires reconciliation or explicit conflict, not blind retry. Transport retry is not idempotency.

| Operation class | Authoritative fact / safe recovery rule |
|---|---|
| Local read or natural idempotent operation | Runtime/owner verifies declared semantics; only retry when current authority and operation invariants hold |
| Stateful provider with durable idempotency/lookup | Provider's durable key/effect record owns business truth; runtime admission alone is insufficient; resolve authoritative result |
| External fixed CLI or provider without reconciliation | After possible invocation and lost response, effect unknown / reconcile-first; no auto-replay |
| Application-owned job system | Verified application handle and actual status own work; runtime adapter cannot claim provider accepted from local queue |
| Producer with transactional outbox | Producer's transaction commits business effect and its outbox record together; PORTWEAVE append/receipt is distinct and deduplicated |
| External effect separate from event storage | Provider owns effect; reconcile via legitimate application record; no cross-process atomicity or implied event completeness |

Confirm which component owns each admission/acceptance/result/outbox record, the durability settings and restart guarantees in a qualified profile (§8.3, §10.3). Provider/domain-state atomicity must be proven, not imputed from a runtime database.

#### 6.3.1 Minimal Contract v0 object flow and fixture contract

The sketch expresses required fields and trust boundaries; choose actual public type definitions and encodings in WP-01, then validate across WP-03A. Do not construct all optional fields for read-only local tools.

```rust
// Conceptual sketch: names and containers are NOT a published API.
struct CapabilityId { namespace: String, kind: Kind, name: String, version: Version }
struct ToolDescriptor {
    id: CapabilityId, input: Schema, output: Schema, effect: EffectKind,
    idempotency: IdempotencySupport, recovery: RecoveryCapability, access: PolicyRef,
}
struct Request {
    capability: CapabilityId, arguments: ValidatedValue, request_id: RequestId,
    idempotency_key: Option<ScopedKey>, fingerprint: Fingerprint,
    provider_generation: Generation,
}
// Constructed ONLY by verified boundary; no Deserialize from tool arguments.
enum AuthorityContext { LocalOperator(LocalGrant), AuthenticatedService(ServiceGrant),
                        DelegatedUser(VerifiedDelegation) }
struct ResultEnvelope<T> {
    outcome: Outcome<T>, effect: EffectStatus, retry: RetryClass,
    boundary: ExecutionBoundary, completion_authority: CompletionAuthority,
    diagnostic: Option<SafeDiagnostic>,
}
// Later selected profiles only:
struct ContinuationRef { opaque: String, expires_at: Expiry, version: Version }
struct JobReceipt { id: JobId, admission: AdmissionDurability,
                    provider_acceptance: ProviderAcceptance, generation: Generation }
```

Flow: native or wire entry -> trusted context + immutable descriptor -> validated/reconciled Request -> same dispatcher -> typed provider operation -> authoritative effect/result -> validated envelope -> selected projection. Native handler sees scoped context, typed arguments, cancellation/budget and correlation; no raw credential, session labels or unrelated metadata. Static provider IPC carries only fixed configured input projection, correlation and scoped delegation/key if supported; provider output is untrusted until validated. Persist scoped references, fingerprints, admission/effect and sanitized outcome only as required by the selected durability/retention policy; secrets stay in credential storage. MCP returns permitted structured outcome/safe summary and authorized handles, not raw authority, internal fingerprints, secret references or hidden diagnostics.

Shared fixtures (synthetic report data; these are design expectations, not executed tests):

| Fixture | Request/setup | Canonical expected outcome / oracle |
|---|---|---|
| CV0-01 | report.read@1, valid report ID, local read scope | Completed, NotApplicable, no write, same structured report |
| CV0-02 | report.annotate@1, permitted bounded note and valid scoped key | Completed, ConfirmedPresent, SameValidKeyOnly if key replay; authoritative effect count one |
| CV0-03 | same write with read-only scope | Denied, ConfirmedAbsent, Forbidden; handler count zero and no leaked private object names |
| CV0-04 | wrong argument type on visible authorized descriptor | InvalidInput, ConfirmedAbsent; handler count zero, corrective schema diagnostic |
| CV0-05 | provider lost response after possible write | Indeterminate, Unknown, ReconcileFirst; verify provider effect separately; no second write without reconciliation |
| CV0-06 | permitted operation requiring missing data or verified confirmation | InputRequired or AuthorizationRequired, ConfirmedAbsent for gated effect; fresh authorization |
| CV0-07 | provider returns invalid schema/reference after invocation | ProviderContractViolation / safe access failure; real effect preserved; no private data returned |

```json
{"fixture":"CV0-05","outcome":"Indeterminate","error_code":"effect_unknown","effect_status":"Unknown","retry_class":"ReconcileFirst","boundary":"invoked","completion_authority":"Unknown"}
```

Implement the same fixture corpus first for native and reference MCP client; then native vs fixed CLI/HTTP sidecar (or declared non-applicability for capabilities provider cannot offer); reuse for ABI only when qualified. Include malformed wire before dispatch, policy/consent distinction and allowed output checks. Compare semantic fields/effect counters, not merely returned text. Document unsupported and lost wire fields; do not claim parity from a conceptual sketch. Link CV0 tests to E2E-20/21/32/38/43/47 as applicable.

### 6.4 Registration, discovery and dynamic catalog

**PW-DISCOVERY-01:** Static registration and immutable per-call catalog snapshot first. Discoverable set = declared descriptor/version in current configured catalog AND supported negotiated capability/profile AND deployment policy AND trusted principal's visibility permission. Server must still reauthorize actual invocation even if previously listed. Use explicit visibility-safe list/error/omission policy for the selected pinned revision; denied discovery must not expose private names, descriptions, aliases or whether a protected object exists. Choose deterministic names and concise model-readable descriptors. Collision is an explicit registration failure; no ambiguous truncation or alias rebinding to a different capability. Cache only when authorized by the wire rules: key by version, projection, effective authority/visibility scope and relevant policy/revocation epoch; otherwise no shared/private cache. Grant or catalog change invalidates affected snapshot; stale calls may resolve only to still-authorized compatible pinned capability/version or explicit unavailable/version error, never a new handler through old alias. Test two principals, removed capability, renamed alias, revocation and host stale listing.

Dynamic registration is optional and separately qualified: authenticated configured provider plus explicit publication permission, namespace, quotas, lease/removal, immutable snapshots, version checks and audit. Declarative descriptions do not authorize execution or arbitrary loading. Reconnect/refresh if the selected client cannot receive change notifications.

### 6.5 Type-specific descriptors and evolution rules

A common metadata envelope (logical ID, logical version, ownership/provenance, access scopes, lifecycle and display description) shall be shared by disjoint typed descriptor categories: Tool, Resource/Template, Prompt, AppView, EventType, JobOperation and optional Skill. Each has its own meaningful schema, handler, discovery/caching and lifecycle contract; do not build a flat descriptor with dozens of ambiguously optional fields or an omnipotent generic operation. Closed validated variants make invalid combinations explicit. Compiler-checked builders, compile-fail tests and dynamic schema validation enforce equivalent rules.

Pin capability/handler version and provider generation when dispatch is admitted. Catalog snapshots are immutable during each call; a changed display label or host-facing alias does not change logical identity. Apply the compatibility table in §13.3; no assumption that additive means compatible. Breaking meanings/constraints require a new version. Old jobs, resource handles and continuations must resolve to their pinned version or explicit refusal/reconciliation, not a new handler. Provider leases/fencing prevent a withdrawn or stale provider from acting; quarantine and withdraw bad descriptors without destabilizing unrelated providers.

Define the core supported schema subset and an extension interface. Unknown noncritical metadata may pass through the versioned projection only where specified and safe; reject unknown mandatory semantics and unsupported enumerators. Any explicit escape hatch for protocol/vendor extensions shall be namespace-scoped, validated, labeled non-portable and still pass central policy, limits and auditing. It cannot grant capabilities that are otherwise denied, imply support from mere type existence, or become the default API. Fixture tests cover round-trip allowable metadata, lossy projection/rejection, schema constraints, version substitution and stale handles.

### 6.6 Testable dispatch invariants

These are the cross-contract invariants tested in §15, not independent alternative definitions:

1. Registration, discovery and invocation are distinct; use PW-AUTH-01 and PW-DISCOVERY-01 (§5.5, §6.4).
2. Canonical ID/version and provider generation pinned on admission; alias and cache are projections (PW-VERSION-01).
3. All runtime-mediated routes use the same validated, authorized dispatch; model/UI metadata, handles and fallback do not increase authority.
4. Unknown or lossy required semantics fail explicitly under PW-SCHEMA-01.
5. Admission, provider effect, durable record, outbox append, transport acknowledgment and host reaction are distinct facts (PW-OUTCOME-01 and PW-JOB-01/PW-EVENT-01).
6. Transport failure cannot establish absence of effect; retry reflects authoritative effect evidence.
7. Every compatibility claim has eligible profile-specific evidence (PW-EVIDENCE-01).

Use CV0 and independent effect counters for native/MCP/sidecar parity, not returned text alone. See §6.3 for dispatch order, consent, error projections and idempotency.

## 7. Language-neutral integration

### 7.1 One canonical contract, several bindings

The SDK's external contract shall version independently from its Rust semver API and from MCP wire revisions. All binding paths share validation, permissions, error meanings, identifiers, event publication, and job status rules.

| Contract | Intended use | Required properties |
|---|---|---|
| Native Rust | Embedded Rust tools and services | Typed handlers, async integration and explicit ownership |
| Experimental then stable C ABI | C, C++, Swift, C#, Go, Perl, Tcl and other native-capable languages | Separately gated embedding, versioned functions, opaque handles, explicit allocator/lifetime, status/error contract |
| Managed-language packages | Python, Java, JS, etc. | Thin ergonomic wrappers over ABI or provider API; no duplicate MCP implementation |
| Provider service protocol | Remote and existing process integrations | Authenticated versioned JSON/HTTP or IPC, capability registration and invocation, cancellation, events and health |
| Declarative sidecar | Existing CLI and service integration | Allowlisted operation definitions, fixed executable/API endpoints, typed schemas, bounded IO and output conversion |
| Generic client/browser | Non-embedding consumers | Authorized MCP or documented fallback web interface |

### 7.2 Foreign-function ABI requirements

Preserve C ABI and language wrappers as product goals, but **do not freeze an ABI before the native and out-of-process provider/sidecar paths demonstrate the actual use cases**. WP-03B is the independently gated provider-process path; WP-03C defines and prototypes the experimental ABI after it has a specific embedding need. Stable ABI certification is a further independent gate; one Rust or one sidecar release never depends on it. The product owner and binding maintainer trigger stable qualification for a named internal/design-partner embedding journey that genuinely needs in-process operation, or an accepted concrete external embedding request, with platform/consumer evidence. If not triggered, ABI remains an explicit open product goal (preview only if qualified), not a fulfilled or deleted requirement. Favor out-of-process isolation for applications that do not require direct embedding.

Before developing the ABI, document a compact ADR for version macros/function table and symbol visibility, library forms (`cdylib`/`staticlib` in a separate package), calling conventions and platform support, opaque handles, release/lifetime rules, ownership, explicit buffer lengths/UTF-8 and allocator symmetry, error/status and diagnostic buffer lifetimes, struct/function-table evolution, panic versus abort policy, async completion and polling, concurrency, callback lifetime/affinity, cancellation and shutdown. Invalid or stale handles must produce a bounded deterministic error where detectable, not refer to a recycled object; never promise safety for arbitrary invalid raw pointers outside the documented C memory contract. No Rust struct layout, trait object, borrowed reference or unwind crosses foreign frames. Document abort/fatal failure limitations rather than claiming unwind interception repairs every process fault.

**Execution model:** native embedding explicitly borrows/uses a caller-provided async execution context when supplied. The default FFI runtime handle owns a dedicated, bounded executor (Tokio as the default profile if compatible with the selected protocol SDK; alternative executors permitted with equivalent lifecycle and platform proof); optional explicitly integrated executor mode is separately qualified. Foreign callbacks that can block execute on bounded foreign callback workers, not protocol async workers. Language-specific dispatch (Python GIL/affinity, Tcl or UI main thread, etc.) is explicit; a generic worker cannot ignore language requirements. Do not hold registry/policy locks during a foreign callback. Synchronous callback reentrancy into the same runtime is prohibited unless a distinct audited nonblocking API is qualified; publication may enqueue to a dedicated bounded nonblocking channel with explicit memory/durable receipt distinction. Timeout requests cancellation, not forced interruption of arbitrary foreign code. Define quiesce/drain order with outstanding operations, callbacks, owned buffers and shutdown deadlines; no callback-after-free. Resource sharing across ABI handles is opt-in and authorized.

Prototype a small contract (runtime create/release, registration, call/invoke, outcome retrieval/poll, cancel/status, event publish when events support is enabled, shutdown and diagnostic retrieval). C++ RAII and Python reference embedding wrappers validate ownership; the initial Python/non-Rust example may instead use the provider process and needs no FFI. Stable C ABI requires binary compatibility across an actual supported upgrade, repeated lifecycle/concurrency/failure tests, external C/C++ and Python consumers, and platform-specific build/link tests. Managed-runtime tests are required for each advertised managed binding. Distinguish source-compatible wrappers from binary-compatible ABI.

Thin optional Java/JNI or Foreign Function & Memory, JavaScript/N-API, C#/PInvoke, Go/cgo, Swift, Perl FFI, and Tcl examples/packages remain target integrations prioritized by proven application demand. Each adopts shared canonical schema, outcome and policy semantics, not a duplicated MCP implementation. No wrapper is certified solely by existence of a C ABI.

### 7.3 Standalone sidecar and declarative mappings

Provide a binary from the same package or a minimal companion entry point backed by the same runtime. It loads a configuration, validates referenced providers, and runs an MCP transport. The configuration is a proposed language-neutral manifest, not an unrestricted scripting language.

Example (illustrative YAML; exact schema to be designed):

```yaml
schema_version: 1
application:
  namespace: example.reporter
  version: 1.0.0
providers:
  - id: report-service
    kind: http
    endpoint_ref: configured_report_service
tools:
  - id: read_summary
    description: Retrieve the approved report summary for a report ID.
    provider: report-service
    operation: read_summary
    effect: read_only
    scopes: [reports:read]
    input_schema: schemas/read-summary-input.json
    output_schema: schemas/read-summary-output.json
events:
  - id: report.completed
    payload_schema: schemas/report-completed.json
    scopes: [reports:read]
apps:
  - id: summary_view
    resource: ui/summary.html
    tool: read_summary
```

The provider endpoint reference must resolve to an operator-configured destination, not a model-selected arbitrary URL. For executable providers, the manifest shall bind a known operation to a fixed trusted executable and declared typed arguments, with no arbitrary shell expansion. Control which working directory, environment, filesystem resources, process budget, and output formats are available. Require explicit registration for every operation. Use structured subprocess IO where feasible; avoid brittle human-output parsing where structured outcomes are available. Exercise process failure and cancellation before declaring support.

Provide an adapter for an existing structured CLI and an existing HTTP API as early real demonstrations. Non-invasive integration means the application can remain unmodified *if* it already exposes the necessary stable operation/result interface. Events and GUI data may require an explicit event source or application adapter; the runtime must not invent events absent a legitimate signal.

#### Sidecar configuration and subprocess contract

Define strict versioned manifest schema: deny unknown fields by default except explicitly namespace-scoped supported extensions; validate paths, schema references and integrity of distributed manifests. Configuration authority belongs to the operator, never to the model. Bind declared operation to approved executable/API and typed argument mappings, preserving direct argv semantics without shell expansion, implicit command choice, arbitrary endpoints or unrestricted argument interpolation. Only explicitly configured working directories, environment keys and artifact paths may be used. Secret references resolve through operator configuration. Resource limits include stdout/stderr separately, artifact size, time, process/group lifetime, concurrent calls, output parse limits and cancellation/orphan cleanup. Prefer operational readiness checks to executing arbitrary description scripts.

The first sidecar supports a narrow fixed set of output modes, not a programming DSL:

| Mode | Canonical result |
|---|---|
| json_stdout | Strict validated JSON result from bounded stdout; error on malformed/nonconforming output |
| text_envelope | Bounded stdout/stderr plus exit status and truncation metadata, with declared sanitized envelope/schema; no inferred business success from human text |
| artifact_file | Runtime-managed per-invocation output location explicitly supplied by declared argument template; validated artifact metadata and authorized stable reference; symlink/path/lifetime controls |

Use explicit exit/error mappings; process exit alone does not establish a successful application-domain result. A job that may have effected external change but loses the process response is indeterminate unless authoritative reconciliation says otherwise. Avoid transforming YAML into arbitrary execution logic. Operator-provided OS sandbox/users/container isolation is needed for untrusted binaries where platform constraints do not provide enforceable containment; fixed executable and scrubbed environment alone are not a complete hard sandbox. Document per-OS enforceable limits and residual process authority.

First prove static CLI and HTTP mappings and reference setup/troubleshooting, with a small internal provider abstraction and the same dispatch policy. Introduce the external provider protocol only to satisfy a demonstrated cross-process request/response requirement, and dynamic provider registration/leases only where genuinely useful. This reconciles the reviews' differing sequencing: avoid a generalized service protocol before working mappings, but keep the canonical provider boundary and a minimal language-neutral process contract from the start.

**PW-SIDECAR-01 — execution trust profiles.** Initially accept (a) a trusted explicitly configured local executable under the operator's OS authority, or (b) an operator-isolated fixed executable with platform-validated containment, declared required isolation, and operator-supplied policy. An allowlist, scrubbed environment and fixed arguments are not OS sandboxing. If isolation is required but unavailable or unverified, refuse configuration; never silently downgrade. No general shell/interpreter or arbitrary executable selection, implicit ambient permission expansion, or uncontrolled provider discovery. Verify applicable OS limits, resource permissions and containment before certifying isolated mode; trusted-local profile honestly exposes its limitation. Record trust class in release profile and docs.

### 7.4 Remote provider protocol

Define a separate versioned provider API after the sidecar proof and an actual service/provider need. Its initial profile covers statically configured authenticated providers, operation invocation, result/error projection, resource retrieval, cancellation and health/readiness; dynamic capability publication and leases are separately gated. Event publication is an independent extension of this provider contract and depends on the event subsystem, not ordinary invocation. Service identity and authorization must be authenticated and independent of provider claims. Expose data only within the configured project or tenant scope. Use bounded queues, connection limits and timeouts. Avoid automatic cross-provider tool fan-out unless explicitly defined by the application.

Start with a simple authenticated request/response protocol. Additional gRPC or broker adapters are optional as justified by evidence. Do not require distributed discovery, brokers or multiple services for the minimal product.

### 7.5 Cross-language acceptance criteria

Apply CV0 fixtures on native Rust, static sidecar and the selected independent non-Rust application first, then remote provider and each offered binding. Verify same scoped authority, validation, outcome, effect/retry, cancellation and lifecycle (not identical wire encoding). Test invalid config/encoding/handles, unavailable provider, bad output, concurrent calls, shutdown/restart; ABI-specific binary, buffer and callback tests only for ABI claims. Each released wrapper has independent build/run/compatibility evidence. Non-Rust event publication separately requires WP-06B and selected binding. Legacy operation remains usable without incorporating an MCP SDK.

## 8. MCP core, jobs, resources, and skills

### 8.1 Tools and execution path

Implement the end-to-end tool path once:

1. Discover the provider/capability using the canonical registry and negotiated protocol.
2. Authenticate the caller and resolve permitted target scope.
3. Validate request envelope, tool name, arguments, schema, size and budget.
4. Evaluate authorization and applicable user approval requirements; do not execute a side effect while authorization is unresolved.
5. Acquire bounded concurrency capacity and construct a trusted handler context.
6. Invoke the registered handler (native or external).
7. Validate and sanitize result; persist job or idempotency/effect state when applicable.
8. Map result and diagnostic to the negotiated protocol and record the appropriate audit/metric.

Cancellation/deadline is cooperative for native handlers unless the application supports stronger guarantees. External provider interruption must follow its documented cancellation model and report uncertainty if an operation cannot be interrupted. For CPU/IO-heavy workloads, bounded dedicated execution is preferred to blocking the host's async event loop.

Tool discovery reviews shall include positive and negative prompts, stable descriptions, narrow operations, schema constraints, annotations, deterministic names, correct choice under ambiguity and model-readable errors. Avoid a single universal "execute anything" tool.

### 8.2 Resources and prompts

Register resource URIs/templates, descriptions, MIME and content size, artifact or blob references, resource authorization, cache semantics, and supported fetch/range strategies. Use resource identifiers for potentially large data rather than stuffing entire waveforms, netlists or reports into tool results. Provide user-facing summaries and authorized retrieval. Do not turn arbitrary file paths into public resources.

Prompts shall define parameter schemas, descriptions, deterministic render behavior, localization where needed, and resource references. Treat prompt definitions and loaded resources as untrusted content at the host boundary; they do not override permissions. The provider may offer ordinary tools as a fallback for clients that do not expose prompt/resource selection.

Artifact contract: an artifact handle identifies an immutable revision, authorized owner/project, media type, logical size, content identity, permitted window/range, expiry and lifecycle. Validate access on each read and during continuation, prohibit unauthorized path-to-resource conversion, and preserve a stable snapshot or return explicit expired/deleted/version-conflict status when underlying content changes. Bound per-result, per-window and aggregate transfer; large waveform/AST/netlist resources use range/window/pagination or legal application-owned streaming, never unbounded model context. Document cache scope/TTL per protocol and test stale/cross-tenant cached content, concurrent deletion, identity substitution and cleanup. Tool-result size and window budgets are chosen from realistic workloads (see §12.3).

### 8.3 Long-running jobs

Long-running EDA/simulation/build/application work must not hold an MCP transport or block independent tools. Ordinary authorized start/status/result/cancel tools are the first job profile. Job execution, transport projection, event publication and retention are distinct. **PW-JOB-01** defines the required lifecycle semantics for WP-05A (not a prerequisite for WP-01).

Model explicit orthogonal persisted facts: admission (Volatile, RuntimeDurable, ApplicationOwnedVerified; receipt not state), provider acceptance (NotInvoked, ConfirmedNotAccepted, Accepted with scoped provider handle, Unknown), version/generation and caller scope, effect status/retry/authority from §6.3, execution eligibility/deadline, and independent result/artifact retention (Retained, Redacted, Purged with defined lookup semantics). Admission receipt indicates precisely which record is durably findable, not whether provider started or effects committed. Application-owned jobs must prove external handles/readability. State is exactly one of Queued, Running, WaitingForInput, CancellationRequested, RecoveryRequired, Succeeded, FailedKnown, CancelledConfirmed, Expired, IndeterminateTerminal. Last five are terminal. FailedKnown means authoritative final failed application outcome, which may have a known partial effect, no effect, or explicitly unknown external effect if a trusted failure result proves only the operation failed; if completion itself is unknown use recovery/IndeterminateTerminal. A queued job may expire before invocation only when no effect is confirmed possible. Retention expiry is NOT execution expiry.

Exhaustive transition rules (unlisted transitions are forbidden; duplicate observations of same state are no-ops only after version/identity validation). State updates and current worker epoch fenced by atomic compare-and-set or equivalent owner transaction; write receipt/effect facts consistently with actual owner evidence. No stale worker overwrites authoritative terminal outcome.

| Source state | Event / guard | Target |
|---|---|---|
| None | Authenticated bounded admission committed/recorded per profile, no prior keyed admission | Queued; return separate receipt |
| Queued | Slot obtained, current policy/version, execution fence held | Running |
| Queued | Missing input prior to effect; full continuation supported | WaitingForInput |
| Queued | Cancellation before invocation confirmed | CancelledConfirmed |
| Queued | Eligibility expires before invocation with confirmed absence of effect | Expired |
| Queued | Definite rejection before invocation | FailedKnown |
| Queued | Crash/restart/lease or uncertain dispatch boundary | RecoveryRequired |
| Running | Typed input/consent needed; safe checkpoint and recorded earlier effects | WaitingForInput |
| Running | Cancel request; no cancellation confirmation yet | CancellationRequested |
| Running | Authoritative completion success or known terminal failure | Succeeded / FailedKnown respectively |
| Running | Verified cancellation (including provider-confirmed stop) | CancelledConfirmed |
| Running | Deadline/worker loss/lease expiry/uncertain effect or acceptance | RecoveryRequired |
| WaitingForInput | Authorized atomic resume; pinned compatible provider and valid input, execution slot not yet held | Queued |
| WaitingForInput | Cancel or expiry with no unresolved execution and safe checkpoint | CancelledConfirmed / Expired respectively, preserving prior effects |
| WaitingForInput | Known terminal error, revoked with no permitted continuation, or incompatible provider version with known terminal failure | FailedKnown |
| WaitingForInput | Crash/uncertain prior effects or resumption race | RecoveryRequired |
| CancellationRequested | Provider verifies cancellation and any retained effects | CancelledConfirmed |
| CancellationRequested | Authoritative terminal success or failure won the race | Succeeded / FailedKnown |
| CancellationRequested | Unknown receipt/outcome, timeout, lost worker | RecoveryRequired |
| RecoveryRequired | Verified not invoked or provider permits safe resumption under same valid key/identity; reauthorize | Queued |
| RecoveryRequired | Verified provider still executing and current provider fence/status | Running |
| RecoveryRequired | Verified input checkpoint and valid continuation/version | WaitingForInput |
| RecoveryRequired | Verified outstanding cancel and applicable authority | CancellationRequested |
| RecoveryRequired | Authoritative terminal fact recovered | Succeeded / FailedKnown / CancelledConfirmed |
| RecoveryRequired | Confirmed never invoked and eligibility expired | Expired |
| RecoveryRequired | Policy-defined recovery exhausted, completion/effect cannot be proven; record reconciliation-required diagnostic | IndeterminateTerminal |
| Any terminal | Later transport retries, repeated status reads or late worker reports | Same terminal; reject stale mutation, no new effect |
| Any terminal | Artifact retention/redaction/compaction or later authorized reconciliation evidence | Same terminal; modify separate retention or append linked reconciliation fact, not rewrite historical terminal record |

Cancellation acknowledgement reports requested cancellation, not completed cancellation, rollback or deletion. Deadline before invocation can yield Expired; after possible execution use RecoveryRequired or authoritative provider result. Revocation blocks new execution/resume/delivery and gated effects; already started effects may need provider stop/reconciliation under explicit policy. Repeated job creation with same authorized valid fingerprint/key returns original ID/receipt; conflicting fingerprint rejects. Persist only selected retention contract; volatile loss cannot promise recovery after restart. A terminal result remains truthful even if a notification failed.

| Crash point | Required observation and recovery owner |
|---|---|
| Before admission and provider invocation | Known no effect; retry under §6.3 |
| Volatile admission lost | No restart guarantee; reconcile if external effect possible |
| Durable admission before dispatch/acceptance | Findable canonical receipt; resume only with valid authorization, generation and repeat-safe contract |
| Provider accepted but receipt uncertain | Provider lookup by authorized scoped handle/key; no blind resubmission |
| Provider effect happened but local state/result lost | Provider/domain transaction owns truth, RecoveryRequired |
| Terminal record committed before response | Authorized lookup or valid key returns same logical result |
| Cancellation/effect race | Actual authoritative terminal fact wins; record earlier effects |
| Old worker response after restart | Fenced; explicit reconciliation if authoritative effect evidence arrives; cannot overwrite terminal |

Store/job owner, actual durability configuration and what survives restart must be declared per advertised operation class. Test illegal transitions and terminal immutability, admission idempotency, cancellation/terminal races, generation fencing, queued expiration, expired artifact access, restart and each failure boundary with independent provider effect oracle (E2E-06/07/20/29/41/47 as applicable).

#### 8.3.1 Native MCP Tasks: separate projection contract (PW-TASK-01)

Use pinned Tasks extension [S24] and associated fixture, with revision-specific older experimental forms treated separately. The following mapping addresses the 2026-07-28 extension; recheck wire details against pinned source before qualification. Native task creation requires per-request extension support AND durable findable task state before returning a native handle. No task discriminator to an incompatible client. Native support is never necessary for ordinary jobs.

| Canonical condition | 2026-07-28 Tasks projection / result | Ordinary job API |
|---|---|---|
| Volatile-only admission | No native CreateTaskResult | Receipt, stated volatility |
| Queued / Running / CancellationRequested | working | Exact lifecycle, cancel requested not confirmed |
| RecoveryRequired | working only while actual recovery/reconciliation ongoing; bounded policy and accurate status diagnostic; never invent progress | RecoveryRequired, effect/owner evidence |
| WaitingForInput | input_required with all outstanding permitted inputs and lifetime-unique keys per pinned contract | Typed continuation or permitted fresh operation |
| Succeeded | completed with original successful result | Succeeded |
| FailedKnown with application tool error | completed with original tool result (including isError: true where appropriate) | FailedKnown, real effect |
| Actual underlying JSON-RPC execution error | failed with required protocol error object | Exact failure/uncertainty preserved |
| CancelledConfirmed | cancelled | Confirmed cancel, prior effects retained |
| Expired or purged task | Apply spec TTL/not-found behavior, never counterfeit execution failure | Scope-safe expiry/retention diagnostic when available |
| IndeterminateTerminal | If underlying operation returns a legitimate tool-level uncertainty result, completed with that truthful error result; failed only when actual JSON-RPC execution error; otherwise do not qualify that native profile until a compliant representation is proven | IndeterminateTerminal, reconcile first |
| Request lacks Tasks extension | Ordinary result/job tool or defined missing-capability error; never return task envelope | Ordinary status/receipt |

Task status and application outcome are independent; domain error must not be mislabeled protocol failure. Implement only pinned methods/negotiation, access-scoped stable handle, durable result readability, polling recommendations/rate limits, TTL updates/expiry, duplicate/already-satisfied input keys and eventually consistent update/cancel acknowledgments according to spec. Task notifications if advertised are separately tested. Provider recovery, continuation version fences and authorization remain canonical; no new authority arises from a task ID. Independent wire fixtures must include ordinary domain error versus protocol error, success, cancelled request versus confirmed cancel, unknown commit, expiry and unsupported per-request negotiation. Use status mapping only when compliant; otherwise keep ordinary jobs or report native projection unavailable.

### 8.4 Skills and lifecycle facilities

Support packaging user-authored `SKILL.md` resources, templates, references and approved scripts in the required host plugin formats. A shared application manifest may define tool usage and sample workflows, but generated instructions must be reviewable and remain subject to host policies. Host-packaged Skills are distinct from MCP Prompts and from Skills over MCP: the first provides installed host resources; the second exposes prompt templates; the third is an official server discovery/retrieval extension. The SEP-2640 proposal is Final; the released Skills extension is Beta [S22], so pin both its commit and schema digest. Optional Skills-over-MCP projection shall advertise `io.modelcontextprotocol/skills` and required Resources capability, implement applicable `skills/list`, `skills/get` and authorized resource retrieval using pinned SEP-2640/extension fixtures [S22], and verify manifest content identity/digests, size, access and lazy retrieval. Discovery or reading instructions does not activate a skill, grant execution permission or imply model-visible loading. Host approval and activation are independent. Treat instruction contents as untrusted data and never auto-execute referenced scripts. Certify the selected profile only when an actual client requires it; ordinary tool and host package releases are independent.

Local host lifecycle-hook support shall be optional, supported only on documented platforms with explicit installation/trust and permissions. Package or validate hook descriptors and referenced scripts; do not turn a remote capability listing into arbitrary hook execution. OpenAI documents restrictions on public directory distribution of hook-containing plugins [S7]. Kimi and DSH may have different local extension and lifecycle mechanisms; use their documented formats and certify separately.

## 9. Universal graphical interface layer (MCP Apps)

### 9.1 Goals and standards

Support write-once portable views served as MCP UI resources and linked to application tools following the standard MCP Apps extension. The runtime shall register UI resources, declare linkage via the applicable metadata (for example `_meta.ui.resourceUri`), negotiate the UI extension, provide tool input/results to the host/view through the standard bridge, and preserve model-readable results when the view is unavailable.

The portable view data/service contract and declared required/optional bridge features are independent of any renderer. The browser-based view may be authored in vanilla HTML/CSS/JavaScript, TypeScript, React, Vue, Svelte, or a Rust/WebAssembly web framework. These are choices made by the application developer; no mandatory React, Node, or WASM runtime in the Rust server. A small optional JavaScript/TypeScript bridge wrapper and example templates may be provided. Prefer standard MCP Apps helpers over a proprietary equivalent. Rust/WASM integrations still have to meet the web host's iframe, asset, networking, and bridge contracts.

The main crate is responsible for UI resource descriptors, content retrieval, policy, host compatibility and authorized tool invocation. It does not implement a waveform renderer, charting library, GPU engine, or generic GUI editor; those belong to actual apps or optional examples.

### 9.2 UI package model

A view descriptor shall identify a stable UI logical ID and versioned resource URI, MIME/resource profile, tool association, entry asset, content digest, required/optional bridge features, allowed asset/network origins, permitted app-to-tool operations/visibility, data contract, supported defaults and fallback behavior. Host-specific metadata may augment the descriptor but not change application meaning.

Bundle suitable self-contained assets where practical. Validate assets, manifest references, MIME types and size. Version immutable assets for cache correctness and rollback. Handle application-defined tool data, UI-only metadata and model-visible summaries according to the host contract; "hidden from the model" must not be interpreted as confidential or inaccessible to the client.

### 9.3 Bidirectional interactions

```mermaid
sequenceDiagram
    participant U as User
    participant H as AI host / MCP client
    participant S as SDK MCP server
    participant A as Provider
    participant V as Isolated MCP App view
    U->>H: Request application data
    H->>S: Discover and call allowed tool
    S->>A: Validate and invoke under policy
    A-->>S: Structured result
    S-->>H: Model-readable result and UI association
    H->>S: Retrieve registered UI resource
    H->>V: Render view and pass permitted data
    U->>V: Change filter / request action
    V->>H: Standard bridge request
    H->>S: Tool call with host/user context
    S->>A: Validate and reauthorize
    A-->>S: Result
    S-->>H: Structured result
    H-->>V: Deliver response
```

All GUI actions using application authority shall use the registered tool/resource contract and runtime policy. Client-controlled widget state is not a trusted security decision. GUI-only/host-only visibility flags are not permissions. The host may reject actions or require confirmations; the bridge shall surface these states clearly.

Support, subject to negotiated host features:

- Tool input/result updates; view-to-tool requests; standard messages and context updates.
- Local selection/filter state, persisted application state via authorized handles when needed, and documented host widget state extensions when available.
- User-driven follow-up conversation messages where the host permits them.
- Display modes such as inline, side-by-side, fullscreen or picture-in-picture where implemented; provide an inline or external browser alternative.
- Modals, file uploads/selection, authorized downloads, external navigation and theme/locale awareness when host support exists.
- Layout adaptation, accessibility, keyboard focus, readable error states, and appropriate handling of mobile or reduced-size surfaces.
- Efficient data acquisition for large interactive views: query windows, pagination/aggregation, artifact references, bounded update cadence. Prefer a provider API to unrestricted direct widget networking.

### 9.4 Standalone browser fallback (separate product boundary)

**PW-VIEW-01.** Standalone browser and native MCP Apps are committed independent capabilities. A small qualified common view/data contract (WP-04F) precedes either; standard Apps also needs the qualified UI resource-serving subset of WP-02A, but not Prompts/Templates or successful browser rendering. Browser needs an authenticated web boundary and permitted data/asset access, not native Apps certification. The product owner and UI maintainer select a real non-Apps path (e.g. eligible Kimi, DSH or CLI user workflow) where structured/text output or an existing authorized application UI is insufficient; this satisfies actual need, not another vendor approval gate. If no such workflow selected, browser remains explicitly open product goal, never silently dropped or labeled implemented. Reuse assets/data where feasible; avoid emulating a proprietary host or host-only capabilities.

**Browser authority and session handoff.** Prefer a normal authorized link with no credential or persistent session token in the URL. Independently authenticate the user at the browser endpoint (or documented approved local trust flow) and bind the browser grant to the permitted principal, audience, project, operation and resource. Links and chat transcripts are not evidence of authentication. If a deployment requires an exchange handoff, use a short-lived single-use scope-bound reference with bounded expiry and replay protection; redemption must be bound to the independently authenticated browser principal or explicitly approved local trust context: an operator-authorized local endpoint with verified OS/application-session binding (or independently authenticated local browser session), restricted loopback exposure, process/user trust assumptions, origin/CSRF checks and short-lived scoped identity. Loopback or possession alone is not proof; a shared/multi-user machine or hostile local process requires actual authentication or refusal. Do not use the code itself as an unconstrained bearer credential, put upstream host tokens in URLs/assets, or leak secrets to the chat/model, logs, referrers or telemetry. Expired/replayed links yield a new authenticated flow or authorized fresh tool result. Establish secure session cookies and a clean post-login URL under documented same-site/origin/CSRF policy, apply logout/revocation, resource retention and per-action authorization.

Treat the renderer as a separate web application: narrow origin and networking policy, content isolation, iframe/bridge message provenance, state management, authenticated resource reads, file/download permission, session lifecycle, CSRF defenses, accessibility and diagnostics. Do not mount arbitrary uploaded HTML as trusted first-party content. Any required external network origin or asset must be approved and bounded. Use a reviewed standard MCP Apps bridge component where appropriate, or an explicit browser adapter with reduced/non-host capabilities; avoid duplicating a general host implementation. Do not claim portable hard browser isolation without platform evidence.

Where host rules permit, offer links to the same authorized application data or equivalent view. Cloud host reachability and user-local browser reachability are different. If the browser route is unreachable or denied, retain useful structured/text results and a clear diagnostic. An action denied under the app's effective authority is denied in the browser fallback; if a host requires a confirmation the fallback must not become a workaround.

Eligibility, shared operation/data semantics, accessibility and actual UI behavior—not pixel-identical rendering—define parity. Test each renderer independently.

### 9.5 GUI host adapters

- Standard MCP Apps first for ChatGPT and Claude. Implement only documented, feature-detected host-specific enhancements; e.g. OpenAI compatibility aliases and widget APIs where needed, Claude supported embedded modes.
- Kimi: investigate documented native MCP Apps support before claiming it. Keep ordinary tool output useful and offer browser fallback when absent. Add a host-native extension only via a documented supported interface and actual test evidence.
- DSH: assess the community Web-profile MCP Apps plugin or a small compatible host adapter. DSH Desktop must be tested separately; do not equate Web, Desktop, and CLI. Where the supported extension is unavailable, ship generic tool/browser integration.
- Generic hosts: test against a reference MCP Apps host and at least one independently implemented compatible host.

### 9.6 GUI demonstrations and gates

1. A small data selection dashboard reads structured data and invokes an authorized read tool on user input.
2. A form validates an edit request and respects confirmation and denial; it cannot perform a change through a fallback path if the same operation is denied via chat.
3. A waveform-like viewer handles a large generated resource through bounded window queries.
4. The initial standard Apps gate requires a reference host plus one real supporting host; then separately certify ChatGPT, Claude and other supporting hosts. Browser fallback has its own gate; DSH community Web path is separate from native Desktop evidence.
5. Tests cover no UI capability, unsupported host extension, rendering failure, resource missing, duplicated UI creation/disposal, state restoration, malformed bridge messages, unexpected message order, origin/permissions, view disposal during in-flight calls, stale view versions, unauthorized tool requests, and inaccessible remote/local resources. Verify keyboard operation, focus management, screen-reader labels, zoom/reflow, contrast, readable errors and reduced motion where applicable.
6. Demonstrate tool-only operation where no GUI can render. Confirm that absence of a graphical view does not suppress valid results.

---

## 10. Host-independent application events and MCP Events

### 10.1 Distinct semantic layers

The product must explicitly distinguish four mechanisms:

1. **Domain event:** an application fact such as `simulation.completed`, emitted by a provider.
2. **SDK event log and subscription:** internal retention, authorization, filtering, and delivery contract.
3. **Protocol projection:** official Beta MCP Events, a pinned host-specific dialect, or another authorized event interface.
4. **Host reaction:** an eligible AI application chooses whether/how to run a task according to the user's subscription and host policy.

An acknowledgement from a transport is not proof of AI execution or completion. A notification of a UI data update is not automatically an agent trigger. The event layer must work with zero connected AI hosts, preserving the application's own delivery/retention guarantees.

### 10.2 Event definition and envelope

Each event type shall have an immutable qualified type ID, schema version, payload schema, description, allowed filter keys/operators, required scopes, visibility, retention class, replayability, sensitivity classification, and production ownership. Include source identity to distinguish events from independent tools. Include correlation and causation identifiers, optional bounded parent/depth accounting used by controlled SDK workflows, and authorization scope metadata held in the protected store; do not transmit private scope details indiscriminately.

A canonical internal envelope may contain the following fields (not the MCP Events wire representation):

```json
{
  "event_id": "evt_example_001",
  "type": "example.simulator.simulation.completed",
  "schema_version": 1,
  "source": "simulator-provider",
  "subject": "job_example_123",
  "occurred_at": "2026-01-01T00:00:00Z",
  "correlation_id": "job_example_123",
  "causation_id": null,
  "causation_depth": 0,
  "payload": {
    "outcome": "passed",
    "report_ref": "report_example_123"
  }
}
```

The example timestamp is a sample event value, not a roadmap date. Runtime assigns or validates identifiers and recording order using the persistence contract. Do not use wall-clock time alone for ordering, unique identification, or replay. Every event publication has a clear receipt meaning (accepted in memory versus committed durably). Persisted events are mapped to particular protocol adapter envelopes, preserving stable event identity.

Separate small routing/model-visible event payloads from potentially large artifacts. Prefer authorized resource references. The SDK shall not expose confidential contents merely because a subscriber has permission to see an event type.

### 10.3 Minimal event store and consistency contract

**PW-EVENT-01.** Common typed publication, store/query/replay are independently useful without a native host adapter. Two explicit initial storage profiles: ephemeral memory and single-instance durable. SQLite is the initial durable candidate, not an unconditional guarantee; test WAL where supported, bounded busy handling, coordinated writer with independent readers, declared transaction/synchronous/fsync/backup configuration, contention and restart under actual storage. An application-owned store may qualify the same contract. Server database/HA is a later measured or demanded profile (WP-10B), not compulsory for local tools or event store. No global distributed total order or exactly-once AI execution.

Store immutable occurrence ID, type/schema version, publisher/source/subject, protected scope and sensitivity class, append sequence within declared partition, committed append fact, retention/deletion/redaction metadata, and bounded operational diagnostics. Subscription/attempt records exist only for modes promising them (§10.4). Timestamp descriptive, not ordering across partitions. A scoped opaque cursor binds store epoch, partition, filter digest, schema/order version, authorized reader/subscription owner and validity policy; do not compare opaque cursors across streams. Migration or backup/restore changing epoch invalidates incompatible cursor explicitly; do not silently skip, rewind or restore old grant.

| Fact | Canonical guarantee |
|---|---|
| Memory receipt | Retained memory accepted; no restart guarantee |
| Durable receipt | Returned only after documented committed transaction under selected storage contract; append identity and replay ordering atomically visible |
| Duplicate publish | Same authorized stable occurrence ID/fingerprint is idempotent receipt; conflict if content differs |
| Business effect outside store | Producer's transaction is authoritative; outbox/reconciliation per §6.3; no implied atomicity across external effect and append |
| Delivery attempt | Separately scheduled/off append critical path; slow consumer does not block unrelated publishers except explicit quota/backpressure |
| Consumer deduplication | Stable ID plus atomic duplicate/effect record or verified idempotent consumer; not ID alone |
| Query/poll | A page/cursor is not downstream acknowledgment; no persistent subscriber state assumed |
| Committed subscriber offset | Advance only at mode's specified acknowledged boundary; no hidden skip after failure |
| Replay | Apply policy below; authorization of source and subject at time of retrieval/delivery; deletion/redaction honored |
| Retention gap | Explicit cursor invalid/gap/exhausted diagnostic or local reconciliation record if wire cannot express it |
| Disk/storage or crash failure | Never acknowledge false durable commit; degrade/reject according to declared mode, recover/backup explicitly |

**Replay policy (PW-REPLAY-01):** default current-authority replay of retained non-restricted events qualified by current principal, project/subject access, event type sensitivity and deletion/redaction; explicitly no historical ACL reconstruction claim. Sensitive types requiring original visibility must either disallow retrospective replay or retain a bounded protected audience/visibility epoch sufficient for enforceable original-plus-current intersection; if evidence cannot be reconstructed, refuse that replay (no implicit broad historical access). Prevent an old cursor becoming an authority grant: reauthorize every read/delivery; changed owner/scope/filter/order/epoch requires compatible validated cursor or explicit replacement/reconciliation. When access revoked or event deleted, suppress protected payload and details; report only safe generic unavailable/gap/tombstone when allowed, without revealing formerly hidden event IDs. Grant expansion permits retrospective data only under declared current-authority policy and subject/retention constraints; restricted history requires actual snapshot proof. Document migration and deletion behavior for all qualified classes. Test grant expansion/revocation, project movement, changed filter, payload deletion, expired cursor, restore epoch and retention, without privilege widening or hidden delivery skip.

Choose concrete storage and authoritative producer contracts before promising durability. Atomic append then independently scheduled bounded delivery; no producer database atomicity except verified transactional outbox with producer-owned commit. Reproduce storage-full, corrupt/unavailable store, bounded busy contention, crash before/after commit and delivery/ack, backup/restore, migration and retention. A fresh process must find the expected record under stated conditions. Reject durable configuration if it cannot be honored; never silently degrade to memory.

### 10.4 Subscription lifecycle

**PW-EVENT-MODE-01.** Distinguish subscription registry (optional management feature) from normative mode-specific state. Poll, push, webhook and local session delivery do not have one shared connection lifecycle. Discovery only for authorized types; validated declarative bounded filters; scope/cursor/version checked per read, subscribe, refresh and delivery. Persistent mode lifecycle: requested -> validated/authorized -> active -> renewed/paused/degraded -> expired/revoked/unsubscribed -> cleanup; pin actual extension/vendor semantics.

| Concern | Stateless official poll | Official push / stream | Persistent webhook (official/vendor as pinned) |
|---|---|---|---|
| State owner | Client owns subscription list/cursor; server validates; no required server subscriber row | Active request/stream state, durable subscriber record only where promised | Server stores scoped callback subscription, identity, expiry, authorization/destination and renewal state |
| Cursor ownership | Client holds returned scoped cursor/read page | Client plus required stream/replay state per adapter; server offset only if explicitly promised | Client/server per pinned delivery/refresh contract; separate receipt/attempt state |
| Disconnect | No active connection to halt; authorized next poll may resume | Stream ends; buffer/replay per advertised bounds | Transport disconnect alone does not unsubscribe; delivery can continue while auth, destination and TTL allow |
| Revocation | Deny next poll/read | Stop stream and deny replay | Stop further attempts/refresh and deny revoked replay |
| Expiry or invalid cursor | Apply explicit valid/gap/new-read rules | Stream/session lifecycle plus retained scope if allowed | Expire/unsubscribe according to contract; no new unauthorized delivery |
| Destination failure | Poll/read error and safe retry policy | End/degrade stream with explicit buffer/replay policy | Bounded retries and reconciliation/dead-letter status; do not advance offset solely on failure |

Internal query is client-owned scoped read; a durable internal subscriber uses a server-owned committed offset only when expressly configured; session-bound Claude Code beta follows actual session lifetime, not persistent webhook semantics. OpenAI persistent subscription follows pinned vendor refresh/expiry/revocation, not generic socket lifecycle. Host session termination affects session-bound delivery only unless actual pinned contract says otherwise. Retention, authorization, retries and destination revocation supersede outstanding delivery; reconcile already in-flight receipts. Callback destination and credential policy per §12.5; no permission inferred from callback URL or event payload. Quotas, bounded queues, retry ceilings, rate/causation limits, stable IDs, explicit suppression and operator diagnostics prevent invisible loss and SDK-controlled notification cycles; the SDK cannot control an entire external model's reasoning loop.

### 10.5 Delivery interfaces and official/vendor-specific revision separation

The official extension is `io.modelcontextprotocol/events` (SEP-3415 Final, extension Beta [S21]); discovery and event occurrence schema, delivery modes and replay are pinned per adapter. The currently documented official overview [S21] names poll (`events/poll`), push (`events/stream`) and webhook (`events/subscribe` and lifecycle methods). These are documentation observations pending exact commit/schema pin and fixture confirmation in WP-07A, not a frozen wire contract. Independently implement only the advertised subset. Vendor integrations may use earlier draft conventions; do not infer official mode support from an older `events` capability flag. Preserve the canonical internal envelope; it is explicitly not the official wire occurrence.

| Adapter | Policy / target |
|---|---|
| Generic official Events | Pin official ext-events repository snapshot, select validated delivery mode subset and protocol (2026-07-28 baseline), negotiate appropriate extension capability; optional, Beta qualified |
| MCP Events — OpenAI | Separate vendor/draft-compatible webhook dialect; documented handshake/revision, callback verification and lifecycle; no presumed poll/push/gap/terminated support |
| MCP Events — Claude Code | Separately qualify actual supported revision/delivery and opt-in eligible local-session beta; independently capture support and lifecycle rather than reuse OpenAI assumptions |
| Internal event stream | Authorized application/browser/remote consumer; independently documented memory/durable profile |
| Authorized application webhook | Opt-in configured subscriber/destination, separate from proprietary host triggers |
| Event query tools | Scoped event query/replay and explicit gap status; no automatic host reaction |
| UI event dashboard | Observe current state/history/delivery status using authorized resources; no host trigger assumption |
| External notification | Optional application-owned notification; does not inject arbitrary AI session turns |

Pin official extension version, SEP stage, fixture version, SDK adapter maturity and real-host mode evidence as independent axes (see §4.5). Test discovery schemas, occurrences, cursor/replay, receipt and error handling by mode, idempotency/renewals, revocation, retention and callback policy. Unsupported modes do not create silently ineffective subscriptions.

### 10.5.1 Consolidated delivery and guarantee matrix

**Bounded at-least-once attempts** means attempts are made only while all relevant retention, subscription lifetime/expiry, current authorization, destination eligibility, retry-count and elapsed retry-budget constraints permit. Explicitly document those bounds and what counts as an attempt/receipt per profile. No unconditional successful delivery; no exactly-once AI execution. Exhaustion, revocation or retention gap produces scoped explicit dead-letter/exhausted/terminated/gap or reconciliation record as appropriate to the wire; it is not acknowledged delivery and cannot silently move an acknowledged cursor across failed events. Explicit operator-authorized skip/recovery must be recorded and policy-compliant.

| Mode | Ordering and delivery | Ack / cursor meaning; replay |
|---|---|---|
| Memory internal | Bounded retained local append order; best effort | No durable cursor or restart guarantee; scoped read/overflow |
| Durable internal subscriber | Per-partition append order; bounded at-least-once attempts; arrival order specified | Configured committed offset on authorized consumer ack; stable dedup; scoped replay per §10.3 |
| Durable query and official stateless poll | Pages in specified partition order; no push guarantee | Client-owned cursor returned with page, not server-stored delivery ack or application effect; explicit retention/epoch/filter/owner rules |
| Official push/stream | Active stream delivery; replay/buffer only if qualified; not required for first event profile | Connection receipt is not downstream effect or persistent subscriber offset; scope/stream death and replay per §10.4 |
| Application/official webhook | Bounded at-least-once attempts when qualified; reordered/duplicate arrivals possible | Successful HTTP receipt per pinned contract, separate from consumer execution; cursor/attempt state per actual lifecycle; exhaustion explicit |
| OpenAI Events | Pinned vendor webhook dialect; persistent subscription where authorized | Explicit callback receipt separate from host reaction; vendor refresh/resume; local query records gaps if native control absent |
| Claude Code beta | Qualified local/session mode only; no assumed persistence | Session restrictions and specified receipt/replay; no promised model reaction |
| UI / external notification | Authorized query or configured notification | Read/receipt only, not host reaction |

Common event store/query and internal publication are the only mandatory first event-capable profile (WP-06A). Each official delivery mode and vendor dialect is separately opt-in and evidence-gated. Mode-specific cursor ownership is defined in §10.4; source-of-truth and replay in §10.3. Track retained, attempted, acknowledged, exhausted/dead-lettered, truncated, revoked and host reaction observed independently; a receipt is not proof of AI execution.

### 10.6 OpenAI/Anthropic event specifics and revision risk

OpenAI documents callback verification, signed webhook delivery, persistent subscriptions, stable event identity, refresh/cursor behavior, asynchronous processing, bounded request body (256 KiB for the documented integration), and a success receipt distinct from processing. Implement these from the current vendor contract and its referenced draft/dialect, independently of official SEP-3415, including permitted response classes, retry/terminal handling, revocation and payload bounds. The endpoint must have legitimate outbound connectivity to the registered callback destinations under deployment policy. Test duplicate, expired, reordered and rejected deliveries. [S8]

Claude Code's beta has different host/session restrictions, including a supported protocol revision and opt-in local interactive conditions. Confirm the actual delivery schema and subscription lifetime from authoritative documentation and observed behavior; a session-bound subscription should not be advertised as persistent chat automation. [S11–S12]

The official Beta adapter and vendor compatibility adapters shall not assume wire field names or maturity are interchangeable or permanent. Pin a fixture/schema set or source revision for each adapter, review updates, and rerun real-host tests before widening supported revisions. If a host updates or removes beta support, the application event subsystem remains usable and no false native-support status is shown.

### 10.7 Event acceptance criteria

WP-06A: publish without connected host, retrieve after actual durable restart; prove store/retention/authorization/duplicate and per-partition guarantees in PW-EVENT-01 and PW-REPLAY-01. WP-06B/07: selected mode's cursor, renewal, disconnect, unavailable destination, retry/revocation and slow-consumer cases per PW-EVENT-MODE-01. Independently demonstrate eligible user-authorized ChatGPT and Claude Code native event workflows only on real supported host profiles; record receipt separately from model reaction. For Kimi/DSH certify native only on actual evidence or demonstrate explicit query/dashboard fallback. Disable host adapters and retain common publication/store/query. Compare actual provider effects, not acknowledgments alone.

## 11. Host adapters and distributable integrations

### 11.1 Adapter contract

Host adapter inputs: canonical manifest, protocol support, UI descriptors/assets, event capabilities, optional workflow skills, selected installation mode, versioned host profile, and operator-provided endpoint/credential references. Outputs: validated host-compatible metadata/configuration, optional documented runtime translation, a locally inspectable package, diagnostics and compatibility status.

The shared runtime remains the authoritative source of capability definitions and authorization. Generated packages may reference it rather than duplicate business logic. Packaging shall be reproducible, reject unresolved placeholders where installation requires concrete values, contain no credentials, and use deterministic artifacts where the host permits them. Export/validate/configuration guidance precede optional explicitly approved installation assistance. Host packaging binaries/companion packages do not force host-branded dependencies into the core server.

Version adapter definitions separately from application descriptors. Maintain template schemas and fixture tests for each supported destination. Generate configurations using explicit requested installation mode, never silently modify existing host settings; offer preview/diff and a documented manual installation path.

### 11.2 Target-specific work

| Destination | Required package/connection work | Capability work / limits |
|---|---|---|
| ChatGPT | Generate native plugin metadata/package as required; document custom private server connection, public HTTPS requirements, and Secure MCP Tunnel alternative for private connection | Standard MCP Apps; optional documented OpenAI bridge features; webhook event adapter; test file-related extensions and user confirmation where used |
| Codex | Generate supported plugin/manifest, MCP config and optional skills; local trusted hook package only where supported | CLI and Desktop separate; GUI and event capability certification, browser/text fallback otherwise |
| Claude Desktop / Web | Document supported local or remote connector installation, using the host's supported mechanism; package allowed components if a compatible format is available | Standard MCP Apps and supported expanded views; event feature independent of Claude Code |
| Claude Code | Generate supported MCP and plugin/skill config; choose local/stdin or remote HTTP transport as appropriate | Tools and opt-in Events beta, no assumed embedded terminal GUI |
| Kimi Work | Generate/validate Kimi plugin definition or personal plugin setup; document host allowed modes | MCP + skills, additional Kimi components only on documented surfaces; GUI and event support conditional |
| Kimi Code Desktop / CLI | Produce compatible user/project MCP configuration with explicit scope and credentials reference; respect workspace trust | stdio/HTTP, optional supported plugins/hooks; independent certification |
| DSH Desktop / Web / CLI | Generate documented Harness profile/plugin or MCP manager configuration, using official MCP client; adapt for specific profile/OS | Evaluate community Web UI plugin and native Desktop behavior independently; ordinary tool and browser/event-query paths must work without this plugin |
| Generic MCP | Provide endpoint, capabilities, sample stdio/HTTP connection config, discovery and conformance notes | Open standards only; extensions opt-in |

ChatGPT and Codex share a plugin architecture and directory [S4, S7]. Do not assume the same package manifest can be installed unmodified in every other host. Private integration is the initial distribution goal; public marketplace publishing is optional and subject to review, policies and endpoint/authentication requirements. A successful package build alone is not certification that a marketplace approves it.

### 11.3 Optional generator functions

- Inspect manifest and produce a human-readable declared capability list.
- Validate a package locally, including referenced files and schema, and report unsupported requested features.
- Export host-native config/package without installing it.
- Generate documentation of setup and supported fallback mode.
- Check endpoint readiness with a reference client and list actual negotiated features.
- Provide a diagnostic report of capability/version mismatches.
- Package app-specific skills and prompts without copying unauthorized source files or secrets.
- Support opt-in installation assistance only when host mechanisms permit it and the operator explicitly requests it.

A host adapter may be implemented partly in a host's native extension language where required. Keep its API boundary narrow, reviewed, and optional. A new host should usually require only a protocol capability test and packaging/profile template, not core changes.

### 11.4 Minimum developer journey and distribution gate

Use J-A/J-B (§1.5) quickstarts scoped to the released route: typed Rust tools or a validated existing CLI/HTTP mapping, selected host setup, authorized and denied calls, diagnostics, disable/uninstall/rollback and second host when available. Specify human trust steps and plan/host prerequisites. WP-01 needs minimal working setup only; generate packages later, never treat a build as host execution. Public packaging requires legal/license/namespace and distribution-policy review (§13.3); private development is independent.

## 12. Security, reliability, performance and operational requirements

These requirements apply to the shared product, not just public plugins. A private assistant invoking a local integration may have access to valuable source code or infrastructure.

### 12.1 Security and trust boundaries

- **Default-deny access policy with explicit LocalSingleUser read-only preset.** Define trusted provenance, effective scopes and configured tenant/project where applicable (§5.5). Authorize every tool invocation, resource fetch, UI operation, job action, subscription, replay and provider registration. IDs are not credentials.
- **Transport authentication.** Use the negotiated MCP authorization profile and documented OAuth requirements for remote hosts, TLS, token verification, resource/audience binding, expiry and appropriate credential lifecycle. Keep local stdio/loopback trust assumptions explicit. Never expose a loopback service on public interfaces by default.
- **Credential handling.** Secret values are injected by an operator-controlled credential store or references; never in plugin archives, UI assets, application schemas, tool outputs, event payloads, plaintext diagnostic logs, or inherited environments unnecessarily. Separate provider credentials from host credentials and scopes; support revocation and rotation.
- **Action-level authority.** Distinguish read-only operations, state changes and potentially consequential actions. Honor application and host confirmation requirements. A model/tool argument cannot grant permission. Provide explicit preview/dry-run where application operations support it. Fail closed if policy or authorization state is unavailable.
- **Data boundaries.** Scope data by owner/project/tenant and test isolation for tools, resources, jobs, GUI, subscriptions, caches and logs. A gateway must not expose cross-project data implicitly. Minimize model-visible data and support redaction/retention policies.
- **Web UI boundaries.** Follow the open MCP Apps isolation model and host requirements. Constrain resource origins, content security, permissions, bridge traffic and access to app-visible tools. Standalone rendering must not grant more privilege than native MCP. Treat browser and model-supplied data as untrusted; only the backend makes authoritative state/permission decisions.
- **External provider boundaries.** Use configured and authenticated providers with bounded operation contracts. Constrain filesystem and process access according to deployment policy, and restrict outbound destinations to approved providers/subscribers. Avoid ambient privilege inheritance.
- **Events.** Authenticate publishers and subscription owners, verify applicable callback delivery/security policy, prevent cross-scope subscription/replay, and enforce revocation. Event contents from external sources are data, not privileged instructions. Subscription alone does not grant authority to perform actions.
- **Host policies.** Do not bypass installation trust, permission prompts, workspace restrictions, vendor policies or account limitations. A fallback is not a way around an authorization denial.
- **Dependencies and artifacts.** Maintain dependency inventory/SBOM, license review, supply-chain checks, pinned reproducible build inputs, and review of community adapters. Release signing/integrity verification where supported. Separate build-time reviews from runtime telemetry.
- **Security verification.** Include negative authorization and isolation tests, input validation tests, protocol/FFI robustness, UI origin/permission tests, and event callback/delivery security review. Resolve critical/high-impact issues before production claims. Document residual risk and deployment assumptions.

### 12.2 Resource and concurrency budgets

The tool is intended to be used alongside large Rust projects and multiple AI agents on constrained workstations as well as persistent Linux services. Resource conservation is part of production quality.

- Feature flags keep UI, event persistence, foreign bindings and gateway facilities optional. A tools-only stdio runtime shall not start unnecessary HTTP servers, browsers or background databases.
- Define explicit maximum request/response sizes, concurrent tool calls, provider slots, jobs, subscriptions, queued events, resource reads, and per-tenant limits.
- Bound buffers, queues, in-flight work, process lifetime and retries; prefer backpressure or clear resource-limit errors to unbounded growth.
- Separate CPU-bound or blocking application calls from async protocol dispatch. Configurable execution limits and cancellation protect unrelated providers.
- Expose memory, worker/queue saturation, event backlog and storage pressure metrics. Use a configured pressure policy to stop accepting new noncritical work, reduce concurrency or reject work predictably.
- Development-host guardrails belong in the operator/development runbook (Appendix B), not portable SDK acceptance guarantees. Expose configured pressure controls with actual measurements where available.
- Support graceful resource cleanup, shutdown, crash/restart reconciliation, temporary file expiry, and bounded cache maintenance.

### 12.3 Benchmark methodology and acceptance budgets

Benchmark before selecting optimization targets, starting at WP-00/WP-01 rather than final release. Numeric budgets must be justified by representative workloads and approved as explicit engineering requirements; do not fabricate production throughput or latency guarantees in this roadmap. Set provisional internal constraints from a measured direct-SDK and minimal native/stdio baseline (startup, idle RSS/binary size/compile cost, p95/p99 dispatch, bounded concurrency and fairness); use them to evaluate architecture choices. Before each advertised preview, record the workload, hardware, sampling/repetition and statistical comparison method, baseline and numeric regression threshold with a named approver. An approved measured budget is an engineering requirement for that profile, not a universal marketing guarantee. Appendix B provides reproducible workload and evidence shape.

Measure and retain reproducible results for:

| Workload | Required measurements |
|---|---|
| Idle minimal stdio server | Startup duration, RSS/heap, threads, open descriptors, binary/dependency footprint |
| Native small tool | End-to-end and dispatch-only p50/p95/p99 latency, throughput, allocations |
| HTTP/sidecar/FFI call | Serialization and transport overhead compared with a direct provider call |
| Multiple projects and agents | Fairness, throughput, queue depth, tail latency, memory growth; include representative 8–15 concurrent consumers and mixed calls |
| Large resource/GUI data | Transfer volume, time to first useful view, memory/CPU, truncation/backpressure correctness |
| Durable event publication and fan-out | Append latency, backlog, delivery lag, retries, storage growth, recovery behavior |
| Long-running jobs | Responsiveness of other calls, cancellation and status overhead, workload isolation |
| Reconnect/churn/soak | Stability across repeated sessions, view lifecycle, provider restarts and subscription renewals; memory/descriptor/task leaks |

Use controlled test data and hardware/OS configuration recorded with results. Benchmark feature combinations independently. Establish numeric regression tolerances from an accepted baseline, automate comparison in CI or nightly runs, and investigate unexplained regressions before release. At saturation, the system must meet correctness and isolation requirements even when latency exceeds its target.

### 12.4 Operational observability and administration

Provide structured, redacted logs and optional metrics/traces. Minimum dimensions: capability/provider, protocol revision, transport, result class, latency, request correlation, job transitions, queue depth, event lag, delivery state, auth failures, and resource pressure. Avoid high-cardinality and sensitive identifiers in metrics when not needed. Keep user-specific audit records separately governed.

Expose health/readiness and operator diagnostics for provider status, active feature set, supported revisions, negotiated capabilities, catalog version, job backlog and event storage/delivery health. Administrative operations must be separately authenticated and not offered to an arbitrary AI client. No telemetry to external services by default; optional telemetry is explicit and privacy documented.

Document deployments, backup/restore for durable state, data retention and deletion, upgrades, migrations, failure recovery, credential rotation and safe disablement. Crash recovery and backup restoration must be tested with actual persisted state, not just described.

---

### 12.5 Threat model and continuous assurance

Threat-model assets: application capabilities and effect authority, project/tenant and user data, artifacts, credentials and signing secrets, event history/subscription grants, job/continuation state, manifest/host configuration, provider identity, package integrity and administrative operations. Actors include a legitimate but untrusted model/GUI input source, unauthorized local/network callers, malicious or compromised resource/provider/UI/host plugin, stale worker, overly broad operator grant, cross-tenant user, compromised host session, and slow or malfunctioning consumer. The SDK cannot ensure every host's behavior; it enforces its own boundaries and documents platform residual risk.

Data crossing protocol, foreign callbacks, subprocess/provider, browser, event source, subscriber and administrative boundaries remains untrusted until validated and explicitly authorized. Model-visible text, instructions, skill/resource payloads and event data cannot grant authority or change policy. The backend decides and audits. Treat host plugins/hooks as installed software outside the backend trust boundary; review provenance and trust, never treat mere package presence as trusted authority.

| Threat / failure class | Control requirement | Verification |
|---|---|---|
| Indirect prompt injection or instructions in tool results/resources/skills/event/UI data | Mark as data, enforce explicit capability and effect policy; never let content grant extra scope | E2E-33, shared authority suite |
| Confused deputy across chat/UI/browser/sidecar/service routes | Server-constructed principal and scoped delegation; equivalent denial; separate transport and effective user | E2E-12, 19, 30 |
| Remote token/issuer/audience confusion; loopback origin/DNS rebinding and CSRF | Pinned auth profile, validate authority and trust boundaries, explicit local exposure and origin/session policies; secure browser controls | E2E-25, 30, 34 |
| Unauthorized cross-project handles, resource paths, caches or event subjects | Scope ownership and capability version independently of guessed IDs; authorized access each time, privacy-safe cache metadata | E2E-04, 13, 21, 22, 23, 35 |
| Callback destination/network abuse | Approved destination policy and bounded outbound client; validate vendor callback authenticity and allowed origin/destination, protect private/local infrastructure; enforce redirect/network/TLS policy according to pinned adapter and deployment controls | E2E-36 |
| Event replay, duplicate effect, notification cycles | Stable IDs, scoped cursors, idempotent/transactional consumer, reauthorization and bounded causation/rate/work guards | E2E-20, 23, 24, 37 |
| Malicious provider descriptors/manifest or compromised executable | Explicit configured operator registration authority and namespace, declared operations, validated manifests, limited execution environment, platform isolation as required, quarantine/withdraw | E2E-26, 30, 38 |
| UI bridge origin/permission confusion or malicious asset | Isolated renderer, audited allowed bridge/tool capabilities, authenticated backend and no privileged direct path | E2E-19, 25, 39 |
| Secret exposure via logs/errors/URL/skills/artifacts/environments/packages | Minimize and redact, credential references, scoped browser auth/handoff and controlled storage/retention | E2E-17, 34, 40 |
| Host plugin/hook supply chain; stale or compromised dependencies | Integrity/provenance, license and trust review, optional packaging, maintain/withdraw community adapters | E2E-17, release evidence |
| Stale worker/provider completing job or publishing event after replacement/revocation | Version/generation fencing, authoritative job record, recheck current admission/authorization | E2E-13, 22, 41 |
| Resource exhaustion via large inputs, slow consumer, runaway work, disk failure | Bounds, admission/backpressure, per-identity isolation, queue/rate budgets, storage degradation and diagnostics | E2E-14, 15, 18, 29, 37 |
| FFI lifetime, callback or process shutdown fault | Explicit memory/ownership/thread rules, bounded foreign workers, lifecycle isolation and qualification | E2E-26, 31, 42 |

For webhooks, local browser/HTTP and remote providers, security design must validate and constrain outbound/endpoint and origin policy under the actual deployment and specification; network location and untrusted supplied destination are not authorization. Limit callbacks to explicitly allowed legitimate destinations, use appropriate secure transport, verification, address/redirect policy and bounded attempts; deny destination classes not authorized for that deployment, including protected local/metadata/private resources by default. Review the official and vendor requirements and confirm through controlled isolated regression fixtures (no testing against third-party infrastructure). This is a security requirement and test boundary, not a promise of portable network isolation.

Each work package owns its applicable threat-model changes, negative tests and residual risks at its own exit gate. WP-00 establishes a minimal local threat sketch, authority and negative-test plan; every consuming package expands its applicable boundaries; final assurance reviews feature-specific evidence rather than introducing all security at WP-12. Blocking defects are fixed before claimed release. Where stronger isolation depends on deployer's OS controls, document prerequisites and verify them on certified profiles; never say a subprocess wrapper alone is a sandbox.

## 13. Repository, packaging and public interfaces

### 13.1 Cargo workspace with one public consumer facade

Commit to a Cargo workspace from the beginning with **one public application-facing crate** `portweave`. It re-exports a documented stable facade once API qualification is achieved. A workspace lets real compilation/dependency boundaries isolate protocol, storage, FFI binary forms and optional UI/packaging. It does not require every listed private package or folder to be scaffolded initially. Introduce a private crate when working functionality or enforced dependency/build evidence warrants it. Initial logical boundaries are core (canonical contracts/policy), runtime, MCP adapter and facade; physical packages can initially be fewer if separation is enforced, rather than four empty crates. Split when working code or dependency evidence justifies it; CLI and FFI need their own executable/static/shared library packaging only when implemented. No host-specific protocol/plugin definitions leak into provider-domain code.

```text
portweave/
├── Cargo.toml                      # workspace and shared dependency policy
├── crates/
│   ├── portweave/                  # single supported consumer facade
│   ├── portweave-core/             # typed IDs, descriptors, schemas, outcomes, policy traits
│   ├── portweave-runtime/          # registry, authority, dispatch, resources/prompts
│   ├── portweave-mcp/              # revision projections, rmcp and transports
│   ├── portweave-cli/              # standalone executable/sidecar/diagnostics
│   ├── portweave-providers/        # static process/HTTP and qualified remote provider contracts
│   ├── portweave-apps/             # standard UI metadata/resources; growth only when needed
│   ├── portweave-jobs/             # canonical asynchronous operations
│   ├── portweave-events/           # independent event semantics and adapter interfaces
│   ├── portweave-events-sqlite/    # qualified optional backend, isolated dependencies
│   ├── portweave-ffi/              # optional cdylib/staticlib and C ABI
│   └── portweave-packaging/        # optional generator binary/library internals
├── schemas/
│   ├── application/
│   ├── provider/
│   ├── config/
│   ├── certification/
│   └── release/
├── bindings/                       # thin wrappers/headers, created on proof of use
├── frontend/                       # optional portable bridge and browser fallback
├── hosts/                          # OpenAI, Anthropic, Moonshot, DeepSeek, generic
├── examples/                       # real vertical slices and independent fixtures
├── tests/
│   ├── contracts/
│   ├── protocol/
│   ├── interoperability/
│   ├── security/
│   └── recovery/
├── benches/
├── docs/
└── README.md
```

Dependency direction: core shall not depend on transport implementations, databases, host packages, browser, FFI or async executor implementation types. Runtime uses core and abstract providers/stores; protocol and other adapters invoke runtime through its API; facade composes selected packages. GUI/events/jobs and provider extensions depend on necessary common contracts, not on all host adapters. Browser renderer and packaging are companion components; FFI binary forms isolated from pure Rust consumers. Use an enforced dependency DAG, inspect Cargo feature and dependency graphs and measure compile footprint. Internal crates may need publishing as implementation dependencies for a public facade distribution, but they are not independently promised user-facing API products. Avoid empty abstractions and unneeded duplicate runtimes: split only meaningful domains and preserve the one supported consumer API.

### 13.2 Feature, packaging and build policy

Cargo feature resolution is additive and may unify dependency features; mutually exclusive host products are not a sound feature-flag design. Use the current appropriate resolver for the chosen supported Rust toolchain, align internal defaults, and measure dependency graph. A minimized supported default profile shall be selected in WP-00/WP-01: basic tools/canonical runtime and selected local stdio path, no hidden HTTP listener, persistent DB, browser, FFI or vendor packaging dependency. Retain configurability for embedded transport-free use if useful. Exact names are implementation choices.

| Feature/profile | Responsibility |
|---|---|
| Minimal/core | Canonical model, registry, tools, validation, execution, standard errors |
| stdio / http | Optional transport selection; remote profile must include applicable authorization/TLS integration |
| resources, prompts | Selected additional core protocol capabilities |
| apps / browser-view | Standard metadata/resources; independently secured renderer when enabled |
| events / events-store-sqlite | Common event model with separately qualified durable storage |
| mcp-events-official | Independently qualified official Beta mode subset, optional |
| mcp-events-openai / mcp-events-anthropic (illustrative) | Individually selected vendor-specific dialect adapters, separate from official and common store |
| jobs / mcp-tasks | Native asynchronous job runtime and optional protocol projection |
| sidecar / provider-http / ffi | Independent external integration routes; FFI builds separate binary package |
| gateway | Optional tools-only aggregation; event fan-in enabled separately |
| skills-over-mcp | Independently qualified protocol extension |
| host-openai / host-anthropic / host-kimi / host-dsh | Runtime-only documented compatibility shims where genuinely necessary; package generators stay in companion tooling |
| observability / testkit | Optional instrumentation and controlled fixtures |

Each optional module fails explicitly at registration/configuration if unavailable; toggling features must not change existing capability authorization, result or domain-effect semantics. Multiple host adapters can coexist. Document allocator, TLS, async-runtime and platform choices when applicable. Add a CI matrix for no-default-features, minimal stdio tools, remote HTTP/security, resources/prompts, sidecar/provider, Apps, standalone browser, jobs, durable events, each advertised wire extension and host adapter, FFI linkage, gateway, and all **supported** features together. Pairwise/risk-based combinations cover interactions; do not require combinatorial exhaustive feature combinations or claim unsupported configurations. Test behavior and no-feature fallback, not only build success. Track dependency footprint, compile time, startup and idle memory per profile.

### 13.3 Versioning

Version independently:

1. Public Rust API (semver).
2. Stable C ABI version and wrapper package compatibility.
3. Application manifest and provider service contract versions.
4. Supported MCP protocol revisions and projection fixtures.
5. Extension versions (standard MCP Apps, official Beta Events and vendor dialects, Tasks, optional Skills over MCP).
6. Host package templates and adapter certifications.
7. Application-defined capability and payload schemas.
8. Persistent state schema/migration versions.
9. UI artifact/resource version.

Publish clear compatibility and migration notes, including breaking versus additive schema changes. Old handlers/resources/jobs/events need a defined lifecycle when a provider upgrades; never reassign stored identifiers across incompatible operations. Migrations shall be explicit, tested and recoverable according to the storage contract.

Distinguish *current promised stable versions* from experimental/internal implementations. Early Rust/ABI/provider previews may evolve with versioned migration notes; do not label them stable before credible compatibility evidence. An experimental extension can change under its documented opt-in policy; stable domain API must not be changed merely because a wire dialect evolves. For each released contract (Rust API, ABI, manifest/provider, schema, persistence and host profiles) state supported versions/readability window, deprecation/re-certification triggers, tested upgrade/rollback or explicit incompatible migration, and ownership. Version qualification is not the same as releasing every component under one semver. Candidate licensing: review MIT OR Apache-2.0 and upstream/companion compatibility; selected project name is PORTWEAVE, package namespace and legal clearance remain unverified. These are public distribution gates, not private-development blockers.

**PW-VERSION-01 — compatibility decisions:** a logical capability ID is not a schema version, provider generation, host alias, wire revision, UI content digest, storage epoch or public API semver. Keep these axes separately versioned and pinned on admission; demonstrate compatibility, never infer from additive syntax alone.

| Change | Version/alias rule | Cache and old handle behavior / fixture |
|---|---|---|
| Add optional input field | Preserve capability version only if absence/default and old validated requests unchanged and old projection accepts it; otherwise new version | Invalidate schema/catalog cache; old request golden fixture still succeeds |
| Add required input or tighten bound | New capability/schema version; no silently rebound old alias | Invalidate descriptor; pinned old continuation resolves to retained contract or explicit refusal |
| Widen enum | New version if consumers, output decoders or host schemas reject unknown values; preserve only with tested compatibility | Retest old validator and projected schema; no silent value substitution |
| Add output field, alter output shape/default or domain meaning | Optional field only compatible for permissive tested clients; otherwise version bump; changed semantics always new version | Golden old decoder/contract and effects; old resource handles remain pinned or explicit invalidation |
| Change host-facing tool alias | Logical ID unchanged; explicit old alias only for same compatible contract/version, else remove without reuse | Catalog/visibility epoch changes; stale calls cannot execute distinct tool |
| Update UI asset digest | New immutable UI resource/content version; data contract may remain if proven | New cache key, prior allowed digest retained or explicit expiry; boot old/new fixture |
| Replace provider generation | Fence prior dispatch/worker generation; same logical version only after semantic equivalence proof | Reauthorize; old jobs/continuations resolve original generation or verified compatible recovery/refusal |
| Resume old continuation | Require bound version/fingerprint/effective authority; no automatic reinterpretation | CV0/continuation fixture and expiry/revocation test; explicit reconcile-first if old unavailable |
| Replay old event / restore store | Retained event schema version, explicit migration or compatible reader; epoch/filter bindings | Cursor valid only under tested migration; explicit incompatible/gap; unchanged old occurrence identity |

Public API/manifest/ABI/wire changes follow their own compatibility promises above; only claim lossless subset with golden old-version tests. Record capability/alias/cache/handle migration in release manifest.

### 13.4 Target platforms and initial distribution

Target macOS arm64 (user's primary workstation), Linux x86_64/arm64 (development and cloud hosting), and Windows x86_64 for desktop consumers. Actual claims require build and runtime testing. WASM is a supported option for the graphical frontend, not a claim that the full native server and sidecar run in a browser.

Evaluate dependency behavior, native linkages, OS process lifecycle, file paths/permissions, runtime scheduling and packaging on each platform. Publish a stable crate, platform-appropriate runtime binaries, headers, selected wrappers and optional host packages with installation examples. Establish licensing and trademark/namespace availability before public release; keep private development independent of marketplace approval.

---

## 14. Dependency-driven implementation plan

**Planning rule:** no calendar dates, delivery durations, effort estimates or universal all-feature completion date. Work packages are independently qualified, capability-scoped vertical deliverables. Preserve v1.0 WP numbers as domain families; suffixes (e.g. WP-03A) identify separately closable deliverables. Optional modules are real target capabilities but cannot be required to close an unrelated base package. A release draws only the dependency closure of its advertised profile. Parallel work is possible once interfaces are proven. Every package has a responsible implementation/review owner recorded in the task tree, actionable artifacts, and an evidence gate; use the smallest useful working implementation, not empty architecture paperwork. The owner names are assigned by the project, not fabricated here.

### WP-00 — Feasibility, contract and product evidence

**Hard prerequisites:** agreed vision. **Deliver only the minimum to authorize the skeleton (Decision A):**

- One disposable upstream fit/reachability probe (PW-WIRE-01); select first observed host/transport/revision/auth tuple, pin rmcp/spec and compatible schema-generator/validator versions, record reproduced gaps and rejected tuples. No mandatory other revision, Apps, provider, Tasks or Events probes.
- Small compilable Cargo workspace with one public facade and meaningful logical core/runtime/protocol separation. No empty future crates; minimal feature/default selection.
- Minimal Contract v0 types/fixtures for the first native read and controlled idempotent write (§6); local authority preset, threat sketch and negative-test plan. Fresh-call typed missing-input only; no persisted continuation or remote identity stack.
- Fair direct-rmcp/J-A comparison protocol and named performance/evidence owner; draft plain record templates with one intentionally unverified example (Appendix A).
- Three short decision records ADR-01, ADR-03 (v0 subset), ADR-04; capture other decisions only when consumed. No full schema validators, matrix generator, cross-product certification, all ADRs, all test catalog or measured second-host proof prerequisites. Check package namespace early if convenient, but actual availability/legal/license resolution is a public-distribution gate.

**Gate:** reproducible selected-profile feasibility, meaningful compiling types, explicit local trust/risks, test and measurement plan, simple records. Authorize experiment, narrow tuple or stop infeasible experiment; do NOT decide product differentiation before working evidence. Other feasibility probes, detailed contracts and schemas are owned by consuming packages. A candidate tuple is local stdio using newer revision if an available host actually supports it; no claimed selected host/build before probe.

### WP-01 — Native local tools walking skeleton

**Hard prerequisites:** WP-00. **Deliver:** selected observed wire/transport tuple, versioned typed native report.read and controlled idempotent report.annotate on synthetic data, immutable discovery/authority (§5.5, §6.4), basic schemas, CV0 error/effect semantics, fresh-call required-input result, bounded execution/cancellation and redacted diagnostics. Independent reference client and one real host; actual configuration instructions, no generator. No durable continuation/database, additional wire/version, UI, jobs, events, sidecar, ABI or gateway requirements.

**Skeleton acceptance checklist (only common prerequisite for optional implementation capacity; no optional certifications needed):**

- [ ] Selected host/profile executes discovery and calls; actual revision/transport separately recorded with independent client fixtures, exact source/build and selected subset.
- [ ] Native read and controlled write from CV0 fixtures pass; schema rejection, policy denial, consent/missing-input distinct, unauthorized/stale discovery safe; authoritative effect count and uncertainty verified.
- [ ] Bounded execution/cancel/deadline and redacted diagnostics; local preset is simple, read-only by default and write explicitly gated, no invented remote claims.
- [ ] Independent developer follows J-A quickstart without author coaching; direct-rmcp baseline matched and artifacts/results retained; record startup/idle/dispatch baseline.
- [ ] Actual minimal records filled, limitations/reproduction evidence recorded; Decision B1 evaluates benefit and simplifies/narrows if needed. No invented second-host result; second host proof belongs to later qualified route.

**Gate:** these applicable checks pass and profile evidence is recorded. WP-12 qualifies public claims separately; sidecar and other optional branches can begin upon meaningful skeleton closure. Protect the narrow skeleton from unrelated implementation work. Once available, drive further abstraction decisions by actual J-B/second-host results, not review agreement.

### WP-02A — Core resources, prompts and runtime hardening

**Hard prerequisite:** WP-01. Independently selected subprofiles, not an all-or-nothing gate:

| Subprofile | Deliver / qualification |
|---|---|
| WP-02A-R (Resources) | Authorized resource read/link/limits, private cache, stale version/handle tests, UI resource MIME/serving if selected; independent client fixtures |
| WP-02A-T (Resource Templates) | Pattern/parameter validation, authorized resolution and bounded enumeration; requires applicable resource access |
| WP-02A-P (Prompts) | Parameterized prompt discovery/retrieval, injection-as-data boundaries, distinct optional completions only if justified |
| WP-02A-C (Continuations) | Full PW-CONT-01 only if selected; cross-route auth, version/expiry/concurrency and pinned native elicitation/MRTR as qualified |
| WP-02A-H (Runtime hardening) | Additional concurrency/cache/projection/lifecycle tests where required; baseline security remains WP-01 |

**Gate:** selected subset independently closes with wire/authorization and parity evidence. WP-04A requires only WP-02A-R UI serving subset (plus view foundation and applicable wire), not T/P/C. State unsupported capabilities explicitly.

### WP-02B — Additional revision and transport profiles

**Hard prerequisites:** WP-01. **Deliver:** qualify target 2025-11-25 and 2026-07-28 projections one at a time (first supported by WP-01); select stdio and Streamable HTTP profiles independently, real host transport auth, revision-specific metadata/results/cache/notifications. Add older legacy transport/revision only on evidenced need. Shared app API unchanged. Remote HTTP qualification includes authorization, reachability and origin/TLS controls.

**Gate:** independent fixtures/protocol client per advertised revision and transport; app semantics and authority parity; version mismatch and private cache cases; actual host evidence only for claimed profiles. WP-02A is additional prerequisite for claiming its extra capabilities on additional wire/transport profile, not for core tool-only HTTP.

### WP-03A — Declarative sidecar and non-Rust reference

**Hard prerequisites:** WP-01. **Deliver:** standalone CLI, strict static manifest and provider abstraction, one approved CLI and one configured HTTP API with bounded typed invocation, output modes and lifecycle (Section 7.3), one independent non-Rust reference using the sidecar (Python or existing CLI), quickstart, canonical validation/permission/errors/cancel. No generalized provider RPC publication/leases, stable FFI or events needed. Qualify fixed structured CLI and configured HTTP separately if useful; PW-SIDECAR-01 trust class must be declared; CV0 cases native vs CLI/HTTP measure effect not only result. Both remain targets.

**Gate:** independent developer connects unmodified structured CLI and HTTP example through same runtime; Rust/native, sidecar and non-Rust route share domain outcomes and authority; malformed manifest, denied operation and provider cancellation/uncertainty covered. Compare onboarding and reuse with direct SDK; Decision B2 after J-B and available second-host proof assesses retained/narrow/scale decision (§1.5). This closes invocation only; subsequent non-Rust event integration is WP-06B.

### WP-03B — Versioned remote/provider-process contract

**Hard prerequisites:** WP-03A. **Deliver:** justified narrow authenticated service/provider-process protocol for a concrete remote need: fixed/configured identity, request/response, authority delegation, result/error/resource, cancellation, health/readiness and independent worker limits. Optional dynamic registration/lease is separate subcapability; no arbitrary endpoints or code loading. Remote exposure requires applicable WP-02B HTTP profile if serving remote MCP, distinct from internal provider link.

**Gate:** actual independent non-Rust provider communicates through declared contract; authorization and lifecycle parity, revocation/restart, provider failure isolation, schema/version and uncertainty handling proven. Document default/static versus dynamic registration support. Events not required.

### WP-03C — Experimental foreign ABI, then qualified stable ABI and wrappers

**Hard prerequisites:** WP-03A and proven native/provider API semantics; WP-03B only if that specific binding needs the remote protocol. **Deliver:** ABI ADR and separate FFI crate with experimental minimal opaque-handle/owned result contract and bounded foreign worker model; C/C++ and Python/language demonstrations. Optional job/event methods require independently qualified WP-05A/WP-06A/B. Add additional managed wrappers when actual use case justifies them.

**Gate C-preview:** lifecycle/callback/concurrency/invalid-handle/error and shutdown tests in reference consumers; mark ABI experimental. **Gate C-stable:** named embedding use case and product owner/binding maintainer decision (§7.2), binary upgrade compatibility, platform/compiler/link qualification and independent C/C++/Python reference tests. Each advertised wrapper independently qualified; no foreign stable ABI claim from conceptual header alone.

### WP-04F — Shared portable view/data contract (small foundation)

**Hard prerequisite:** WP-01. **Deliver:** minimal view descriptor, immutable asset/data contract, typed action and permission path, windowed generated data example and structured fallback (§9.1–9.3). No standard Apps host, browser web session or completed resource/prompt/template package needed to prove canonical view/data semantics. Test contract using a reference harness, data and action/deny parity; spec/host-specific bridge and browser authentication remain branch work.

**Gate:** one original view fixture and shared authorized data/action semantics verified; no real-host rendering claim. Close only the relevant common boundary, no generalized UI framework.

### WP-04A — Standard MCP Apps

**Hard prerequisites:** WP-04F, WP-02A-R UI resource-serving subset and relevant wire/transport (WP-01 or WP-02B). **Deliver:** standard Apps metadata/resource linkage/negotiation and bridge, portable data contract, supported interaction semantics, structured fallback, generated-data dashboard/windowed artifact and accessibility. Run standard Apps reference feasibility probe in this package, not WP-00.

**Gate:** view renders and performs an authorized action in independent reference Apps client and one real supporting host; denial parity, no-UI/failure, malformed messages, state/cleanup and accessibility. Host-specific enhancement/certification independent. Neither Prompts/Templates nor browser renderer is a predecessor.

### WP-04B — Secure standalone browser renderer

**Hard prerequisites:** WP-04F, authenticated browser/web boundary and authorized asset/data access; applicable remote deployment profile when remote MCP itself is advertised, not a gratuitous dependency on WP-04A or Prompts/Templates. **Deliver:** selected genuine non-Apps journey per §9.4 (including Kimi/DSH/CLI), independent browser auth/session/access policies, legitimate links, content isolation and supported bridge, reuse shared view/data assets or equivalent renderer. No host-only conversation or bridge assumption.

**Gate:** actual non-Apps workflow reaches authorized equivalent view independently of Apps host availability; per-action denial parity, expiry/revocation, reachability, origin/session, accessibility and reduced fallback tests. Cannot bypass host restriction or claim native embed. Product/UI owner records concrete journey trigger; if not selected, browser remains open committed capability.

### WP-05A — Canonical jobs and ordinary job tools

**Hard prerequisites:** WP-01; WP-02A if job results use that resource profile. **Deliver:** exact PW-JOB-01 state/receipt and recovery machine (§8.3), bounded queues, authorized start/status/result/cancel, continuation, idempotency/reconciliation where promised, provider fencing, progress/diagnostics, volatile and durable/application-owned profiles as explicitly certified.

**Gate:** long-running job does not block unrelated tools; fault, timeout/restart, cancellation/input and uncertain-write tests demonstrate actual state consistency. No requirement for event publication.

### WP-05B — Native MCP Tasks

**Hard prerequisites:** WP-05A with qualifying durable state and actual supported protocol/extension. **Deliver:** independently pinned Tasks projection and negotiation, PW-TASK-01 status/result/input/cancel mapping, including protocol vs domain error, ordinary tool fallback.

**Gate:** independent compatible client conformance plus eligible host evidence for native host claim; no incompatible result discriminator or duplicate execution, status mapped from canonical state AND outcome/effect using §8.3.1, not naïve terminal-state mapping. If native host not available, mark reference-only or unverified and ship ordinary job profile independently.

### WP-06A — Common event store, query/replay and internal delivery

**Hard prerequisites:** WP-01 and shared canonical authority. **Deliver:** typed event registration/publication (no AI host needed), explicit memory and local single-instance durable candidate/store contract, validated envelope, authorized query/filter/cursor/replay/retention, append/delivery separation, internal stream and status/metrics, backpressure, dedup and recovery tests. Prototype SQLite under declared settings; separate storage interface and future expansion. Advanced fan-out app delivery only when justified.

**Gate:** durable receipt matches actual recovered state, reproducible restart/retention/gap/disk-full/corruption/backup restore, per-stream semantics, PW-REPLAY-01 current-authority/restricted-history replay and scoped cursor epoch tests; no slow subscriber disruption beyond bounds. Event-log release independent of jobs, provider remote integration, charts/UI and any host native Events.

### WP-06B — Cross-capability event scenarios and delivery extensions

**Hard prerequisites:** WP-06A plus corresponding source capability only. **Deliver:** non-Rust typed publication through qualified WP-03A/B/C path as appropriate; job-completion event after WP-05A; UI event dashboard after applicable WP-04A/B; configured external notification/webhook/internal stream mode; classified receipt, bounded feedback controls and diagnostics. Each scenario independently qualified, not a requirement on either base module's earlier closure.

**Gate:** per enabled source/adapter, verified event domain identity, publication/authorization/recovery parity and actual receipt; no claim of native host trigger. Optional job completion-event proof does not redefine job success.

### WP-07A — Official Beta MCP Events projection

**Hard prerequisites:** WP-06A and compatible WP-02B/01 wire profile. **Deliver:** pinned official ext-events/SEP-3415 snapshots, declared negotiated event discovery and justified mode subset (poll/push/webhook as applicable), versioned occurrence/filter/cursor semantics, adapter guarantee matrix and independent fixtures, delivery/backpressure, explicit fallback.

**Gate:** independent client test with advertised mode(s), restart/replay/revocation and receipt semantics, unsupported mode handling. Beta maturity remains explicit; vendor-specific dialects and actual host triggering are separate gates.

### WP-07B — Native ChatGPT Events adapter

**Hard prerequisites:** WP-06A and qualified relevant ChatGPT MCP connection/profile; WP-07A generic interfaces where reusable, but implementation/certification not contingent on every official mode. **Deliver:** independently pinned OpenAI draft-compatible webhook contract, approved subscription/callback/verification, refresh/expiry/cursor, bounded delivery/retries/response handling policy and user-authorized subscription workflow. Capture transport receipt separately from actual host processing/reaction.

**Gate:** independent vendor fixtures and actual eligible ChatGPT user subscription, matching/nonmatching event, renewal/unsubscribe, permission/delivery failure; record observed host reaction separately. No promise of poll/stream delivery or guaranteed AI execution. If vendor surface not available, record unverified, release other profiles without this claim.

### WP-07C — Claude Code Events beta and other native host projections

**Hard prerequisites:** WP-06A and respective supported profile; official adapter interfaces as needed. **Deliver:** actual opted-in local Claude Code beta conditions, supported protocol/delivery modes and session lifecycle, separate fixtures and tests for each other documented host feature. Nothing assumes ChatGPT wire dialect.

**Gate:** real eligible authorized environment, actual subscription/delivery/cleanup and independently recorded reaction behavior, beta limits and session coverage. Other native-host event support is qualified individually when documented, not assumed for Kimi/DSH/Claude chat or Desktop.

### WP-08A — OpenAI and Anthropic host connections and package generation

**Hard prerequisites:** WP-01 for initial local tools; relevant remote/other core transport profiles WP-02A/B for corresponding host. **Deliver:** documented and generated supported connection/config/plugin package for ChatGPT Web/Desktop and Codex CLI/Desktop, Claude Web/Desktop and Claude Code CLI, private/tunnel/HTTPS distinction, preview/diff and manual trust/install, host-packaged Skills/hooks as allowed. Start from feasible minimal connection spike; each surface and feature certification independent.

**Gate:** per advertised surface actual supported setup and tool discovery/invocation evidence, no credentials in package, refresh/install/uninstall docs, accurate scope and diagnostics. UI certification WP-08B depends on WP-04A and appropriate host; native Events WP-07B/C, Tasks WP-05B. Packages for tools do not wait for GUI/events.

### WP-08B — OpenAI/Anthropic graphical and optional host enhancements

**Hard prerequisites:** WP-04A + qualifying host connection. **Deliver:** separately certified standard Apps rendering/actions across ChatGPT and Claude supported surfaces; optional documented vendor features (fullscreen/side-by-side/PiP, modal/file/widget/context extensions as appropriate) and desktop differences. Qualify host-provided extensions feature by feature.

**Gate:** actual render/interaction, fallbacks and authorization evidence per named host/surface; no claim of support across CLI/desktop/web from one family result. Browser fallback certification WP-04B independent.

### WP-09A — Kimi and DeepSeek Harness ordinary tools and packaging

**Hard prerequisites:** WP-01 and required transport/profile. **Deliver:** Kimi Work personal plugin/export and Kimi Web supported modes, Kimi Code user/project configs and workspace trust (Desktop/CLI), DSH documented MCP client/profile or manager (Desktop/Web/CLI) with version/OS-specific installation guidance. Test Kimi delayed/dynamic loading, catalog refresh/reconnect behavior for actual model/session. Use host-supported configuration, no automatic modification of arbitrary user config.

**Gate:** real tool invocation and installation evidence per available advertised surface, operator-controlled trust, correct delayed discovery/refresh diagnostics. Other surfaces remain unverified if unavailable. No GUI or native event dependency.

### WP-09B — Kimi and DSH optional GUI/Events adapters and fallback qualification

**Hard prerequisites:** WP-09A for chosen profile; WP-04A for embedded Apps, WP-04B for standalone browser, WP-06A for event query, WP-07A/C for corresponding native event projection only when support confirmed. **Deliver:** investigate documented MCP Apps/Events and actual host extension mechanisms; review community DSH Web Apps plugin provenance/license/security/maintenance, optionally qualify adapter-assisted rendering. Native DSH Desktop is separate; Kimi and DSH native feature remains unverified until demonstrated. Qualify structured text, existing UI or browser and event-query fallback without equating it to native hosting.

**Gate:** certify each claimed GUI/event capability or fallback with actual evidence; unsupported/unavailable and residual risk visible. Never require undocumented plugin features or bypass vendor restrictions.

### WP-10A — Optional tools-only gateway

**Hard prerequisites:** WP-03B scoped static provider contract or equivalent proved configured provider path, WP-02B appropriate authenticated MCP serving, policy/limits WP-01/02A. **Deliver:** scoped multi-provider catalog, deterministic namespace mapping, project/tenant authority, leases only if required, provider readiness and failure containment, independent concurrency/rate budgets. No event dependency.

**Gate:** multiple heterogeneous providers and clients, authorization isolation, no namespace collisions, bounded saturation and provider restart/replacement without harming other projects; standalone mode remains independent.

### WP-10B — Optional gateway event fan-in and multi-instance storage

**Hard prerequisites:** WP-10A and WP-06A; delivery extensions as advertised. **Deliver:** event source identity/scope fan-in, durable subscriber isolation, measured single-node pressure/recovery; qualify server database/HA only on evidenced need and explicit storage/order semantics. Never treat global ordering as implied.

**Gate:** scoped replay, fan-out and failure/backpressure, restart/migration and saturation evidence for advertised deployment/storage. No server DB or distributed broker prerequisite for local modules.

### WP-11 — Reference applications, usability, additional ecosystem bindings and packaging

**Hard prerequisites:** chosen relevant completed capability only. **Deliver:** references independent of named private projects, the applicable completed user journeys and external feedback for each preview, generated EDA-style large data/long operation/event examples, cookbook, additional languages and host surfaces per demand, optional Skills-over-MCP projection (requires qualifying resources/protocol and pinned extension), optional public package submission only after licensing/namespace/compliance review. Each subcapability owns its tests.

**Gate:** independent developer can install/connect/diagnose/disable using released docs, standard path reuses domain handler across certified hosts; host file packaged skills and server Skills independently distinguished/qualified, actual bindings/surfaces only claimed if tested. Existing project integrations require owner cooperation.

### WP-12 — Profile-specific release qualification (repeatable gate, not all-features dependency)

**Hard prerequisites:** exactly selected profile's feature dependency closure, including required conformance/negative tests and evidence; no blanket WP-08/WP-09/WP-10 dependency. **Deliver:** capability-scoped release manifest, platform artifacts, deterministic protocol and independent route tests, actual host records where advertised, measured performance and budgets, security/dependency/license review, migration/backup/recovery where promised, documentation, residual risks and upgrade/rollback policy. Experimental components labeled with separate qualification and constraints; unverified/skipped not pass.

**Gate:** Section 16 release rules met for each advertised capability/profile; fix blocking defects without silently rescinding scope; unsupported vendor beta cannot hold unrelated release. Produce a portable, reproducible evidence bundle.

### 14.1 Hard dependency summary

The following lists minimum base prerequisites. Cross-capability tests and host certifications apply **only when that capability is advertised**; additional dependencies specified above are selected according to projection/deployment. WP-12 consumes the chosen profile's dependency closure, not every branch at once.

| Deliverable | Hard dependency closure entry | Explicitly not required |
|---|---|---|
| WP-00 | None | Product implementation |
| WP-01 | WP-00 | Extra revisions, GUI, events, FFI |
| WP-02A / WP-02B | WP-01 independently | Each other for tool-only mode |
| WP-03A | WP-01 | Events, ABI, remote provider leasing |
| WP-03B / WP-03C | WP-03A; proven applicable API contracts | Each other by default; unrelated events/jobs |
| WP-04F | WP-01 | Native Apps or browser host |
| WP-04A | WP-04F + WP-02A-R UI subset + selected wire | Browser, Prompts/Templates |
| WP-04B | WP-04F + secure web/data boundary | Native Apps certification, Prompts/Templates |
| WP-05A / WP-06A | WP-01 independently | Each other |
| WP-05B | WP-05A qualifying durability and selected wire | Host Events |
| WP-06B | WP-06A + selected source module | All other source modules |
| WP-07A | WP-06A + compatible wire | Every delivery mode or vendor |
| WP-07B / WP-07C | WP-06A + qualifying host connection/wire; shared interfaces as applicable | Each other or all official Events delivery modes |
| WP-08A / WP-09A | WP-01 + selected wire/transport profile | GUI, native Events, Tasks |
| WP-08B / WP-09B | Relevant host connection + chosen optional capability as defined above | Other hosts/modes |
| WP-10A | WP-03B or equivalent configured provider path + applicable WP-02B | WP-06A events |
| WP-10B | WP-10A + WP-06A | All other host event modes |
| WP-11 | Chosen capability only | All potential wrapper/host targets |
| WP-12 | Selected manifest capability closure | Any unadvertised profile |

```mermaid
flowchart TD
    W0["WP-00: feasibility / contracts"] --> W1["WP-01: native tool skeleton"]
    W1 --> W2A["WP-02A-R: UI resource subset"]
    W1 --> W2B["WP-02B: additional revision / transport"]
    W1 --> W3A["WP-03A: sidecar / non-Rust"]
    W3A --> W3B["WP-03B: provider service"]
    W3A --> W3C["WP-03C: ABI preview / stable gate"]
    W1 --> W4F["WP-04F: shared view/data"]
    W2A --> W4A["WP-04A: standard Apps"]
    W4F --> W4A
    W4F --> W4B["WP-04B: browser fallback"]
    W1 --> W5A["WP-05A: jobs"]
    W5A --> W5B["WP-05B: Tasks"]
    W1 --> W6A["WP-06A: event core"]
    W6A --> W6B["WP-06B: selected event integration"]
    W6A --> W7A["WP-07A: official Events"]
    W6A --> W7B["WP-07B/C: host Events"]
    W1 --> W8A["WP-08A: OpenAI / Anthropic tools"]
    W1 --> W9A["WP-09A: Kimi / DSH tools"]
    W8A --> W8B["WP-08B: selected GUI / enhancements"]
    W4A --> W8B
    W9A --> W9B["WP-09B: selected native/fallback features"]
    W3B --> W10A["WP-10A: tools gateway"]
    W10A --> W10B["WP-10B: event fan-in"]
    W6A --> W10B
```

The diagram depicts the base DAG, not all conditional prerequisites or a release funnel. The accompanying table and explicit WP definitions are authoritative for selected wire/deployment/module dependencies. No forward exit dependencies: non-Rust event publication requires WP-06A plus appropriate WP-03 route and is closed in WP-06B; job completion-event link requires WP-05A and WP-06A and is closed there too. WP-11 and WP-12 apply separately to a selected profile; they are not universal sinks requiring all branches. A profile containing neither UI nor events must not depend on them.

### 14.2 Delivery profiles and evidence

Example independently releasable profiles (labels illustrative; no calendar commitments or prescriptive implementation version numbers):

1. **Native tools preview:** WP-00, WP-01 plus WP-12 claim gate. Local/native reference, one certified wire/transport and host.
2. **Portable tools / bridge preview:** WP-00/01/03A, plus selected WP-02A/B/03B as required. Rust and non-Rust in two independent apps; correct semantics/authority; cross-language parity; claim second-host portability only after zero provider-domain code changes are demonstrated. This is the first broadly useful cross-language PORTWEAVE release profile.
3. **Remote core/resources profile:** selected WP-02A/B with applicable authenticated deployment. Additional revision/transport evidence independent of preview 1.
4. **Interactive add-on:** WP-04F foundation; WP-04A with UI resource subset and one real Apps host, or WP-04B with secure web boundary and genuine non-Apps journey, independently. No jobs or events requirement.
5. **Job add-on:** WP-05A; optional native Tasks projection WP-05B separately. No common events requirement.
6. **Application events add-on:** WP-06A; selected cross-module event proofs WP-06B; host-triggered native adapters WP-07 independently labeled. Application Events may release with zero native host reactions.
7. **Host profiles and ecosystem:** WP-08/09 per target/feature; optional WP-03C ABI, WP-10 gateway and WP-11 skills/wrappers. No native GUI/events promised on non-supporting hosts.
8. **Full target:** cumulative reusable SDK product vision defined by R-01–R-14, split into core and modular qualification (§16). It does not require every vendor to implement native optional features, nor make their availability an artificial release date. Only claim full scope where included capabilities and limitations have actual evidence; retain open product targets that lack evidence.

Select explicit profile name/manifest, feature dependency closure and responsible owner. For each declare user journey, scope, intentionally absent features, evidence, and residual risks. WP-12 repeats for each advertised release and is not a universal all-features milestone.

## 15. Verification and conformance strategy

### 15.1 Test layers

| Layer | Evidence |
|---|---|
| Unit/property | Descriptor validation, ID/name mapping, state machines, filter/cursor semantics, schema/version conversions |
| Contract | Same semantics across native Rust, ABI, sidecar and remote providers; public API behavior and examples |
| Protocol | Golden messages and independently implemented clients for all claimed revisions, transport behavior, discovery, errors, extension negotiation |
| GUI | Bridge/asset validation, browser rendering, interactive flows, state restoration, no-UI behavior, authorization parity |
| Events | Durable storage and recovery, publication, subscription lifecycle, filters/replay, delivery/ack failures, revocation, host reaction evidence |
| Jobs | State/cancel/recovery, resource limits, long-running execution and native/fallback projection |
| Security | Permission/isolation, invalid input, transport origin/auth, UI boundaries, event revocation, provider containment, redaction |
| Integration | Real host installation and user flow, same application through multiple clients, feature-specific compatibility |
| Operational | Restart, disk/network interruption, provider/API failure, package/config errors, migrations and rollback |
| Performance | Recorded baselines, load, saturation, memory use, cross-feature regressions and soak |
| Distribution | Build/run and installer/package validation on claimed environments, artifact integrity, documented reproduction |

Use upstream spec/schema fixtures where permitted and MCP Inspector as a complementary inspection tool [S20]. A Rust server tested only with a Rust client can share the same bug; use independent implementations/reference tools. Real host evaluation includes representative direct and indirect prompts, malicious/untrusted data resilience at a defensive level, edge cases, unsupported commands and appropriate user-confirmation behavior. Do not give tests broad production permissions or real secrets.

### 15.2 Core end-to-end test scenarios

| ID | Scenario | Expected evidence |
|---|---|---|
| E2E-01 | Register native typed tool; connect via stdio | Discovery, call, schema validation and correctly mapped results |
| E2E-02 | Connect through authenticated Streamable HTTP on supported revisions | Independent client interoperability, denied invalid access, version mismatch behavior |
| E2E-03 | Same operation via every advertised route in the selected profile (native, sidecar, HTTP/provider, ABI/language binding as applicable) | Equivalent validated outcome, effect/retry and authority; no unavailable route required; independent fixture/effect oracle |
| E2E-04 | Two applications sharing a gateway | Namespace isolation, fair bounded execution, provider failure containment |
| E2E-05 | Resource-backed interactive dashboard | Native MCP Apps rendering and authorized view-to-tool call on a real supporting host |
| E2E-06 | Host without GUI capability | Meaningful structured output and, when allowed, secure external browser view |
| E2E-07 | Start lengthy job and inspect/cancel appropriately | No blocking of unrelated calls, real state transition, explicit result/failure |
| E2E-08 | Durable application event storage and replay through restart | Stable event ID/cursor, no unauthorized subjects, accurate receipt status |
| E2E-09 | User-approved ChatGPT native event subscription | Actual subscription, selected event delivery, observed user-authorized reaction, unsubscribe |
| E2E-10 | Eligible Claude Code beta subscription | Version/account/session conditions, actual delivery and cleanup evidence |
| E2E-11 | Kimi and DSH integrations | Verified tool call per surface; GUI/events explicitly native, adapter-assisted, fallback-only or unverified |
| E2E-12 | Authorization denied from conversation, GUI and alternative provider route | Consistent denial and no side effects |
| E2E-13 | Provider update while a job and event subscription exist | Old handle/version semantics preserved or documented migration/refusal |
| E2E-14 | Slow and disconnected consumer during event load | Bounded backlog, retry/replay/gap behavior, no disruption of unrelated consumers |
| E2E-15 | Invalid/malformed oversized inputs across public boundaries | Predictable bounded errors and service stability |
| E2E-16 | Upgrade persisted schema and restore backup | Tested migration/rollback or explicit incompatibility path |
| E2E-17 | Host package generation and installation/config refresh | Reproducible package, no secrets, correct advertised metadata |
| E2E-18 | Full workload under constrained and provisioned environments | Recorded resource/latency metrics, no unbounded growth, correctness at limits |

Tests requiring an eligible proprietary host may require manual setup with a legitimate test account. Store sanitized evidence and label tests skipped due to availability rather than marking them passed. Mock hosts prove a protocol contract only; real-host behavior must be independently demonstrated.

### 15.2.1 Additional review-driven verification scenarios

Retain E2E-01–18 as product target scenarios. They are required **for the applicable advertised profile**, not all prerequisites to the first local tool runtime. Add the following independent/cross-capability tests and explicitly register profile/requirements, expected results and evidence.

| ID | Scenario (controlled fixture / eligible test environment) | Expected result |
|---|---|---|
| E2E-19 | Equivalent scoped operation from conversation, Apps, separately authenticated browser and direct sidecar/provider path | Verified equivalent effective authority; consistent allowed/denied side effects; no bypass |
| E2E-20 | Loss of response after possible provider commit; same/different requests reuse idempotency key | Indeterminate and authorized reconciliation or same committed outcome; conflicting key refused, no unsafe duplicate effect |
| E2E-21 | Catalog/resources cached and retrieved across distinct tenant scopes | No unauthorized metadata/data leakage; revision-correct cache scope and TTL |
| E2E-22 | Provider/capability updates while handles, views, jobs and continuation refs active | Pinned version resolves or explicit refusal/reconciliation; no incompatible rebind |
| E2E-23 | Event replay, subscription renewal and resource access after current scope revocation or filter change | Denied replay/delivery and linked artifact access; explicit appropriate cursor scope/gap |
| E2E-24 | Retention boundary, duplicate/reordered delivery, cursor recovery | Stable IDs, explicit truncation/recovery, declared ordering and receipt meaning |
| E2E-25 | Controlled browser origin/session/CSRF/bridge permission negative cases | No unauthorized action; explicit login/expiry/revoke and data controls |
| E2E-26 | Malformed/oversized subprocess/FFI payload; outstanding callback shutdown | Predictable bounded error and safe lifecycle per claimed route, no hidden worker saturation |
| E2E-27 | Skills listed/retrieved without approved host activation, malformed skill resource digest or scope | No automatic execution or additional privilege; correct retrieval/auth failure |
| E2E-28 | Kimi Code delayed/initial-loading variants, runtime catalog change, stale call, reconnect | Document actual scope/model behavior, no false dynamic refresh promise |
| E2E-29 | Disk-full, partial write/corrupt store and deterministic crash around job/event commit/ack | Receipts match durable state or explicit indeterminate/degraded; fresh-process recovery/backup tested |
| E2E-30 | Provider/principal/tenant confusion with remote or gateway requests and token audience mismatch | Authenticated identities scoped independently; denied unauthorized publication/invocation |
| E2E-31 | Embedded runtime with existing async executor; repeated construct/drain/stop | No unrequested nested runtime, task leak or unbounded shutdown |
| E2E-32 | Compare direct upstream SDK and PORTWEAVE native/non-Rust user journeys | Measured developer burden, footprint, correctness and zero provider-domain changes for tested second-host standard operation |
| E2E-33 | Untrusted instructions in generated resources, skills, events, UI or provider result | Data cannot elevate scope or bypass consent; expected bounded result |
| E2E-34 | Credential/authorization/session expiry, local origin/loopback policy, browser link/session handoff negative cases | Protected resources remain inaccessible outside valid grant; no host credential leakage |
| E2E-35 | Cross-project artifact/handle and path-reference substitution; concurrent deletion/expiry | No leakage; proper identity/range/version/expiry validation |
| E2E-36 | Controlled callback authenticity/destination policy and network resolution/redirect failure cases | No unauthorized outbound delivery; bounded failure and diagnostic, approved legitimate destination preserved |
| E2E-37 | Repeated-trigger loop, slow subscriber and configured admission/fan-out limits | Bounded suppression/reconciliation and metrics; no runaway work or unobserved data loss |
| E2E-38 | Invalid sidecar manifest, unapproved capabilities/provider changes, bad output/process shutdown | Reject malformed/unauthorized registration, bounded cleanup and domain-effect uncertainty |
| E2E-39 | App view disposal/state reload/out-of-order messages and accessibility checks | Safe in-flight result handling and no stale privileged actions; keyboard/focus/reflow/error behavior |
| E2E-40 | Construction/export of manifests, logs, artifacts and browser paths containing synthetic sensitive values | Redacted, credential-free generated artifacts and model-visible errors |
| E2E-41 | Stale worker/provider generation reports result, continuation replay with changed principal/expired grant | Fencing/authorization stops stale action; no conflicting terminal outcome |
| E2E-42 | Foreign worker concurrency, reentrant callback restriction, language thread affinity and supported binary version upgrade | No deadlock/use-after-release; documented ABI compatibility or explicit version refusal |
| E2E-43 | MRTR/elicitation continuation success, duplicate/expired/unauthorized continuation and unsupported host | Typed continuation and safe retry; validated fresh grant; no duplicate or unauthorized effects |
| E2E-44 | Revision/extension metadata and lossy schema mapping, unknown required discriminator | Independent fixtures validate exact wire shape; refuse or labeled reduction; same semantic policy |
| E2E-45 | Official Events supported mode(s) vs vendor webhook/other compatible dialect | No wire conflation; advertise only actual modes and report receipt/host reaction distinctly |
| E2E-46 | Minimal and representative combined Cargo/runtime feature configurations | Build and behavioral parity; optional modules fail explicitly, no authorization or semantics drift |
| E2E-47 | Install/upgrade/migrate/rollback/deregister a selected independently qualified host/profile | Actual compatibility and state migration evidence for declared versions; no reliance on public marketplace approval |

For provider/network/UI/security-related cases, use controlled synthetic fixtures and authorized test environments. This roadmap requires defensive boundary verification; it does not prescribe offensive exploitation of third-party systems.

**Targeted v1.2 cases inside existing IDs (not an additional universal checklist):**

| Existing test | New exact oracle and applicability |
|---|---|
| E2E-20/21/43 | CV0 outcomes distinguish schema invalid, denial, required data/consent, domain rejection and provider failure; no side effect before authorization, no private discovery leak. Fresh-call-only WP-01; resume tests in selected continuation profile |
| E2E-21/22/47 | Principal-specific discovery and cache, revoke, stale/renamed/removed alias, provider generation and old schema/handle compatibility or explicit refusal |
| E2E-07/20/29/41 | PW-JOB-01 legal/illegal transition model, queued expiration, reauthorization, crash/receipt/commit race, lease/fencing, terminal immutability; WP-05A |
| E2E-07/41/44 | PW-TASK-01 success, tool isError with completed, actual JSON-RPC failure with failed, cancel request vs confirmed, uncertain effect, per-request negotiation and TTL; WP-05B only |
| E2E-24/29/30/45 | Client-owned poll cursor vs server offset, filter/owner/epoch change after restore, retention gap, grant expansion/revocation/deletion, restricted history, push disconnect vs persistent webhook; applicable mode only |
| E2E-25/39 | Non-Apps target independently uses browser with shared view/data, no Apps certification or Prompts required; no policy bypass; Apps-only compiles/serves without browser/templates/prompts |
| E2E-38 | Trusted-local vs operator-isolated fixed provider profile; required containment missing -> refusal; same CV0 outcomes and uncertainty across selected CLI/HTTP routes |
| E2E-41/43 | Cross-session/transport resume only when equivalent verified binding and declared profile, no consent from ordinary text, one atomic resume; optional full continuation only |
| E2E-44 | Separately captured host/build/revision/transport tuple, portable schema subset and actual lossless/refused projections; never infer transport or extension from revision |
| E2E-47 / WP-12 | Claim validator rejects stale/mismatched artifacts, package-only host execution, reference-only native, fallback-only native and stochastic conformance |

For each selected case record requirement ID, owning package, applicable profile, setup, oracle, result/evidence and owner in actual test metadata; pending optional cases are not skeleton blockers. Reuse fixtures; no second endless test catalog.

### 15.2.2 Deterministic conformance versus model behavior

Use independent protocol implementations and golden typed fixtures, property/fuzz tests of parser/schema/version and bounded inputs, manifest, ABI buffer/handle lifecycle, event filter/cursor and UI bridge contracts, and deterministic fault injection at admission/effect/job transition/event append/cursor/delivery/migration boundaries. Test network interruption/clock changes/disk failure/slow provider where relevant. Fault injection cannot prove a production guarantee unless the deployment and persistence assumptions match.

Model tool selection is stochastic and distinct from protocol correctness. Maintain versioned prompt corpus with positive, indirect, ambiguous, unsupported and untrusted-content/negative cases; record host/model/build, configuration, attempts/repetitions, expected allowed/forbidden behavior, scoring rubric, success rate and failure classes. Evaluate excessive exposed tool inventories, schema restrictions and catalog staleness as usability dimensions. Do not select a single successful model response as evidence of protocol conformance. Manual screenshots or private host traces are tagged separately from public deterministic reproducible fixtures and do not expose credentials or user data.

### 15.2.3 Evidence index and early product validation

Each requirement group R-01–R-14 and normative boundary receives stable IDs incrementally in the task tree, links to versioned fixtures/test results and actual host certification records. Generate index/report from evidence and manifests where practical. The requirement suite and work-package proof set follow the release's actual dependency closure. Keep real independent-developer quickstart and direct-SDK comparison from WP-01/J-A and WP-03A/J-B with every relevant preview. Record external failure and steps needed, not just author experience. Select support tiers and risk-based matrix (§4.5); test every advertised capability on exact claimed profile, not every possible product combination.

### 15.3 Requirements traceability and review discipline

Maintain requirement IDs in the implementation task tree and link each requirement to source, feature, tests, and open issues. Review proposed changes at the level of a working capability and actual interfaces. For dependencies managed as Git submodules, keep blocking issues reproducible in a self-contained, Git-tracked upstream bug-report directory under the reporting project; follow existing report conventions and contact upstream through its documented channel (REASONBRAID where established). Local workarounds must not conceal the upstream defect.

Governance and status paperwork shall be proportionate. Prioritize functionality, correctness, and test evidence over elaborate administrative machinery, and defer non-blocking improvements rather than allowing them to interrupt delivery of core capabilities.

---

## 16. Product acceptance and release gates

The version of this document (v1.2) is not an implementation release promise. The original product vision remains, but release qualification is compositional. A profile containing only tools never needs a native GUI, event subscription, stable ABI, another protocol revision, or every vendor's permission to be released usefully. Every advertised capability must meet its own gate; unverified features may be listed as targets/experimental where honestly implemented, but never silently treated as completed.

### 16.1 First useful profiles

**Native tools preview:** WP-00 and WP-01, one selected revision and transport, one verified host profile plus independent protocol client, typed tool, bounded policy/read and controlled write/cancellation path, minimal redacted diagnostics, reproducible independent developer quickstart and measured basic performance. The second version/transport and extra features are separately qualified. This is intentionally a small proof/development preview, not language-neutral/full SDK certification.

**Portable core/bridge release profile:** native tools plus WP-03A, at least one independently integrated non-Rust application through a static sidecar/CLI/service route, two independent applications, selected core Resources/Prompts and remote/extra revision/transport where included. Shared canonical semantics, authorization, error and fallback, provider-independent code, direct-`rmcp` comparison and second compatible host proof for claimed multi-host standard path. C ABI, dynamic provider protocol, browser, event store, jobs, marketplace and additional host extensions are independent deliverables. Core production-readiness requires defined support/version/upgrade, security, reproducible build/platform evidence, approved measured limits, developer docs and profile-specific verification (WP-12). Do not promise all baseline protocol revisions until independently qualified; full target continues to include both target revisions.

### 16.2 Capability requirements and qualification

Preserve the R-01–R-14 requirement groups from v1.0. Clarify that they collectively describe the long-term product target, not a simultaneous release gate. The release manifest enumerates the covered subset; do not amend requirement meaning silently to mark an unimplemented capability as done.

| ID | Capability requirements for full target | Profile-specific qualification |
|---|---|---|
| R-01 Core reuse | Single public Rust facade; canonical typed contracts, policy/validation and result semantics reused across embedding, sidecar, FFI and remote providers | Native core/bridge first; FFI/provider only on their own gates |
| R-02 Protocol | Documented selected core capabilities, target baseline revisions/transports, negotiated optional extensions | WP-01 single wire first; WP-02A/B per added scope; actual capability coverage |
| R-03 Language neutrality | Rust, C/C++, Python references and generic external provider/CLI support; additional documented wrappers demand-driven | WP-03A non-Rust process path first; WP-03B remote and WP-03C ABI/individual wrappers separately |
| R-04 GUI | Standard MCP Apps, real supporting-host render/actions, structured fallback and separately secured standalone browser renderer | WP-04F shared contract; WP-04A native Apps and WP-04B independent web qualification, each with selected necessary dependencies |
| R-05 Events | Typed publication, durable/replayable log, secure subscription/lifecycle and query/recovery; target native MCP Events on supporting eligible hosts | WP-06A/B separate durable/core/source profiles; WP-07A/B/C separately certify official extension and actual host modes/reaction. Common events readiness never waits for vendor beta |
| R-06 Jobs | Normative long-running job handles, status/result/cancel/uncertainty; Tasks projection where compatible; ordinary fallback | WP-05A ordinary jobs, WP-05B negotiated native extension |
| R-07 AI hosts | OpenAI, Anthropic, Moonshot and DSH integration packages/connection guidance with surface/feature evidence and honest fallbacks | WP-08A/B, WP-09A/B per product/surface/feature; no unverified host advertised as certified; unavailability does not block unrelated profiles |
| R-08 Packaging | Versioned manifest/schema, reproducible target generation, local validation/diagnostic flow, documented private/public deployment boundaries, optional Skills mechanisms | Independently qualify host package/template and Skills extension/host packaging as applicable; public submission optional |
| R-09 Deployment | Embedded, local standalone, remote service; optional gateway separately qualified | WP-01, WP-03A/B and WP-02B; tools-only WP-10A, fan-in WP-10B separately |
| R-10 Security | Principal/delegation, action/scope authority, credential/approval boundaries, threat-model verification, UI/event protection and dependency/artifact review | Applies at every boundary of every advertised profile; see §12.5 |
| R-11 Reliability | Fault/restart guarantees, explicit uncertain effects, bounded queues, migration and recovery as claimed | Test actual persistence, process/transport/host behavior and supported effects for profile |
| R-12 Performance | Approved representative resource/latency budgets and workload comparisons | Establish measured baseline and threshold before each advertised preview; no invented targets |
| R-13 Usability | Reproducible developer journeys, independent testing, quickstarts/API/errors/manifest/bindings/compatibility and troubleshooting | Incrementally prove user value vs direct SDK and actual host setup; docs match shipped scope |
| R-14 Maintainability | Versioned contracts, reproducible builds, conformance, migration and no host-specific domain logic | Every qualified profile, with extended feature matrix when relevant |

For external-facing **full PORTWEAVE SDK** wording, require core profile plus developed common UI, browser, jobs, events, cross-language/deployment and packaging objectives within their stated qualified profiles. The full long-term goal includes actual native Events on at least one eligible host, and verified ordinary tools integration with the four vendor ecosystems (each named surface separately evidenced). Where optional proprietary features are unavailable, clearly signal *full common SDK functionality* versus incomplete native-host certification; it is never legitimate to claim a native event/GUI integration from fallback or vendor documentation. If an ecosystem or native feature remains unverified, the corresponding full-vision requirement remains open without blocking core/common modules or requiring an all-host-native release. No commitment is removed from the target because of sequencing changes.

### 16.3 Definition of done for any advertised capability

- The capability is implemented end-to-end, not a placeholder, descriptor or mock.
- Public contract and behavior are documented, including authorization, limits, failure modes, state/receipt and lifecycle.
- Applicable independent protocol/contract tests and relevant deterministic crash/negative tests pass. Stable requirement/test/fixture IDs and exact evidence retained.
- Real-host evidence exists per actual host claim; distinguish documentation, reference compatibility, observed real host, certification, beta, unavailable, skipped and failed; use capability/surface matrix (§4.5).
- Compatibility/fallback/degradation behavior verified without weakening authority or claiming absent native behavior.
- Approved performance and failure/isolation budget measured under representative conditions; saturation behavior correct.
- Operational recovery/cleanup and support/deprecation/migration/rollback impact addressed; ABI binary upgrade only if advertised.
- Threat-model controls and negative tests verified for applicable boundaries, no unresolved critical/high-impact security defect within claimed scope.
- Source, examples and documentation build/run from reproducible install path; external developer journey verified for profile.
- Capability-scoped release manifest lists precise scope, artifact versions, dependency closure and evidence; no unadvertised branch considered a mandatory release blocker.

### 16.4 Machine-readable release and certification records

Qualify minimal record templates as real evidence evolves: plain YAML/Markdown unverified example WP-00, actual records WP-01 (adjust fields), versioned certification/release schema and validator at first WP-12 applicable claim gate. Generate user matrices from records once enough real profiles exist to justify automation; do not make generation or all future schema fields a skeleton prerequisite. Appendix A is blueprint, not a completed schema. Records include exact source/artifact digests, selected dependency closure, predicates/profile tuple, tests, evidence kind/status, authorization/operational assumptions, security/performance, limitations, owner and freshness. A schema checks structure; a reviewer checks applicability and quality. Programmatic validator must reject stale/mismatched build/host, failed/skipped/not_run/blocked evidence, reference-only evidence for real-host predicate, fallback-only for native, package build for execution, and stochastic model results for deterministic conformance. Each claim binds to actual compatible capability, not aggregate vendor status. Release profiles close only their manifest closure (§14.1); beta and unverified labels remain explicit.

## 17. Principal risks, unresolved decisions and reviewer requests

### 17.1 Risk register

| Risk | Mitigation / evidence required |
|---|---|
| Rapid MCP spec, Beta extension and vendor dialect changes | Canonical domain model, pinned revision adapters, fixture and host re-certification |
| Proprietary host surfaces diverge | Surface-specific profiles and evidence, standard UI first, browser/text/event-query fallbacks |
| Native support is unavailable due to plan/rollout | Record conditions; test eligible environment if available; do not claim based on other surface |
| Community DSH UI plugin dependency | License/security and maintenance review; optional pinned adapter, reference browser renderer as independent fallback |
| Unnecessarily broad SDK or ABI | One stable facade, narrowly scoped interfaces, feature flags, vertical proof before extra wrappers |
| Large application artifacts overwhelm host/model | Resource references, bounds, pagination/windowed data and concise summaries |
| Event delivery mistaken for AI execution | Explicit receipt and job/task status, no exactly-once/real-time claim, observed host evidence only |
| Side-effect duplication after disconnect | Explicit status/uncertainty, idempotency contract, bounded retries and recovery |
| Multi-provider isolation failure | Scope enforcement at dispatch/storage and independent tests, no mandatory shared global authority |
| Foreign ABI mismatch or callback failure | Versioned opaque handles, ownership/threading contract, lifecycle and cross-language tests |
| Dependency or host package incompatibility | Pin/test versions, generated package validation, optional host adapters, release compatibility report |
| Excessive background load on constrained systems | Minimal features, bounded executors/queues, memory and latency benchmarks, pressure controls |
| Event loops or runaway task generation | Correlation/causation, explicit authorized subscriptions, bounded work and application workflow controls |

### 17.2 Settled decisions and open engineering decisions

See §0.2 for settled direction. The remaining real engineering decisions belong to owners and consuming packages: actual first host tuple/SDK/schema compatibility (WP-00), measured UX/overhead and v0 fixture outcomes (WP-01/03A), later protocol/host profiles (WP-02B/08/09), selected continuation/representation compatibility, C ABI/runtime/ownership (WP-03C), selected UI workflows and authenticated boundary (WP-04F/A/B), authoritative job/recovery settings (WP-05A/B), storage/retention/replay and official/vendor mode pins (WP-06/07), distribution namespace/license (public-release gate), and optional gateway/HA/wrappers on demonstrated need. No arbitrary unresolved cross-module design decision blocks the skeleton.

Do not reopen the fundamental vision merely because an optional host is unavailable. Revisit settled abstractions if real measurements, protocol conformance or provider semantics falsify them.

### 17.3 Risk ownership and decision triggers

Retain risk register above and add concrete management expectations: the implementation task tree assigns a responsible owner/reviewer to each work package, risk and profile gate. Record likelihood/impact judgments based on evidence, leading indicator, mitigation, residual risk and contingency. No fabricated assigned human or numeric probabilities; high-impact risks are not avoided by paperwork or hidden scope reductions.

| High-impact decision/risk | Owner role (assign actual owner in task tree) | Indicator / contingency |
|---|---|---|
| Upstream SDK fit and protocol change | Protocol owner | Incorrect independent fixture or unsupported extension; narrow profile, local adapter/upstream bug, re-certify |
| Premature platform abstraction / no advantage vs direct SDK | Product/API owner | Independent journey inferior/no reuse; simplify contract or narrow integration model after review |
| Provider protocol proliferation / API freeze | Runtime/binding owner | Extra protocol without demonstrated need or incompatible wrapper semantics; defer optional interface, prototype before stable |
| Native host beta or community dependency | Host certification owner | Plan/rollout/version or adapter fails; label status, fall back truthfully, recertify/replace |
| Identity/authority confusion, browser or callback boundary | Security/runtime owner | Failed denial/isolation/verified destination case; stop affected profile until corrected |
| Event storage / uncertain external effect | Event/job owners | Lost durable receipt, duplicate side effect or stale worker; reconcile, halt affected durable claim and repair |
| Performance pressure / feature bloat | Performance/build owner | Measured regressions above approved budgets; isolate dependencies, bound resources, narrow active feature profile |
| Stable ABI mismatch | Binding owner | Callback/ownership/lifecycle/upgrade test fails; keep experimental, refuse stable claim |
| Misleading standard maturity | Protocol/host owner | SEP Final but implementation differs; pin Beta/vendor dialect and direct evidence, never infer host support |
| Name/license/public release readiness | Release owner | Namespace or license/legal review unresolved; keep private development independent |

Keep explicit decision records lightweight (Appendix C). The proposed crate namespace and trademark clearance remain unverified; licensing, chosen `rmcp` release, exact Rust signatures, selected schema dialect/subset, representative measured budgets, storage settings/recovery results, per-host plans/builds/protocol support and additional language binding priorities still require implementation evidence. This revision asserts no completed implementation tests. Retain the original no-timeline and product-first constraints.

## 18. References and standards

The links below are provided for independent review of the proposed compatibility baseline. They are live documentation and may move or evolve; implementation shall record pinned revision identifiers, actual host versions and retrieved evidence. Entries mentioning Final SEP, official extensions, draft vendor dialect, preview or beta describe different maturity axes and must not be interpreted as production guarantees. Reference observation date: 19 December 2026; this is a source snapshot, not an implementation schedule. WP-00 pins first selected profile sources; each consuming package pins additional spec/extension/vendor commits and fixture evidence; never infer exact deployment from live docs.

- **[S1] MCP specification revision 2026-07-28** — [Official specification](https://modelcontextprotocol.io/specification/2026-07-28); [explanation of changes](https://blog.modelcontextprotocol.io/posts/2026-07-28/); [specification changelog source](https://github.com/modelcontextprotocol/modelcontextprotocol/blob/main/docs/specification/2026-07-28/changelog.mdx).
- **[S2] MCP specification revision 2025-11-25** — [Official specification](https://modelcontextprotocol.io/specification/2025-11-25).
- **[S3] Official Rust MCP SDK** — [modelcontextprotocol/rust-sdk](https://github.com/modelcontextprotocol/rust-sdk), including rmcp wire versions, transport support, examples and dependency fit assessment.
- **[S4] OpenAI plugin platform** — [Developer portal](https://developers.openai.com/plugins); [Plugin architecture](https://developers.openai.com/plugins/concepts/plugins).
- **[S5] OpenAI MCP server and UI** — [Build an MCP server](https://developers.openai.com/plugins/build/mcp-server); [MCP server and UI quickstart](https://developers.openai.com/plugins/build/app-quickstart); [Add UI to your MCP server](https://developers.openai.com/plugins/build/chatgpt-ui); [UI guidelines](https://developers.openai.com/plugins/concepts/ui-guidelines); [component and plugin reference](https://developers.openai.com/plugins/reference).
- **[S6] OpenAI private integration** — [Connect and test a plugin](https://developers.openai.com/plugins/deploy/connect-chatgpt); [Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels).
- **[S7] OpenAI packaging and distribution** — [Package a plugin](https://developers.openai.com/plugins/build/plugins); [Skills](https://developers.openai.com/plugins/concepts/skills); [submission](https://developers.openai.com/plugins/deploy/submission).
- **[S8] OpenAI MCP Events implementation** — [MCP Events](https://developers.openai.com/plugins/build/mcp-events), independently pinned vendor draft-compatible webhook dialect, callback verification, limits and subscription lifecycle. Distinct from official extension [S21].
- **[S9] Anthropic interactive connectors** — [MCP Apps announcement](https://claude.com/resources/articles/interactive-tools-in-claude); [expanded app surfaces and developer preview](https://claude.com/resources/articles/interactive-connectors-full-tool).
- **[S10] Open MCP Apps standard** — [MCP Apps overview](https://modelcontextprotocol.io/extensions/apps/overview); [Apps SDK/API](https://apps.extensions.modelcontextprotocol.io/api/index.html); [MCP Apps announcement](https://blog.modelcontextprotocol.io/posts/2026-01-26-mcp-apps/).
- **[S11] Anthropic Claude Code MCP** — [Connect Claude Code to tools via MCP](https://code.claude.com/docs/en/mcp), including eligible MCP Events configuration and current limitations.
- **[S12] Anthropic Claude Code Events beta** — [MCP event subscriptions in Claude Code](https://claude.com/changelog/mcp-event-subscriptions-in-claude-code).
- **[S13] Moonshot Kimi plugins** — [Kimi plugins overview](https://www.kimi.com/en/help/plugins-and-skills/overview); [personal plugins](https://www.kimi.com/en/help/plugins-and-skills/create).
- **[S14] Kimi Work** — [Kimi Work overview](https://www.kimi.com/en/help/kimi-work/overview).
- **[S15] Kimi Code Desktop** — [Settings and extensions](https://www.kimi.com/code/docs/en/kimi-code-desktop/settings-and-extensions.html).
- **[S16] Kimi Code MCP** — [MCP client and transports](https://www.kimi.com/code/docs/en/kimi-code-cli/customization/mcp).
- **[S17] DeepSeek Harness official configuration** — [Plugin configuration catalog](https://deepseek-harness.github.io/deepseek-harness/en/reference/config-catalog), particularly MCP client and manager configuration.
- **[S18] DeepSeek Harness documented integration example** — [Configure persistent plugins, including MCP client](https://deepseek-harness.github.io/deepseek-harness/en/develop/practice/dynamic-cordis).
- **[S19] DSH community MCP Apps implementation** — [Discussion #2104 in DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness/discussions/2104); [community plugin repository](https://github.com/sugarforever/dsh-mcp-apps). Community Web-profile evidence only; separate native Desktop verification and license/security review needed.
- **[S20] MCP Inspector** — [Official repository](https://github.com/modelcontextprotocol/inspector) and OpenAI connection/testing documentation [S6].

---

- **[S21] Official MCP Events extension** — [Overview](https://modelcontextprotocol.io/extensions/events/overview); [official ext-events specification repository](https://github.com/modelcontextprotocol/ext-events). Official overview identifies SEP-3415 Final and extension Beta; modes include poll, push and webhook. Pin exact snapshot and supported modes.
- **[S22] Official Skills over MCP** — [Overview](https://modelcontextprotocol.io/extensions/skills/overview); [official ext-skills specification repository](https://github.com/modelcontextprotocol/ext-skills). SEP-2640 Final; released extension Beta; pin repository commit/schema digest; host/SDK implementation coverage evolves.
- **[S23] MCP extension support matrix** — [Community-maintained source](https://modelcontextprotocol.io/extensions/client-matrix). Useful to discover reported support, not a project certification. Includes Apps, Skills, Events and auth extensions.
- **[S24] MCP Tasks extension** — [Overview](https://tasks.extensions.modelcontextprotocol.io/); [Tasks specification](https://tasks.extensions.modelcontextprotocol.io/specification/2026-07-28/tasks). Pin extension snapshot; negotiate supported client capability on each applicable request and provide durable retrievable task state when returning a native handle.

**First review round (v1.0, historical; detailed dispositions preserved in v1.1 §20):**

- **[REV-G] Grok:** `PORTWEAVE_Roadmap_v1.0_Technical_Review - grok.md`
- **[REV-GE] Gemini:** `portweave_roadmap_v1_0_technical_review - gemini.md`
- **[REV-D] DeepSeek:** `portweave_roadmap_v1_0_technical_review - deepseek.md`
- **[REV-K] Kimi:** `PORTWEAVE Roadmap v1.0 - Technical Review - kimi.md`
- **[REV-C] Copilot:** `PORTWEAVE Roadmap v1.0 — Independent Technical Review - copilot.md`

**Second review round (v1.1, historical source inputs):**

- **[REV2-G] Grok:** `PORTWEAVE_Roadmap_v1.1_Technical_Review - grok.md`
- **[REV2-GE] Gemini:** `portweave_roadmap_v1_1_technical_review - gemini.md`
- **[REV2-D] DeepSeek:** `PORTWEAVE Roadmap review v1.1 - deepseek.md`
- **[REV2-K] Kimi:** `PORTWEAVE Roadmap v1.1 - Technical Review - kimi.md`
- **[REV2-C] Copilot:** `PORTWEAVE Roadmap v1.1_ Independent Technical Review - copilot.md`

Current reviewer dispositions: §20. The official Tasks status/error distinction, Events mode semantics and Skills Beta maturity were cross-checked against [S24], [S21] and [S22], respectively; they remain documentation evidence, not PORTWEAVE or named host certification. All prior source claims require their applicable project proof.

**Source observation limitation:** neither the reviewers nor this revision executed PORTWEAVE (it is a proposed product), live installed host integrations, ABI tests, performance benchmarks, legal clearance, or persistent recovery tests. Documentation observations are starting evidence only. The first tuple and SDK pins are WP-00 outputs; additional profiles and extension snapshots are consuming-package outputs.

## 19. Closing position

**Delivered document integrity:** the Markdown source preserves native Markdown tables and fenced Mermaid, Rust, JSON, YAML and text examples. The author validates the complete source, closing marker, table column consistency, configuration snippet syntax, dependency DAG and GFM parsing using two independent renderers (Pandoc and marked). Mermaid remains fenced diagram source for render-capable recipients; where Mermaid is unavailable, the accompanying dependency table and text retain the semantics. No recipient-side import, rendering engine-specific Mermaid execution, compiler-run Rust sketch, external link availability sweep or PORTWEAVE implementation test is claimed. Relevant specification URLs were checked for the corrected standards semantics; consuming work packages pin authoritative sources.

A successful project will let a developer expose a bounded application capability once and reuse it across independent projects and supported AI hosts with minimal host-specific application code. It will add graphical interaction, application events, long-running tasks and foreign-language integration as composable, testable capabilities while respecting real client support and permissions.

The central test is not that every vendor has identical features; it is that the **same application contract remains useful, secure, semantically consistent and maintainable across the supported environments**, and that any difference in capability is handled explicitly and honestly. This is the foundation for a portable AI-facing software ecosystem without dependence on one AI provider.

v1.2 retains the original universal integration vision while allowing independently useful releases. The review ledger is historical, supporting blueprints are non-blocking reference artifacts, and the normative owning contracts and capability gates govern actual work.


---

## 20. Review disposition ledger (non-normative history)

All five reviewers favor the architecture. Gemini and Grok recommend immediate execution; DeepSeek, Kimi and Copilot identify specific semantic/contract and/or representation defects. Accept the execution direction but correct those defects now; v1.2 is a focused proposed implementation baseline, not a third round of speculative expansion. Accepted = reflected in requirements, not implemented. Qualified = intent accepted with different timing/implementation or evidence. The first-round exhaustive item ledger remains in v1.1 §20, part of immutable review history; it is not duplicated as normative text here.

### 20.1 Grok [REV2-G], Gemini [REV2-GE]

| Review item | Disposition and destination |
|---|---|
| Grok §§5.1–5.3, recs 1/2/6/9: process weight, skeleton, independent protocol/trial, limited ADRs, status | Accepted: reading map §0.2, §1.5 written comparable trial, WP-00 Decision A, WP-01 checklist, living selected-profile evidence and Decision B; brief ADRs only |
| Grok §5.4/recs 4/5: common events first, dialects optional, ABI preview | Accepted: §§7.2, 10.3–10.5, WP-03C/06A/07 |
| Grok §5.5–5.7/recs 7/8/10: measurement, naming, formatting, honest status, recurring certification | Accepted: §4.5, §12.3, §13.3, Appendix B, §16.4; source/format validation and no fabricated host claim |
| Grok rec 3: machine schemas and generated matrices in WP-00 | Qualified: plain templates early, actual records WP-01, validated versioned schema first WP-12 and automated matrix once justified; no separate manual truth |
| Gemini §3.1: only feasible local probe, minimal workspace, three ADRs, template not validators | Accepted with flexibility on physical crate count; WP-00 and Appendix C |
| Gemini §3.2: LocalSingleUser | Accepted with provenance correction from Copilot F-09: deterministic local/default namespace labels, verified local trust, read-only convenience, explicit writes; §5.5 |
| Gemini §3.3: schemars alignment and safe portable subset | Accepted: §§3.6, 6.1 and E2E-44; pin actual dependency/dialect rather than assume versions |
| Gemini §4 / Grok conclusion: no v1.2 cycle | Qualified: no wholesale redesign; this targeted correction pass incorporates genuine contract issues from other reviews, then proceed to actual evidence |

### 20.2 DeepSeek [REV2-D]

| Finding | Disposition and destination |
|---|---|
| G-01/G-16 truncated artifact/DAG/table | Verified original v1.1 stored file was complete (244,113 bytes, 1,940 lines, §§0–20 and A–C); reviewed representation ended early. Cause unknown; deliver full fresh Markdown with validated closing marker and DAG/table (§14.1). Do not attribute a confirmed truncation to original saved file. |
| G-02/G-03 continuation resume/approval | Accepted: PW-CONT-01, bound equivalent authority, version/fingerprint, verified approval path or app confirmation, no bearer resume, fresh-call baseline |
| G-04/G-05 ABI/browser trigger | Accepted: §§7.2, 9.4 and WP-03C/04B identify responsible owner roles and genuine use case; open goals until delivered |
| G-06 queued expiration | Accepted: §8.3 explicit no-effect guard; receipt and retention independent |
| G-07/G-08 official push and bounded attempts | Accepted: §§10.4–10.5.1 mode-specific cursor/ack, expiry/retry/retention/exhaustion |
| G-09 executor | Accepted: Tokio default when suitable, alternate proven executor not prohibited |
| G-10/G-11 journey count and transport/revision wording | Accepted: §§1.5, 3.1, PW-WIRE-01 |
| G-12/G-13/G-14 host identity, opaque continuation, local browser trust | Accepted: §§5.5, 6.1, 9.4 |
| G-15 method names pending pin | Accepted: §10.5, official overview observation with consuming-package commit/schema/fixtures |
| G-17 attribution | Accepted: distinct REV2-D and this ledger; round-one record remains immutable |

DeepSeek's unresolved round-one F-02, F-05, F-10 and partial F-11 were due in part to missing received sections. Original complete v1.1 §16 and Appendices A/B addressed compositional release, schema blueprints and workload/runbook; v1.2 further lightens schema timing, preserves explicit glossary/guarantee tables. No claim reviewer received or verified the complete original. Sources S21–S24 and 47 E2E IDs remain present.

### 20.3 Kimi [REV2-K]

| Finding | Disposition and destination |
|---|---|
| V11-01 | Accepted: WP-00 feasibility only; B1/B2 after working evidence; optional probes consumed separately |
| V11-02 | Accepted: PW-OUTCOME-01 independent application/protocol, effect, idempotency, retry and completion dimensions; CV0 |
| V11-03 / V11-04 | Accepted: PW-JOB-01 receipt/state/retention and exhaustive transition/recovery; PW-TASK-01 exact status/result mapping incl. domain error, durable negotiation and TTL |
| V11-05 / V11-06 | Accepted: PW-EVENT-MODE-01 per-mode lifecycle; current-authority default + restricted snapshot/deny retrospective policy, cursor owner/epoch tests |
| V11-07 | Accepted: fresh-call-only skeletal input/consent; full continuation in WP-02A-C/05A when selected |
| V11-08 / V11-09 | Accepted/qualified: this requested self-contained file retains concise non-normative review ledger and draft blueprints, original detailed history remains in v1.1; move actual schemas/runbook/ADRs to versioned implementation artifacts when useful, no upfront automation |
| V11-10 / §11 consistency | Accepted: revision-specific facilities, Skills Beta, fixed provider request/response only, vendor-specific label, spelling, separate official/vendor feature flags, E2E-03 applicability, smaller meaningful workspace, schema draft status |
| §12 optional CLI then HTTP | Accepted: WP-03A separate qualified increments retain both goals |
| §13 preserve settled choices | Accepted: §0.2; only implementation evidence reopens decisions |

### 20.4 Copilot [REV2-C]

| Finding / patch | Disposition and destination |
|---|---|
| F-01/P-01 | Accepted: PW-WIRE-01 tuple independently recorded; WP-00/01 and E2E-44 |
| F-02/03, P-02/03 | Accepted: Contract v0 sketch and executable shared fixture requirements; distinctions/precedence; safe discovery, outcome, effect and authority |
| F-04/P-04 | Accepted: PW-VERSION-01 compatibility/cache/handle matrix and golden old-version tests |
| F-05/P-05 | Accepted: PW-TASK-01; verify exact pinned spec before qualification |
| F-06/P-06 | Accepted: §6.3 fact ownership and durability profile, §8.3/10.3 crash/receipt boundary; no blind external write replay |
| F-07/08, P-07/08 | Accepted: WP-04F common UI foundation, separate branches, WP-02A-R resource-serving subset only for Apps; diagram/table updated |
| F-09/P-09 | Accepted: PW-AUTH-01 closed LocalOperator, AuthenticatedService, DelegatedUser variants; no fabricated identities or privilege amplification |
| F-10/P-10 | Accepted: PW-EVIDENCE-01 explicit claim predicates and eligible evidence; real-host and stochastic separated; freshness and applicability validation |
| F-11 | Accepted: PW-DISCOVERY-01 principal/version/policy-scoped catalog and cache, stale alias denial |
| F-12/P-11 | Accepted: PW-SIDECAR-01 explicit trust/isolation declarations and refusal rather than downgrade |
| F-13/P-12 | Accepted: PW-REPLAY-01 and PW-EVENT-MODE-01 ownership/epoch/filter/retention, authorization and backup tests |
| F-14/P-13 | Original stored v1.1 had Markdown fences, no HTML tables; recipient representation reported degradation. Qualified: author fresh Markdown and render/structure checks; do not claim remote importer proof. Check rendering/transfer from recipient's actual bytes before any further sign-off. |
| F-15/P-14 | Accepted: concise historical ledger, owning normative contract IDs, no duplicated independent obligations, no second test catalog |

### 20.5 Resolution of conflicting recommendations

- **Freeze versus revise:** accept architecture now; correct genuine ambiguities before affected API/module qualification; use executable evidence next.
- **Evidence automation upfront versus deferred:** small draft records in WP-00, real records WP-01, validate before first released claim, generate human matrix when justified. Support honest no-work claims without a governance framework.
- **Local convenience versus identity integrity:** default local namespace labels are not remote verified users; require explicit trust scope and write policy, preserve same dispatcher.
- **Standard Apps first versus independent browser:** shared data/view foundation first; standards-first embedded projection, browser independent. No needless resource/prompt coupling.
- **Historical ACL guarantee versus implementable privacy:** current-authority replay explicitly labeled; restricted-history policies snapshot or deny retrospective access, never fabricate historical reconstruction.
- **Scope/demand:** stable ABI and reusable browser are committed targets, independently triggered/qualified and explicitly open until proven; no requirement that vendors offer native features they cannot support.

No additional whole-roadmap review requirement is imposed. Correct identified defects at their owning gate, use versioned contracts, fixtures and actual evidence; keep product delivery primary.

## Appendix A — Certification, source and release record blueprints

These are illustrative draft record blueprints, not compiled schemas or certifications. WP-00 uses the minimum template, WP-01 fills it with actual evidence; version/validate structure and evidence applicability at the first WP-12 advertised profile, then automate human matrices as real profiles warrant. Follow PW-EVIDENCE-01. The schema alone cannot certify quality; an accountable reviewer checks applicability.

### A.1 Minimum certification-record fields

| Field | Constraints |
|---|---|
| record_schema_version, evidence_id | Required, stable schema/version and unique record ID |
| product/version/build/channel, surface, platform/OS | Exact host profile or explicit unknown/unverified; auto-updating web snapshot captured |
| deployment, transport, core_protocol_revision | Explicit location/mode (local/cloud/remote) and transport/protocol actually negotiated; never infer |
| claim_predicate, capability_id, negotiation | Separate tools.protocol, tools.host_install/discovery/execution, apps.render/action, events.callback_receipt/host_reaction etc.; exact extension/dialect/fixture, claimed subset |
| context/prerequisites | Plan/account/workspace/trust/model/permission prerequisites without credentials |
| evidence_kind, source_refs, test IDs, result | Documentation vs deterministic fixture vs real host vs stochastic vs package build; pass/fail/not_run/skipped/blocked/stale, links, source/build/artifact digests, observation and reproduction |
| delivery_mode, support_tier, extension_maturity | Native/adapter-assisted/fallback-only/none; certified/compatible/experimental/unverified/unsupported; separately pinned SEP/extension/vendor stage |
| limitations, retest triggers, support range, owner | Explicit reduced behavior, known failures, freshness and maintenance ownership |
| claim eligibility | Certified only when profile-specific applicable test evidence passes; documentation/mocks alone insufficient |

Example (intentionally unverified; values are not real host test evidence):

```yaml
record_schema_version: 1
evidence_id: EXAMPLE-NOT-A-CERTIFICATION
host:
  product: DeepSeek Harness
  surface: Desktop
  build: null
  platform: macOS
deployment: local
transport: null
core_protocol_revision: null
claim_predicate: apps.render
source_revision: null
artifact_digest: null
capability: apps.render
extension_id: io.modelcontextprotocol/ui
extension_snapshot: null
delivery_mode: none
support_tier: unverified
evidence_kind: documentation_only
test_status: not_run
test_ids: []
source_refs: [S17, S19]
limitations:
  - Community Web-profile support is not native Desktop evidence.
retest_triggers: [host_profile_available, adapter_change]
owner: unassigned_until_task_tree_assignment
claim_eligible: false
freshness_policy: unassigned_until_profile_selection
```

Source manifest record separately covers source ID, exact URL, observation/retrieval, spec revision, SEP status, extension/vendor snapshot and maturity, repository tag/commit or archive digest (if available), relevant section, derived requirement/fixture IDs and evidence classification. No made-up commit or retrieval claims. A compatibility certificate may reference sanitized private evidence plus setup replication instructions; preserve source artifacts without personal credentials.

### A.2 Release manifest blueprint

```yaml
manifest_schema_version: 1
release_version: null
source_revision: null
profile: native-tools-preview
artifacts: []
platforms: []
capabilities:
  - id: tools.native
    inclusion: proposed
    requirements: [R-01, R-02, R-10, R-11, R-12, R-13, R-14]
    work_packages: [WP-00, WP-01]
    negotiated_protocol: null
    transport: null
    host_certifications: []
    fixture_evidence: []
    security_evidence: []
    performance_evidence: []
    status: unverified
excluded_from_profile:
  - mcp-apps
  - mcp-events
  - stable-ffi
  - additional-protocol-revision
  - gateway
limitations:
  - Example planning record, not a published release.
upgrade_rollback_evidence: []
approval_owner: unassigned_until_task_tree_assignment
qualification_status: not_run
```

The concrete validator shall derive applicable WP dependencies, requirements and tests from each capability profile, with explicit conditional edges (e.g. WP-06B + selected source, remote auth, browser fallback). Manifest records actual artifacts, build/source, features/transport/OS/host profiles, evidence, limitations and supported version/migration policy, with pass requirements from §16.3. No unimplemented module is marked merely "included" or certified. Host packaging, native GUI, native Events and observed host reaction each have their own claim, never a single aggregate vendor boolean.

## Appendix B — Performance methodology and environment-specific runbook

No numeric target or elapsed-time estimates for project delivery are prescribed. The following workloads are engineering measurements, not an implementation schedule. Establish baseline on reference hardware before each advertised preview; choose thresholds with owner and approver from direct-SDK comparisons, correct representative payloads, and intended use. Keep measurements and regression tolerances tied to tested builds. Record request/payload sizes and relevant OS/runtime/store settings, cold versus warm definition, sample count/repetitions, warmup, p50/p95/p99 and variance, CPU/RSS/high-water/steady-state memory, allocations where possible, throughput, queue lag, storage growth, compile/binary footprint, observable correctness under saturation and benchmark commands/fixtures in the actual implementation repo. Report failures/noisy runs rather than selecting favorable anecdotes.

| Workload ID | Candidate reference workload | Required evidence |
|---|---|---|
| PERF-01 | Minimal local native/stdio tools idle and cold startup | RSS, binary/build/compile and startup comparison using direct upstream baseline |
| PERF-02 | Bounded small typed native read/write and equivalent sidecar/FFI where offered | Dispatch/end-to-end latency quantiles, input/output parse/serialization costs, allowed/denied/uncertain result correctness |
| PERF-03 | Authenticated remote HTTP/provider with multiple consumers and one slow provider | Illustrative 8–15 concurrent consumers reflecting expected development ecosystem; saturating load, fairness and containment, not a guaranteed supported count until measured |
| PERF-04 | Large generated windowed waveform/AST/report resource and view | Window/range/timing/first-useful-render, transfer and memory bounds; artifact identity consistency |
| PERF-05 | Long-running job plus unrelated read/cancel queries | Unrelated responsiveness, cancellation/queue overhead, recovery/terminal-state correctness |
| PERF-06 | Single-node durable event append/query/replay and fan-out | Declared transaction durability settings, append latency/throughput/backlog, storage/retention and restart/ack interruption tests |
| PERF-07 | Host/session/provider churn and view/event subscription lifecycle | Leak/steady state, descriptors, worker tasks, recovery/renewal, capped queues and resource cleanup |
| PERF-08 | Developer integration comparison | Setup steps, code changes, observed effort to first call/second host, errors and independent developer experience |

Select initial macOS arm64 workstation and Linux service profile based on intended deployment; Windows/other platforms measured when advertised. Record hardware, OS/runtime, feature flags, build optimization and storage conditions. Establish provisional internal budgets for idle RSS, startup, native dispatch p95/p99, fair bounded concurrent service and later event lag from baseline; assess regressions with an approved repeatability/statistical treatment, not a single volatile CI point. On pressure, reject or throttle legitimately without changing domain semantics. Each release manifest points to concrete measurement artifacts and owner-approved constraints.

**Development runbook — local operator requirement, not a portable SDK promise:** On the user's 24 GB workstation, development/test agents and build jobs shall monitor total system memory and avoid exceeding 90%; if reached, promptly reduce below 86% via load reduction, throttling or deferral. No claim that an SDK process alone can enforce system-wide usage or that these thresholds apply to other hosts. Prefer minimal feature builds and bounded concurrency when carrying out local work; assess actual measurements. Ensure cloud service profiles have appropriate operator-configured resource envelopes.

## Appendix C — Focused decision records and evidence owners

Maintain short task-tree-owned decision records only for consequential choices. WP-00 requires just ADR-01, ADR-03 (minimal sketch, not full continuation) and ADR-04; other entries are potential consuming-package records, not upfront artifacts to complete before coding. Close with observed evidence, not paperwork; use implementation task notes where sufficient.

| ADR | Policy / open choice | Required closure evidence |
|---|---|---|
| ADR-01 Upstream protocol stack | Default rmcp behind version boundary; exact release/fit ownership open | WP-00 probes, independent fixtures and upstream/local gap record |
| ADR-02 Workspace and defaults | Single public facade plus meaningful private boundaries; minimal tools default, optional modules | Dependency graph, feature profiles and measured build/runtime cost |
| ADR-03 Canonical typed contract | Minimal v0 schema and outcome in WP-00; later contract extensions only as selected | WP-01 native fixture; WP-03A two-route proof; continuation only in owning package |
| ADR-04 First wire/transport | One chosen profile; target dual baseline remaining, local vs cloud | Feasible host evidence, exact selected revision and test definitions |
| ADR-05 Identity/delegation | Explicit per-boundary authority, scopes and consent | Threat model, cross-route deny/revoke and tenant/cache tests |
| ADR-06 External providers | Static CLI/HTTP mapping first; minimal remote protocol only on need | Non-Rust journey, cancellation/uncertainty/type equivalence |
| ADR-07 Job persistence | Volatile/durable/app-owned evidence-specific, recovery and fencing | Crash-point transition and idempotency results |
| ADR-08 Event store | SQLite initial single-node candidate, measured commit/retain/replay policy | Restart, disk-full, corrupt-store, backup/migration proof and contention benchmarks |
| ADR-09 Events and Skills projections | Official extension snapshot vs vendor protocol adapters; opt-in capabilities and precise maturity | Pinned fixtures and certified actual mode/host; skill retrieval not activation |
| ADR-10 Browser fallback | Separate authenticated web component, normal auth links preferred | Actual target use, authority/session and accessibility/reachability tests |
| ADR-11 Dynamic provider service/gateway | Separate only after real demand; tools-only first | Static mapping need and multi-provider tenant/failure evidence |
| ADR-12 Foreign ABI | Experimental before stable, dedicated bounded callback model | Ownership/thread/cancel/shutdown/upgrade and reference consumers |
| ADR-13 Host distribution | Export/validate/config before install; qualified claims and trust | Package and setup evidence, public legal/license checks only when needed |
| ADR-14 Support tier/recertification/release manifest | Capability-scoped qualified profiles, exact evidence, no unrelated blockers | Schema validator, generated matrix, profile closure and failed/skipped handling |
| ADR-15 Performance and adoption | Early measured direct upstream/user journey baseline, decline unjustified abstraction | Approved workload methods/budgets, independent developer result and product decision |

Use actual accountable owners assigned in the implementation task tree, not fictional names. Per-work-package exit proof and owner decision records are enough; prioritize product and correctness over bureaucratic overhead.

---

**End of PORTWEAVE roadmap v1.2 — complete proposed implementation baseline incorporating both rounds of five independent technical reviews.**
