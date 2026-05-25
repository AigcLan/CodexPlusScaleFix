#!/bin/zsh
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
build_dir="$root/build"
dist_dir="$root/dist"
app_name="Codex Scale Fix.app"
app_path="$build_dir/$app_name"
dmg_path="$dist_dir/Codex-Scale-Fix-Intel.dmg"

rm -rf "$build_dir" "$dist_dir"
mkdir -p "$app_path/Contents/MacOS" "$app_path/Contents/Resources/bin" "$dist_dir"

cc -O2 -Wall -Wextra -o "$app_path/Contents/MacOS/CodexScaleFix" "$root/CodexScaleFixLauncher.c"

cp "$root/app/Contents/Info.plist" "$app_path/Contents/Info.plist"
cp "$root/app/Contents/Resources/launcher.sh" "$app_path/Contents/Resources/launcher.sh"
cp "$root/app/Contents/Resources/bin/open" "$app_path/Contents/Resources/bin/open"

if [ -f "/Applications/Codex.app/Contents/Resources/icon.icns" ]; then
  cp "/Applications/Codex.app/Contents/Resources/icon.icns" "$app_path/Contents/Resources/icon.icns"
fi

chmod +x "$app_path/Contents/MacOS/CodexScaleFix" \
  "$app_path/Contents/Resources/launcher.sh" \
  "$app_path/Contents/Resources/bin/open"

codesign --force --deep --sign - "$app_path"
xattr -dr com.apple.quarantine "$app_path" 2>/dev/null || true

stage="$build_dir/dmg-stage"
mkdir -p "$stage"
ditto "$app_path" "$stage/$app_name"
ln -s /Applications "$stage/Applications"
cat > "$stage/README.txt" <<'EOF'
Codex Scale Fix for macOS Intel

Install:
1. Drag "Codex Scale Fix.app" into the Applications shortcut.
2. Launch Codex with "Codex Scale Fix.app" instead of the original Codex icon.

This helper starts Codex/Codex++ with:
--force-device-scale-factor=2
--use-angle=gl
--disable-zero-copy
--disable-gpu-memory-buffer-compositor-resources

This is a local ad-hoc signed helper, not a notarized public installer.
EOF

hdiutil create -volname "Codex Scale Fix Intel" -srcfolder "$stage" -ov -format UDZO "$dmg_path"
xattr -dr com.apple.quarantine "$dmg_path" 2>/dev/null || true

if [ "${1:-}" = "--install" ]; then
  rm -rf "/Applications/$app_name"
  ditto "$app_path" "/Applications/$app_name"
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "/Applications/$app_name" >/dev/null 2>&1 || true
fi

echo "Built app: $app_path"
echo "Built DMG: $dmg_path"
