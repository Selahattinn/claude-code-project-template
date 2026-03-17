---
description: HTTP handler structure convention
paths:
  - "**/*handler*/**/*.go"
  - "**/*handler*.go"
---

## REST handler flow

Every REST handler must follow this exact order:

1. Get resource from context (if needed — set by middleware)
2. Parse request body
3. Validate parsed DTO
4. Execute business logic — always pass context
5. Return response helper

```go
func (h *itemHandler) Create(c *fiber.Ctx) error {
    // 1. Get resource from context (set by middleware)
    resource := c.Locals(constants.ResourceKey).(*domain.Resource)

    // 2. Parse
    var dto request.CreateItemRequest
    if err := c.BodyParser(&dto); err != nil {
        return response.HandleBodyParserErrorResponse(c, err)
    }

    // 3. Validate
    if vErr := validate(dto); vErr != nil {
        return response.HandleValidationErrorResponse(c, vErr)
    }

    // 4. Execute — always pass context
    result, err := h.service.Create(c.Context(), dto)
    if err != nil {
        return response.HandleErrorResponse(c, err)
    }

    // 5. Respond
    return response.HandleSuccessResponse(c, result)
}
```

## WebSocket handler flow

WebSocket handlers receive an upgraded `*websocket.Conn` instead of `*fiber.Ctx`.
Auth, session resolution, and upgrade check happen in middleware before the handler.

```go
func (h *handler) Handle(conn *websocket.Conn) {
    // 1. Get resource from context (set by middleware)
    resource := conn.Locals(constants.ResourceKey).(*domain.Resource)

    // 2. Subscribe to data source
    ch, err := h.service.Subscribe(context.Background(), resource, clientID)
    if err != nil {
        conn.WriteMessage(websocket.CloseMessage,
            websocket.FormatCloseMessage(websocket.CloseInternalServerErr, "reason"))
        return
    }
    defer h.service.Unsubscribe(resource.ID, clientID)

    // 3. Read loop in goroutine (detects client disconnect)
    // 4. Write loop in main goroutine (relays data to client)
}
```

## Rules

- Handlers never contain business logic — delegate to services
- Always pass context to service/domain calls
- Resources always come from context (injected by middleware), never fetched directly in handler
- Handlers are defined as methods on a private struct
- Use `response.HandleErrorResponse` / `HandleBodyParserErrorResponse` / `HandleValidationErrorResponse` — never write raw JSON
