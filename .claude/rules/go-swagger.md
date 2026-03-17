---
description: Swagger/swag annotation convention for API documentation
paths:
  - "**/*handler*.go"
  - "**/*router*.go"
  - "**/*route*.go"
  - "**/main.go"
---

Every handler method MUST have swag annotations directly above the function signature. Use the `swaggo/swag` comment format.

Required annotations per handler:

```go
// Create godoc
// @Summary      Create a new item
// @Description  Creates a new item under the given resource
// @Tags         items
// @Accept       json
// @Produce      json
// @Param        resourceId  path      string                    true  "Resource ID"
// @Param        body        body      request.CreateItemRequest true  "Request body"
// @Success      200         {object}  response.SuccessResponse{data=resource.ItemResponse}
// @Failure      400         {object}  response.ErrorResponse
// @Failure      422         {object}  response.ValidationErrorResponse
// @Failure      500         {object}  response.ErrorResponse
// @Router       /resources/{resourceId}/items [post]
func (h *itemHandler) Create(c *fiber.Ctx) error {
```

Rules:
- `@Summary` — short, imperative verb phrase (e.g. "Create a new item", "List all devices")
- `@Description` — one sentence expanding on the summary; omit if summary is self-explanatory
- `@Tags` — group name matching the resource (lowercase plural: `items`, `devices`, `sessions`)
- `@Accept` and `@Produce` — always `json`
- `@Param` — one line per path param, query param, and body; use the request DTO type for body
- `@Success` — use `response.SuccessResponse{data=<ResourceType>}` for the envelope
- `@Failure` — include 400, 422, and 500 at minimum; add 401/404 if applicable
- `@Router` — must match the actual route path and HTTP method exactly

For list endpoints returning arrays:
```go
// @Success 200 {object} response.SuccessResponse{data=[]resource.ItemResponse}
```

General API info annotation goes in `main.go` or a dedicated `docs.go`:
```go
// @title           Service API
// @version         1.0
// @description     API description

// @host            localhost:8080
// @BasePath        /api/v1

// @schemes         http https
```

Do NOT:
- Skip annotations on any public handler
- Use raw struct literals instead of DTO type references
- Forget to update annotations when route paths or request/response types change
- Add `@Security` unless the endpoint actually requires auth middleware
