# tt — releases

Download page for `tt`. Source is private; only built binaries live here.

**Windows (PowerShell):**
```
irm https://github.com/sait-turanalp/tt-releases/releases/latest/download/install.ps1 | iex
```
**macOS (Terminal):**
```
curl -fsSL https://github.com/sait-turanalp/tt-releases/releases/latest/download/install.sh | sh
```
Fallback: `tt-windows.zip` from the latest release (see KURULUM.txt inside).

Every release is tested on a clean Windows runner (`.github/workflows/windows.yml`) using the published files.
