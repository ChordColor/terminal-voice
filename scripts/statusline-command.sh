#!/usr/bin/env bash
input=$(cat)
ESC=$'\e'

# Guard: jq is required for parsing Claude Code status data
if ! command -v jq &>/dev/null; then
  echo "Terminal Voice: jq not found — run: brew install jq"
  exit 0
fi

# ─── Configuration ──────────────────────────────────

TV_CONF="$HOME/.claude/terminal-voice.conf"

WEATHER_LOCATION=""
WEATHER_UNITS="u"
EYE_BREAK_MINUTES=25
STATUS_SHOW_WEATHER=1
STATUS_SHOW_MOON=1
STATUS_SHOW_EYES=1
STATUS_SHOW_QUOTES=1
STATUS_SHOW_SUN=1
STATUS_SHOW_DIRTY=1
STATUS_THEME="full"
SOUND_EYES=1
SOUND_RATE_LIMIT=1
SOUND_MILESTONES=1
NOTIFY_AUDIO=1
NOTIFY_BELL=0
NOTIFY_PUSH=0
NOTIFY_PUSH_URL=""
CUSTOM_QUOTES=""

[ -f "$TV_CONF" ] && . "$TV_CONF"

# ─── Functions ───────────────────────────────────────

# Rainbow letters (uses global colors array)
rainbow_letters() {
  local nc=${#colors[@]}
  local ci=0
  local str="$1"
  for (( i=0; i<${#str}; i++ )); do
    local ch="${str:$i:1}"
    local c=${colors[$((ci % nc))]}
    printf '%s' "${ESC}[${c}m${ch}"
    ci=$((ci + 1))
  done
  printf '%s' "${ESC}[0m"
}

# Progress bar: colored background fill with text inside, padded to fixed width
pbar() {
  local pct=${1:-0}
  local text="${2:- }"
  local width=${3:-20}
  text=$(printf "%-${width}s" "$text")
  text="${text:0:$width}"
  local filled=$(( pct * width / 100 ))
  [ "$filled" -gt "$width" ] && filled=$width
  [ "$pct" -gt 0 ] && [ "$filled" -lt 1 ] && filled=1
  [ "$filled" -lt 0 ] && filled=0
  local fg=${colors[$((ci++ % nc))]}
  local bg=$((fg + 10))
  printf "${ESC}[97;${bg}m%s" "${text:0:$filled}"
  printf "${ESC}[${fg};100m%s${ESC}[0m" "${text:$filled}"
}

# Debounced notification (audio + bell + push)
play_sound() {
  local sound=$1
  local key=$2
  local debounce=${3:-60}
  local msg="${4:-}"
  local flag="/tmp/.claude_sound_${key}"
  local last=0
  [ -f "$flag" ] && last=$(cat "$flag" 2>/dev/null)
  if [ $((now_s - ${last:-0})) -ge "$debounce" ]; then
    [ "$NOTIFY_AUDIO" -eq 1 ] && afplay "/System/Library/Sounds/${sound}.aiff" 2>/dev/null &
    [ "$NOTIFY_BELL" -eq 1 ] && printf '\a' > /dev/tty 2>/dev/null
    if [ "$NOTIFY_PUSH" -eq 1 ] && [ -n "$NOTIFY_PUSH_URL" ] && [ -n "$msg" ]; then
      curl -sf -H "Title: Terminal Voice" -d "$msg" "$NOTIFY_PUSH_URL" &>/dev/null &
    fi
    printf '%s' "$now_s" > "$flag"
  fi
}

# ─── Data Gathering ─────────────────────────────────

# Project name + working dir
project=$(basename "$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')")
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')

# Refresh counter + crazy levels
count_file="/tmp/.claude_statusline_count"
count=0
[ -f "$count_file" ] && count=$(cat "$count_file" 2>/dev/null)
count=$((count + 1))
printf '%s' "$count" > "$count_file"

crazy=0; crazy_level=0
if [ $((count % 100)) -eq 0 ]; then
  crazy=1; crazy_level=3
elif [ $((count % 50)) -eq 0 ]; then
  crazy=1; crazy_level=2
elif [ $((count % 10)) -eq 0 ]; then
  crazy=1; crazy_level=1
fi

# Timestamps
now_s=$(date +%s)

# Context
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
used_int=0
[ -n "$used" ] && used_int=$(printf "%.0f" "$used" 2>/dev/null)
[ -z "$used_int" ] && used_int=0

# Rate limits
seven_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')

week_int=0; week_h=""
if [ -n "$seven_pct" ]; then
  week_int=$(printf "%.0f" "$seven_pct" 2>/dev/null)
  [ -z "$week_int" ] && week_int=0
  sr=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
  if [ -n "$sr" ]; then
    ss=$(( sr - now_s ))
    [ "$ss" -gt 0 ] && week_h=$(( ss / 3600 ))
  fi
fi

sess_int=0; sess_m=""
if [ -n "$five_pct" ]; then
  sess_int=$(printf "%.0f" "$five_pct" 2>/dev/null)
  [ -z "$sess_int" ] && sess_int=0
  fr=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
  if [ -n "$fr" ]; then
    fs=$(( fr - now_s ))
    [ "$fs" -gt 0 ] && sess_m=$(( fs / 60 ))
  fi
fi

# Git dirty count (skip if toggled off)
dirty=0
[ "$STATUS_SHOW_DIRTY" -eq 1 ] && [ -n "$cwd" ] && dirty=$(git -C "$cwd" status --porcelain 2>/dev/null | wc -l | tr -d ' ')

# Current time (no AM/PM)
cur_time=$(date +"%I:%M" | sed 's/^0//')

# Weather (cached 10 min, skip if both weather and sun are off)
temp_str=""
wind_str=""
sunrise=""
sunset=""

if [ "$STATUS_SHOW_WEATHER" -eq 1 ] || [ "$STATUS_SHOW_SUN" -eq 1 ]; then
  cache_file="/tmp/.claude_tv_weather"

  if [ -f "$cache_file" ]; then
    cache_ts=$(sed -n '1p' "$cache_file" 2>/dev/null)
    age=$(( now_s - ${cache_ts:-0} ))
    if [ "$age" -lt 600 ]; then
      temp_str=$(sed -n '2p' "$cache_file" 2>/dev/null)
      sunrise=$(sed -n '3p' "$cache_file" 2>/dev/null)
      sunset=$(sed -n '4p' "$cache_file" 2>/dev/null)
      wind_str=$(sed -n '5p' "$cache_file" 2>/dev/null)
    fi
  fi

  if [ -z "$temp_str" ]; then
    wttr_loc=$(printf '%s' "$WEATHER_LOCATION" | sed 's/ /+/g')
    raw=$(curl -sf --max-time 3 "wttr.in/${wttr_loc}?format=%s~%S~%t~%w&${WEATHER_UNITS}" 2>/dev/null | tr -d '\r')
    if [ -n "$raw" ]; then
      sunset=$(echo "$raw" | cut -d'~' -f1 | sed 's/^ *//;s/ *$//')
      sunrise=$(echo "$raw" | cut -d'~' -f2 | sed 's/^ *//;s/ *$//')
      temp_str=$(echo "$raw" | cut -d'~' -f3 | sed 's/^ *//;s/ *$//;s/^+//')
      wind_str=$(echo "$raw" | cut -d'~' -f4 | sed 's/^ *//;s/ *$//')
      printf "%s\n%s\n%s\n%s\n%s\n" "$now_s" "$temp_str" "$sunrise" "$sunset" "$wind_str" > "$cache_file"
    else
      temp_str="--"
      wind_str="--"
    fi
  fi
  temp_str=$(echo "$temp_str" | sed 's/[FC]$//')
  wind_str=$(echo "$wind_str" | sed 's/ //g')
fi

# Sunrise / sunset (skip if toggled off)
sun_label=""
sun_time=""
if [ "$STATUS_SHOW_SUN" -eq 1 ] && [ -n "$sunrise" ] && [ -n "$sunset" ]; then
  today=$(date +"%Y-%m-%d")
  rise_epoch=$(date -j -f "%Y-%m-%d %H:%M:%S" "$today $sunrise" +%s 2>/dev/null)
  set_epoch=$(date -j -f "%Y-%m-%d %H:%M:%S" "$today $sunset" +%s 2>/dev/null)
  if [ -n "$rise_epoch" ] && [ -n "$set_epoch" ]; then
    next_rise=$rise_epoch
    [ "$next_rise" -le "$now_s" ] && next_rise=$((next_rise + 86400))
    next_set=$set_epoch
    [ "$next_set" -le "$now_s" ] && next_set=$((next_set + 86400))
    if [ "$next_rise" -lt "$next_set" ]; then
      secs=$((next_rise - now_s)); sun_label="rise"
    else
      secs=$((next_set - now_s)); sun_label="set"
    fi
    sh=$((secs / 3600)); sm=$(( (secs % 3600) / 60 ))
    [ "$sh" -gt 0 ] && sun_time="${sh}H${sm}M" || sun_time="${sm}M"
  fi
fi

# Moon phase (skip if toggled off)
moon=""
if [ "$STATUS_SHOW_MOON" -eq 1 ]; then
  lunar_ref=947182440
  lunar_cyc=2551444
  moon_age=$(( (now_s - lunar_ref) % lunar_cyc ))
  moon_phase=$(( moon_age * 8 / lunar_cyc ))
  case $moon_phase in
    0) moon="🌑";; 1) moon="🌒";; 2) moon="🌓";; 3) moon="🌔";;
    4) moon="🌕";; 5) moon="🌖";; 6) moon="🌗";; 7) moon="🌘";;
    *) moon="🌑";;
  esac
fi

# Eye break (skip if both display and sound are off)
eye_min=0
if [ "$STATUS_SHOW_EYES" -eq 1 ] || [ "$SOUND_EYES" -eq 1 ]; then
  eye_cycle=$((EYE_BREAK_MINUTES * 60))
  eye_secs=$(( eye_cycle - (now_s % eye_cycle) ))
  eye_min=$(( eye_secs / 60 ))
fi

# Rotating quotes (skip if toggled off)
quote=""
if [ "$STATUS_SHOW_QUOTES" -eq 1 ]; then
  quotes=(
    "Every interval has a color."
    "Ship it."
    "Make it work, make it right, make it fast."
    "The best code is no code."
    "☕ Take a sip."
    "🎵 Music is the space between the notes."
    "Look up. The sky is right there."
    "You're building something cool."
    "Trust the process."
    "What would the user want?"
    "Simplicity is the ultimate sophistication."
    "Done is better than perfect."
    "Code is poetry."
    "Breathe."
    "🎸 Play a chord."
    "Small steps, big vision."
    "Delete more code than you write."
    "🧠 Take a brain break."
    "See the music."
  )
  if [ -n "$CUSTOM_QUOTES" ]; then
    IFS='|' read -ra cq <<< "$CUSTOM_QUOTES"
    quotes+=("${cq[@]}")
  fi
  quote="${quotes[$((count % ${#quotes[@]}))]}"
fi

# ─── Full Rainbow Palette ───────────────────────────

colors=(31 33 32 36 34 35 91 93 92 96 94 95)
nc=12

# ─── Seasonal Crazy Emojis ──────────────────────────

month=$(date +"%m" | sed 's/^0//')
if [ "$month" -ge 3 ] && [ "$month" -le 5 ]; then
  crazy_emoji=("🌸" "🌷" "🌱" "🦋" "🐣" "🌼" "🐝" "🌿" "☘️" "🌺" "🌈" "🐰" "💐" "🪻" "🧚")
elif [ "$month" -ge 6 ] && [ "$month" -le 8 ]; then
  crazy_emoji=("☀️" "🏖️" "🌊" "🍉" "🌻" "🔥" "🌞" "🍦" "⛱️" "🌴" "🦩" "🐚" "🧊" "🎆" "🌅")
elif [ "$month" -ge 9 ] && [ "$month" -le 11 ]; then
  crazy_emoji=("🍂" "🍁" "🎃" "🌾" "🍎" "🥧" "🦉" "🌰" "🍄" "🦊" "🕸️" "🫖" "🧶" "🪵" "🌙")
else
  crazy_emoji=("❄️" "⛄" "🌨️" "🎄" "🎁" "☃️" "🧣" "🫎" "🕯️" "✨" "🎅" "🧊" "🌟" "🎿" "🤶")
fi
re() { printf '%s' "${crazy_emoji[$((RANDOM % ${#crazy_emoji[@]}))]}" ; }

# ─── Audio Cues (debounced, respects sound toggles) ─

[ "$SOUND_EYES" -eq 1 ] && [ "$eye_min" -eq 0 ] && play_sound "Tink" "eyes" 120 "Eye break — look away for 20 seconds"
[ "$SOUND_RATE_LIMIT" -eq 1 ] && [ "$sess_int" -ge 80 ] && play_sound "Basso" "rate5h" 300 "Rate limit: ${sess_int}% of 5-hour limit"
[ "$SOUND_RATE_LIMIT" -eq 1 ] && [ "$week_int" -ge 80 ] && play_sound "Submarine" "rate7d" 300 "Rate limit: ${week_int}% of weekly limit"
[ "$SOUND_MILESTONES" -eq 1 ] && [ "$crazy_level" -ge 3 ] && play_sound "Hero" "crazy100" 30 "Legendary! ${count} refreshes!"

# ─── Output Helpers ─────────────────────────────────

ci=0
pc() { printf "${ESC}[${colors[$((ci++ % nc))]}m%s" "$1"; }
sp() { printf ' '; }
div() {
  if [ "$crazy" -eq 1 ]; then
    printf " %s " "$(re)"
  else
    printf "${ESC}[2m │ ${ESC}[0m"
  fi
}

# ═══ LINE 1: three uniform bars (all themes) ═══

bar_w=16
ctx_text=" ${used_int}% ctx "
week_text=" ${week_int}% wk${week_h:+ ${week_h}H} "
sess_text=" ${sess_int}% ses${sess_m:+ ${sess_m}M} "

[ "$crazy" -eq 1 ] && printf "%s " "$(re)"
pbar "$used_int" "$ctx_text" "$bar_w"
sp
pbar "$week_int" "$week_text" "$bar_w"
sp
pbar "$sess_int" "$sess_text" "$bar_w"
[ "$crazy" -eq 1 ] && printf " %s" "$(re)"
printf "${ESC}[0m\n"

# ═══ LINE 2: time │ dirty │ eyes (standard + full) ═══

if [ "$STATUS_THEME" != "minimal" ]; then
  ci=0
  [ "$crazy" -eq 1 ] && printf "%s " "$(re)"
  pc "$cur_time"
  [ "$STATUS_SHOW_DIRTY" -eq 1 ] && [ "$dirty" -gt 0 ] && { div; pc "${dirty}∆"; }
  [ "$STATUS_SHOW_EYES" -eq 1 ] && { div; pc "eyes"; sp; pc "${eye_min}M"; }
  [ "$crazy" -eq 1 ] && printf " %s" "$(re)"
  printf "${ESC}[0m\n"
fi

# ═══ LINE 3: project │ sun │ moon │ weather │ quote (full only) ═══

if [ "$STATUS_THEME" = "full" ]; then
  ci=0
  [ "$crazy" -eq 1 ] && printf "%s " "$(re)"
  rainbow_letters "$project"
  [ "$STATUS_SHOW_SUN" -eq 1 ] && [ -n "$sun_label" ] && { div; pc "$sun_label"; sp; pc "$sun_time"; }
  [ "$STATUS_SHOW_MOON" -eq 1 ] && [ -n "$moon" ] && { div; printf "%s" "$moon"; }
  [ "$STATUS_SHOW_WEATHER" -eq 1 ] && [ -n "$temp_str" ] && [ "$temp_str" != "--" ] && { div; pc "$temp_str"; }
  [ "$STATUS_SHOW_WEATHER" -eq 1 ] && [ -n "$wind_str" ] && [ "$wind_str" != "--" ] && { div; pc "$wind_str"; }
  if [ "$crazy_level" -ge 3 ]; then
    div; printf "%s " "$(re)$(re)"; pc "LEGENDARY! ${count}!"; printf " %s" "$(re)$(re)"
  elif [ "$crazy_level" -ge 2 ]; then
    div; printf "%s " "$(re)"; pc "HALF CENTURY!"; printf " %s" "$(re)"
  elif [ "$crazy" -eq 1 ]; then
    div; pc "VIBE CHECK"
  elif [ "$STATUS_SHOW_QUOTES" -eq 1 ] && [ -n "$quote" ]; then
    div; pc "$quote"
  fi
  [ "$crazy" -eq 1 ] && printf " %s" "$(re)"
  printf "${ESC}[0m"
fi
