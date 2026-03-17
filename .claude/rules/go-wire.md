---
description: Google Wire dependency injection conventions
paths:
  - "**/wire.go"
  - "**/wire_gen.go"
---

## File layout

Wire files live in the application entry point directory (e.g. `cmd/server/`):

```
cmd/server/
├── wire.go       ← manual: build tag + injector functions
├── wire_gen.go   ← auto-generated: never edit by hand
├── main.go
└── server.go
```

## wire.go structure

```go
//go:build wireinject

//go:generate wire

package main

import (
    "github.com/google/wire"
)

var handlerProviders = wire.NewSet(
    handler.NewItemHandler,
    handler.NewUserHandler,
)

var allProviders = wire.NewSet(
    handlerProviders,
)

func InitRoute(
    logger *zap.SugaredLogger,
    service inbound.Service,
    devMode bool,
) route.Route {
    wire.Build(allProviders, route.NewRoute)
    return nil
}
```

## Rules

- `wire.go` must have `//go:build wireinject` build tag
- `//go:generate wire` directive must be present
- Never edit `wire_gen.go` manually — run `go generate ./cmd/server/`
- Group providers by layer: `handlerProviders`, `serviceProviders`, etc.
- Injector functions accept runtime values (logger, config) and return composed types
- Constructors must follow `NewXxx` convention and return concrete types
