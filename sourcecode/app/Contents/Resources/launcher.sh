#!/bin/zsh
set -u

app_root="$(cd "$(dirname "$0")/.." && pwd)"
wrapper_bin="$app_root/Resources/bin"
log_file="$HOME/Library/Logs/CodexScaleFix.log"
codex_app="/Applications/Codex.app"
codex_plus_bin="/Applications/Codex++.app/Contents/MacOS/CodexPlusPlus"

scale_factor="${CODEX_SCALE_FIX_FACTOR:-2}"
extra_args="${CODEX_SCALE_FIX_EXTRA_ARGS:---use-angle=gl --disable-zero-copy --disable-gpu-memory-buffer-compositor-resources}"

mkdir -p "$(dirname "$log_file")"

{
  printf '\n[%s] Codex Scale Fix launcher started, scale=%s, extra=%s\n' "$(/bin/date '+%Y-%m-%d %H:%M:%S')" "$scale_factor" "$extra_args"

  if [ ! -d "$codex_app" ]; then
    printf 'Codex.app not found at %s\n' "$codex_app"
    /usr/bin/open -a Finder /Applications
    exit 1
  fi

  /usr/bin/pkill -x CodexPlusPlus >/dev/null 2>&1 || true
  /usr/bin/osascript -e 'tell application id "com.openai.codex" to quit' >/dev/null 2>&1 || true

  for _ in $(/usr/bin/seq 1 50); do
    /usr/bin/pgrep -x Codex >/dev/null 2>&1 || break
    /bin/sleep 0.2
  done

  /usr/bin/pkill -x Codex >/dev/null 2>&1 || true

  if [ -x "$codex_plus_bin" ]; then
    printf 'Launching Codex++ with PATH shim\n'
    cd "$(dirname "$codex_plus_bin")" || exit 1
    PATH="$wrapper_bin:/usr/bin:/bin:/usr/sbin:/sbin" \
      CODEX_SCALE_FIX_ACTIVE=1 \
      CODEX_SCALE_FIX_FACTOR="$scale_factor" \
      CODEX_SCALE_FIX_EXTRA_ARGS="$extra_args" \
      "$codex_plus_bin" &
  else
    printf 'Codex++ not found; launching Codex directly\n'
    direct_args=(
      --remote-debugging-port=9229
      --remote-allow-origins=http://127.0.0.1:9229
      "--force-device-scale-factor=$scale_factor"
      ${=extra_args}
    )
    /usr/bin/open -n -a "$codex_app" --args "${direct_args[@]}"
  fi
} >>"$log_file" 2>&1

exit 0
