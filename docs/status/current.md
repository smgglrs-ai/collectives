# collectives status

## 2027-01-01 — the commit-gate wiring + the probe-branch debt pass

The owner's 2027-01-01 tool-gating ruling (org practice 22,
`org@e8b7581`, reported on org
[#10](https://github.com/smgglrs-ai/org/issues/10)) wired into this
repo: a tracked `.githooks/` gates every commit with ci.yml's lint
arms — never invented, never weakened, `--no-verify` forbidden for
agent commits. Setup once per clone: `git config core.hooksPath
.githooks`.

- **The gate** (`df40bcd`): `.githooks/pre-commit` mirrors ci.yml
  exactly — fmt (`--check -p tp-ring`; the vendored nixl-sys is
  never reformatted) always, both clippy arms (`--all-targets
  --no-deps` under `-D warnings` + the three recorded allow classes)
  at the default and under `--features nixl` (no NIXL_PREFIX — the
  stub-API runner shape) when `*.rs`/`Cargo.toml`/`Cargo.lock` is
  staged, actionlint on staged `.github/workflows/*.yml`. The
  test/check/deny arms stay CI-class; Kani anything is never local
  (org law). AGENTS.md gains the gate section with the branch-CI
  caveat: ci.yml runs on main + PRs only, so this gate is a probe
  branch's ONLY lint authority (and the floating-stable-vs-local
  toolchain divergence is recorded, not fixed).
- **Debt pass on `tp-uv-composite-probe` @ `946c5af`** — the branch
  had NO CI testifying (ci.yml is main-only; main's green tip says
  nothing about this tree), so this run is its lint authority:
  fmt 0 drift, clippy default 0 findings, clippy nixl 0 (stub-API
  fallback confirmed on the runner shape), actionlint 0 over
  ci/deny/kani.yml. The two branch-only commits (`0d6a8d6` the
  UV_COMPOSITE arm, `946c5af` the WITNESS) carried NO ungated drift
  — found 0, fixed 0, no drift commits needed.
- **Negative controls** (each BLOCKED the commit, then torn down
  via `git rm --cached` + rm — nothing landed): an unformatted
  throwaway bin → the fmt arm's diff; an unused-variable throwaway
  bin → clippy's `-D warnings` error; a broken workflow yml →
  actionlint's syntax-check. The real changes then committed clean
  through the hook (the green-scopes line).

Commits: `df40bcd` (hook + AGENTS.md wiring, committed through the
hook); this status entry rides its own commit.

## 2026-12-29 — the org #10 class-1 quality round (the D0 burn-down)

The dedicated style pass — D0's own named trigger (org
[#10](https://github.com/smgglrs-ai/org/issues/10), the owner's
2026-12-29 standing-round-class directive). D0 is RETIRED
(docs/verification-debt.md); the style surface is fully gated.

- **fmt** (`c5db9f0`): `cargo fmt -p tp-ring` — **189 rustfmt hunks =
  1262+/506− across 13 files** (hunk count via `rustfmt --check` at the
  round baseline; the original "400+ sites" figure was an unmethodized
  estimate — see the D0 retirement for the reconciliation). The
  `#[kani::proof]` regions in alltoall.rs were reflowed
  token-for-token; the vendored nixl-sys untouched (upstream pin; fmt
  scoped `-p`). The `cargo fmt --check -p tp-ring` CI gate replaces
  the NOTE placeholder.
- **clippy** (`c929c74` + `fb255e0`): the 39 D0(c) bin-driver findings
  burned down (tp-uv x9, tp-uvring x1, tp-uv-ctx x5, tp-uv-gpu x9,
  tp-uv-coh x15 — re-measured, matching the recorded census exactly),
  plus 4 findings on the nixl-gated tp-ring bin that escaped BOTH
  gates (required-features gap, closed: the nixl clippy arm is now
  `--all-targets`). Zero semantic changes — every fix an equivalence
  transform (the commit bodies name each). The 18 lib sites named in
  D0(b) were already paid at the 0b6625d default-flip round.
- **dead code** (`f9eba22` + removals riding the clippy commits): the
  ctx bin's two dead CUDA API-table slots, NixlWire's unread `slots`
  field, the redundant `UvContext.dev_name` allow deleted; every
  standing `#[allow]` carries its recorded rationale at the site (7
  uverbs ABI-record constants, 4 struct-Cu tables documented; 2
  redundant allows removed). The three recorded classes stay by
  design.
- **unused deps**: clean bill — the pure-std core and uverbs default
  are zero-dep; the one optional dep (nixl-sys) is feature-gated and
  used. No commit (nothing to fix).
- **Kani matrix re-verified on fishtank BEFORE push** (the fmt touched
  the proof regions; `scripts/r33-kani-style-round.sh`, args matching
  kani.yml: `--lib --no-default-features`, singleton `--harness`
  shards, ulimit -v 32G + timeout 900 each): **6/6 green —
  kani_arrival_classify 0.08s, kani_own_roundtrip 0.04s,
  kani_expert_block_partition 6.60s, kani_fill_frame_layout 1.94s,
  chunk_range_bounds 0.09s, chunk_range_partition_symbolic_elems
  0.32s**. The 3 skips stay tracked debt (D1/D2/D3) with their holding
  gates. Fishtank run on the host-default Kani 0.69.0; the CI matrix
  pins 0.67.0 and runs on the push (the authoritative pinned-version
  verdict).
- **Tripwire**: ring gates 10/10 + lib unit gates 17/17 bit-exact vs
  `ring_reference` after every commit — zero numeric movement.

**v0.2.1 tagged** (the first SRC change past v0.2.0 — origin's 5
interim commits were CI/supply-chain only): consumers pinning `v0.2.0`
(tempura, dashi) get the identical semantics; the re-pins belong to
those repos' own rounds (obligation recorded on org #10).

Battery per commit: fmt clean; clippy `-D warnings` green on default
`--all-targets`, nixl `--all-targets`, and the pure-std core (beyond
the three recorded classes); `cargo test` 27/0; core/bins/nixl checks
green.

## 2026-12-29 — the org #9 dependency-versions sweep round

The audit + hardening round for the supply chain (org
[#9](https://github.com/smgglrs-ai/org/issues/9), the noren #6 template
shape). The default-feature (uverbs, pure-std) tree was clean from the
start; ALL the debt sat under the opt-in nixl feature's build graph:

- **4 yanked pins cleared** (commit `cf3f4a7`): serde / serde_derive /
  serde_core 1.0.229 → 1.0.230, pin-project-lite 0.2.17 → 0.2.19 —
  deliberate `cargo update -p` per crate, all under vendored nixl-sys's
  chains (bincode / os_info / tracing).
- **The nixl-sys wildcard fixed** (commit `ab4c274`): tp-ring's optional
  path dep now carries `version = "0.1.0"` — cargo-deny bans deny
  wildcard deps on public-metadata crates. A vendor re-pin that bumps
  nixl-sys's version must move both sides.
- **ONE tracked ignore, everything else fixed-not-ignored** (commit
  `10d0177`): RUSTSEC-2025-0141 (bincode unmaintained) — a direct,
  load-bearing dep of the vendored nixl-sys (descriptor serialization),
  reachable only via the opt-in nixl feature, no safe upgrade path;
  elimination is an upstream re-pin decision (the advisory's named
  alternatives all break the descriptor wire format vs the C side).
  Full rationale in `deny.toml`. The syn/shlex duplicate-version
  warnings are the multiple-versions=warn policy class (bindgen vs
  serde_derive split) — allowed by policy.
- **The cargo-deny gate wired and green** (org #5 rung C): the reusable
  workflow `smgglrs-ai/.github/.github/workflows/cargo-deny.yml@v4`
  with `config: deny.toml`, default `--all-features` arguments — the
  MAXIMAL graph is gated, so the opt-in nixl chains are covered too.
  First green run 52535690694 (28 s); ci and the Kani matrix green on
  the same push.

Battery per commit (the ci.yml arms, laptop-safe): clippy `--lib
--test ring -D warnings` clean (three standing allow classes); `cargo
test` 27 passed / 0 failed (ring gates worlds 2+3, uverbs unit gates);
`cargo check --no-default-features` / `--bins` / `--features nixl`
(stub-API fallback) clean. No rustc floor / toolchain pins exist in
this repo to interact with org #6.

Commits: `cf3f4a7`, `ab4c274`, `10d0177` (all `-s`, pushed).
