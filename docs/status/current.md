# collectives status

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
