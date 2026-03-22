#!/bin/bash
# qwen-sov Debian/Ubuntu Installer
# Installs qwen-sov launcher for using your sovereign API with Qwen Code

set -e

echo "=== qwen-sov Debian/Ubuntu Installer ==="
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

# Create symlink in /usr/local/bin for system-wide access
echo "Creating system-wide symlink..."
sudo ln -sf "$QWEN_SOV_DIR/qwen-sov" /usr/local/bin/qwen-sov

echo ""
echo "=== Installation Complete ==="
echo ""
echo "You can now run: qwen-sov"
echo ""
echo "Or add to PATH in ~/.bashrc or ~/.zshrc:"
echo "  export PATH=\"\$PATH:$QWEN_SOV_DIR\""
echo ""
echo "This launches Qwen Code with your sovereign API at http://72.61.78.161:8182/v1"
