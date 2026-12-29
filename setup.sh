#!/usr/bin/env bash
# One-time setup: installs a pinned SageMath 10.7 + Jupyter environment via
# micromamba/conda-forge, using environment.yml.
#
# We use conda-forge instead of apt because apt's `sagemath` package version
# is whatever the distro happens to ship (not controllable), so there's no
# way to guarantee the SageMath 10.7 pin this repo's notebooks are tested
# against via apt alone.
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAMBA_ROOT_PREFIX="${MAMBA_ROOT_PREFIX:-$HOME/.local/share/mamba_root}"
MICROMAMBA_BIN="${MICROMAMBA_BIN:-$HOME/.local/bin/micromamba}"
ENV_NAME="sage107"

mkdir -p "$(dirname "$MICROMAMBA_BIN")" "$MAMBA_ROOT_PREFIX"

if [ ! -x "$MICROMAMBA_BIN" ]; then
  echo "==> Downloading micromamba..."
  curl -Ls https://micro.mamba.pm/api/micromamba/linux-64/latest \
    | tar -xvj -C "$(dirname "$MICROMAMBA_BIN")" --strip-components=1 bin/micromamba
fi

echo "==> Creating/updating the '$ENV_NAME' environment from environment.yml..."
echo "    (this installs SageMath 10.7 + Jupyter + the mpmath<1.4 pin; needs ~8GB disk)"
"$MICROMAMBA_BIN" create -y -n "$ENV_NAME" -f "$PROJECT_DIR/environment.yml" \
  --root-prefix "$MAMBA_ROOT_PREFIX"

echo "==> Verifying install..."
"$MICROMAMBA_BIN" run -r "$MAMBA_ROOT_PREFIX" -n "$ENV_NAME" sage --version
"$MICROMAMBA_BIN" run -r "$MAMBA_ROOT_PREFIX" -n "$ENV_NAME" jupyter --version

echo "==> Done. Run ./start-notebook.sh to launch the notebook server."
