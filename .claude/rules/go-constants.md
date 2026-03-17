---
description: Typed constants convention
paths:
  - "**/*.go"
---

All enum-like values must be typed constants with accessor methods.

```go
// String-based enum
type Status string

func (s Status) String() string { return string(s) }

const (
    StatusActive   Status = "ACTIVE"
    StatusInactive Status = "INACTIVE"
)
```

```go
// Int-based enum
type Priority int

func (p Priority) Int() int { return int(p) }

const (
    PriorityLow Priority = iota
    PriorityMedium
    PriorityHigh
)
```

Rules:
- Never use raw int/string literals for domain values — always a named constant
- Group constants by domain in separate files
- Context/Locals keys are always constants (never inline strings)
- String enums implement `String()` method
- Int enums implement `Int()` method
- Locals keys use plain `string` constants grouped in a dedicated file (e.g. `pkg/constants/context_keys.go`):

```go
const (
    LocalizerKey = "localizer"
    SessionKey   = "session"
    RequestIDKey = "requestid"
)
```
