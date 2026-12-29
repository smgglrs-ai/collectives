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

### D0 — style surface debt (fmt + clippy allow-list + the bin drivers)

RETIRED 2026-12-29 by the org #10 class-1 round (the entry's own named
trigger: "a dedicated style pass"). Commit-by-commit, each with the
battery after:

- **fmt** (`c5db9f0`): `cargo fmt -p tp-ring` reflowed **189 rustfmt
  hunks = 1262 insertions / 506 deletions across 13 files**
  (measurement: rustfmt `--check` hunk count at the round's baseline;
  git diffstat for the lines). The original "400+ sites" figure in this
  entry was an unmethodized estimate from the tempura-era accounting —
  no measurement method was recorded for it, and per-hunk counting
  (rustfmt's own unit) gives 189; the two counts are not in conflict so
  much as the old figure was unverifiable. The vendored nixl-sys was
  never touched (upstream pin; fmt scoped with `-p tp-ring`). The
  `cargo fmt --check -p tp-ring` CI gate replaces the NOTE placeholder.
- **clippy** (`c929c74`, `fb255e0`): the 39 recorded bin-driver style
  findings all fixed (tp-uv x9, tp-uvring x1, tp-uv-ctx x5, tp-uv-gpu
  x9, tp-uv-coh x15 — the D0(c) census, re-measured this round and
  matching exactly), plus 4 findings on the nixl-gated tp-ring bin that
  escaped BOTH gates (required-features gap, closed: the nixl clippy
  arm is now `--all-targets`). ZERO semantic changes — every fix an
  equivalence transform. The 18 lib sites named in the entry's WHAT(b)
  were ALREADY burned down at the 0b6625d default-flip round
  (2026-12-28) — this round carried no lib clippy work; that number is
  recorded as closed there, not here.
- **dead code** (`f9eba22` + the removals riding the clippy commits):
  the ctx bin's two dead CUDA API-table slots, NixlWire's unread
  `slots` field, and the redundant `UvContext.dev_name` allow deleted;
  every standing `#[allow]` now carries its recorded rationale at the
  site (7 uverbs ABI-record constants documented, 4 struct-Cu
  type_complexity tables documented, 2 redundant allows removed).
  The three recorded classes stay by design: the ci.yml `-A` classes
  over verified arithmetic, the three `ibv_modify_qp` per-fn allows,
  the `PROT_*`/`uar_uuarn` ABI-record pair.
- **unused deps**: clean bill — the pure-std core and the uverbs
  default are zero-dep; the one optional dep (nixl-sys) is
  feature-gated and used.
- **docs**: this retirement; AGENTS.md CI section updated; the round
  entry in docs/status/current.md.

**Verification**: ring gates 10/10 + lib unit gates 17/17 bit-exact vs
`ring_reference` after every commit (the tripwire never tripped); the
Kani matrix re-run on fishtank after the fmt pass touched the
`#[kani::proof]` regions (6/6 runnable harnesses — result recorded in
the round status entry); clippy `-D warnings` green on all three
feature arms beyond the three recorded classes.
