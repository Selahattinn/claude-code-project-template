## Godoc comments on all exported functions

Every exported function and method must have a godoc-style comment.
The comment starts with the function name and describes what it does.

```go
// FunctionName does something specific.
func FunctionName() {
```

```go
// MethodName performs a specific action on the receiver.
func (r *Receiver) MethodName() error {
```

Rules:
- Comment must start with the exact function/method name
- Use a complete sentence ending with a period
- Describe **what** the function does, not **how**
- Place the comment directly above the `func` line with no blank line between them

Do not add godoc comments to unexported (lowercase) functions unless the logic is non-obvious.

## Constructor comments

Every constructor (`New*` function) must have a godoc comment that states what it creates and briefly describes its dependencies.

```go
// NewService creates a new service with the given repository and logger.
func NewService(repo Repository, logger *zap.SugaredLogger) *service {
```

```go
// NewClient creates a new HTTP client configured with the provided base URL
// and timeout settings.
func NewClient(baseURL string, timeout time.Duration) *client {
```

Rules:
- First line: `// NewXxx creates a new ...`
- Mention key dependencies when they clarify the constructor's purpose
- Multi-line comments are fine for constructors with many parameters
- The comment must be a complete sentence ending with a period
