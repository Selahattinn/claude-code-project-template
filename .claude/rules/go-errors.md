---
description: Custom error type convention
paths:
  - "**/*.go"
---

The project uses a custom `ErrorBag` type for all domain/business errors:

```go
type ErrCode string

func (c ErrCode) String() string { return string(c) }

type ErrorBag struct {
    Code       ErrCode
    Cause      error
    HTTPStatus int
}
```

Never use `errors.New()` or `fmt.Errorf()` for business/domain errors.
Always use `ErrorBag`, which carries:
  - Code       ErrCode — string error code (e.g. "NOT_FOUND")
  - HTTPStatus int     — HTTP status code (defaults to 500 if omitted)
  - Cause      error   — original underlying error (can be nil)

There is no `Message` field — user-facing messages come from i18n translations.

Construct via the factory function:

```go
// httpStatus is optional — omit it to default to 500
NewError(code, cause, httpStatus ...int)
```

Error codes are defined as typed string constants in `internal/domain/errors.go`.
Always use the constant, never a raw string:

```go
// Default 500
return domain.NewError(domain.UnexpectedErrCode, err)

// Explicit status
return domain.NewError(domain.NotFoundErrCode, nil, http.StatusNotFound)

// With cause and explicit status
return domain.NewError(domain.SessionServiceErrCode, err, http.StatusServiceUnavailable)
```

`errors.New()` and `fmt.Errorf()` are only acceptable inside stdlib-level utilities that have no domain meaning,
or as the `cause` argument to `NewError`.
