# {{PROJECT_NAME}}

[![CI](https://github.com/{{OWNER}}/{{REPO}}/actions/workflows/ci.yml/badge.svg)](https://github.com/{{OWNER}}/{{REPO}}/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

{{DESCRIPTION}}

## The problem

<!-- Two sentences: what goes wrong without this, and for whom. -->

## Architecture

```mermaid
flowchart LR
    app([Your app]) --> pkg[starter_package]
    example([example/ Flutter app]) --> pkg
    pkg -->|HTTP| server[Reference server]
```

| Folder | What it is |
| --- | --- |
| `packages/starter_package/` | The package published to pub.dev |
| `server/` | The reference server, on shelf |
| `example/` | A Flutter app that uses the package |

More detail in [docs/architecture.md](docs/architecture.md).

## Quick start

Needs Docker. Nothing else: the Flutter SDK runs in a container.

```sh
git clone https://github.com/{{OWNER}}/{{REPO}}.git
cd {{REPO}}
cp .env.example .env
make sdk     # once: builds the pinned Flutter SDK image
make up      # the server, at http://localhost:8080
make test
```

To run the example app on a phone or a desktop, use a local Flutter SDK of the version in `example/pubspec.yaml`:

```sh
cd example && flutter run
```

## The number

<!-- One hard number: a benchmark, a tested invariant, or a measured latency. -->

| Metric | Result | How it was measured |
| --- | --- | --- |
| | | Machine, conditions, and the exact command |

## Failure modes and limits

<!-- The two or three that matter most. The full list is in docs/failure-modes.md. -->

See [docs/failure-modes.md](docs/failure-modes.md).

## Decisions

Recorded in [docs/decisions/](docs/decisions/), one file per decision.

## Future work

<!-- Anything from the "won't build" list goes here, not into the code. -->

## Licence

[MIT](LICENSE)
