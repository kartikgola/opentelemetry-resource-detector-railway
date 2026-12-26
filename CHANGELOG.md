# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.3.0] - 2026-12-26

### Added

- `service.version` attribute, derived from `RAILWAY_GIT_COMMIT_SHA` with
  `RAILWAY_DEPLOYMENT_ID` as a fallback. This matches the value Railway sets
  in `OTEL_SERVICE_VERSION`, which the Go SDK does not read.

### Changed

- Upgraded to `go.opentelemetry.io/otel` v1.48.0 and semantic conventions
  v1.45.0. The minimum supported Go version is now 1.26.
- Documented passing `resource.WithFromEnv()` after the detector so that
  `OTEL_SERVICE_NAME` takes precedence.

### Fixed

- `conflicting Schema URL` error when combining the detector with
  `resource.WithTelemetrySDK()` or `resource.Default()` on SDK v1.48.0.

## [0.2.0] - 2026-07-25

### Added

- `vcs.ref.head.type` attribute (always `"branch"`, derived from `RAILWAY_GIT_BRANCH`).
- `vcs.provider.name` attribute (always `"github"`, derived from `RAILWAY_GIT_REPO_OWNER`).
- CI workflow running tests and lint on every push and pull request.

### Changed

- Documented that `cloud.provider` is an intentional custom value and that
  the `vcs.*` attributes are still Release Candidate stability upstream.

## [0.1.0]

- Initial release: detects `cloud.*`, `service.*`, `deployment.*`, `vcs.*`,
  and `railway.*` resource attributes from Railway's provider-injected
  environment variables.
