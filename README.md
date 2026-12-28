# tp-ring — the org's collectives crate

> **Repo vs crate name (org #7, 2026-12-28):** the repository is
> `smgglrs-ai/collectives` (the owner's pick for the home); the PACKAGE
> inside stays `tp-ring` — the rename was ruled non-mechanical at flip
> time (it would ripple through every `use tp_ring::` in tempura +
> dashi source, the GB10 script/log surface, and four months of round
> narrative for zero functional gain). Consumers pin
> `tp-ring = { git = "https://github.com/smgglrs-ai/collectives", tag = ... }`
> — the dep key is the package name, the URL is the repo.

Chunked ring reduce-scatter + allgather (the TP collective) and the EP
all-to-all (block expert dispatch + ordered combine) over NIXL/UCX and the
pure-Rust uverbs write-ABI transport. **The reduction order IS the
schedule**: cross-rank determinism without consensus — bit-exact against
the order-faithful reference (`src/reference.rs`) independent of message
timing. World size is part of an experiment's identity.

Extracted from tempura (`crates/tp-ring` @ 6f3134e1) into its own repo per
[smgglrs-ai/org#7](https://github.com/smgglrs-ai/org/issues/7): the crate
had become the org's ONLY cross-repo path dependency (dashi's
`../tempura/crates/tp-ring`), which is the shape that broke CI once already
(tempura 814f00c8 — cargo resolves optional path-dep manifests even when
the features are off, so a checkout without the sibling fails in 0s).
Consumption is git dep + tag now — no sibling layout anywhere.

## Consuming

```toml
[dependencies]
tp-ring = { git = "https://github.com/smgglrs-ai/collectives", tag = "v0.1.0" }
```

Consumers today: **tempura** (TP: engine `tp.rs`/`ep.rs`, kernels
`allreduce.rs`, server `tp.rs`) and **dashi** (the DP gradient allreduce —
`RingCombine` over the same driver; world size is part of the
experiment's identity).

**The default transport is the Rust-native uverbs path** (owner ruling
2026-12-28, org #7): the in-tree `/dev/infiniband/uverbs*` write-ABI
transport (the tp-uverbs spike, r31/r32 — the composed engine's path)
bypasses nixl's per-post ep-flush machinery, the measured 8-9x gap's
attributed cost (tempura #2). Default features compile it in; zero deps;
an RDMA device is only needed to RUN it.

- **`uverbs` (DEFAULT)**: the pure-Rust uverbs transport — no libibverbs,
  no UCX, no NIXL, zero deps.
- **`nixl` (OPT-IN)**: the NIXL/UCX byte-mover over the vendored
  `vendor/nixl-sys` (pinned ai-dynamo/nixl @ e72c52c7 / v1.5.2; this repo
  is its ONE home — cargo forbids two same-`links = "nixl"` packages in
  one graph). Needs a local NIXL prefix to link for real; without one,
  build.rs falls back to the stub API. Kept for attribution and the
  standing bisect discipline — `TRANSPORT=nixl scripts/run-gb10-pipeline.sh`
  runs the pre-ruling arm unchanged; never deleted.
- **`default-features = false`**: the pure-std core (schedule, reference,
  the in-process `MemWorld` gates) — what dashi-class consumers exercise
  when they compile no transport.

## Gates

- `cargo test` — the in-process ring gates (MemWorld, worlds 2+3):
  every rank's combined buffer bit-exact vs `ring_reference`.
- `scripts/run-local.sh <n>` — multi-process loopback gates over real
  NIXL/UCX on one node (needs the NIXL env).
- `scripts/run-fabric.sh gate2|gate3|bench` — the real cross-node GB10
  fabric gates (bit-exact, run from 9b99 driving a772).
- `scripts/run-gb10-pipeline.sh` — the full GB10 pipeline (build +
  loopback N=2/3/4 + fabric gates + bench sweep). FAIL-CLOSED; prints
  `TP-RING-PIPELINE PASS` only on full success.
- `scripts/run-uvwire-*.sh`, `scripts/run-wire-coh.sh`,
  `scripts/run-uvwire-head2head.sh` — the uverbs wire gates and the
  NIXL-vs-uverbs head-to-head. **THE DEFAULT ARM since the 2026-12-28
  ruling.**
- `scripts/run-local.sh` + `scripts/run-fabric.sh` — the NIXL/UCX gates
  (the opt-in arm; `TRANSPORT=nixl scripts/run-gb10-pipeline.sh`).
- CI (`.github/workflows/`): `ci.yml` (clippy `-D warnings` on the
  default arm with three recorded allow classes + `cargo test` + feature
  compile checks — the fmt gate and full clippy strictness are tracked
  debt) and `kani.yml` (the org's reusable self-maintaining
  Kani matrix — every `#[kani::proof]` harness in its own singleton
  shard, 3 recorded-skip entries tracked in
  [docs/verification-debt.md](docs/verification-debt.md)).

`oracle/` is the libibverbs ground truth for the uverbs transport: a
complete working RDMA dance in C plus the kernel headers it is validated
against — the port must produce byte-identical command streams. It never
again lives only in `/tmp` on a GB10.

**Kani/cbmc NEVER runs on the laptop** (org rule; it has OOM-killed user
sessions). Fishtank only, always under the memory cap + timeout; the
diff-scoped driver is `scripts/r29-kani.sh`.

## Layout

```
src/            the crate (schedule, reference, driver, mem, alltoall,
                bootstrap, composite, prof + the transport modules nixl/
                uverbs/uvwire + the gate/bench bins under src/bin/)
tests/ring.rs   the in-process ring gates
oracle/         the uverbs ABI ground truth (C + pinned headers)
vendor/nixl-sys the vendored NIXL bindings (this repo is their one home)
scripts/        the gate/pipeline/battery drivers + the Kani manifest
docs/           verification debt backlog
```
