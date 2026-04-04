#!/usr/bin/env bash
# Per-project voice notification — plays a unique voice clip per directory.
# Supports three notification channels: audio (local), bell (SSH/tmux), push (ntfy.sh).
# Voice clips live in ~/.claude/voices/<dirname>.aiff

dir=$(basename "$PWD")
vd="$HOME/.claude/voices"

# Load config
TV_CONF="$HOME/.claude/terminal-voice.conf"
DEFAULT_VOICE="Samantha"
DEFAULT_WORD="Done"
DEFAULT_VOLUME="0.50"
NOTIFY_AUDIO=1
NOTIFY_BELL=0
NOTIFY_PUSH=0
NOTIFY_PUSH_URL=""
[ -f "$TV_CONF" ] && . "$TV_CONF"

# Audio — plays on local Mac speakers
if [ "$NOTIFY_AUDIO" -eq 1 ]; then
  if [ -f "$vd/${dir}.aiff" ]; then
    afplay -v "$DEFAULT_VOLUME" "$vd/${dir}.aiff" &
  elif [ -f "$vd/default.aiff" ]; then
    afplay -v "$DEFAULT_VOLUME" "$vd/default.aiff" &
  else
    say -v "$DEFAULT_VOICE" "$DEFAULT_WORD" &
  fi
fi

# Bell — works over SSH/tmux (triggers vibrate/sound in Terminus, iTerm, etc.)
[ "$NOTIFY_BELL" -eq 1 ] && printf '\a' > /dev/tty 2>/dev/null

# Push — sends notification via ntfy.sh (or any POST-compatible endpoint)
if [ "$NOTIFY_PUSH" -eq 1 ] && [ -n "$NOTIFY_PUSH_URL" ]; then
  curl -sf -H "Title: Terminal Voice" -H "Tags: white_check_mark" \
    -d "Task complete: $dir" "$NOTIFY_PUSH_URL" &>/dev/null &
fi
