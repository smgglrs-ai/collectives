# Verification debt backlog

Tracked deferred proofs (org policy 2026-12-23 — see tempura's AGENTS.md
"Formal Verification" for the tiering text; the org rules apply here).
A debt entry is a first-class deliverable, never a silent skip: dedicated
batch proof rounds (Kani on fishtank, ALWAYS under the memory cap +
timeout) burn this file down. These three entries moved with the crate
from tempura (org #7 extraction, 2026-12-26); their measurements were
taken on tempura trees and remain valid — the source regions are
byte-identical here.

## Entry format

- **WHAT** the uncovered property is
- **WHY** deferred (which tier the change landed at)
- **HOLDING GATE** — the cheapest check keeping it safe today
- **TRIGGER** — what upgrades it (touch by a Tier-0 structure, a batch
  proof round, a CI harness-count delta)
- **ADDED** — date + round/branch

## Open entries

### D0 — style surface debt (fmt + clippy allow-list + the bin drivers)

- **WHAT**: (a) no `cargo fmt --check` gate: 400+ fmt sites across the
  crate (including the `#[kani::proof]` regions in alltoall.rs) plus the
  vendored nixl-sys (which must never be reformatted — upstream pin);
  (b) the clippy gate carries three allow classes
  (`manual_is_multiple_of`, `manual_checked_ops`, `type_complexity`) over
  verified arithmetic (`max_chunk_elems`'s `elems % n`, the driver's
  `rs_idx % slots` gating, `alltoall.rs`'s `row_elems` contract line) and
  three per-fn allows in uverbs.rs (the `ibv_modify_qp` C idiom) plus two
  per-item ABI-record allows (`PROT_*`, `uar_uuarn`); (c) the BIN
  drivers (`src/bin/*` — GB10 gate/bench runners) carry 39 recorded
  style findings (transmute annotations, while-let forms, CString,
  div_ceil...), none behavioral. The LIB surface is clean at the
  uverbs default since the 0b6625d burn-down (18 sites fixed/deleted).
- **WHY deferred**: the crate was never fmt/clippy-gated in tempura (no
  such CI); the extraction landed it byte-faithfully and the default-flip
  round only burned down what the strict gate now covers (the lib).
- **HOLDING GATE**: clippy `-D warnings` on the lib + ring test fails on
  everything EXCEPT the recorded classes (new regressions still fail
  CI); the bins compile on every push; `cargo test` gates semantics.
- **TRIGGER**: the ruling's fabric re-gates on the GB10s (the natural
  moment to touch the bin drivers), a dedicated style pass, or the first
  feature round that touches the flagged lines anyway.
- **ADDED**: 2026-12-26 (org #7 extraction); BURNED DOWN 2026-12-28 (the
  lib's 18 sites at the default flip; this entry is the remainder).

### D1 — `allgather_schedule_fixed_dims_partition` (src/schedule.rs)

- **WHAT**: the allgather schedule's partition property over fixed dims
  (every element delivered exactly once across the 2N-2 step schedule).
- **WHY deferred**: MEASURED symex wall — verif-debt wave-3 fishtank arm,
  2026-12-25, tempura tree 34694cbe: the checker's own coverage loop
  (`for e in s.elo..s.ehi`, schedule.rs:331, ranges derived from schedule
  outputs) hits 3550 unwindings at the 240 s probe cap with no VCC count;
  CUT per the recipe.
- **HOLDING GATE**: `chunk_range_partition_symbolic_elems` (MEASURED PASS,
  987 VCCs) + the exhaustive unit gates (tests/ring.rs) + the fabric
  bit-exact gates (TP-WIRE-PIPELINE, scripts/run-gb10-pipeline.sh).
- **TRIGGER**: a batch proof round that restructures the checker's
  coverage loop to a bounded fixed-trip form (the candidate lever), or
  any Tier-0 touch of schedule.rs composition.
- **ADDED**: 2026-12-25 (tempura verif-debt wave-3); moved 2026-12-26
  (org #7).

### D2 — `kani_frame_roundtrip_bounded` (src/alltoall.rs)

- **WHAT**: frame_bytes → frame_parse round-trip byte parity, bounded.
- **WHY deferred**: MEASURED CBMC timeout class — rc=124 at the 1500 s cap
  on fishtank (2026-12-21 round), reproduced identically at the tempura
  origin/main e80dbd baseline (pre-existing). The `frame_bytes`/
  `frame_parse` Vec machinery is the documented timeout class; the
  harness delivered its real finding in-round (the zero-row `row_elems`
  CONTRACT) before hitting the wall.
- **HOLDING GATE**: the `zcp_fill_frame_matches_frame_bytes` unit gate +
  the vec-free `kani_fill_frame_layout` (CI-run) + the wire tests
  re-assembling real frames.
- **TRIGGER**: a vec-free rewrite of the frame codec's Kani path, or a
  batch proof round targeting the Vec class.
- **ADDED**: recorded 2026-12-21 (tempura docs/status, item 2); moved
  2026-12-26 (org #7).

### D3 — `kani_dispatch_targets_bounds_fixed` (src/alltoall.rs)

- **WHAT**: `dispatch_targets` bounds over fixed dims (every expert block
  lands in exactly one dispatch group; indices in bounds).
- **WHY deferred**: MEASURED CBMC timeout class — rc=124 at the 1500 s cap,
  same run and same e80dbd baseline reproduction as D2.
  `dispatch_targets`' `Vec<Vec<u32>>` build is the same class.
- **HOLDING GATE**: the `dispatch_targets_dedup_and_home` unit gate.
- **TRIGGER**: same as D2 (the Vec class burns down together).
- **ADDED**: recorded 2026-12-21 (tempura docs/status, item 2); moved
  2026-12-26 (org #7).

## Closed

(migrate entries here with the closing round/date)
