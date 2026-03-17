---
description: Mock generation and usage convention
paths:
  - "**/*.go"
---

Tool: `mockgen` from `uber-go/mock`.

## What to mock

Only port interfaces are mocked — never domain entities or concrete adapter structs.

```go
// CORRECT — mock the port interface
repo := mocks.NewMockOrderRepository(t)

// WRONG — mocking a concrete type
repo := mocks.NewMockPostgresRepository(t)
```

## go:generate placement

The directive lives in the port interface file itself, not in the test file.

```go
// port/outbound/order_repository.go
//go:generate mockgen -source=order_repository.go -destination=mocks/order_repository.go -package=mocks
package outbound

type OrderRepository interface {
    Save(ctx context.Context, o *order.Order) error
    Get(ctx context.Context, id order.OrderID) (*order.Order, error)
}
```

## Mock location

Generated mocks go to a `mocks/` subdirectory next to the port file.

```
internal/port/
├── outbound/
│   ├── order_repository.go
│   ├── payment_gateway.go
│   └── mocks/
│       ├── order_repository.go   ← generated
│       └── payment_gateway.go    ← generated
└── inbound/
    ├── order_service.go
    └── mocks/
        └── order_service.go      ← generated
```

## Naming

Use mockgen default: `MockXxx`. Do not rename or alias.

## Usage in tests

Mocks are only imported in `_test.go` files — never in production code.

```go
// order_service_test.go
import (
    "testing"

    "go.uber.org/mock/gomock"

    "github.com/org/project/internal/port/outbound/mocks"
)

func TestOrderService_Create(t *testing.T) {
    ctrl := gomock.NewController(t)

    repo := mocks.NewMockOrderRepository(ctrl)
    payment := mocks.NewMockPaymentGateway(ctrl)

    repo.EXPECT().Save(gomock.Any(), gomock.Any()).Return(nil)
    payment.EXPECT().Authorize(gomock.Any(), gomock.Any()).Return(nil)

    svc := app.NewOrderService(repo, payment)
    err := svc.Create(context.Background(), cmd)

    assert.NoError(t, err)
}
```

## Regenerate all mocks

```bash
go generate ./...
```
