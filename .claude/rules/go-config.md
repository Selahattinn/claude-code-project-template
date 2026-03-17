---
description: Environment configuration conventions
paths:
  - "**/config/**/*.go"
  - "**/.env*"
---

## Config struct

Configuration lives in `internal/config/config.go` using `caarlos0/env`:

```go
type Config struct {
    Env        string `env:"APP_ENV" envDefault:"production"`
    ServerPort int    `env:"SERVER_PORT" envDefault:"8080"`
    APIURL     string `env:"API_URL,required"`
    Auth       AuthConfig
}

type AuthConfig struct {
    ClientID     string   `env:"OAUTH2_CLIENT_ID,required"`
    ClientSecret string   `env:"OAUTH2_CLIENT_SECRET,required"`
    TokenURL     string   `env:"OAUTH2_TOKEN_URL,required"`
    Scopes       []string `env:"OAUTH2_SCOPES" envSeparator:","`
}

func (c *Config) IsDev() bool {
    return c.Env == "dev" || c.Env == "development"
}

func Load() (*Config, error) {
    cfg := &Config{}
    if err := env.Parse(cfg); err != nil {
        return nil, err
    }
    return cfg, nil
}
```

## Rules

- Use `env:"VAR_NAME,required"` for mandatory variables — app fails to start if missing
- Use `envDefault:"value"` for optional variables with sensible defaults
- Use nested structs for logical grouping (e.g. auth, database)
- `Load()` returns `(*Config, error)` — caller handles the error
- Config is immutable after `Load()` — never modify fields at runtime
- Helper methods for environment checks: `IsDev()`, not raw string comparison
- Never hardcode secrets — always use environment variables
- List all variables in `.env.example` with placeholder values
