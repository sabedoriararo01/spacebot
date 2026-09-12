#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "$CLAUDE_PROJECT_DIR"

echo "[session-start] installing system dependencies (protoc, just)..."
apt-get update -qq
apt-get install -y --no-install-recommends protobuf-compiler libprotobuf-dev just

# Frontend build embeds interface/dist into the Rust binary via build.rs.
# Skip it for the session: it triggers a full `bun run build` on every
# cargo invocation, which isn't needed to run tests and linters.
echo 'export SPACEBOT_SKIP_FRONTEND_BUILD=1' >> "$CLAUDE_ENV_FILE"

echo "[session-start] fetching cargo dependencies..."
cargo fetch

echo "[session-start] installing frontend dependencies..."
(cd interface && bun install)

echo "[session-start] warming cargo build cache (check + test targets)..."
if ! SPACEBOT_SKIP_FRONTEND_BUILD=1 cargo check --all-targets; then
  echo "[session-start] WARNING: 'cargo check --all-targets' failed (see above)." >&2
  echo "[session-start] This is often the fastembed/ort crate trying to download its" >&2
  echo "[session-start] ONNX Runtime binary from an external host; check network policy" >&2
  echo "[session-start] if that's the cause. cargo/clippy/test may not work until resolved." >&2
elif ! SPACEBOT_SKIP_FRONTEND_BUILD=1 cargo test --lib --no-run; then
  echo "[session-start] WARNING: 'cargo test --lib --no-run' failed (see above)." >&2
fi

echo "[session-start] done."
