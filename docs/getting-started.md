# Getting Started

## Requirements

- macOS (Linux support planned for v2)
- Claude Code
- `jq` (auto-installed via Homebrew if missing)

## Install

One command sets up everything:

```bash
curl -fsSL https://terminalvoice.app/install.sh | bash
```

The installer will:

1. Check dependencies (`jq`, `curl`, `say`, `afplay`)
2. Ask for your weather location, units, theme preference
3. Scan your machine for code projects (looks for `.git`, `package.json`, `Cargo.toml`, etc.)
4. Generate a unique voice clip for each project using macOS text-to-speech
5. Write your config to `~/.claude/terminal-voice.conf`
6. Install the status line and chime scripts to `~/.claude/`
7. Patch `~/.claude/settings.json` to wire up the status line and Stop hook

## First Run

Start a new Claude Code session after installing. You should see:

- **Three colored progress bars** at the bottom showing context usage, weekly rate limit, and session rate limit
- **A second line** with the current time, git dirty count, and eye break timer
- **A third line** (on `full` theme) with your project name in rainbow, sunrise/sunset, moon phase, weather, and a rotating quote

When Claude finishes a task, your terminal will speak the project name in the assigned voice.

## What Gets Installed

```
~/.claude/
  terminal-voice.conf     Your configuration
  statusline.sh           Status line script (piped JSON from Claude Code)
  chime.sh                Voice notification script (runs on Stop hook)
  uninstall-tv.sh         Clean removal
  update-tv.sh            Pull latest scripts
  settings.json           Patched with statusLineCommand + Stop hook
  settings.json.tv-backup Backup of your original settings
  voices/
    myproject.aiff         Voice clip for "myproject"
    default.aiff           Fallback voice clip
```

## Customize

Two ways to customize:

1. **Web configurator** at [terminalvoice.app/configure](https://terminalvoice.app/configure) — visual UI with live preview, voice gallery, export/import/share
2. **Edit the config file** directly: `~/.claude/terminal-voice.conf`

See [Configuration](configuration.md) for every available setting.

## Quick Tweaks

**Change your theme:**
```bash
# Edit config
vim ~/.claude/terminal-voice.conf
# Change STATUS_THEME to "standard" (2 lines) or "minimal" (1 line)
```

**Silence the voice but keep the status line:**
```bash
# Remove the Stop hook from settings.json, or set volume to 0
# In terminal-voice.conf:
DEFAULT_VOLUME="0.00"
```

**Add a custom quote:**
```bash
# In terminal-voice.conf:
CUSTOM_QUOTES="Stay curious|Build something great|Keep shipping"
```

## Next Steps

- [Configuration Reference](config-reference.md) — every setting with types and valid values
- [Voice Notifications](voice-notifications.md) — per-project voices, custom clips
- [Status Line](status-line.md) — themes, sections, what each element means
- [Remote Access](remote-access.md) — iPad, SSH, tmux setup
- [Troubleshooting](troubleshooting.md) — common issues and fixes
