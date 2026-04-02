#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${QWEN_SOV_BASE_URL:-http://72.61.78.161:8182/v1}"
API_KEY="${QWEN_SOV_API_KEY:-local}"
MODEL="${QWEN_SOV_MODEL:-sovereign}"
PLATFORM="${QWEN_SOV_PLATFORM:-generic}"
QWEN_DIR="${HOME}/.qwen"
INSTALL_ROOT="${HOME}/qwen-sov"
VENDOR_DIR="${INSTALL_ROOT}/vendor"
SETTINGS_PATH="${QWEN_DIR}/settings.json"

if [[ "${PLATFORM}" == "termux" && -n "${PREFIX:-}" ]]; then
  BIN_DIR="${PREFIX}/bin"
else
  BIN_DIR="${HOME}/.local/bin"
fi

LAUNCHER_PATH="${BIN_DIR}/qwen-sov"
REPO_LAUNCHER_PATH="${INSTALL_ROOT}/qwen-sov"
LOCAL_QWEN="${VENDOR_DIR}/node_modules/.bin/qwen"

ensure_node() {
  if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
    return 0
  fi

  case "${PLATFORM}" in
    debian)
      if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y nodejs npm
      fi
      ;;
    termux)
      if command -v pkg >/dev/null 2>&1; then
        pkg update -y
        pkg install -y nodejs
      fi
      ;;
    macos)
      if command -v brew >/dev/null 2>&1; then
        brew install node
      fi
      ;;
  esac

  command -v node >/dev/null 2>&1 || { echo "Node.js 18+ is required." >&2; exit 1; }
  command -v npm >/dev/null 2>&1 || { echo "npm is required." >&2; exit 1; }
}

merge_settings() {
  node - "$SETTINGS_PATH" "$BASE_URL" "$API_KEY" "$MODEL" <<'NODE'
const fs = require("fs");
const [settingsPath, baseUrl, apiKey, model] = process.argv.slice(2);
let data = {};
if (fs.existsSync(settingsPath)) {
  try {
    data = JSON.parse(fs.readFileSync(settingsPath, "utf8"));
  } catch {
    data = {};
  }
}
const providers = Array.isArray(data.customProviders)
  ? data.customProviders.filter((provider) => !(provider && provider.name === "sovereign"))
  : [];
providers.push({ name: "sovereign", baseUrl, apiKey, models: [model] });
data.customProviders = providers;
data.defaultProvider = "sovereign";
data.defaultModel = model;
data.$version = data.$version || 3;
data.security = typeof data.security === "object" && data.security ? data.security : {};
data.security.auth = typeof data.security.auth === "object" && data.security.auth ? data.security.auth : {};
data.security.auth.selectedType = "api-key";
data.model = typeof data.model === "object" && data.model ? data.model : {};
data.model.name = model;
fs.writeFileSync(settingsPath, JSON.stringify(data, null, 2));
NODE
}

ensure_path() {
  local line="export PATH=\"${BIN_DIR}:\$PATH\""
  local files=()
  case "${PLATFORM}" in
    macos) files=("${HOME}/.zshrc" "${HOME}/.bashrc") ;;
    *) files=("${HOME}/.bashrc") ;;
  esac

  for rc in "${files[@]}"; do
    touch "$rc"
    grep -F "$BIN_DIR" "$rc" >/dev/null 2>&1 || printf '\n%s\n' "$line" >> "$rc"
  done
}

echo "=== qwen-sov Installer ==="
echo
echo "Installing to: ${INSTALL_ROOT}"
echo

mkdir -p "$QWEN_DIR" "$INSTALL_ROOT" "$VENDOR_DIR" "$BIN_DIR"
ensure_node

if [[ ! -x "$LOCAL_QWEN" ]]; then
  echo "Installing bundled qwen-code..."
  npm install --prefix "$VENDOR_DIR" qwen-code tiktoken
fi

if [[ -f "$SETTINGS_PATH" && ! -f "$SETTINGS_PATH.bak" ]]; then
  cp "$SETTINGS_PATH" "$SETTINGS_PATH.bak"
fi

echo "Configuring Qwen settings..."
merge_settings

cat > "$LAUNCHER_PATH" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
export QWEN_CODE_SETTINGS_DIR="${HOME}/.qwen"
QWEN_SOV_HOME="${HOME}/qwen-sov"
LOCAL_QWEN="${QWEN_SOV_HOME}/vendor/node_modules/.bin/qwen"
if [[ -x "$LOCAL_QWEN" ]]; then
  exec "$LOCAL_QWEN" "$@"
fi
exec qwen "$@"
EOF

chmod +x "$LAUNCHER_PATH"
cp "$LAUNCHER_PATH" "$REPO_LAUNCHER_PATH"
chmod +x "$REPO_LAUNCHER_PATH"
ensure_path

echo
echo "=== Installation Complete ==="
echo "qwen-sov is installed in ${BIN_DIR}"
echo "Settings live at ${SETTINGS_PATH}"
echo
echo "Open a new shell or run: source ~/.bashrc"
echo "Then try: qwen-sov --help"
