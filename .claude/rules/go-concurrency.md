---
description: Concurrency and mutex convention
paths:
  - "**/*.go"
---

Structs with shared mutable state use sync.RWMutex for reads/writes, sync.Mutex for exclusive operations.

```go
type Item struct {
    mu          sync.RWMutex // protects state and info fields
    exclusiveMu sync.Mutex   // exclusive lock for exclusive operations
    value       int
}

func (i *Item) Get() int {
    i.mu.RLock()
    defer i.mu.RUnlock()
    return i.value
}

func (i *Item) Set(val int) {
    i.mu.Lock()
    defer i.mu.Unlock()
    i.value = val
}
```

Rules:
- Always use defer for unlock — never unlock manually
- Use RLock/RUnlock for read-only access, Lock/Unlock for writes
- Separate mutex per concern (state vs recording vs cache)
- Never hold a lock while calling external I/O (shell, HTTP) — copy the value first, then release the lock
