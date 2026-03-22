#!/usr/bin/env bash
# qwen-sov Installer
# Installs qwen-sov launcher for using your sovereign API with Qwen Code

set -e

echo "=== qwen-sov Installer ==="
echo ""

# Detect home directory
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    HOME_DIR="$USERPROFILE"
    SCRIPT_EXT=".bat"
else
    HOME_DIR="$HOME"
    SCRIPT_EXT=".sh"
fi

QWEN_DIR="$HOME_DIR/.qwen"
QWEN_SOV_DIR="$HOME_DIR/qwen-sov"

echo "Installing to: $QWEN_SOV_DIR"
echo ""

# Create .qwen settings if not exists
if [[ ! -d "$QWEN_DIR" ]]; then
    echo "Creating .qwen directory..."
    mkdir -p "$QWEN_DIR"
fi

# Create/update settings.json for sovereign API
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

if [[ "$SCRIPT_EXT" == ".bat" ]]; then
    # Windows batch file
    cat > "$QWEN_SOV_DIR/qwen-sov.bat" << 'EOF'
@echo off
set QWEN_CODE_SETTINGS_DIR=%USERPROFILE%\.qwen
qwen
EOF
else
    # Unix shell script
    cat > "$QWEN_SOV_DIR/qwen-sov" << 'EOF'
#!/bin/bash
export QWEN_CODE_SETTINGS_DIR="$HOME/.qwen"
qwen "$@"
EOF
    chmod +x "$QWEN_SOV_DIR/qwen-sov"
fi

echo ""
echo "=== Installation Complete ==="
echo ""
echo "To use qwen-sov:"
echo ""
if [[ "$SCRIPT_EXT" == ".bat" ]]; then
    echo "1. Add to PATH (run in PowerShell as Admin):"
    echo "   [Environment]::SetEnvironmentVariable('Path', \$env:Path + ';$QWEN_SOV_DIR', 'User')"
    echo ""
    echo "2. Restart your terminal"
    echo ""
    echo "3. Run: qwen-sov"
else
    echo "1. Add to PATH:"
    echo "   export PATH=\"\$PATH:$QWEN_SOV_DIR\"  # Add to ~/.bashrc or ~/.zshrc"
    echo ""
    echo "2. Run: qwen-sov"
fi
echo ""
echo "This launches Qwen Code with your sovereign API at http://72.61.78.161:8182/v1"
