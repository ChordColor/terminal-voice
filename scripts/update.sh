#!/usr/bin/env bash
# Terminal Voice — Updater
# Downloads the latest scripts without touching your config or voice clips.

set -euo pipefail

BASE_URL="${TERMINAL_VOICE_URL:-https://raw.githubusercontent.com/ChordColor/terminal-voice/main}"
INSTALL_DIR="$HOME/.claude"

info()    { printf "  %s\n" "$1"; }
success() { printf "  \033[32m✓\033[0m %s\n" "$1"; }
warn()    { printf "  \033[33m⚠\033[0m %s\n" "$1" >&2; }

# Where this script lives (for local file detection)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}" 2>/dev/null)" 2>/dev/null && pwd 2>/dev/null || echo "")"

update_file() {
  local name="$1" dest="$2"
  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/$name" ]; then
    cp "$SCRIPT_DIR/$name" "$dest"
    chmod +x "$dest"
    success "$name (local)"
    return 0
  elif curl -fsSL "${BASE_URL}/scripts/$name" -o "$dest" 2>/dev/null; then
    chmod +x "$dest"
    success "$name (downloaded)"
    return 0
  else
    warn "Could not update $name"
    return 1
  fi
}

echo ""
echo "  \033[1mUpdating Terminal Voice\033[0m"
echo ""

update_file "statusline-command.sh" "$INSTALL_DIR/statusline.sh"
update_file "chime.sh" "$INSTALL_DIR/chime.sh"
update_file "uninstall.sh" "$INSTALL_DIR/uninstall-tv.sh"
update_file "update.sh" "$INSTALL_DIR/update-tv.sh"

echo ""
info "Preserved:"
info "  Config  → $INSTALL_DIR/terminal-voice.conf"
info "  Voices  → $INSTALL_DIR/voices/"
echo ""
echo "  \033[32m✅ Updated! Start a new Claude Code session to use the latest.\033[0m"
echo ""
