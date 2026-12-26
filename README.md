# Railway Resource Detector for OpenTelemetry Go

This module detects [resource](https://opentelemetry.io/docs/specs/otel/resource/sdk/)
attributes available when a Go application is running on [Railway](https://railway.com).

## Installation

```bash
go get -u github.com/kartikgola/opentelemetry-resource-detector-railway
```

## Usage

```go
package main

import (
	"context"
	"log"

	"github.com/kartikgola/opentelemetry-resource-detector-railway"
	"go.opentelemetry.io/otel/sdk/resource"
	sdktrace "go.opentelemetry.io/otel/sdk/trace"
)

func main() {
	res, err := resource.New(
		context.Background(),
		resource.WithDetectors(railway.NewResourceDetector()),
		resource.WithFromEnv(), // last, so OTEL_* variables take precedence
	)
	if err != nil {
		log.Fatal(err)
	}

	tp := sdktrace.NewTracerProvider(sdktrace.WithResource(res))
	defer tp.Shutdown(context.Background())
}
```

`Detect` returns an empty resource, with no error, when the process is not
running on Railway.

Options passed to `resource.New` later win. Keep `resource.WithFromEnv()` after
the detector, otherwise `RAILWAY_SERVICE_NAME` overrides a custom
`OTEL_SERVICE_NAME` or `OTEL_RESOURCE_ATTRIBUTES`.

### Compatibility

OpenTelemetry Go reports a `conflicting Schema URL` error when merging
resources built against different semantic-conventions versions. This module
uses the same version as the SDK release it requires (semconv v1.45.0,
`go.opentelemetry.io/otel/sdk` v1.48.0). If you see that error after upgrading
the SDK, check for a newer release of this module.

## Attributes

The detector reads Railway's [provider-injected environment
variables](https://docs.railway.com/variables/reference) and reports the
following resource attributes when the corresponding variable is set:

| Resource Attribute | Railway Environment Variable | Example Value |
| --- | --- | --- |
| `cloud.provider` | _(always set to `railway`)_ | `railway` |[^1]
| `cloud.region` | `RAILWAY_REPLICA_REGION` | `us-west1` |
| `service.namespace` | `RAILWAY_PROJECT_NAME` | `my-project` |
| `service.name` | `RAILWAY_SERVICE_NAME` | `my-service` |
| `service.version` | `RAILWAY_GIT_COMMIT_SHA`, or `RAILWAY_DEPLOYMENT_ID` when there is no commit SHA | `e613495...` |
| `service.instance.id` | `RAILWAY_REPLICA_ID` | `9d2f...` |
| `deployment.environment.name` | `RAILWAY_ENVIRONMENT_NAME` | `production` |
| `deployment.id` | `RAILWAY_DEPLOYMENT_ID` | `f47a...` |
| `vcs.ref.head.revision` | `RAILWAY_GIT_COMMIT_SHA` | `e613495...` |
| `vcs.ref.head.name` | `RAILWAY_GIT_BRANCH` | `main` |
| `vcs.ref.head.type` | _(always `branch` when `RAILWAY_GIT_BRANCH` is set)_ | `branch` |
| `vcs.repository.name` | `RAILWAY_GIT_REPO_NAME` | `my-repo` |
| `vcs.owner.name` | `RAILWAY_GIT_REPO_OWNER` | `my-org` |
| `vcs.provider.name` | _(always `github` when `RAILWAY_GIT_REPO_OWNER` is set)_ | `github` |
| `railway.project.id` | `RAILWAY_PROJECT_ID` | `2b6b...` |
| `railway.environment.id` | `RAILWAY_ENVIRONMENT_ID` | `9c1a...` |
| `railway.service.id` | `RAILWAY_SERVICE_ID` | `7e4d...` |

`railway.project.id`, `railway.environment.id`, and `railway.service.id` have
no equivalent generic semantic convention. Unlike the `*_NAME` variables
they're derived alongside, these IDs are stable across renames and can be
used to link telemetry back to the Railway dashboard/API.

The following Railway environment variables are intentionally not mapped:
networking configuration (`RAILWAY_PUBLIC_DOMAIN`, `RAILWAY_PRIVATE_DOMAIN`,
`RAILWAY_TCP_PROXY_*`), storage configuration (`RAILWAY_VOLUME_*`), the
internal rollback pointer `RAILWAY_SNAPSHOT_ID`, and the free-form
`RAILWAY_GIT_COMMIT_MESSAGE` / `RAILWAY_GIT_AUTHOR` variables. See
[doc.go](./doc.go) for the full reasoning.

The `vcs.*` attributes are still Release Candidate stability upstream, not
yet Stable, and have been renamed before - expect they could change again in
a future semantic-conventions release.

[^1]: `railway` isn't one of the well-known values in the `cloud.provider`
registry (`aws`, `gcp`, `azure`, `heroku`, ...). The specification allows a
custom value when the provider isn't listed, which is what's used here.

## Useful links

- For more on resource semantic conventions, visit <https://opentelemetry.io/docs/specs/semconv/resource/>
- For the full list of Railway environment variables, visit <https://docs.railway.com/variables/reference>
- For more information on OpenTelemetry, visit <https://opentelemetry.io/>
- For more about OpenTelemetry Go, visit <https://github.com/open-telemetry/opentelemetry-go>

## License

MIT - See [LICENSE](./LICENSE) for more information.
