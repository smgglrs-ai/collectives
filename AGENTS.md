# tp-ring — repo policy

The org-level rules (~/Code/github.com/smgglrs-ai/AGENTS.md) and the
risk-tiered verification policy (tempura's AGENTS.md "Formal Verification",
2026-12-23 — org-wide) apply here. This file holds only what is specific to
this repo. Keep it THIN: a line earns its place only if a future session
would make a different decision because of it.

## What this repo is

**Repo `smgglrs-ai/collectives`, package `tp-ring`** (org #7): the home the
owner named `collectives`, the crate keeping its historical package name —
the rename was ruled non-mechanical at flip time (every `use tp_ring::` in
tempura + dashi source, the GB10 script/log surface, and the round
narrative reference it). Consumers pin the package name against this
repo's URL + a tag. Chunked ring reduce-scatter +
allgather (TP) + the EP all-to-all, over NIXL/UCX and the pure-Rust
uverbs write-ABI transport. **The reduction order IS the schedule** —
bit-exact vs `src/reference.rs::ring_reference`, independent of message
timing; world size is part of an experiment's identity, never compare
bit-patterns across world sizes. Extracted byte-faithfully from tempura
@ 6f3134e1 (2026-12-26); tempura remains the semantic authority for the
engine-facing API surface it consumed.

## The invariants (load-bearing)

- **OWNER RULING 2026-12-28 (org #7): the DEFAULT transport is the
  Rust-native uverbs path** (r31/r32, the composed engine's path — it
  bypasses nixl's per-post ep-flush machinery, tempura #2's attributed
  residual). nixl is OPT-IN: still gated, still attribution-accessible
  for the standing bisect discipline, never deleted, never the silent
  default. The pipeline runs it via `TRANSPORT=nixl`. Consumers pinning
  v0.2.0+ get uverbs compiled in by default; `default-features = false`
  selects the pure-std core.
- The ORDER-FAITHFUL SPEC travels with the crate: `src/reference.rs` is
  the external-checkable reference; `tests/ring.rs` gates every rank
  bit-exact against it over the in-process MemWorld (worlds 2+3). Any
  transport change that cannot be checked against the reference is not a
  transport change, it is a semantics change.
- `vendor/nixl-sys` lives HERE and nowhere else (`links = "nixl"` forbids
  two sources in one graph). tempura's engine + tp-fabric-smoke git-dep it
  from this repo. Upstream re-pins are deliberate, recorded moves —
  update the pin header in its Cargo.toml.
- Consumers pin a TAG, never a branch:
  `tp-ring = { git = "https://github.com/smgglrs-ai/collectives", tag = "v..." }`.
  Tags are the flip points; consumers re-point deliberately.
- The Kani SKIP table (`.github/workflows/kani.yml` skip-harnesses) and
  `scripts/kani_manifest.tsv` are CONTRACTS: every `#[kani::proof]` fn is
  born with a manifest row; a skip is a recorded, tracked debt entry
  (docs/verification-debt.md), never a silent deletion.
- `oracle/` is the external ground truth for the uverbs ABI — the Rust
  port must produce byte-identical command streams to the C oracle
  (modulo kernel-assigned handles). Never regenerated casually; the
  pinned headers are part of the proof.

## Verification tiers (this crate's mapping)

- Tier 0 (protocol/structure): the schedule + frame codec + alltoall plan
  math — the Kani harness set (9 proofs; 6 CI-run, 3 tracked debt with
  holding gates).
- Tier 1 (reference-gated): the transports (nixl/uverbs/uvwire) gate
  bit-exact vs `ring_reference` at runtime (run-local/run-fabric/
  run-gb10-pipeline; GB10s only — RDMA hardware required).
- Tier 2: scripts/plumbing.

**Kani/cbmc NEVER runs on the laptop.** Fishtank only, under
`systemd-run --user -p MemoryMax=32G -p MemorySwapMax=0` + timeout
(ulimit -v fallback); the diff-scoped driver is `scripts/r29-kani.sh`.
A runaway harness must die at the cap, never threaten the box.

## CI

- `ci.yml`: fmt (`--check -p tp-ring` — the vendored nixl-sys, a
  separate workspace member, is never reformatted) + clippy
  `-D warnings` on ALL targets at the default arm AND the nixl arm
  (three recorded allow classes over verified arithmetic; the style
  surface is fully gated since the org #10 class-1 round — D0 retired,
  every standing `#[allow]` carries its rationale at the site) +
  `cargo test` (default — the ring gates) + `cargo check` for the
  pure-std core and the GB10 bin drivers. No soft mode on what's gated.
- `kani.yml`: the org reusable `kani-matrix.yml@v1` — plan (grep-enumerate
  + shard, refuses empty/vacuous) + verify (singleton shards). Coverage
  is claimed ONLY after a green run (an UNRUN harness is a vacuous pass).

## The commit gate

The tool-gating ruling (org practice 22, `org@e8b7581`): the
fmt/clippy/actionlint set gates COMMITS via the tracked `.githooks/`
directory — mirroring ci.yml's lint arms exactly, never invented,
never weakened. `--no-verify` is forbidden for agent commits. Setup
once per clone: `git config core.hooksPath .githooks`.

`.githooks/pre-commit`, scoped to the staged set (a docs-only commit
runs nothing heavy):

- fmt — `cargo fmt --check -p tp-ring` — always (parse-only; the
  vendored nixl-sys stays out of scope, as in CI)
- clippy — ci.yml's two arms, `--all-targets --no-deps` under
  `-D warnings` + the three recorded allow classes
  (`-A clippy::manual_is_multiple_of -A clippy::manual_checked_ops
  -A clippy::type_complexity`): the default arm and the
  `--features nixl` arm (which runs with NO NIXL_PREFIX — the
  stub-API runner shape) — when `*.rs` / `Cargo.toml` / `Cargo.lock`
  is staged
- actionlint — staged `.github/workflows/*.yml`

ci.yml triggers on push to main + PRs ONLY — a probe branch has no
CI, so this gate is its only lint authority; the branch's debt pass
is a local gate run recorded in docs/status. Stays CI-class (never
commit-gated): the test/check arms (the ring gates, the pure-std
core, the bins, the nixl check), cargo-deny, and ALL Kani anything
(kani.yml + the SKIP-table contract; org law — never on the laptop).
Known divergence, not a bug to fix: ci.yml floats on
dtolnay/rust-toolchain@stable while the gate runs the local cargo.
A missing tool fails the gate closed with its install one-liner.

## The GB10 workflow

The GB10s have no GitHub SSH egress; sync via git bundles over ssh
(the tempura round-27..33 pattern). NIXL env: `NIXL_PREFIX=~/.local/nixl152`
(+ `ucx123ib` for the verbs fabric — see scripts/run-fabric.sh's pinned
interface map). The d33b disk is tight — stream, don't store. VALIDATE ON
THE GB10s (the target hardware) — the fabric gates are the real arms.
