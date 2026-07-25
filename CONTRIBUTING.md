# Contributing

## Setup

```bash
go mod download
```

## Before sending a PR

```bash
go test ./...
golangci-lint run ./...
```

CI runs both on every push and PR, so keep them green locally first.

## Adding a new attribute

1. Map the Railway env var to an attribute in `envAttrs` (or a standalone
   `if` in `Detect`, for attributes with a fixed value) in `railway.go`.
2. Add a test case in `railway_test.go`.
3. Add a row to the attributes table in `README.md` and to the list in
   `doc.go`.
4. Add an entry under `## [Unreleased]` in `CHANGELOG.md`.

## Releasing

```bash
./pre_release.sh <new-version>   # e.g. ./pre_release.sh 0.2.0
git push origin main --tags
```
