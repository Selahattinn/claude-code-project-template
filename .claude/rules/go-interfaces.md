---
description: Interface design and usage convention
paths:
  - "**/*.go"
---

## Accept interfaces, return structs

Functions and constructors accept interfaces, never concrete types. Constructors always return the concrete struct, not the interface.

```go
// Correct
func NewService(repo Repository, pub EventPublisher) *Service {
    return &Service{repo: repo, pub: pub}
}

// Wrong — concrete dependency, untestable
func NewService(repo *memory.Repository) *Service { ... }

// Wrong — returning interface hides the type
func NewService(repo Repository) Service { ... }
```

## Define interfaces at the consumer side (Hexagonal Architecture)

The package that **uses** the interface defines it — not the package that implements it.
This is the core of the Ports & Adapters pattern: the domain/app layer owns the contract,
the infrastructure layer satisfies it.

```
internal/
├── port/
│   └── outbound/
│       └── device_repository.go   ← interface defined here (consumer = app layer)
└── adapter/
    └── outbound/
        └── memory/
            └── device_repository.go  ← implementation lives here (provider)
```

```go
// port/outbound/device_repository.go — owned by the app layer
package outbound

type DeviceRepository interface {
    Save(ctx context.Context, d *device.Device) error
    Get(ctx context.Context, id device.DeviceID) (*device.Device, error)
    ListAll(ctx context.Context) ([]*device.Device, error)
    Delete(ctx context.Context, id device.DeviceID) error
}

// adapter/outbound/memory/device_repository.go — infrastructure detail
package memory

type deviceRepository struct { ... }  // private struct

func NewDeviceRepository() *deviceRepository { ... }  // returns concrete type

// Satisfies outbound.DeviceRepository implicitly — no explicit declaration needed
func (r *deviceRepository) Save(ctx context.Context, d *device.Device) error { ... }
```

## Small, focused interfaces — compose don't bloat

Prefer many small interfaces over one large interface. Compose them when needed.

```go
// Good — focused
type DeviceConnector interface {
    Connect(ctx context.Context, id DeviceID) error
    Disconnect(ctx context.Context, id DeviceID) error
    Ping(ctx context.Context, id DeviceID) error
}

type DeviceInspector interface {
    GetBatteryInfo(ctx context.Context, id DeviceID) (BatteryInfo, error)
    GetScreenInfo(ctx context.Context, id DeviceID) (ScreenInfo, error)
    GetDiskInfo(ctx context.Context, id DeviceID) (DiskInfo, error)
}

// Compose when a component needs both
type DeviceAdapter interface {
    DeviceConnector
    DeviceInspector
}

// Bad — god interface, hard to mock and extend
type DeviceAdapter interface {
    Connect(...)
    Disconnect(...)
    Ping(...)
    GetBattery(...)
    GetScreen(...)
    InstallApp(...)
    UninstallApp(...)
    ListApps(...)
    StartCapture(...)
    // ...
}
```

## Naming conventions

- Single-method interfaces use the `-er` suffix: `Reader`, `Writer`, `Connector`, `Notifier`, `Publisher`
- Multi-method interfaces are named by role: `DeviceRepository`, `StorageUploader`, `AuthVerifier`
- Avoid `IFoo` or `FooInterface` naming

```go
type EventPublisher interface {    // role-based name
    Publish(ctx context.Context, event Event) error
}

type StorageUploader interface {   // role-based name
    UploadSegment(ctx context.Context, sessionID string, seg Segment) (string, error)
}
```

## Private struct, public interface

The concrete implementation is always a private struct.
The public contract is always the interface defined in the port layer.

```go
// port/inbound/recording_service.go — public contract
type RecordingService interface {
    Start(ctx context.Context, deviceID DeviceID, sessionID string) error
    Stop(ctx context.Context, deviceID DeviceID) error
}

// app/recording_service.go — private implementation
type recordingService struct {         // private
    repo     outbound.DeviceRepository
    capturer outbound.ScreenCapturer
    encoder  outbound.VideoEncoder
    uploader outbound.StorageUploader
    pub      outbound.EventPublisher
}

func NewRecordingService(...) *recordingService { ... }  // returns concrete, wire assigns to interface
```

## Domain layer has zero interface imports from infrastructure

The domain core (`internal/domain/`) must never import from `internal/adapter/` or `internal/port/`.
Domain entities and value objects are plain structs — no interface embedding, no framework tags.

```go
// domain/device/device.go — pure domain, no external imports
package device

type Device struct {
    id    DeviceID
    state State
    info  DeviceInfo
}

func (d *Device) MarkHealthy() error { ... }  // pure business logic
```
