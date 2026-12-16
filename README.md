# template-flutter-package

[![CI](https://github.com/taiwoteni/template-flutter-package/actions/workflows/ci.yml/badge.svg)](https://github.com/taiwoteni/template-flutter-package/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A template for a Dart package with a Flutter example app and a reference server, built on [repo-starter](https://github.com/taiwoteni/repo-starter). The package is ready for pub.dev, the server ships as a small container, and CI checks all of it, including a publish dry run.

## Use it

```sh
gh repo create my-package --template taiwoteni/template-flutter-package --public --clone
cd my-package
./scripts/init.sh     # name, description, owner and Dart package name; deletes itself
pre-commit install
make sdk              # once: the pinned Flutter SDK as a Docker image
make test             # package, server and example tests
make up               # the server in Compose, at http://localhost:8080
```

## What's inside

Everything in repo-starter, plus:

| Piece | Details |
| --- | --- |
| Layout | A Dart workspace with one lockfile: `packages/starter_package/` (published) and `server/`. `example/` is a Flutter app beside it, with its own lockfile, so the server image builds with plain Dart |
| Package | Pure Dart, so it works in Flutter apps, on servers and in CLI tools. The sample is exponential backoff with jitter, with tests |
| Server | shelf, with `GET /health/live` and a sample route that uses the package. Errors are RFC 9457 problem details. Tests call the handler directly, plus one over a real socket |
| Example app | Flutter, using the package, with a widget test. Android, iOS and web folders included |
| Flutter SDK | Pinned once, in `example/pubspec.yaml` (`environment: flutter`). `make` runs it from a Docker image that `make sdk` builds; `LOCAL=1` uses your own install instead |
| Analysis | `lints` recommended set plus strict casts, inference and raw types, and stricter rules such as `unawaited_futures` and `avoid_dynamic_calls`; Flutter's lints for the example |
| Container | The server compiled ahead of time onto a `scratch` image: no shell, no SDK, not root. The binary has a `healthcheck` mode for Compose |
| Publishing | `make publish-check` runs `dart pub publish --dry-run`; [docs/publishing.md](docs/publishing.md) is the release checklist |

## Commands

| Command | What it does |
| --- | --- |
| `make sdk` | Build the pinned Flutter SDK image (once per Flutter version) |
| `make up` / `make down` | Build and start the server in Compose, waiting for its health check / stop it |
| `make test` | Package tests with coverage, server tests, example widget tests |
| `make lint` / `make format` | Definition of Done check, `dart format` check and `dart analyze` / apply formatting |
| `make publish-check` | pub.dev dry run of the package |
| `make build-example` | Build the example app for the web |
| `make smoke` | The server in Compose: call it, restart it, tear it down |
| `make bench` / `make seed` | Placeholders |

Add `LOCAL=1` to any of them to use the `flutter` and `dart` on your PATH instead of Docker.

## CI

Three jobs on every push:

- A gitleaks scan of the full history.
- Analyze, test and publish dry run: installs the pinned Flutter, then the Definition of Done check, format and analyze, all tests with the package's line coverage in the run summary, the pub.dev dry run, and a web build of the example.
- A Compose smoke test of the server image.

## Pinned versions

Checked against each project's latest release on 16 Dec 2026.

| Tool | Version |
| --- | --- |
| Flutter / Dart | 3.50.3 / 3.14.3 |
| `dart` image (server build) | 3.14.3, matching the Dart in Flutter 3.50.3 |
| Debian (SDK image) | trixie-20261123-slim |
| shelf / shelf_router | 1.4.3 / 1.1.5 |
| test / lints / flutter_lints | 1.34.0 / 6.1.0 / 6.0.0 |
| http (server tests) | 1.7.0 |
| `subosito/flutter-action` | v2 |

No ready-made Flutter 3.50.3 image existed on the day, so `tool/flutter.Dockerfile` builds one from the release tag. That also gives a native arm64 SDK on Apple silicon, which Flutter's Linux download doesn't.

Dependabot proposes pub, Actions and image updates weekly, two days after release. It leaves Dart image minor and major upgrades to be done by hand, together with Flutter.

## Licence

[MIT](LICENSE)
