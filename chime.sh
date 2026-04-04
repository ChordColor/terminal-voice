#!/usr/bin/env bash
# Per-project voice notification (voice-only, no chimes)
# Configure: open ~/.claude/chime-picker.html

dir=$(basename "$PWD")
vd="$HOME/.claude/voices"

pv() {
  if [ -f "$vd/${1}.aiff" ]; then
    afplay -v "$2" "$vd/${1}.aiff" &
  else
    say -v "$3" "$4" &
  fi
}

case "$dir" in
  chordcolor) pv chordcolor 0.50 Daniel "Chord" ;;
  noisemap)   pv noisemap   0.50 Karen  "Noise" ;;
  lifelore)   pv lifelore   0.50 Moira  "Life"  ;;
  notes)      pv notes      0.50 Tom    "Notes" ;;
  *)          pv default    0.50 Samantha "Done" ;;
esac
