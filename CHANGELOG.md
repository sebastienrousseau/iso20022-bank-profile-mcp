# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.0.9] - 2026-12-06

### Added

- A manual page, `iso20022-bank-profile-mcp(1)`. `make man` builds it from the argument
  parser with `argparse-manpage`; what the parser cannot say (exit status,
  examples, where to report a bug) stands in `man/iso20022-bank-profile-mcp.include`.
  `make install-man` and `make uninstall-man` take `PREFIX` and `DESTDIR`.
  A test compares the page with `--help` both ways, and CI fails when the
  page is missing or `man` warns about it. The wheel does not carry the
  page: poetry-core cannot put files under `share/man`.

### Fixed

- `OTEL_EXPORTER_OTLP_ENDPOINT` alone turns tracing on, as `--help` always
  said. Until now the server read it only together with `--otel-endpoint`.

### Security

- `docutils` 0.23.2 in the build tools, with a floor of 0.23.1: older
  releases have two advisories. `ruff` 0.17.8 and `mypy` 2.5.0.

### Changed

- The shared suite conformance file is split by theme into
  `tests/test_suite_conformance.py` (versioning, the coverage gate, the
  Python floor) and `tests/test_suite_conformance_tooling.py` (shipped
  files, toolchain, CI), each within the 500-line file ceiling and each
  with its own canonical stamp. Every assertion is unchanged;
  `_dev_spec` is split into helpers to bring it under the complexity
  ceilings, and a new check fails if either file goes missing.
- `tests/test_suite_conformance.py` and
  `tests/test_suite_conformance_tooling.py` take the current canonical
  copies from code-portfolio-compliance (`suite_conformance/`, rolled
  out with `tools/suite_rollout.py`): their docstrings and the
  self-check's failure message now say where to change them. No
  assertion changes.

## [0.0.8] - 2026-12-05

### Security

- Floored `opentelemetry-api` at 1.45.2 in `pyproject.toml` and the
  requirement sets so no release affected by GHSA-mf5v-w3w3-f6cg (a denial
  of service in traceparent parsing) can resolve; the lockfiles carry 1.45.3
  (#80, #81).
- Floored `filelock` at 4.3.0 in `requirements/build.in` and locked 4.3.3
  (it pinned 4.2.4), so none of the 30 filelock advisories published on
  2026-12-04 (GHSA-jcf5-mpj4-xfg8 and 29 others, all fixed in 4.3.0) can
  resolve in the release tooling. Only filelock moved in
  `requirements/build.txt`.
- The container image installs nothing unpinned: the `poetry-core` build
  backend now comes hash-pinned from `requirements/runtime.txt`, the package
  is built without build isolation and installed as a wheel with `--no-deps`,
  and `pip check` runs in the build (OpenSSF Scorecard Pinned-Dependencies,
  code-scanning alert #27).

### Changed

- Pinned the remaining tag-pinned GitHub Actions by SHA and moved every
  `pip install` in CI and the Dockerfile onto hash-pinned requirement files,
  including a new `requirements/runtime.{in,txt}` for the image (#81).
- Container base image moved from Python 3.14 slim to Python 3.15 slim,
  pinned by digest (#75), and the `github-actions` group updated (#79).
- Dependencies: `certifi` 2026.11.20, `pydantic` 2.14.4, `httpx` 0.29.0,
  `ruff` 0.17.6 and `packaging` 26.4 (#80).
- `glama.json` title and the README Glama badge follow the MCP server
  standard; the image licence label now reads `Apache-2.0 OR MIT` (#81).

## [0.0.7] - 2026-11-13

### Fixed

- Reworded cross-tool imperatives in MCP tool descriptions (`list_profiles`,
  `get_profile`, `lint_payload`, and `validate_profile_definition`) into
  declarative scope boundaries with a catalogue vocabulary regression test so
  each tool governs only itself and reaches `passmcp` `100/100` (Grade `A`)
  conformance (#73).
- Restored valid JSON structure in `glama.json` and aligned the HTTP transport
  type hint with `MCPServer` from the SDK compatibility layer (#50).

### Changed

- Added a stable `Test (all)` aggregate check job in CI so branch protection
  has one required check name across Python matrix updates (#66).
- CI and release workflows: updated `actions/checkout` to v7,
  `actions/setup-python` to v7, `actions/deploy-pages` to 5.0.1,
  `actions/setup-node` to 7.1.0, `pypa/gh-action-pypi-publish` to 1.14.3,
  `anchore/sbom-action` to 0.24.3, `actions/upload-artifact` to 7.0.2,
  `ossf/scorecard-action` to 2.5.0, `github/codeql-action` to 4.39.3, and
  `sigstore/cosign-installer` to 4.1.3 (#59, #69).
- Dependencies and hash-pinned requirement sets: `pydantic` 2.14.3, `ruff`
  0.17.4 in `requirements/lint.{in,txt}` (0.17.5 in `poetry.lock`),
  `pytest-asyncio` 1.4.1.post1 in `requirements/test.txt` (1.5.0 in
  `poetry.lock`), and `cyclonedx-bom` 8.0.1 in `requirements/sbom.txt` while
  pruning orphaned `cyclonedx-bom` entries from `poetry.lock` (#67, #70, #71,
  #72).

### Security

- Upgraded `anyio`, `pyjwt`, `urllib3`, and `httpx` to patched releases across
  locked requirement trees (#50).
- The release tooling (`requirements/build.txt`) keeps `virtualenv >= 21.14.13`
  (GHSA-cx6f-vjhg-g3cc) and floors `filelock >= 4.2.1`
  (GHSA-9vhv-jxww-xfm5, GHSA-567q-5qvw-pf92, GHSA-v4x8-3wr5-3wq8; it pinned
  4.0.10) and `certifi >= 2026.10.19` (PYSEC-2026-4320). `filelock` 4.2.1
  needs Python 3.11 and only 3.12 jobs install the tree, so it is compiled
  for 3.12 (#57, #58, #64).
- The release SBOM job points `cyclonedx-py environment` and `pip-licenses`
  at the Poetry venv (`poetry env info --executable`). Run through `poetry
  run`, they described their own interpreter, so the SBOM listed the SBOM
  tooling instead of the runtime set (#64).
- `mcp >= 1.30.0, != 2.0.*, != 2.1.*` (GHSA-84m7-p3x7-pcfv), so neither
  affected range can resolve. Also `opentelemetry-api >= 1.45.1`
  (GHSA-xcq7-p3pf-p88h) and `certifi >= 2026.10.19` (PYSEC-2026-4320), in
  `pyproject.toml` and the test, lint and docs trees; `black` moves to 26.10.1
  (CVE-2026-114134) (#53, #64).

## [0.0.6] - 2026-10-03

### Added

- Framework adapters in `iso20022_bank_profile_mcp.adapters` (`as_langchain_tools`,
  `as_crewai_tools`, `as_llamaindex_tools`) exposing all registered server
  tools to agent frameworks lazily without heavy mandatory runtime dependencies.
- Added `AGENTS.md` defining repository invariants and verification gates.
- Normalized dual licensing to full Apache 2.0 text and added `LICENSES/` tree.
- `--transport streamable-http` and `--transport sse`, with `--host` and
  `--port`. Streamable HTTP serves both current protocol revisions
  (2026-07-28 stateless with `server/discover`, and 2025-11-25 with the
  `initialize` handshake) on one endpoint and streams responses as
  server-sent events; `sse` serves the older HTTP+SSE transport. stdio
  stays the default and is unchanged, and so is the authenticated
  `--transport http` with `--bind`. ADR 0001 records the decision.
- Governance parity with the suite: `ARCHITECTURE.md`, `RELEASING.md`,
  `CITATION.cff`, `DCO.txt` with a Developer Certificate of Origin check
  on every pull request, and `docs/adr/`.

### Fixed

- The Glama and MCP-registry manifests (`glama.json`, `server.json`) named a
  release several versions old, so the directory listings advertised a stale
  install; both are stamped to the shipped version and a CI job now fails
  when they, the package version and the changelog disagree.
- Normalized Glama license metadata to dual license `Apache-2.0 OR MIT`.

## [0.0.5] - 2026-08-29

Adds the scheduled release-consistency check this repository was
missing, and refreshes the shared conformance gate.

### Added

- `scripts/check_suite_consistency.py` and a scheduled **Release
  Consistency** workflow compare this tree against what is actually
  published on PyPI. A version bumped in the tree and never released
  breaks nothing — the tree is consistent, the tests pass, the changelog
  is written — and only the index disagrees. That has happened three
  times in this suite, each time stranding a security floor that reached
  nobody.
- The check distinguishes the two directions: a tree ahead of the index
  is the expected transient between merging a bump and pushing its tag,
  while a tree *behind* it means a release was cut from somewhere other
  than this branch.

### Changed

- Refreshed `tests/test_suite_conformance.py` to the current canonical
  copy. This repository was carrying a 24-invariant version; the
  twenty-fifth is the one that requires the check added above, so it had
  been conformant only against an older bar.

## [0.0.4] - 2026-08-28

Brings this repository onto the **suite conformance gate**.

### Added

- **`benches/bench_lint_payload.py`** — what linting costs, and how it
  grows. An agent working a folder calls `lint_payload` once per file, and
  a corporate batch is hundreds of `<PmtInf>` blocks, not one.

  Two things it already confirms:

  **Linting is linear.** `us/block` moves **1.04x** between 10 and 5,000
  blocks, so the linter makes one pass over the tree rather than
  re-walking it per rule. Fixtures are all small and would never have
  shown the difference.

  **The entitlement gate refuses before doing the work.** A gated profile
  is refused in **0.006 ms** against **0.33 ms** for the cheapest
  permitted one. That is the right way round: a gate that lints first and
  discards the answer wastes the work *and* leaks timing about rules the
  caller is not entitled to see. It was never measured before.

  Nothing asserts a timing threshold — wall-clock is not comparable
  between machines, and a flaky performance gate teaches people to ignore
  red. CI runs `--quick`, so a benchmark that stops compiling fails the
  build rather than rotting.

- **`tests/test_suite_conformance.py`** — invariants shared by every
  repository in the suite, vendored from one canonical copy and
  checksummed by its own test. Editing the local copy fails by design.

### Changed

- CI lints, formats and runs `benches/` alongside everything else.
- `tomli` (on 3.10) and `packaging` are declared dev dependencies rather
  than relied on transitively via pytest. The conformance gate parses
  `pyproject.toml`, and a gate that silently stops running is worse than
  no gate.
- `tests/test_suite_conformance.py` is excluded from black: it is
  generated, and the suite uses three different line lengths.

## [0.0.3] - 2026-08-21

### Added

- **MCP prompts and resources** for parity across the MCP trinity, so
  this server exposes the same surface shape as its siblings.
- **Optional OpenTelemetry tracing** behind the `[otel]` extra.

### Fixed

- **`cryptography` 50.0.0**, the release that patches the outstanding
  advisory. The previous ceiling made it unresolvable.
- **`mcp` capped below 2.0**, restoring the FastMCP API the server is
  written against.

### Changed

- **Adopted the shared MCP compatibility layer.**
- **A `lockfile` CI job.** `release.yml` installs with poetry and CI did
  not, so a stale `poetry.lock` was undetectable until a release — with
  the tag already public. The same gap turned a sibling package's
  release red at its first step.
- Dependency and GitHub Actions updates consolidated across several
  Dependabot batches.

## [0.0.2] - 2026-07-18

Adds an **optional streamable-HTTP transport** with OAuth 2.1 resource-server
authentication for shared, multi-tenant deployments, and **premium rule-pack
entitlement gating** so higher-tier, licensed clearing profiles can be served
alongside the open baseline. The default transport is unchanged — stdio, one
process per operator, no network surface — and the open baseline profiles stay
unrestricted.

### Added

- **Optional streamable-HTTP transport**:
  `iso20022-bank-profile-mcp --transport=http --bind=HOST:PORT` serves the
  MCP session over HTTP (default `--bind` `127.0.0.1:8080`, loopback-only, so
  exposing it beyond the host is an explicit opt-in). stdio remains the
  default transport.
- **OAuth 2.1 resource-server auth (RFC 9728)** on the HTTP transport: set
  `ISO20022_BANK_PROFILE_OAUTH_ISSUER` and `ISO20022_BANK_PROFILE_OAUTH_AUDIENCE`
  (with optional `ISO20022_BANK_PROFILE_OAUTH_JWKS_URL`, defaulting to
  `<issuer>/.well-known/jwks.json`, and `ISO20022_BANK_PROFILE_OAUTH_SCOPES`)
  to validate `Authorization: Bearer` JWTs against the JWKS, `iss`, `aud`,
  `exp`, `nbf`, and any required scopes. Failures are rejected `401` / `403`
  with an RFC 9728 `WWW-Authenticate` challenge, and protected-resource
  metadata is served at `/.well-known/oauth-protected-resource`. A static
  dev-mode bearer token (`ISO20022_BANK_PROFILE_TOKEN`) remains available as a
  fallback; starting the HTTP transport with **no** auth configured is refused.
  An optional `X-MCP-Tenant` request header is forwarded into the tool-visible
  request context. New runtime dependencies: `pyjwt[crypto]`, `httpx`,
  `starlette`, `uvicorn`.
- **Premium rule-pack entitlement gating**: clearing profiles now carry a
  `tier` — `"open"` (baseline, unrestricted) or `"premium"` (licensed). A
  bundled premium sample profile, `ACME_Premium` (`tier: premium`), ships to
  demonstrate the gate.
  - `list_profiles` now reports each profile's `tier` and a per-caller
    `entitled` boolean.
  - `get_profile` and `lint_payload` on a **premium** profile return a
    `BP_NOT_ENTITLED` error unless the caller is entitled; open profiles are
    always accessible.
  - Entitlement is granted by **either** an OAuth scope on the token
    (`profile:premium` grants every premium profile; `profile:<profile_id>`
    grants one) under the HTTP transport, **or** the
    `ISO20022_BANK_PROFILE_ENTITLEMENTS` environment allowlist
    (comma-/space-separated premium `profile_id` values; `*` grants all) under
    stdio / dev mode. The two sources are ORed.

### Documentation

- New [`docs/transport.md`](https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/blob/main/docs/transport.md)
  covering the HTTP transport and OAuth 2.1 setup.
- [`docs/profiles.md`](https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/blob/main/docs/profiles.md)
  gains an **Entitlement & premium packs** section; the README documents the
  HTTP transport and the concrete entitlement mechanism.

## [0.0.1] - 2026-07-18

Initial release: the bank clearing-profile Model Context Protocol (MCP) server
of the **ISO 20022 MCP Suite** — a fully local, closed-world server that
manages, validates, and serves the bank-specific clearing profiles / rule packs
that sit beyond structural XSD validation. It is a sibling of
`iso20022-readiness-suite-mcp`, which can consume the profiles this server
serves, ahead of the November 2026 ISO 20022 milestones.

### Added

- **4 MCP tools over stdio**, each a pure, local, read-only, idempotent,
  closed-world lookup that returns typed, JSON-serialisable data and an
  `{"error": ...}` payload on any failure (never a traceback):
  - `list_profiles` — list the available clearing profiles as lightweight
    summaries (`profile_id`, `market_practice`, `supported_messages`,
    `rule_count`).
  - `get_profile` — return one clearing profile in full, including its rule
    bodies.
  - `lint_payload` — evaluate a raw payload against a profile and return
    findings.
  - `validate_profile_definition` — validate a bank-supplied profile /
    rule-pack definition (raw JSON).
- **Clearing-profile engine**: bundled JSON baseline profiles (`Generic`,
  `CBPR+`, `SEPA_Instant`, `FedNow`) — open source — with a `register()` seam
  for runtime-loaded premium rule packs. The rule mini-language supports
  `required`, `equals:<v>`, and `if:<elem>=<v>:equals:<v2>` assertions; XML is
  parsed with `defusedxml` only.
- **`iso20022-bank-profile-mcp` console entry point** launching the FastMCP
  server over stdio (`--version` supported).
- **Read-only / closed-world tool annotations**: every tool is marked
  read-only, non-destructive, idempotent, and closed-world (no network, no
  sub-servers).
- **Supply chain**: 100% line + branch coverage gate, ruff + black +
  mypy `--strict` + bandit + interrogate in CI across Python 3.10/3.11/3.12/
  3.13; OpenSSF Scorecard; SLSA Build L3 provenance + PEP 740 sigstore
  attestations on release; CycloneDX 1.6 + SPDX 2.3 + pip-licenses SBOMs on
  every GitHub release; NIST SP 800-218 SSDF practice mapping in
  `SECURITY.md`; MCP registry + Glama directory manifests.

[0.0.9]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/compare/v0.0.8...v0.0.9
[0.0.8]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/compare/v0.0.7...v0.0.8
[0.0.7]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/compare/v0.0.6...v0.0.7
[0.0.6]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/compare/v0.0.5...v0.0.6
[0.0.5]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/compare/v0.0.4...v0.0.5
[0.0.4]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/compare/v0.0.3...v0.0.4
[0.0.3]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/compare/v0.0.2...v0.0.3
[0.0.2]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/releases/tag/v0.0.2
[0.0.1]: https://github.com/sebastienrousseau/iso20022-bank-profile-mcp/releases/tag/v0.0.1
