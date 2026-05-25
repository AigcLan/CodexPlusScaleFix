# Codex Scale Fix for macOS Intel

Local helper app for launching OpenAI Codex Desktop on Intel Retina Macs with a rendering workaround.

## Final Workaround

The final verified launch flags are:

```sh
--force-device-scale-factor=2
--use-angle=gl
--disable-zero-copy
--disable-gpu-memory-buffer-compositor-resources
```

The helper preserves Codex++ support by launching Codex++ with a temporary `open` wrapper earlier in `PATH`. When Codex++ launches `/Applications/Codex.app`, the wrapper injects the final flags.

## Requirements

- macOS on Intel (`x86_64`)
- `/Applications/Codex.app`
- Optional: `/Applications/Codex++.app`
- Xcode Command Line Tools for rebuilding (`cc`, `codesign`, `hdiutil`)

## Build

```sh
./build.sh
```

Outputs:

- `build/Codex Scale Fix.app`
- `dist/Codex-Scale-Fix-Intel.dmg`

## Install Locally

```sh
./build.sh --install
```

This installs:

```text
/Applications/Codex Scale Fix.app
```

## Notes

This is ad-hoc signed for local use, not notarized for public distribution.
