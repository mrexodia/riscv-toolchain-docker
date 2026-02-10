#!/usr/bin/env bash
set -euo pipefail

# Fetch the latest release tag from riscv/riscv-gnu-toolchain.
# Requires: curl and internet access (no authentication needed).

TAG=$(curl -sfL https://api.github.com/repos/riscv/riscv-gnu-toolchain/releases/latest | jq -r .tag_name)
echo "$TAG"
