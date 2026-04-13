# Status Line

The status line is a live-updating dashboard that appears below your Claude Code session. It shows context usage, rate limits, weather, eye break reminders, and more.

## How It Works

Claude Code pipes JSON data to `~/.claude/statusline.sh` on every refresh. The script parses the JSON with `jq`, gathers additional data (weather, git status, time), and outputs ANSI-colored text.

## Themes

Three themes control how much information is displayed:

### Full (3 lines)
```
 8% context  3% week 163H  24% session 170M
12:09 │ 3∆ │ eyes 5M
shellsauce │ rise 6H46M │ 🌗 │ 43° │ ↗6mph │ Take a sip.
```

### Standard (2 lines)
```
 8% context  3% week 163H  24% session 170M
12:09 │ 3∆ │ eyes 5M
```

### Minimal (1 line)
```
 8% context  3% week 163H  24% session 170M
```

Set with `STATUS_THEME` in your config.

## Line 1: Progress Bars

Always shown in all themes.

| Bar | Source | What it means |
|-----|--------|---------------|
| **Context** | `context_window.used_percentage` | How full the conversation context window is. High = approaching compaction |
| **Week** | `rate_limits.seven_day.used_percentage` | 7-day rate limit usage. Shows hours until reset (e.g., `163H`) |
| **Session** | `rate_limits.five_hour.used_percentage` | 5-hour rate limit usage. Shows minutes until reset (e.g., `170M`) |

Bars are color-coded: red, yellow, green/teal. The filled portion shows the percentage visually.

## Line 2: Time, Dirty, Eyes

Shown in `full` and `standard` themes.

| Element | Description |
|---------|-------------|
| **Time** | Current time in 12-hour format (no AM/PM) |
| **Dirty count** | Number of uncommitted git changes (e.g., `3∆`). Hidden if 0 |
| **Eyes** | Minutes until next eye break (e.g., `eyes 5M`) |

## Line 3: Project Info

Shown in `full` theme only.

| Element | Config key | Description |
|---------|-----------|-------------|
| **Project name** | always shown | Current directory name in rainbow colors |
| **Sunrise/Sunset** | `STATUS_SHOW_SUN` | Countdown to next sunrise or sunset (e.g., `rise 6H46M`, `set 2H34M`) |
| **Moon phase** | `STATUS_SHOW_MOON` | Current lunar phase emoji |
| **Temperature** | `STATUS_SHOW_WEATHER` | Current temperature (e.g., `43°`) |
| **Wind** | `STATUS_SHOW_WEATHER` | Wind direction and speed (e.g., `↗6mph`) |
| **Quote** | `STATUS_SHOW_QUOTES` | Rotating quote from built-in + custom list |

## Audio Cues

The status line triggers sounds based on events:

| Sound | Trigger | Config key | Debounce |
|-------|---------|-----------|----------|
| Tink | Eye break timer hits 0 | `SOUND_EYES` | 2 minutes |
| Basso | 5-hour rate limit exceeds 80% | `SOUND_RATE_LIMIT` | 5 minutes |
| Submarine | 7-day rate limit exceeds 80% | `SOUND_RATE_LIMIT` | 5 minutes |
| Hero | 100th refresh milestone | `SOUND_MILESTONES` | 30 seconds |

All sounds use macOS system sounds from `/System/Library/Sounds/`.

## Milestones ("Crazy Mode")

At refresh milestones, the status line enters a celebration mode with seasonal emoji:

| Milestone | Effect |
|-----------|--------|
| Every 10 refreshes | `VIBE CHECK` + seasonal emoji separators |
| Every 50 refreshes | `HALF CENTURY!` + emoji |
| Every 100 refreshes | `LEGENDARY! 100!` + Hero sound + extra emoji |

Emoji are seasonal:
- **Spring** (Mar-May): flowers, butterflies, rainbows
- **Summer** (Jun-Aug): sun, beach, watermelon
- **Autumn** (Sep-Nov): leaves, pumpkins, owls
- **Winter** (Dec-Feb): snowflakes, presents, hot cocoa

## Weather

Weather data comes from [wttr.in](https://wttr.in) and is cached for 10 minutes in `/tmp/.claude_tv_weather`.

- Location auto-detects via IP if `WEATHER_LOCATION` is empty
- Spaces in city names are URL-encoded automatically
- Units are controlled by `WEATHER_UNITS`: `"u"` for Fahrenheit/mph, `"m"` for Celsius/km/h

## Toggling Sections

Every section can be individually toggled in `~/.claude/terminal-voice.conf`. See [Configuration](configuration.md) for the full list.
