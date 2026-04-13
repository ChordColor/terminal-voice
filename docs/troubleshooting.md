# Troubleshooting

## No sound when Claude finishes a task

**Check that the Stop hook is configured:**
```bash
cat ~/.claude/settings.json | jq '.hooks.Stop'
```
You should see a hook with `"command": "bash ~/.claude/chime.sh"`. If not, re-run the installer or add it manually.

**Check that chime.sh exists and is executable:**
```bash
ls -la ~/.claude/chime.sh
```

**Check that NOTIFY_AUDIO is enabled:**
```bash
grep NOTIFY_AUDIO ~/.claude/terminal-voice.conf
```
Should be `NOTIFY_AUDIO=1`.

**Check volume:**
```bash
grep DEFAULT_VOLUME ~/.claude/terminal-voice.conf
```
Make sure it's not `0.00`.

**Test manually:**
```bash
cd /your/project/dir
bash ~/.claude/chime.sh
```

## Status line not showing

**Check that statusLineCommand is set:**
```bash
cat ~/.claude/settings.json | jq '.statusLineCommand'
```
Should be `"bash ~/.claude/statusline.sh"`.

**Check that the script exists:**
```bash
ls -la ~/.claude/statusline.sh
```

**Test manually (pipe mock JSON):**
```bash
echo '{"context_window":{"used_percentage":42}}' | bash ~/.claude/statusline.sh
```

**Restart Claude Code** — the status line command is read on startup.

## "jq not found" error

The status line requires `jq` for parsing JSON. Install it:
```bash
brew install jq
```

## Bars not updating / still showing old width

The installed copy at `~/.claude/statusline.sh` is separate from the repo copy. If you edited only the repo version:
```bash
# Copy the repo version to the installed location
cp scripts/statusline-command.sh ~/.claude/statusline.sh
```

Or run the updater:
```bash
bash ~/.claude/update-tv.sh
```

## Weather shows "--" or is missing

**Check your location:**
```bash
grep WEATHER_LOCATION ~/.claude/terminal-voice.conf
```
Try setting it explicitly: `WEATHER_LOCATION="New York"`.

**Test the weather API:**
```bash
curl -s "wttr.in/New+York?format=%t&u"
```

If wttr.in is down or blocked, weather will show `--` until the next successful fetch (retries every 10 minutes).

**Spaces in city names** are handled automatically (`New York` becomes `New+York` in the URL).

## No sound over SSH / tmux / iPad

Audio via `afplay`/`say` only plays on the Mac's local speakers. For remote access:

1. **Enable bell notifications:**
   ```bash
   # In terminal-voice.conf:
   NOTIFY_BELL=1
   ```

2. **Configure tmux to forward bells:**
   ```bash
   # In ~/.tmux.conf:
   set-option -g visual-bell off
   set-option -g bell-action any
   ```

3. **Enable push notifications:**
   ```bash
   # In terminal-voice.conf:
   NOTIFY_PUSH=1
   NOTIFY_PUSH_URL="https://ntfy.sh/your-secret-topic"
   ```

See [Remote Access](remote-access.md) for full setup.

## Bell corrupting status line output

The bell character (`\a`) must be written to `/dev/tty`, not stdout, or it will corrupt the status line. This is handled automatically — if you're seeing corruption, make sure you're running the latest version:
```bash
bash ~/.claude/update-tv.sh
```

## Uninstall isn't cleaning up settings.json

The uninstaller uses a single `jq` pass to remove Terminal Voice entries. If `settings.json` is malformed:

1. Check with: `jq empty ~/.claude/settings.json`
2. If it fails, fix the JSON manually or restore from backup: `cp ~/.claude/settings.json.tv-backup ~/.claude/settings.json`

## Unicode / emoji rendering issues

Some terminals don't render emoji well. If moon phase, weather arrows, or milestone celebrations look broken:

- Try a different terminal font (Menlo, SF Mono, and JetBrains Mono all support emoji)
- Or disable the problematic section: `STATUS_SHOW_MOON=0`

## Web configurator changes not reflecting locally

The web configurator generates a setup script — it doesn't modify your local files directly. After configuring:

1. Copy the generated script from the configurator
2. Paste and run it in your terminal
3. Restart Claude Code
