---
description: Zap SugaredLogger usage convention
paths:
  - "**/*.go"
---

Always use `*zap.SugaredLogger`. Never use fmt.Println, log.Printf, or slog.

Structured logging with key-value pairs:
```go
logger.Infow("device initialized",
    "device_id", deviceID,
    "device_type", deviceType,
    "state", state,
)

logger.Errorw("recording failed",
    "device_id", deviceID,
    "session_id", sessionID,
    "error", err,
)
```

Log level guidelines:
- Errorw — operation failed AND cannot auto-recover
- Warnw  — auto-recoverable failure or degraded operation
- Infow  — significant state change (device connected, recording started, etc.)
- Debugw — detailed flow (shell commands, frame counts, retry attempts)

Standard field names (use these consistently):
  "device_id", "device_type", "session_id", "recording_id",
  "correlation_id", "error", "duration", "method", "path", "status"

When a component holds a logger, store it as `*zap.SugaredLogger` field named `logger`.
Pass logger via constructor — never use a global logger directly in business logic.

```go
type myService struct {
    logger *zap.SugaredLogger
}

func New(logger *zap.SugaredLogger) *myService {
    return &myService{logger: logger}
}
```
