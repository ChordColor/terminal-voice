# Contributing

Terminal Voice is open-source under the MIT license. Contributions are welcome.

## Getting Started

```bash
git clone https://github.com/ChordColor/terminal-voice.git
cd terminal-voice
```

No build step — the project is plain HTML, CSS, JS, and bash scripts.

## Local Development

### Website

Serve the repo root with any static file server:

```bash
python3 -m http.server 8000
```

- Landing page: `http://localhost:8000/site/index.html`
- Configurator: `http://localhost:8000/site/configure.html`

### Scripts

Test scripts locally without installing:

```bash
# Test status line with mock data
echo '{"context_window":{"used_percentage":42}}' | bash scripts/statusline-command.sh

# Test voice notification
cd /your/project/dir
bash scripts/chime.sh

# Test installer (uses local files instead of downloading)
bash scripts/install.sh
```

### Installer

When run from the repo directory, `install.sh` copies scripts from the local `scripts/` folder instead of downloading from GitHub. This makes it easy to test changes before pushing.

## Code Style

- **Shell scripts:** Bash 3.2 compatible (macOS ships 3.2, not 4.x). No `readarray`, no associative arrays. Use `while IFS= read -r` instead.
- **HTML/CSS/JS:** Vanilla, no frameworks, no build tools. Single-file pages.
- **Config:** Plain `KEY=value` shell files, sourceable with `. "$file"`.

## What to Work On

- Bug fixes and compatibility improvements
- New macOS voice support
- Linux support (v2 roadmap item)
- Documentation improvements
- Web configurator enhancements

## Submitting Changes

1. Fork the repo
2. Create a feature branch
3. Make your changes
4. Test locally (scripts + website)
5. Open a pull request with a clear description

## Architecture

See [architecture.md](architecture.md) for how the pieces fit together.
