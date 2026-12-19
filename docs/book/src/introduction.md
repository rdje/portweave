# PORTWEAVE

PORTWEAVE is a planned Rust SDK for connecting applications to AI hosts through MCP. An application will register typed handlers once. The SDK will connect those handlers to a host and apply the same validation, permission checks, and outcome rules across supported routes.

The first milestone is native local tools. It will verify one available host with an exact MCP revision, transport, and auth configuration. The first native example will read and annotate synthetic reports, with read access available by default and writes requiring an explicit grant.

## Current state

The repository contains a Rust scaffold and the roadmap. The SDK, host profiles, and tool examples are planned.

```sh
./scripts/run check
./scripts/run docs
```

The second command requires mdBook. Open `docs/book/book/index.html` to read the built book. GitHub Actions checks that the book builds on pushes and pull requests.
