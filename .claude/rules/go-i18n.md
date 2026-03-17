---
description: Internationalization (i18n) conventions
paths:
  - "**/*.go"
  - "**/*.json"
---

## Translation files

Translations live in `pkg/i18n/translations/` as JSON files in go-i18n v2 flat format:

```json
[
  {
    "id": "NOT_FOUND",
    "other": "The requested resource was not found."
  },
  {
    "id": "VALIDATION_ERROR",
    "other": "Request validation failed. Please check the provided fields."
  }
]
```

- Message IDs must match error code string values exactly
- Every translation file must contain entries for all codes returned by `domain.AllErrCodes()`

## Bundle initialization

The bundle is created via `NewBundle()` which:
1. Loads all embedded translation files via `embed.FS`
2. Validates completeness — every error code must exist in every supported language
3. Returns an error if any translation is missing (fail-fast at startup)

## Adding a new error code

1. Add the constant in `internal/domain/errors.go`
2. Add it to the `AllErrCodes()` slice
3. Add translations to all language JSON files
4. If any file is missing the new code, the app will refuse to start

## Translation in responses

Translations happen automatically in the response layer.
The `translateMessage` helper uses the request-scoped localizer from `c.Locals()`.
If translation fails, the fallback message from the error is returned.
