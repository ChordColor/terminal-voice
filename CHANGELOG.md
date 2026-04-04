# Changelog

## v1.0.0

Initial release.

- **Voice notifications** — per-project voice identity using macOS TTS, with pre-generated `.aiff` clips for instant playback
- **Rich status line** — 3-line dashboard with context usage, rate limits, weather, eye breaks, moon phase, sunrise/sunset, git dirty count, and rotating quotes
- **Web configurator** — browser-based tool to customize voices, status line settings, custom quotes, and generate install scripts
- **One-line installer** — `curl | bash` setup with interactive prompts, project auto-detection, and Claude Code hooks configuration
- **Configuration file** — `~/.claude/terminal-voice.conf` with 16 settings for weather, themes, section toggles, sounds, and voice defaults
- **Three themes** — full (3-line), standard (2-line), minimal (1-line)
- **Config portability** — export/import JSON, share via URL
- **Clean uninstall** — removes all files and settings entries
- **Update script** — pull latest scripts without losing config or voice clips
- **Landing page** — dark-themed site with live terminal demo

### Platform

- macOS only (v1). Linux support planned for v2.
- Built for Claude Code. Other AI coding tools planned for future versions.
