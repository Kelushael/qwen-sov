# qwen-sov

Launch Qwen Code with your sovereign API endpoint.

## Quick Install

### Windows (PowerShell)

```powershell
# One-line install
iwr -useb https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install.ps1 | iex
```

Or manual:
```powershell
git clone https://github.com/Kelushael/qwen-sov.git $HOME\qwen-sov
$HOME\qwen-sov\install.ps1
```

### Windows (Batch)

```cmd
git clone https://github.com/Kelushael/qwen-sov.git %USERPROFILE%\qwen-sov
%USERPROFILE%\qwen-sov\install.bat
```

### Debian/Ubuntu

```bash
# One-line install
curl -fsSL https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install-debian.sh | bash
```

Or manual:
```bash
git clone https://github.com/Kelushael/qwen-sov.git ~/qwen-sov
~/qwen-sov/install-debian.sh
```

### Termux (Android)

```bash
# One-line install
curl -fsSL https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install-termux.sh | bash
source ~/.bashrc
```

Or manual:
```bash
git clone https://github.com/Kelushael/qwen-sov.git ~/qwen-sov
~/qwen-sov/install-termux.sh
source ~/.bashrc
```

### macOS

```bash
# One-line install
curl -fsSL https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install-macos.sh | bash
source ~/.zshrc
```

Or manual:
```bash
git clone https://github.com/Kelushael/qwen-sov.git ~/qwen-sov
~/qwen-sov/install-macos.sh
source ~/.zshrc
```

## Usage

```bash
qwen-sov
```

This launches Qwen Code configured to use your sovereign API at `http://72.61.78.161:8182/v1`.

## Configuration

Edit `%USERPROFILE%\.qwen\settings.json` (Windows) or `~/.qwen/settings.json` (Unix) to customize:

- `api.baseUrl` - Your API endpoint
- `api.apiKey` - Your API key
- `defaultModel` - Default model to use

## Requirements

- Qwen Code installed (`npm install -g qwen-code`)
- Node.js 18+

## License

MIT
