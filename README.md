# kvm-governance-rpc

gRPC / protobuf schema for the [KVM Agent governance protocol](https://github.com/qiurui144/KVM) — defines the 7-state agent lifecycle, T0/T1/T2 tier model, single-capability chokepoint, and append-only audit chain.

## Layout

```
proto/kvm/governance/v1/
├── agent.proto    — AgentState (7-state enum) / AgentTier / Capability /
│                    Manifest / AgentRecord / StateTransition
└── hub.proto      — HubService gRPC (Register / Approve / Invoke /
                     GetState / Transition / StreamAudit)
```

## Generate bindings

```bash
make gen          # buf generate → gen/go/...
make lint         # buf lint + format check
make test         # build generated Go
```

Requires [buf](https://buf.build) CLI 1.34+.

## Key contracts

### 7-state agent lifecycle

```
NEW → REGISTERED → APPROVED → ACTIVE ⇄ SUSPENDED
         ↓             ↓         ↓
       REVOKED      REVOKED   REVOKED → TERMINATED
```

Transitions:
- `NEW → REGISTERED`: manifest signature verified
- `REGISTERED → APPROVED`: T0 auto / T1 human gate / T2 multi-party
- `APPROVED → ACTIVE`: first capability invocation
- `ACTIVE ↔ SUSPENDED`: rate-limit / audit anomaly / manual
- `* → REVOKED`: manifest violation
- `* → TERMINATED`: irrecoverable (token rotated, hub uninstall)

### Capability chokepoint

Manifest declares an exact capability set; hub enforces at every Invoke. Current cap whitelist:
- `SCREEN_READ` — encoded H.264 / JPEG frame subscription
- `OCR_READ` — privacy-redacted OCR snapshots
- `HID_WRITE` — mouse / keyboard injection (T1+ only)
- `AUDIT_READ` — tail audit chain for own agent_id
- `METRICS_READ` — Prometheus scrape

### Audit chain

Every Invoke advances a per-agent hash chain. Records returned by `StreamAudit` carry `prev_hash` + `hash`, externally verifiable by [kvm-audit-sdk](https://github.com/qiurui144/kvm-audit-sdk) `VerifyChain`.

## Status

- v0.1.0 — .proto schema for agent + hub services (this release)
- v0.2.0 — Go bindings published as `gen/go/...` import path
- v0.3.0 — Rust bindings via tonic

## License

Apache-2.0
