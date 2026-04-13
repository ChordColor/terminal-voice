# FAQ

## Does this work on Linux?

Not yet. Terminal Voice v1 requires macOS for the `say` command (text-to-speech) and `afplay` (audio playback). Linux support is planned for v2.

## Does this work with other AI coding tools?

The status line is specific to Claude Code's `statusLineCommand` API. The voice notification (`chime.sh`) could work with any tool that supports shell hooks on task completion, but you'd need to wire it up manually.

## Do I need an internet connection?

For weather data, yes — it fetches from wttr.in. Everything else works offline. If the weather request fails, it shows `--` and retries on the next 10-minute cycle.

## Can I use my own voice recordings?

Yes. Drop any `.aiff` file into `~/.claude/voices/` named after the project directory. Terminal Voice doesn't care how the file was created — it just runs `afplay` on it.

```bash
# Convert an MP3 to AIFF
ffmpeg -i myvoice.mp3 ~/.claude/voices/myproject.aiff
```

## How do I add a voice for a new project?

```bash
say -v Daniel -r 200 -o ~/.claude/voices/newproject.aiff "New Project"
```

Or use the [web configurator](https://terminalvoice.app/configure) to set it up and generate the script.

## Can I disable the status line but keep voice notifications?

Remove `statusLineCommand` from `~/.claude/settings.json` but keep the Stop hook. Or set `STATUS_THEME="minimal"` for a single-line status bar.

## Can I disable voice notifications but keep the status line?

Remove the Stop hook from `~/.claude/settings.json`, or set `DEFAULT_VOLUME="0.00"`.

## What's the refresh count / milestone system?

The status line tracks how many times it's been called in `/tmp/.claude_statusline_count`. At milestones (every 10, 50, 100 refreshes), it briefly replaces the quote with a celebration message and seasonal emoji. This resets when the temp file is cleared (reboot or manual deletion).

## Why does it use `/dev/tty` for the bell?

Claude Code captures stdout from the status line script to render the status bar. If the bell character `\a` goes to stdout, it corrupts the display. Writing to `/dev/tty` sends the bell directly to the terminal, bypassing Claude Code's capture.

## Is ntfy.sh free?

Yes. The public ntfy.sh server is free with no account required. You can also self-host it. See [remote-access.md](remote-access.md).

## How do I change the eye break interval?

Edit `~/.claude/terminal-voice.conf`:
```bash
EYE_BREAK_MINUTES=30
```

Or use the web configurator's slider (15-60 minutes).

## How do I completely remove Terminal Voice?

```bash
bash ~/.claude/uninstall-tv.sh
```

This removes all scripts, config, voice clips, and settings.json entries. Your `settings.json.tv-backup` is preserved in case you need it.

## The bars look too wide / too narrow

The bar width is controlled by `bar_w` in `statusline.sh`. Edit `~/.claude/statusline.sh` and change the value (default is 12 characters).
