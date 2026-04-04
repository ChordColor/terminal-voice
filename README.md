# Terminal Voice

> Give your terminal a voice.

Voice notifications, a rich status line, and total customization for your AI coding terminal. Built for [Claude Code](https://claude.ai/code), free and open-source.

## Install

```bash
curl -fsSL https://terminalvoice.app/install.sh | bash
```

The installer detects your projects, assigns unique voices, configures your status line, and sets up Claude Code hooks — all in about 10 seconds.

## Features

### Voice Notifications

Each project gets a unique macOS voice. When Claude finishes a task, your terminal speaks the project name. No more tabbing back to check "is it done yet?"

### Rich Status Line

A live-updating, 3-line dashboard:

- **Context usage** — progress bar showing how full the context window is
- **Rate limits** — 7-day and 5-hour usage with reset countdowns
- **Weather** — temperature and wind for your location
- **Eye break timer** — Pomodoro-style reminders (25 min default)
- **Sunrise/sunset** — countdown to the next one
- **Moon phase** — because why not
- **Quotes** — rotating motivational quotes plus your own custom ones
- **Audio cues** — sounds for eye breaks, rate limit warnings, and milestones

Three themes: **full** (3 lines), **standard** (2 lines), **minimal** (1 line).

### Web Configurator

Pick voices, adjust every setting, and preview in real-time at [terminalvoice.app/configure](https://terminalvoice.app/configure).

- Voice gallery with browser preview
- Status line settings (theme, toggles, weather location)
- Custom quotes editor
- Live terminal preview
- Export/import/share configs

## Configuration

Edit `~/.claude/terminal-voice.conf` or use the [web configurator](https://terminalvoice.app/configure).

| Setting | Default | Description |
|---------|---------|-------------|
| `WEATHER_LOCATION` | auto-detect | City for weather data |
| `WEATHER_UNITS` | `u` | `u` = Fahrenheit, `m` = Celsius |
| `EYE_BREAK_MINUTES` | `25` | Break reminder interval |
| `STATUS_THEME` | `full` | `full` / `standard` / `minimal` |
| `STATUS_SHOW_WEATHER` | `1` | Show/hide weather |
| `STATUS_SHOW_MOON` | `1` | Show/hide moon phase |
| `STATUS_SHOW_EYES` | `1` | Show/hide eye break timer |
| `STATUS_SHOW_QUOTES` | `1` | Show/hide quotes |
| `STATUS_SHOW_SUN` | `1` | Show/hide sunrise/sunset |
| `STATUS_SHOW_DIRTY` | `1` | Show/hide git dirty count |
| `SOUND_EYES` | `1` | Eye break audio cue |
| `SOUND_RATE_LIMIT` | `1` | Rate limit warning sound |
| `SOUND_MILESTONES` | `1` | Milestone celebration sound |
| `DEFAULT_VOICE` | `Samantha` | Fallback voice for unknown projects |
| `DEFAULT_VOLUME` | `0.50` | Voice clip playback volume |
| `NOTIFY_AUDIO` | `1` | Play sounds on local Mac speakers |
| `NOTIFY_BELL` | `0` | Send terminal bell (works over SSH/tmux) |
| `NOTIFY_PUSH` | `0` | Send push notification via ntfy.sh |
| `NOTIFY_PUSH_URL` | | ntfy.sh endpoint URL |
| `CUSTOM_QUOTES` | | Pipe-delimited custom quotes |

## Remote Access (SSH / tmux / iPad)

If you access your Mac remotely via SSH or tmux (e.g., from iPad with Terminus), audio notifications play on the Mac's speakers — you won't hear them. Enable bell and/or push notifications instead:

```bash
# Edit your config
vim ~/.claude/terminal-voice.conf

# Add these lines:
NOTIFY_BELL=1          # terminal bell — works over SSH/tmux
NOTIFY_PUSH=1          # push notifications — works anywhere
NOTIFY_PUSH_URL="https://ntfy.sh/tv-yourname-secret"
```

**Terminal bell setup** — add to your `~/.tmux.conf`:
```
set-option -g visual-bell off
set-option -g bell-action any
```
Then configure your terminal app (Terminus, iTerm, etc.) to vibrate or play a sound on bell.

**Push notification setup:**
1. Install the [ntfy app](https://ntfy.sh) on your iPad/iPhone
2. Subscribe to a unique topic (e.g., `tv-yourname-secret`)
3. Set `NOTIFY_PUSH_URL` to `https://ntfy.sh/your-topic-name`

You can enable all three channels simultaneously — audio for when you're at the Mac, bell for active terminal sessions, push for when the app is backgrounded.

## Manage

```bash
# Update to latest (preserves config and voice clips)
bash ~/.claude/update-tv.sh

# Uninstall (removes everything cleanly)
bash ~/.claude/uninstall-tv.sh
```

## Requirements

- macOS (Linux support coming in v2)
- Claude Code
- `jq` (auto-installed via Homebrew if missing)

## Project Structure

```
site/
  index.html          Landing page
  configure.html      Web configurator
scripts/
  install.sh          One-line installer
  uninstall.sh        Clean removal
  update.sh           Pull latest scripts
  statusline-command.sh   Status line script
  chime.sh            Voice notification script
  terminal-voice.conf.example
```

## License

MIT
