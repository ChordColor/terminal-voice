# Configuration Reference

Complete reference for every key in `~/.claude/terminal-voice.conf`.

The config file is a plain shell script sourced with `. "$TV_CONF"`. All values must be valid bash assignments.

## Schema

| Key | Type | Default | Valid Values | Description |
|-----|------|---------|-------------|-------------|
| `WEATHER_LOCATION` | string | `""` | Any city/region name | Weather data location. Empty = auto-detect via IP |
| `WEATHER_UNITS` | string | `"u"` | `"u"`, `"m"` | `u` = Fahrenheit/mph, `m` = Celsius/km/h |
| `EYE_BREAK_MINUTES` | integer | `25` | `15`–`60` | Eye break reminder interval in minutes |
| `STATUS_THEME` | string | `"full"` | `"full"`, `"standard"`, `"minimal"` | Number of status line rows |
| `STATUS_SHOW_WEATHER` | integer | `1` | `0`, `1` | Show temperature and wind |
| `STATUS_SHOW_MOON` | integer | `1` | `0`, `1` | Show moon phase emoji |
| `STATUS_SHOW_EYES` | integer | `1` | `0`, `1` | Show eye break countdown |
| `STATUS_SHOW_QUOTES` | integer | `1` | `0`, `1` | Show rotating quotes |
| `STATUS_SHOW_SUN` | integer | `1` | `0`, `1` | Show sunrise/sunset countdown |
| `STATUS_SHOW_DIRTY` | integer | `1` | `0`, `1` | Show git uncommitted changes count |
| `SOUND_EYES` | integer | `1` | `0`, `1` | Play sound on eye break |
| `SOUND_RATE_LIMIT` | integer | `1` | `0`, `1` | Play sound on rate limit warning |
| `SOUND_MILESTONES` | integer | `1` | `0`, `1` | Play sound on refresh milestones |
| `DEFAULT_VOICE` | string | `"Samantha"` | Any `say -v ?` voice | Fallback TTS voice |
| `DEFAULT_WORD` | string | `"Done"` | Any text | Word spoken by fallback voice |
| `DEFAULT_VOLUME` | string | `"0.50"` | `"0.00"`–`"1.00"` | Voice clip playback volume |
| `NOTIFY_AUDIO` | integer | `1` | `0`, `1` | Play sounds on local Mac speakers |
| `NOTIFY_BELL` | integer | `0` | `0`, `1` | Send terminal bell character |
| `NOTIFY_PUSH` | integer | `0` | `0`, `1` | Send push notification via ntfy.sh |
| `NOTIFY_PUSH_URL` | string | `""` | URL | ntfy.sh endpoint |
| `CUSTOM_QUOTES` | string | `""` | Pipe-delimited text | Custom quotes added to rotation |

## Notes

- **Boolean toggles** use `0`/`1`, not `true`/`false`
- **Strings** must be quoted: `WEATHER_LOCATION="New York"`
- **Volume** is a string (decimal), not an integer: `DEFAULT_VOLUME="0.50"`
- **Pipe delimiter** for quotes: `CUSTOM_QUOTES="Quote one|Quote two|Quote three"`
- All keys are optional — every key has a hardcoded default in the scripts
- Changes take effect on the next status line refresh (no restart needed)

## File Location

```
~/.claude/terminal-voice.conf
```

## Minimal Config

A config that changes only what you need:

```bash
WEATHER_LOCATION="Portland,OR"
STATUS_THEME="standard"
NOTIFY_BELL=1
```

Everything else falls back to defaults.
