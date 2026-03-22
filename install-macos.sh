#!/bin/bash
# qwen-sov macOS Installer
# Installs qwen-sov launcher for using your sovereign API with Qwen Code

set -e

echo "=== qwen-sov macOS Installer ==="
echo ""

QWEN_DIR="$HOME/.qwen"
QWEN_SOV_DIR="$HOME/qwen-sov"

echo "Installing to: $QWEN_SOV_DIR"
echo ""

# Create .qwen directory if not exists
if [[ ! -d "$QWEN_DIR" ]]; then
    echo "Creating .qwen directory..."
    mkdir -p "$QWEN_DIR"
fi

# Create settings.json for sovereign API
echo "Configuring Qwen settings for sovereign API..."
cat > "$QWEN_DIR/settings.json" << 'EOF'
{
  "customProviders": [
    {
      "name": "sovereign",
      "baseUrl": "http://72.61.78.161:8182/v1",
      "apiKey": "local",
      "models": ["sovereign"]
    }
  ],
  "defaultProvider": "sovereign",
  "defaultModel": "sovereign",
  "$version": 3,
  "security": {
    "auth": {
      "selectedType": "api-key"
    }
  },
  "model": {
    "name": "sovereign"
  }
}
EOF

# Create launcher script
echo "Creating launcher script..."
cat > "$QWEN_SOV_DIR/qwen-sov" << 'EOF'
#!/bin/bash
export QWEN_CODE_SETTINGS_DIR="$HOME/.qwen"
qwen "$@"
EOF
chmod +x "$QWEN_SOV_DIR/qwen-sov"

# Add to PATH in .zshrc (default macOS shell)
echo "Adding to PATH in .zshrc..."
if ! grep -q "qwen-sov" "$HOME/.zshrc" 2>/dev/null; then
    echo "export PATH=\"\$PATH:$QWEN_SOV_DIR\"" >> "$HOME/.zshrc"
fi

# Also add to .bashrc for compatibility
if ! grep -q "qwen-sov" "$HOME/.bashrc" 2>/dev/null; then
    echo "export PATH=\"\$PATH:$QWEN_SOV_DIR\"" >> "$HOME/.bashrc"
fi

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Run: source ~/.zshrc && qwen-sov"
echo "(or restart your terminal)"
echo ""
echo "This launches Qwen Code with your sovereign API at http://72.61.78.161:8182/v1"
