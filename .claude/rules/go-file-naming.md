---
description: File and package naming convention
paths:
  - "**/*.go"
---

## File naming

- All file names are `snake_case`
- Name files after what they contain, not the package
- One primary type or concern per file

```
device_repository.go     // DeviceRepository interface or implementation
device_lifecycle.go      // DeviceLifecycleService
recording_session.go     // RecordingSession value object
circuit_breaker.go       // CircuitBreaker
```

## Suffix conventions

| Suffix | When to use | Example |
|--------|-------------|---------|
| `_service.go` | Application service | `recording_service.go` |
| `_repository.go` | Repository interface or impl | `device_repository.go` |
| `_handler.go` | HTTP handler | `device_handler.go` |
| `_middleware.go` | HTTP middleware | `auth_middleware.go` |
| `_adapter.go` | Adapter implementation | `adb_adapter.go` |
| `_client.go` | External API client | `management_client.go` |
| `_test.go` | Test file (Go standard) | `device_service_test.go` |
| `errors.go` | Domain/package errors | `errors.go` |
| `doc.go` | Package documentation | `doc.go` |

## Test files

Test files live next to the file they test, same package.

```
device_lifecycle_service.go
device_lifecycle_service_test.go
```

Integration tests use build tags:

```go
//go:build integration
```

## Package naming

- Always `lowercase`, single word, no underscores
- Name the package after its role, not its content type

```
package device      // not devicemodels, not models
package recording   // not recordingservice
package adb         // not adbadapter
package memory      // not memoryrepository
```

## Do not use generic package names

Avoid: `util`, `utils`, `helper`, `helpers`, `common`, `shared`, `misc`
Use a descriptive name instead:

```
pkg/timeutil/    // time helpers
pkg/ctxutil/     // context helpers
pkg/httputil/    // HTTP helpers
pkg/resilience/  // retry, circuit breaker
```
