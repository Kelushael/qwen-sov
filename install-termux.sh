#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd 2>/dev/null || true)"
if [[ -n "${SCRIPT_DIR}" && -f "${SCRIPT_DIR}/install.sh" ]]; then
  QWEN_SOV_PLATFORM=termux bash "${SCRIPT_DIR}/install.sh" "$@"
else
  curl -fsSL https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install.sh | QWEN_SOV_PLATFORM=termux bash -s -- "$@"
fi
