#!/usr/bin/env bash
# Terminal Voice — Uninstaller
# Removes all Terminal Voice files and settings. Does not touch ~/.claude/ itself.

set -euo pipefail

INSTALL_DIR="$HOME/.claude"
SETTINGS_FILE="$INSTALL_DIR/settings.json"

info()    { printf "  %s\n" "$1"; }
success() { printf "  \033[32m✓\033[0m %s\n" "$1"; }
warn()    { printf "  \033[33m⚠\033[0m %s\n" "$1"; }

echo ""
echo "  \033[1mUninstalling Terminal Voice\033[0m"
echo ""

# ─── Remove scripts ─────────────────────────────────

for f in statusline.sh chime.sh terminal-voice.conf uninstall-tv.sh update-tv.sh; do
  if [ -f "$INSTALL_DIR/$f" ]; then
    rm "$INSTALL_DIR/$f"
    success "Removed $f"
  fi
done

# ─── Remove voice clips ─────────────────────────────

if [ -d "$INSTALL_DIR/voices" ]; then
  count=$(find "$INSTALL_DIR/voices" -name "*.aiff" 2>/dev/null | wc -l | tr -d ' ')
  rm -rf "$INSTALL_DIR/voices"
  success "Removed voices/ ($count clips)"
fi

# ─── Clean settings.json ────────────────────────────

if [ -f "$SETTINGS_FILE" ] && command -v jq &>/dev/null && jq empty "$SETTINGS_FILE" 2>/dev/null; then
  tmp=$(mktemp)

  # Remove statusLineCommand + chime.sh hooks in a single jq pass
  jq '
    del(.statusLineCommand)
    | if .hooks.Stop then
        .hooks.Stop = [.hooks.Stop[] | select(
          (.hooks // []) | all(.command != "bash ~/.claude/chime.sh")
        )]
        | if .hooks.Stop == [] then del(.hooks.Stop) else . end
        | if .hooks == {} then del(.hooks) else . end
      else . end
  ' "$SETTINGS_FILE" > "$tmp" 2>/dev/null && mv "$tmp" "$SETTINGS_FILE"

  rm -f "$tmp"
  success "Cleaned settings.json"
else
  [ -f "$SETTINGS_FILE" ] && warn "Could not parse settings.json — clean manually if needed"
fi

# ─── Remove temp/cache files ────────────────────────

rm -f /tmp/.claude_tv_weather /tmp/.claude_statusline_count /tmp/.claude_sound_*
success "Cleaned temp files"

# ─── Backup info ────────────────────────────────────

if [ -f "${SETTINGS_FILE}.tv-backup" ]; then
  echo ""
  info "Settings backup still available at:"
  info "  ${SETTINGS_FILE}.tv-backup"
  info "Delete it manually if you no longer need it."
fi

echo ""
echo "  \033[32m✅ Terminal Voice uninstalled.\033[0m"
echo ""
