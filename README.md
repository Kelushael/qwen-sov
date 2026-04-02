# qwen-sov

`qwen-sov` installs a private `qwen-code` runtime and points it at your sovereign OpenAI-compatible endpoint.

It is built to be low-friction:
- no global `qwen` command required
- private bundled `qwen-code` install under your home directory
- safe `settings.json` merge instead of full overwrite
- user-local launcher added to `PATH` automatically

Default endpoint: `http://72.61.78.161:8182/v1`

## Quick Install

### Windows (PowerShell)

```powershell
iwr -useb https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install.ps1 | iex
```

### Windows (Batch)

```cmd
git clone https://github.com/Kelushael/qwen-sov.git %USERPROFILE%\qwen-sov
%USERPROFILE%\qwen-sov\install.bat
```

### Debian / Ubuntu

```bash
curl -fsSL https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install-debian.sh | bash
```

### Termux

```bash
curl -fsSL https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install-termux.sh | bash
```

### macOS

```bash
curl -fsSL https://raw.githubusercontent.com/Kelushael/qwen-sov/main/install-macos.sh | bash
```

## Usage

```bash
qwen-sov --help
qwen-sov
```

## Overrides

You can override the defaults during install.

### PowerShell

```powershell
.\install.ps1 -BaseUrl "http://your-host:8182/v1" -ApiKey "local" -Model "sovereign"
```

### Bash

```bash
QWEN_SOV_BASE_URL="http://your-host:8182/v1" QWEN_SOV_API_KEY="local" QWEN_SOV_MODEL="sovereign" ./install.sh
```

## What It Changes

- installs bundled `qwen-code` under `~/qwen-sov/vendor` or `%USERPROFILE%\qwen-sov\vendor`
- merges a `sovereign` provider into `~/.qwen/settings.json`
- creates a `qwen-sov` launcher in your user bin directory
- keeps a one-time backup at `settings.json.bak` if you already had config

## Requirements

- Node.js 18+
- npm

## License

MIT
