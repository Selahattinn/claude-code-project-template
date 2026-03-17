---
description: WebSocket handler and streaming conventions
paths:
  - "**/*handler*/**/*.go"
  - "**/*middleware*/**/*.go"
  - "**/*broadcaster*/**/*.go"
---

## WebSocket handler pattern

WebSocket handlers receive `*websocket.Conn` (not `*fiber.Ctx`).
Auth, resource resolution, and upgrade checks are handled by middleware before the handler.

```go
func (h *handler) Handle(conn *websocket.Conn) {
    resource := conn.Locals(constants.ResourceKey).(*domain.Resource)
    clientID := uuid.New().String()

    ch, err := h.service.Subscribe(ctx, resource, clientID)
    if err != nil {
        conn.WriteMessage(websocket.CloseMessage,
            websocket.FormatCloseMessage(websocket.CloseInternalServerErr, "reason"))
        return
    }
    defer h.service.Unsubscribe(resource.ID, clientID)

    // Read loop: detect client disconnect
    closeCh := make(chan struct{})
    go func() {
        defer close(closeCh)
        defer func() {
            if r := recover(); r != nil { /* log */ }
        }()
        for {
            _, _, err := conn.ReadMessage()
            if err != nil {
                return
            }
        }
    }()

    // Write loop: relay data
    for {
        select {
        case data, ok := <-ch:
            if !ok {
                conn.WriteMessage(websocket.CloseMessage,
                    websocket.FormatCloseMessage(websocket.CloseNormalClosure, "source_closed"))
                return
            }
            if err := conn.WriteMessage(websocket.BinaryMessage, data); err != nil {
                return
            }
        case <-closeCh:
            return
        }
    }
}
```

## Rules

- Use `websocket.BinaryMessage` for binary data, `websocket.TextMessage` for JSON
- Always close gracefully: send `CloseMessage` with `FormatCloseMessage` before returning
- Read loop runs in a separate goroutine — write loop stays in the main goroutine
- Add `recover()` in the read goroutine to handle panics during shutdown
- Use buffered channels for client delivery to prevent blocking the broadcaster
- Define close reason constants at package level

## Broadcaster (fan-out) pattern

The broadcaster reads from a single source and distributes to multiple clients:

- Use `sync.RWMutex` to protect the client map
- Non-blocking sends with `select`/`default` — drop frames for slow clients
- Context-managed goroutine lifecycle with a done channel for completion signaling
- `AddClient` / `RemoveClient` / `Stop` methods for lifecycle management
