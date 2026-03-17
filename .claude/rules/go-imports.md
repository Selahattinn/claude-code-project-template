---
description: Go import ordering convention
paths:
  - "**/*.go"
---

Go imports must be grouped in this exact order, separated by blank lines:

1. stdlib
2. third-party
3. project (the module path from `go.mod`)

```go
import (
    "context"
    "fmt"
    "time"

    "github.com/gofiber/fiber/v2"
    "go.uber.org/zap"

    "github.com/org/project/internal/domain"
    "github.com/org/project/pkg/response"
)
```

When a third-party package name collides with a project package, use a prefix alias:

```go
import (
    pkgi18n "github.com/org/project/pkg/i18n"
)
```
