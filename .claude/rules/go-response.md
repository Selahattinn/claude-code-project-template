---
description: HTTP response format convention
paths:
  - "**/*.go"
---

Response envelope structs:

```go
type SuccessResponse struct {
    Status    string `json:"status"`
    Timestamp int64  `json:"timestamp"`
    Data      any    `json:"data"`
}

type ErrorResponse struct {
    Status    string      `json:"status"`
    Timestamp int64       `json:"timestamp"`
    Error     ErrorDetail `json:"error"`
}

type ErrorDetail struct {
    Code    string `json:"code"`
    Message string `json:"message"`
    Detail  string `json:"detail,omitempty"`
}

type ValidationErrorResponse struct {
    Status     string           `json:"status"`
    Timestamp  int64            `json:"timestamp"`
    Error      ErrorDetail      `json:"error"`
    Attributes []ErrorAttribute `json:"attributes"`
}

type ErrorAttribute struct {
    Name    string `json:"name"`
    Message string `json:"message"`
}
```

All HTTP responses must use the project's response helpers. Never write raw JSON or call the framework's JSON method directly in handlers.

Success responses:
  HandleSuccessResponse(c, data)  // HTTP 200

Error responses:
  HandleErrorResponse(c, err)                    // Extracts ErrorBag, maps to HTTP status
  HandleBodyParserErrorResponse(c, err)           // HTTP 400 for body parse failures
  HandleValidationErrorResponse(c, errors)        // HTTP 422 for validation failures

Every response envelope includes:
  - status    string  — "success" or "error"
  - timestamp int64   — time.Now().UnixNano()
  - data      any     — payload (success only)
  - error     object  — code + message + detail (error only)

Error messages are automatically translated via i18n using the request-scoped localizer.
The error code string is used as the i18n message ID.
If translation is unavailable, the fallback message from ErrorBag is returned.
