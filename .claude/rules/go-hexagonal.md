---
description: Hexagonal architecture (Ports & Adapters) rules
paths:
  - "**/*.go"
---

## Layer structure

```
internal/
├── domain/      ← Core business logic. Zero external dependencies.
├── port/
│   ├── inbound/  ← What the app offers (use case interfaces)
│   └── outbound/ ← What the app needs (dependency interfaces)
├── app/         ← Application services. Implements inbound ports. Uses outbound ports.
└── adapter/
    ├── inbound/  ← Primary adapters: HTTP, WebSocket, Scheduler
    └── outbound/ ← Secondary adapters: DB, external APIs, third-party tools
```

## Dependency rule

Dependencies always point **inward**. Outer layers know about inner layers, never the reverse.

```
adapter → app → domain
adapter → port
app     → port
domain  → nothing
```

```go
// CORRECT — app layer depends on port (interface), not adapter (concrete)
package app

import "github.com/org/project/internal/port/outbound"

type OrderService struct {
    repo    outbound.OrderRepository  // interface from port layer
    payment outbound.PaymentGateway  // interface from port layer
}

// WRONG — app layer importing infrastructure
import "github.com/org/project/internal/adapter/outbound/postgres"

type OrderService struct {
    repo *postgres.OrderRepository  // concrete adapter — breaks dependency rule
}
```

## Domain layer rules

- Zero imports from `internal/adapter/`, `internal/port/`, or any third-party library
- Only allowed imports: Go stdlib
- No framework tags (`json`, `validate`, `db`) on domain entities
- No interface embedding from outside the domain
- All business rules live here — app and adapter layers contain no business logic

```go
// CORRECT — pure domain entity
package order

type Order struct {
    id     OrderID
    state  State
    amount Money
}

func (o *Order) Confirm() error {
    return o.state.TransitionTo(StateConfirmed)
}

// WRONG — domain importing infrastructure
import "github.com/some/framework"

type Order struct {
    ID string `json:"id"` // framework tag in domain — violation
}
```

## Port layer rules

- Contains **interfaces only** — no structs, no logic, no implementations
- Inbound ports are owned by the app layer (use cases the app exposes)
- Outbound ports are owned by the app layer (dependencies the app requires)
- May import domain types — nothing else

```go
// port/outbound/order_repository.go
package outbound

type OrderRepository interface {
    Save(ctx context.Context, o *order.Order) error
    Get(ctx context.Context, id order.OrderID) (*order.Order, error)
    ListAll(ctx context.Context) ([]*order.Order, error)
    Delete(ctx context.Context, id order.OrderID) error
}

// port/inbound/order_service.go
package inbound

type OrderService interface {
    Create(ctx context.Context, cmd CreateOrderCommand) (*order.Order, error)
    Cancel(ctx context.Context, id order.OrderID) error
}
```

## Application service rules

- Implements inbound port interfaces
- Orchestrates domain entities and outbound ports
- Contains **no business rules** — delegates to domain
- Contains **no infrastructure code** — delegates to outbound ports
- All methods accept `context.Context` as first argument

```go
package app

type orderService struct {
    repo    outbound.OrderRepository
    payment outbound.PaymentGateway
    pub     outbound.EventPublisher
}

func (s *orderService) Create(ctx context.Context, cmd inbound.CreateOrderCommand) (*order.Order, error) {
    o, err := order.New(cmd.CustomerID, cmd.Amount) // domain logic — lives in entity
    if err != nil {
        return nil, err
    }

    if err := s.payment.Authorize(ctx, o.Amount()); err != nil { // outbound port
        return nil, err
    }

    s.pub.Publish(ctx, event.OrderCreated{OrderID: o.ID()}) // outbound port
    return o, s.repo.Save(ctx, o)                           // outbound port
}
```

## Adapter layer rules

- Inbound adapters (HTTP, Scheduler, WS) call application services via **inbound port interfaces only**
- Outbound adapters implement **outbound port interfaces**
- Adapters may import third-party libraries freely — that is their job
- DTOs and mappers live in the inbound adapter — domain types never leak to HTTP responses
- No business logic in adapters — if logic creeps in, it belongs in domain or app layer

```go
// inbound adapter — calls app via interface, maps DTO to/from domain
type orderHandler struct {
    svc inbound.OrderService // inbound port interface
}

func (h *orderHandler) Create(c *fiber.Ctx) error {
    var dto request.CreateOrderRequest
    // ... parse, validate
    o, err := h.svc.Create(c.Context(), toCommand(dto)) // inbound port
    if err != nil {
        return response.HandleErrorResponse(c, err)
    }
    return response.HandleSuccessResponse(c, toResponse(o)) // DTO mapping here
}

// outbound adapter — implements port interface, pure infrastructure
type stripeGateway struct {
    client *stripe.Client
}

func (g *stripeGateway) Authorize(ctx context.Context, amount Money) error {
    // pure infrastructure: call Stripe API
    _, err := g.client.PaymentIntents.New(&stripe.PaymentIntentParams{
        Amount: stripe.Int64(amount.Cents()),
    })
    return err
}
```

## Cross-layer communication via events

State changes in the domain emit domain events. Adapters subscribe through the EventPublisher port — they never call each other directly.

```
domain.Order.Confirm()
  → emits OrderConfirmed event
    → app publishes via outbound.EventPublisher
      → eventbus adapter fans out to:
          → NotificationAdapter (sends email)
          → WebSocket hub adapter (pushes to clients)
          → AnalyticsAdapter (records metric)
```
