---
description: Testing conventions — table tests, assertions, mocks, test layers
paths:
  - "**/*_test.go"
---

## Tools

| Concern     | Library                                                               |
|-------------|-----------------------------------------------------------------------|
| Runner      | stdlib `testing`                                                      |
| Assertions  | `github.com/stretchr/testify/assert` (non-fatal) / `require` (fatal) |
| Mocks       | `go.uber.org/mock/gomock`                                             |
| HTTP stubs  | stdlib `net/http/httptest`                                            |
| Logger      | `zap.NewNop().Sugar()` — silences test output                         |

## File placement and package naming

```
internal/app/
├── order_service.go
└── order_service_test.go   ← package order_test (black-box, preferred)
                             ← package order    (white-box, only for unexported)
```

Prefer `package foo_test` for app and adapter layers.
Use `package foo` only when you must access unexported identifiers.

## Table-driven tests

The idiomatic Go pattern for multiple related cases:

```go
func TestOrder_TotalPrice(t *testing.T) {
	tests := []struct {
		name  string
		items []order.Item
		want  int
	}{
		{
			name:  "empty order",
			items: nil,
			want:  0,
		},
		{
			name:  "single item",
			items: []order.Item{{Price: 10}},
			want:  10,
		},
		{
			name:  "multiple items",
			items: []order.Item{{Price: 10}, {Price: 20}},
			want:  30,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			o := order.New(tc.items)
			assert.Equal(t, tc.want, o.TotalPrice())
		})
	}
}
```

Rules:
- Struct field `name string` is always first.
- Always use `t.Run` — never loop without subtests.
- Keep each case in its own struct literal with a blank line between cases.
- Use `tc` (not `tt`) as the loop variable.

## Error path coverage

Every function that returns an error must have at least one error-case test:

```go
{
	name: "repository failure",
	setupFn: func(repo *mocks.MockOrderRepository) {
		repo.EXPECT().Save(gomock.Any(), gomock.Any()).Return(errors.New("db down"))
	},
	wantErr: true,
},
```

Use `require.NoError` (fatal) before accessing the result; use `assert.Error` /
`assert.NoError` for the final error assertion when other checks still matter.

## Assertions

```go
// Fatal — stops test immediately on failure (use before accessing result)
require.NoError(t, err)
require.NotNil(t, result)

// Non-fatal — continues test after failure
assert.Equal(t, expected, actual)
assert.NoError(t, err)
assert.Error(t, err)
assert.ErrorIs(t, err, domain.ErrNotFound)
assert.ErrorContains(t, err, "timeout")
assert.Nil(t, x)
assert.NotNil(t, x)
assert.Len(t, slice, 3)
assert.Contains(t, slice, "item")
assert.True(t, condition)
assert.False(t, condition)
```

Never use bare `if got != want { t.Errorf(...) }` when testify is available.

## Mocks (gomock)

```go
func TestOrderService_Create(t *testing.T) {
	ctrl := gomock.NewController(t) // auto-calls Finish on t.Cleanup

	repo    := mocks.NewMockOrderRepository(ctrl)
	payment := mocks.NewMockPaymentGateway(ctrl)

	repo.EXPECT().
		Save(gomock.Any(), gomock.Any()).
		Return(nil).
		Times(1)

	svc := app.NewOrderService(repo, payment)
	err := svc.Create(context.Background(), validCmd)

	require.NoError(t, err)
}
```

Argument matchers:
- `gomock.Any()` — any value (always use for `context.Context`)
- `gomock.Eq(x)` — exact equality
- `gomock.AssignableToTypeOf(x)` — type match
- `gomock.InAnyOrder(slice)` — unordered slice match

Call count:
- `Times(n)` — exact n calls
- `MinTimes(n)` / `MaxTimes(n)` — bounds
- `AnyTimes()` — use sparingly; prefer explicit counts

Do not call `ctrl.Finish()` manually — `gomock.NewController(t)` registers it
via `t.Cleanup` automatically.

## Test layers

### Domain — no mocks

Domain logic is pure Go; test with real structs, zero mocks.

```go
func TestOrder_Validate(t *testing.T) {
	tests := []struct {
		name    string
		order   order.Order
		wantErr bool
	}{
		{"valid order",    order.Order{ID: "x", Total: 10}, false},
		{"missing ID",     order.Order{Total: 10},          true},
		{"negative total", order.Order{ID: "x", Total: -1}, true},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			err := tc.order.Validate()
			if tc.wantErr {
				assert.Error(t, err)
			} else {
				assert.NoError(t, err)
			}
		})
	}
}
```

### App service — mock every outbound port

Test orchestration, not business logic. Verify call sequences and error propagation.

```go
repo.EXPECT().Get(gomock.Any(), orderID).Return(existing, nil)
payment.EXPECT().Charge(gomock.Any(), existing.Total).Return(nil)
repo.EXPECT().Save(gomock.Any(), gomock.Any()).Return(nil)

err := svc.Checkout(ctx, orderID)
require.NoError(t, err)
```

### Adapter / HTTP client — httptest.Server

Test real HTTP serialisation against a local stub server.

```go
func TestPaymentClient_Charge(t *testing.T) {
	var capturedBody []byte

	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		capturedBody, _ = io.ReadAll(r.Body)
		w.WriteHeader(http.StatusOK)
		json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
	}))
	t.Cleanup(srv.Close)

	client := payment.NewHTTPClient(srv.URL, http.DefaultClient)
	err := client.Charge(context.Background(), 100)

	require.NoError(t, err)
	assert.Contains(t, string(capturedBody), `"amount"`)
}
```

## Shared setup with TestMain

Use `TestMain` for package-level setup that cannot go in `TestXxx`:

```go
func TestMain(m *testing.M) {
	// setup (e.g. start test DB, load fixtures)
	code := m.Run()
	// teardown
	os.Exit(code)
}
```

Do not use `TestMain` just to call `m.Run()` — omit it when there is no real setup.

## Helper functions

Extract repeated construction into helpers; call `t.Helper()` so failures point
to the call site:

```go
func newTestOrder(t *testing.T, opts ...func(*order.Order)) *order.Order {
	t.Helper()
	o := &order.Order{ID: "test-id", Total: 100}
	for _, opt := range opts {
		opt(o)
	}
	return o
}
```

## Logger in tests

```go
logger := zap.NewNop().Sugar()
```

Never pass `nil` where `*zap.SugaredLogger` is expected. Never assert on log
output — test behaviour, not log messages.

## What NOT to do

- Do not use `t.Log` / `t.Fatal` for assertion messages — use testify.
- Do not share state between subtests without `t.Parallel()` awareness.
- Do not make network calls to real external services — stub with httptest or mock.
- Do not test unexported functions via `//go:linkname` or reflection hacks.
- Do not skip cleanup (`srv.Close`, context cancel) — always use `t.Cleanup`.
- Do not write a single mega-test function covering multiple behaviours.
