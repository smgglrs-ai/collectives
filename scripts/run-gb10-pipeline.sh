#!/usr/bin/env bash
# The full GB10 gate pipeline for the tp-ring crate. Runs ON gx10-9b99
# (drives a772 over ssh). FAIL-CLOSED: any stage failure aborts and the
# final marker is only printed on full success — grep TP-RING-PIPELINE.
#
# TRANSPORT (owner ruling 2026-12-28, org #7): default = uverbs — the
# in-tree Rust-native transport (r31/r32), which bypasses nixl's per-post
# ep-flush machinery (tempura #2's attributed residual). TRANSPORT=nixl
# runs the OLD nixl stages unchanged — kept for attribution and the
# standing bisect discipline, never deleted.
#   TRANSPORT=uverbs (default): stage 0 builds default features (uverbs,
#     no NIXL prefix needed); stages 1-3 run the uverbs wire gates
#     (loopback multi-process N=2/3/4, cross-node fabric, bench).
#   TRANSPORT=nixl: stage 0 builds --features nixl (NIXL_PREFIX); stages
#     1-3 run the nixl/UCX gates (the pre-ruling pipeline, verbatim).
# Both arms gate BIT-EXACT vs ring_reference — the order-faithful spec
# travels with the crate, not with the transport.
set -euo pipefail

TRANSPORT=${TRANSPORT:-uverbs}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ "$TRANSPORT" = nixl ]; then
    echo "=== stage 0: build -p tp-ring --features nixl (the pre-ruling arm)"
    export NIXL_PREFIX="$HOME/.local/nixl152"
    export LIBCLANG_PATH="${LIBCLANG_PATH:-/usr/lib64/llvm22/lib64}"
    cargo build -q -p tp-ring --features nixl $([ "$PROFILE" = release ] && echo --release)
    RUNNER_LOCAL=run-local.sh
    RUNNER_FABRIC=run-fabric.sh
else
    echo "=== stage 0: build -p tp-ring (default features = uverbs; no NIXL prefix needed)"
    cargo build -q -p tp-ring $([ "$PROFILE" = release ] && echo --release)
    RUNNER_LOCAL=run-uvwire-local.sh
    RUNNER_FABRIC=run-uvwire-fabric.sh
fi

echo "=== stage 1: local loopback gates (multi-process on this node, TRANSPORT=$TRANSPORT)"
bash "scripts/$RUNNER_LOCAL" 2
bash "scripts/$RUNNER_LOCAL" 3
bash "scripts/$RUNNER_LOCAL" 4

echo "=== stage 2: fabric gates (cross-node, TRANSPORT=$TRANSPORT)"
bash "scripts/$RUNNER_FABRIC" gate2
bash "scripts/$RUNNER_FABRIC" gate3

echo "=== stage 3: bench sweep (cross-node N=2, TP shapes, TRANSPORT=$TRANSPORT)"
bash "scripts/$RUNNER_FABRIC" bench

echo "TP-RING-PIPELINE PASS (TRANSPORT=$TRANSPORT)"
