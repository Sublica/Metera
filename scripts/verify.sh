#!/usr/bin/env bash
# Required verification entry for Metera.
set -euo pipefail
cd "$(dirname "$0")/.."

cargo fmt --all -- --check
bash scripts/build-kernel.sh
kernel=crates/metera-sdk/wasm/metera.wasm
{ git ls-files --error-unmatch -- "$kernel" >/dev/null && git diff --quiet -- "$kernel"; } || {
    echo "the rebuilt kernel differs from the tracked $kernel; commit the rebuilt file" >&2
    exit 1
}
cargo clippy --locked --workspace --all-targets --all-features -- -D warnings
cargo clippy --locked --workspace --lib --bins --all-features -- -D warnings -D clippy::panic -D clippy::panic_in_result_fn -D clippy::let_underscore_must_use
cargo clippy -p metera-wasm --target wasm32-unknown-unknown --all-features --locked -- -D warnings
cargo test --workspace --locked
(
    cd sdk/go
    go vet ./...
    go test ./...
)
