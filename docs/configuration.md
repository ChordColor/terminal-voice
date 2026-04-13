# Configuration

Terminal Voice is configured via `~/.claude/terminal-voice.conf` — a plain shell file sourced by the scripts. Every key has a default, so the file is optional.

## Editing

Edit the file directly:
```bash
vim ~/.claude/terminal-voice.conf
```

Or use the [web configurator](https://terminalvoice.app/configure) to generate a config visually.

Changes take effect on the next status line refresh (a few seconds) — no restart needed.

## Settings

### Weather

| Key | Default | Description |
|-----|---------|-------------|
| `WEATHER_LOCATION` | `""` (auto-detect via IP) | City or region. Examples: `"New York"`, `"London,UK"`, `"Escalante,Utah"` |
| `WEATHER_UNITS` | `"u"` | `"u"` = Fahrenheit/mph, `"m"` = Celsius/km/h |

Weather data is fetched from [wttr.in](https://wttr.in) and cached for 10 minutes.

### Eye Break

| Key | Default | Description |
|-----|---------|-------------|
| `EYE_BREAK_MINUTES` | `25` | Pomodoro-style break reminder interval (15-60 minutes) |

When the timer hits 0, a sound plays (configurable) reminding you to look away from the screen for 20 seconds.

### Status Line Theme

| Key | Default | Description |
|-----|---------|-------------|
| `STATUS_THEME` | `"full"` | `"full"` = 3 lines, `"standard"` = 2 lines, `"minimal"` = 1 line |

- **full** — bars + time/dirty/eyes + project/sun/moon/weather/quote
- **standard** — bars + time/dirty/eyes
- **minimal** — bars only

### Section Toggles

Control which elements appear. Set to `0` to hide. Only affects `full` and `standard` themes.

| Key | Default | Description |
|-----|---------|-------------|
| `STATUS_SHOW_WEATHER` | `1` | Temperature and wind speed |
| `STATUS_SHOW_MOON` | `1` | Current moon phase emoji |
| `STATUS_SHOW_EYES` | `1` | Eye break countdown timer |
| `STATUS_SHOW_QUOTES` | `1` | Rotating motivational quotes |
| `STATUS_SHOW_SUN` | `1` | Sunrise/sunset countdown |
| `STATUS_SHOW_DIRTY` | `1` | Git uncommitted changes count |

### Sound Toggles

| Key | Default | Description |
|-----|---------|-------------|
| `SOUND_EYES` | `1` | Play a sound when eye break timer hits 0 |
| `SOUND_RATE_LIMIT` | `1` | Play a sound when rate limits exceed 80% |
| `SOUND_MILESTONES` | `1` | Play celebration sounds at refresh milestones (every 10/50/100) |

### Voice Defaults

Used by `chime.sh` when no per-project voice clip exists.

| Key | Default | Description |
|-----|---------|-------------|
| `DEFAULT_VOICE` | `"Samantha"` | macOS TTS voice name. Run `say -v ?` to see all available voices |
| `DEFAULT_WORD` | `"Done"` | Word spoken by the fallback voice |
| `DEFAULT_VOLUME` | `"0.50"` | Playback volume for voice clips (`0.00` to `1.00`) |

### Notification Channels

How you receive alerts. Enable multiple for redundancy.

| Key | Default | Description |
|-----|---------|-------------|
| `NOTIFY_AUDIO` | `1` | Play sounds via `afplay`/`say` (local Mac speakers only) |
| `NOTIFY_BELL` | `0` | Send terminal bell `\a` (works over SSH/tmux) |
| `NOTIFY_PUSH` | `0` | Send push notification via ntfy.sh |
| `NOTIFY_PUSH_URL` | `""` | ntfy.sh endpoint URL, e.g. `"https://ntfy.sh/tv-yourname-secret"` |

See [Remote Access](remote-access.md) for detailed setup.

### Custom Quotes

| Key | Default | Description |
|-----|---------|-------------|
| `CUSTOM_QUOTES` | `""` | Pipe-delimited list of quotes added to the built-in rotation |

Example:
```bash
CUSTOM_QUOTES="Stay curious|Build something great|Keep shipping"
```

## Example Config File

See [`scripts/terminal-voice.conf.example`](../scripts/terminal-voice.conf.example) for a fully annotated config with all keys and their defaults.
