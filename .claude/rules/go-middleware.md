---
description: Fiber middleware conventions
paths:
  - "**/*middleware*/**/*.go"
  - "**/*middleware*.go"
---

## Middleware signature

Every middleware is a function that returns `fiber.Handler`:

```go
// Simple middleware (no dependencies)
func AuthMiddleware() fiber.Handler {
    return func(c *fiber.Ctx) error {
        // ...
        return c.Next()
    }
}

// Middleware with dependencies (injected at setup)
func SessionMiddleware(svc inbound.SessionService) fiber.Handler {
    return func(c *fiber.Ctx) error {
        // ...
        return c.Next()
    }
}
```

## Rules

- Always call `c.Next()` on the success path to continue the chain
- On error, return early with `response.HandleErrorResponse` — never call `c.Next()`
- Use `c.Locals(constants.Key, value)` to inject values into the request context
- Always use typed constants from `pkg/constants` for locals keys — never inline strings
- File naming: `<name>_middleware.go` (e.g. `auth_middleware.go`)
- Godoc must describe what the middleware does and what it stores in locals

## Middleware categories

**Global middleware** — applied to all routes (CORS, request ID, logger, localizer, validator).

**Route-scoped middleware** — applied to specific route groups (auth, resource resolution, upgrade checks).

## Middleware ordering

Order matters. Route-scoped middleware chain example:

```go
app.Use("/resource/:id", middleware.AuthMiddleware())
app.Use("/resource/:id", middleware.ResourceMiddleware(service))
app.Use("/resource/:id", middleware.WebSocketUpgradeMiddleware())
app.Get("/resource/:id", websocket.New(handler.Handle))
```
