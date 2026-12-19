# PORTWEAVE

PORTWEAVE is a planned Rust SDK for exposing an application's typed capabilities to AI hosts through the Model Context Protocol (MCP). It starts with native tools and a small public Rust facade. Resources, prompts, jobs, events, UI, and other integration routes have independent requirements and qualification gates.

The repository is bootstrapped. The first implementation milestone selects and verifies a single host, transport, MCP revision and auth profile before it builds the native tools example.

## Getting started

```bash
./scripts/bootstrap.sh --contributor
./scripts/run check
./scripts/run docs
```

The check requires Rust. The documentation build requires mdBook and writes to `docs/book/book/`.

## Project references

| Where | What to find |
| --- | --- |
| [mdBook source](docs/book/src/SUMMARY.md) | How PORTWEAVE works and which features have evidence |
| [Roadmap](ROADMAP.md) | Product architecture, work packages, dependencies, and qualification |
| [Task trees](docs/TASK_TREE.md) | Work ownership, frontier, and verification |
| [Live status](LIVE_STATUS.md) | Current implementation and qualification progress |
| [Agent instructions](AGENTS.md) | Contributor workflow, memory and handoff rules |
| [Artifact policy](docs/ARTIFACT_POLICY.md) | Local output paths and regeneration commands |
| [README policy](README_POLICY.md) | Landing page scope and size limits |

Run `scripts/run map` for the Knowledge Map rendered from the current Git index.

The discipline spine is LGPL-2.1-or-later. Its seed files are 0BSD. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
