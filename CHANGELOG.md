# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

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
