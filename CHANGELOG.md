# Changelog

All notable changes to this template are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-12-16

### Added

- A Dart workspace: a publishable package (`packages/starter_package`, exponential backoff with jitter as the sample) and a shelf reference server that uses it, with one lockfile.
- A Flutter example app in `example/` that uses the package, with a widget test and a web build.
- The pinned Flutter SDK (3.50.3) as a Docker image, so `make` runs format, analyze, tests and builds without a local Flutter; `LOCAL=1` uses your own.
- The server as an AOT-compiled binary on a `scratch` image, running as a non-root user, with a health check built into the binary.
- CI: gitleaks history scan; Definition of Done, format and analyze; package, server and example tests with a coverage summary; a pub.dev dry run; a web build of the example; a Compose smoke test.
- `docs/publishing.md`, a pub.dev release checklist.
- Everything in [repo-starter](https://github.com/taiwoteni/repo-starter): README skeleton, decision records, failure modes, case study, progress log, pre-commit with gitleaks.
