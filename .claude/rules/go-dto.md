---
description: DTO naming and structure convention
paths:
  - "**/*dto*/**/*.go"
  - "**/*request*.go"
  - "**/*response*.go"
  - "**/*resource*.go"
---

Request DTOs:
- Always use `json` tags + `validate` tags together
- Place in request/ package

```go
type CreateItemRequest struct {
    Name string `json:"name" validate:"required,min=1,max=100"`
    Tags []string `json:"tags" validate:"omitempty,dive,min=1"`
}
```

Response DTOs:
- Use `json` tags with `omitempty` for optional/nullable fields
- Place in resource/ or response/ package
- Use constructor functions named `New*Response` or `New*Resource`

```go
type ItemResponse struct {
    ID       string       `json:"id"`
    Name     string       `json:"name"`
    Metadata *MetaInfo    `json:"metadata,omitempty"` // pointer + omitempty for optional
}

func NewItemListResponse(items []models.Item) *ItemListResponse {
    result := make([]ItemResponse, 0, len(items))
    for _, item := range items {
        result = append(result, newItemResponse(item))
    }
    return &ItemListResponse{Items: result}
}
```

Rules:
- Never return domain entities directly from handlers — always map to DTO first
- Nested optional structs use pointer + omitempty
- Helper functions that check emptiness are prefixed with `is` (e.g., `isEmptyMeta`)
- Constructor functions are unexported for single-item mapping (`newItemResponse`), exported for collections (`NewItemListResponse`)
