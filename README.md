# homebrew-tilde

Homebrew tap for the [Tilde text editor](https://os.ghalkes.nl/tilde/) — a terminal-based text editor with an interface similar to GUI editors.

This tap installs a **pre-built macOS binary** from [dflynnwit/tilde](https://github.com/dflynnwit/tilde), so no compilation is required.

## Installation

```bash
brew tap dflynnwit/tilde
brew install tilde
```

Then just run:

```bash
tilde [file]
```

## Notes

- **Apple Silicon (arm64)** only for now.
- All libraries and character-set data files are bundled — no extra dependencies needed.
- Gatekeeper quarantine is cleared automatically on first run.

## Source

The pre-built binaries are produced by the GitHub Actions workflow in [dflynnwit/tilde](https://github.com/dflynnwit/tilde/actions).  
The upstream project is [gphalkes/tilde](https://github.com/gphalkes/tilde).
