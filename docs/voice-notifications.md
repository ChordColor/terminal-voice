# Voice Notifications

Terminal Voice plays a unique sound when Claude finishes a task. Each project gets its own voice and word, so you can tell which project just completed without looking at the screen.

## How It Works

1. Claude Code fires a **Stop hook** when a task completes
2. The hook runs `~/.claude/chime.sh`
3. `chime.sh` checks the current directory name against `~/.claude/voices/`
4. If a matching `.aiff` clip exists, it plays that clip
5. If not, it falls back to the default voice clip
6. If no clips exist at all, it uses macOS `say` command with the configured voice

## Voice Clips

Voice clips are stored as `.aiff` files in `~/.claude/voices/`:

```
~/.claude/voices/
  myproject.aiff     Plays when you're in ~/Projects/myproject
  webapp.aiff        Plays when you're in ~/code/webapp
  default.aiff       Plays for any unrecognized directory
```

The filename must match the directory name (case-sensitive, no extension).

### Generate a voice clip

```bash
# Basic — default rate
say -v Daniel -o ~/.claude/voices/myproject.aiff "My Project"

# With custom speed (words per minute)
say -v Karen -r 200 -o ~/.claude/voices/myproject.aiff "Project"
```

### Available voices

List all installed macOS voices:
```bash
say -v ?
```

Common choices:

| Voice | Accent | Character |
|-------|--------|-----------|
| Samantha | American | Standard, clear |
| Daniel | British | Warm, authoritative |
| Karen | Australian | Bright, friendly |
| Moira | Irish | Warm, melodic |
| Fiona | Scottish | Soft, lilting |
| Alex | American | Deep, resonant |
| Tom | American | Casual, friendly |
| Whisper | — | Soft whisper |
| Bells | — | Musical bells |
| Zarvox | — | Robotic alien |

Download more voices in **System Settings > Accessibility > Spoken Content**.

### Preview voices in the browser

The [web configurator](https://terminalvoice.app/configure) uses the Web Speech API to preview voices. Open in **Safari** for the best match to macOS voices.

## Per-Project Setup

The installer auto-discovers projects by scanning common directories (`~/`, `~/Projects`, `~/Developer`, `~/code`, etc.) for project indicators (`.git`, `package.json`, `Cargo.toml`, `go.mod`, etc.).

It assigns voices round-robin from a pool of 12 voices.

### Add a project manually

```bash
# Generate the voice clip
say -v Fiona -r 200 -o ~/.claude/voices/newproject.aiff "New Project"
```

That's it — `chime.sh` will find it automatically next time a task completes in a directory named `newproject`.

### Change a project's voice

```bash
# Overwrite the existing clip
say -v Alex -r 200 -o ~/.claude/voices/myproject.aiff "My Project"
```

### Remove a project's voice

```bash
rm ~/.claude/voices/myproject.aiff
```

It will fall back to the default voice.

## Configuration

In `~/.claude/terminal-voice.conf`:

```bash
# Fallback voice (used when no .aiff clip exists)
DEFAULT_VOICE="Samantha"

# Word the fallback voice speaks
DEFAULT_WORD="Done"

# Playback volume (0.00 = silent, 1.00 = full)
DEFAULT_VOLUME="0.50"
```

## Notification Channels

Voice notifications support three channels, enabled independently:

- **Audio** (`NOTIFY_AUDIO=1`) — plays the voice clip on local Mac speakers
- **Bell** (`NOTIFY_BELL=1`) — sends terminal bell `\a` (works over SSH/tmux)
- **Push** (`NOTIFY_PUSH=1`) — sends push notification via ntfy.sh

See [Remote Access](remote-access.md) for configuring bell and push.
