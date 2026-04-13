# Claude Code Hooks

Terminal Voice integrates with Claude Code through two mechanisms: the **status line command** and **event hooks**.

## Status Line Command

```json
{
  "statusLineCommand": "bash ~/.claude/statusline.sh"
}
```

Claude Code pipes JSON to this command on every refresh cycle. The JSON includes:

```json
{
  "context_window": {
    "used_percentage": 42.5
  },
  "rate_limits": {
    "seven_day": {
      "used_percentage": 3.2,
      "resets_at": 1744492800
    },
    "five_hour": {
      "used_percentage": 24.1,
      "resets_at": 1744420800
    }
  },
  "workspace": {
    "current_dir": "/Users/you/myproject"
  }
}
```

The script reads this JSON via `jq`, gathers supplementary data (weather, git status, time), and outputs ANSI-formatted text to stdout. Claude Code renders this text below the chat interface.

## Stop Hook

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/chime.sh"
          }
        ]
      }
    ]
  }
}
```

The **Stop** event fires when Claude finishes a task. The empty `matcher` means it triggers on every stop, regardless of the outcome.

`chime.sh` runs in the working directory of the current Claude Code session, so `basename "$PWD"` gives the project name used to look up the voice clip.

## Settings File

Both entries go in `~/.claude/settings.json`. The installer adds them automatically and creates a backup at `~/.claude/settings.json.tv-backup`.

### Manual Setup

If auto-patching fails, add these entries to your `~/.claude/settings.json`:

```json
{
  "statusLineCommand": "bash ~/.claude/statusline.sh",
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/chime.sh"
          }
        ]
      }
    ]
  }
}
```

Merge with any existing settings — don't replace the whole file.

## How the Installer Patches Settings

The installer uses `jq` to safely merge entries:

1. Backs up `settings.json` to `settings.json.tv-backup`
2. Adds `statusLineCommand` if not already present
3. Appends the chime hook to `hooks.Stop` (preserving any existing hooks)
4. Each operation checks if the entry already exists to avoid duplicates

## How the Uninstaller Cleans Up

The uninstaller uses a single `jq` pass to:

1. Remove `statusLineCommand`
2. Filter out any Stop hook whose command is `bash ~/.claude/chime.sh`
3. Clean up empty `hooks.Stop` array and `hooks` object if nothing remains
4. Validates JSON with `jq empty` before patching
