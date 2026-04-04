# Terminal Voice — Roadmap to v1.0

> Proposal document — current state audit, phased roadmap, and full feature inventory.

---

## Current State Audit

### What Exists (Phase 0 — Complete)

| File | Purpose | Status |
|------|---------|--------|
| `chime.sh` | Per-project voice notifications via macOS `say`/`afplay` | Working, but hardcoded to 5 projects |
| `statusline-command.sh` | 3-line rich status bar (context %, rate limits, weather, moon, eye breaks, quotes) | Working, but hardcoded to Escalante, Utah |
| `index.html` | Web voice configurator with preview + install script generation | Working, deployed |
| `chime-picker.html` | Near-identical copy of `index.html` | **Duplicate — needs removal or differentiation** |
| `PROJECT-VISION.md` | Vision document with phases 0-5 | Reference only |
| `vercel.json` | Minimal Vercel config (`{"name": "terminal-voice"}`) | No routing rules |

### Critical Gaps Blocking v1.0

1. **No installer** — `install.sh` doesn't exist. Users must manually copy scripts and configure hooks.
2. **No configuration layer** — Weather location, quotes, eye break interval, and project list are all hardcoded in the shell scripts. There is no `~/.claude/terminal-voice.conf`.
3. **No uninstaller** — No clean way to remove the tool.
4. **No landing page** — `index.html` IS the configurator. There's no marketing/onboarding page.
5. **No project structure** — All 6 files sit flat in root. No `scripts/`, `site/`, or `assets/` directories.
6. **Duplicate file** — `chime-picker.html` and `index.html` are functionally identical (~95% same code).
7. **No status line configurator** — The web UI only configures voices. The status line (weather, quotes, eye breaks, themes) has zero web configuration.
8. **No Vercel routing** — `vercel.json` has no rewrites for `/install.sh`, `/configure`, etc.
9. **No git repo** — This working directory is not a git repository.

---

## v1.0 Definition

**v1.0 = a stranger can go from zero to fully working in one terminal command, and customize everything from a web UI.**

Specifically:
- `curl -fsSL https://terminalvoice.app/install.sh | bash` works end-to-end
- Web configurator handles voices AND status line settings
- Clean uninstall available
- Landing page explains what this is and why
- Repo is structured, documented, and ready for public sharing

---

## Phased Roadmap

### Phase 1: Cleanup & Configuration Layer

**Goal:** Eliminate tech debt from Phase 0. Make the codebase configurable before building the installer.

#### 1.1 — Resolve the duplicate file

| Task | Detail |
|------|--------|
| Delete `chime-picker.html` | It's a stale copy of `index.html`. One source of truth. |
| Rename `index.html` to `configure.html` | Frees up `index.html` for the landing page later. |

#### 1.2 — Create `terminal-voice.conf` support

Add a config file at `~/.claude/terminal-voice.conf` (simple `KEY=value` format) with these settings:

| Key | Default | Description |
|-----|---------|-------------|
| `WEATHER_LOCATION` | `""` (auto-detect via IP) | City/region for weather data |
| `WEATHER_UNITS` | `u` | `u` for Fahrenheit, `m` for Celsius |
| `EYE_BREAK_MINUTES` | `25` | Pomodoro interval |
| `QUOTE_SET` | `default` | Which quote list to use |
| `CUSTOM_QUOTES` | `""` | Pipe-delimited custom quotes |
| `STATUS_SHOW_WEATHER` | `1` | Toggle weather on/off |
| `STATUS_SHOW_MOON` | `1` | Toggle moon phase on/off |
| `STATUS_SHOW_EYES` | `1` | Toggle eye break on/off |
| `STATUS_SHOW_QUOTES` | `1` | Toggle quotes on/off |
| `STATUS_SHOW_SUN` | `1` | Toggle sunrise/sunset on/off |
| `STATUS_SHOW_DIRTY` | `1` | Toggle git dirty count on/off |
| `STATUS_THEME` | `full` | `full` (3-line), `standard` (2-line), `minimal` (1-line) |
| `SOUND_EYES` | `1` | Audio cue on eye break |
| `SOUND_RATE_LIMIT` | `1` | Audio cue on 80%+ rate limit |
| `SOUND_MILESTONES` | `1` | Audio cue on legendary milestones |

#### 1.3 — Refactor `statusline-command.sh`

| Task | Detail |
|------|--------|
| Read config at startup | Source `~/.claude/terminal-voice.conf` with sane defaults for every key |
| Replace hardcoded `Escalante,Utah` | Use `$WEATHER_LOCATION`, fall back to IP geolocation |
| Replace hardcoded quotes array | Load from config, merge with defaults |
| Parameterize eye break interval | `1500` seconds becomes `$((EYE_BREAK_MINUTES * 60))` |
| Add theme modes | `full` = current 3-line, `standard` = bars + project, `minimal` = single bar |
| Respect toggle flags | Skip weather/moon/eyes/quotes sections when toggled off |

#### 1.4 — Refactor `chime.sh`

| Task | Detail |
|------|--------|
| Read project voice map from config | Instead of a hardcoded `case` block, read from `~/.claude/voices/` directory |
| Auto-discover voice clips | If `~/.claude/voices/<dirname>.aiff` exists, play it. Else fall back to default. |
| Make the fallback voice configurable | `DEFAULT_VOICE=Samantha` in config |

**Deliverables:** Config file spec, refactored scripts, one canonical web page.

---

### Phase 2: Installer & Uninstaller

**Goal:** One command takes a new user from zero to working.

#### 2.1 — `install.sh`

The installer must:

1. **Detect environment**
   - Confirm macOS (friendly error + exit on Linux with "coming in v2" message)
   - Confirm `bash` >= 4, `jq` installed (offer to `brew install jq` if missing)
   - Detect Claude Code installation (`~/.claude/` directory exists)

2. **Interactive setup** (with sane defaults for non-interactive `curl | bash`)
   - Prompt for weather location (default: auto-detect via `curl ipinfo.io`)
   - Prompt for temperature units (F/C)
   - Prompt for eye break interval (default: 25 min)
   - Prompt for status line theme (full/standard/minimal)

3. **Project voice setup**
   - Scan common project directories (`~/`, `~/Projects/`, `~/Developer/`, `~/code/`)
   - List detected project directories
   - Auto-assign voices from a round-robin pool
   - Generate `.aiff` clips via `say -o`
   - Or: print URL to web configurator for fine-grained voice picking

4. **Install files**
   - Copy `statusline-command.sh` to `~/.claude/statusline.sh`
   - Copy `chime.sh` to `~/.claude/chime.sh`
   - Write `~/.claude/terminal-voice.conf` with user's choices
   - `chmod +x` on scripts

5. **Configure Claude Code hooks**
   - Patch `~/.claude/settings.json` to add:
     - `hooks.postToolUse` (or appropriate hook) pointing to `chime.sh`
     - `statusLine.command` pointing to `statusline.sh`
   - Back up original settings to `~/.claude/settings.json.backup`

6. **Print success**
   - Summary of what was installed
   - How to customize: link to web configurator
   - How to uninstall: `bash ~/.claude/uninstall.sh`

#### 2.2 — `uninstall.sh`

1. Remove `~/.claude/statusline.sh`, `~/.claude/chime.sh`, `~/.claude/terminal-voice.conf`
2. Remove `~/.claude/voices/` directory
3. Remove Terminal Voice entries from `~/.claude/settings.json` (restore backup if available)
4. Remove temp/cache files (`/tmp/.claude_weather_*`, `/tmp/.claude_statusline_count`, `/tmp/.claude_sound_*`)
5. Print confirmation

#### 2.3 — `update.sh`

1. Fetch latest scripts from the hosted URL
2. Preserve `terminal-voice.conf` (don't overwrite user config)
3. Re-generate voice clips if the voice script changed
4. Print changelog summary

**Deliverables:** `install.sh`, `uninstall.sh`, `update.sh` — all tested on clean macOS.

---

### Phase 3: Enhanced Web Configurator

**Goal:** The web UI becomes the single hub for ALL customization — voices AND status line.

#### 3.1 — Status line configuration panel

Add a new section to the web configurator:

| Control | Type | Maps to config key |
|---------|------|--------------------|
| Weather location | Text input + "Auto-detect" button | `WEATHER_LOCATION` |
| Temperature units | Toggle (F / C) | `WEATHER_UNITS` |
| Eye break interval | Slider (15-60 min) | `EYE_BREAK_MINUTES` |
| Status line theme | Radio (Full / Standard / Minimal) | `STATUS_THEME` |
| Show weather | Toggle | `STATUS_SHOW_WEATHER` |
| Show moon phase | Toggle | `STATUS_SHOW_MOON` |
| Show eye break | Toggle | `STATUS_SHOW_EYES` |
| Show quotes | Toggle | `STATUS_SHOW_QUOTES` |
| Show sunrise/sunset | Toggle | `STATUS_SHOW_SUN` |
| Show git dirty count | Toggle | `STATUS_SHOW_DIRTY` |
| Sound: eye breaks | Toggle | `SOUND_EYES` |
| Sound: rate limits | Toggle | `SOUND_RATE_LIMIT` |
| Sound: milestones | Toggle | `SOUND_MILESTONES` |

#### 3.2 — Custom quotes editor

- Add/remove/reorder motivational quotes
- Preview how they'll appear in the status line
- Import/export quote lists

#### 3.3 — Live terminal preview

- CSS-rendered fake terminal showing the status line output
- Updates in real-time as settings change
- Uses the same ANSI color palette as the real output
- Shows all 3 themes (full/standard/minimal) side by side

#### 3.4 — Unified install script generation

The "Generate Install Script" button now produces a single script that:
- Installs voice clips (existing behavior)
- Writes `terminal-voice.conf` with all status line settings
- Installs both `chime.sh` and `statusline.sh`
- Configures Claude Code hooks

Three modes:
- **Full install** — voices + status line + hooks (default)
- **Voices only** — just the chime system
- **Status line only** — just the status bar

#### 3.5 — Config portability

| Feature | Detail |
|---------|--------|
| Export as JSON | Download full config (voices + status line + quotes) |
| Import from JSON | Upload to restore settings |
| Share link | URL-encoded config in `#hash` fragment — shareable, bookmarkable |

**Deliverables:** Unified web configurator with status line panel, live preview, export/import.

---

### Phase 4: Landing Page & Project Structure

**Goal:** A brandable website that explains the tool and a repo structure ready for open source.

#### 4.1 — Landing page (`index.html`)

Single-page site structure:

```
Section 1: Hero
  - Animated terminal showing status line in action (CSS animation)
  - "Give your terminal a voice." tagline
  - One-line install command with copy button

Section 2: Features (3 cards)
  - Voice Notifications — "Each project speaks its name"
  - Rich Status Line — "Context, rate limits, weather, eye breaks"
  - Web Configurator — "Customize everything from your browser"

Section 3: Demo
  - Embedded GIF or video (30 seconds, install-to-working)
  - Before/after terminal screenshots

Section 4: How It Works
  - Step 1: Run the install command
  - Step 2: Customize in the web configurator
  - Step 3: Your terminal talks to you

Section 5: Screenshots
  - Full terminal with status line visible
  - Multi-project terminals side by side
  - Web configurator in action

Section 6: CTA
  - "Customize yours" button → /configure
  - GitHub link with star badge

Section 7: Footer
  - "Built by Chase" + social links
  - MIT License
```

Design direction:
- Dark theme (matches terminal aesthetic)
- Monospace typography (SF Mono / JetBrains Mono / Fira Code)
- Subtle glow effects matching the rainbow color palette
- Mobile responsive
- Pure HTML/CSS/JS — no framework, no build step

#### 4.2 — Repository restructure

```
terminal-voice/
├── site/
│   ├── index.html              # Landing page
│   ├── configure.html          # Web configurator (voices + status line)
│   └── assets/
│       ├── og-image.png        # Open Graph social sharing image
│       ├── favicon.svg         # Terminal cursor + sound wave
│       └── demo.gif            # 30-second demo recording
├── scripts/
│   ├── install.sh              # One-line installer
│   ├── uninstall.sh            # Clean removal
│   ├── update.sh               # Pull latest without losing config
│   ├── statusline.sh           # Status line script
│   ├── chime.sh                # Voice notification script
│   └── terminal-voice.conf.example  # Annotated example config
├── README.md                   # Hero image, install command, features, FAQ
├── LICENSE                     # MIT
├── CHANGELOG.md                # Version history
├── ROADMAP-v1.md               # This document
├── PROJECT-VISION.md           # Long-term vision
└── vercel.json                 # Routing config
```

#### 4.3 — Vercel routing

```json
{
  "name": "terminal-voice",
  "rewrites": [
    { "source": "/configure", "destination": "/site/configure.html" },
    { "source": "/install.sh", "destination": "/scripts/install.sh" }
  ],
  "headers": [
    {
      "source": "/install.sh",
      "headers": [{ "key": "Content-Type", "value": "text/plain; charset=utf-8" }]
    }
  ],
  "outputDirectory": "site"
}
```

#### 4.4 — README.md

- Hero screenshot at top
- One-line install command with copy-friendly formatting
- Feature list with inline GIFs
- Configuration docs (web UI + manual conf file)
- Troubleshooting FAQ (common issues: jq missing, voices not playing, wrong location)
- Contributing guide
- License (MIT)

**Deliverables:** Landing page, restructured repo, Vercel routing, README.

---

### Phase 5: Testing, Polish & Launch Prep

**Goal:** Everything works end-to-end on a clean machine. Ready to show the world.

#### 5.1 — End-to-end testing

| Test | Method |
|------|--------|
| Fresh install on clean macOS | Run `curl` installer on a machine with no prior setup |
| Install with no `jq` | Verify installer prompts to install it |
| Install with no Claude Code | Verify installer warns but still installs scripts |
| Uninstall completeness | Verify all files and config entries are removed |
| Update preserves config | Verify `terminal-voice.conf` survives update |
| Web configurator → install | Generate script from web UI, run it, verify it works |
| Status line themes | Verify full/standard/minimal all render correctly |
| Weather fallback | Verify graceful handling when `wttr.in` is down |
| Config toggles | Verify each toggle actually hides/shows the section |
| Voice playback | Verify `.aiff` generation and `afplay` for each voice |

#### 5.2 — Performance

| Area | Target |
|------|--------|
| Status line refresh | < 200ms (currently ~300ms due to weather curl; cached path should be <50ms) |
| Landing page load | < 1s on 3G |
| Install time | < 30s for 5 projects |
| No background daemons | Zero ongoing CPU/memory cost when not refreshing |

#### 5.3 — Polish

| Item | Detail |
|------|--------|
| Error messages | Every failure mode has a human-readable message |
| Color accessibility | Status line colors pass WCAG AA on dark backgrounds |
| Responsive web UI | Configurator and landing page work on mobile |
| Favicon + OG image | Branded social preview when sharing links |
| `--help` flag | `bash install.sh --help` prints usage |
| `--non-interactive` flag | `install.sh` works in `curl | bash` mode with all defaults |
| Version string | Scripts print version on `--version` |

#### 5.4 — Launch checklist

- [ ] All features working end-to-end
- [ ] Install tested on clean machine
- [ ] Uninstall tested
- [ ] README has real screenshots (not placeholders)
- [ ] Website loads fast, looks good on mobile
- [ ] GitHub repo description and topics set
- [ ] Open Graph image renders on Twitter/Slack/Discord
- [ ] `curl -fsSL <url>/install.sh | bash` works from the live URL
- [ ] CHANGELOG.md has v1.0 entry
- [ ] LICENSE file present

**Deliverables:** Tested, polished, launch-ready v1.0.

---

## Complete Feature Inventory for v1.0

### Voice Notification System

| # | Feature | Priority | Status |
|---|---------|----------|--------|
| V1 | Per-project voice identity (unique voice per directory) | Must | Done |
| V2 | Pre-generated `.aiff` clips for instant playback | Must | Done |
| V3 | Volume control per project | Must | Done |
| V4 | Speed control per project | Must | Done |
| V5 | Fallback to `say` command if clip missing | Must | Done |
| V6 | Default voice for unrecognized directories | Must | Done |
| V7 | Web-based voice picker with browser preview | Must | Done |
| V8 | Auto-discover voice clips from `~/.claude/voices/` | Must | Not started |
| V9 | Configurable default voice in conf file | Should | Not started |

### Status Line System

| # | Feature | Priority | Status |
|---|---------|----------|--------|
| S1 | Context window usage bar | Must | Done |
| S2 | 7-day rate limit bar with reset countdown | Must | Done |
| S3 | 5-hour session rate limit bar with reset countdown | Must | Done |
| S4 | Current time display | Must | Done |
| S5 | Git dirty file count | Must | Done |
| S6 | Eye break timer (Pomodoro) | Must | Done |
| S7 | Weather (temperature + wind) | Must | Done (hardcoded location) |
| S8 | Sunrise/sunset countdown | Must | Done |
| S9 | Moon phase emoji | Nice | Done |
| S10 | Rotating motivational quotes | Nice | Done |
| S11 | Seasonal celebration emojis (spring/summer/fall/winter) | Nice | Done |
| S12 | Milestone markers (10th/50th/100th refresh) | Nice | Done |
| S13 | Rainbow project name | Nice | Done |
| S14 | Audio cue on eye break expiry | Must | Done |
| S15 | Audio cue on 80%+ rate limit | Must | Done |
| S16 | Audio cue on legendary milestones | Nice | Done |
| S17 | Configurable weather location | Must | Not started |
| S18 | Configurable eye break interval | Should | Not started |
| S19 | Toggle sections on/off | Should | Not started |
| S20 | Theme modes (full/standard/minimal) | Should | Not started |
| S21 | Custom quotes support | Nice | Not started |
| S22 | Weather unit toggle (F/C) | Should | Not started |
| S23 | Config file support (`terminal-voice.conf`) | Must | Not started |

### Web Configurator

| # | Feature | Priority | Status |
|---|---------|----------|--------|
| W1 | Project voice cards (add/remove/edit) | Must | Done |
| W2 | Voice gallery with browser preview | Must | Done |
| W3 | Volume and speed sliders | Must | Done |
| W4 | "Test All" sequential playback | Nice | Done |
| W5 | Install script generation (voices) | Must | Done |
| W6 | Copy to clipboard | Must | Done |
| W7 | localStorage persistence | Must | Done |
| W8 | Status line configuration panel | Must | Not started |
| W9 | Live terminal preview | Should | Not started |
| W10 | Unified install script (voices + status line + hooks) | Must | Not started |
| W11 | Config export/import (JSON) | Should | Not started |
| W12 | Share link (URL-encoded config in hash) | Nice | Not started |
| W13 | Install mode picker (full/voices only/status line only) | Should | Not started |
| W14 | Custom quotes editor | Nice | Not started |

### Installer

| # | Feature | Priority | Status |
|---|---------|----------|--------|
| I1 | `curl \| bash` one-liner install | Must | Not started |
| I2 | macOS detection (friendly error on Linux) | Must | Not started |
| I3 | `jq` dependency check | Must | Not started |
| I4 | Claude Code detection | Must | Not started |
| I5 | Interactive prompts (location, units, theme) | Must | Not started |
| I6 | Non-interactive mode with defaults | Should | Not started |
| I7 | Project auto-detection (scan home dirs) | Should | Not started |
| I8 | Voice clip generation via `say -o` | Must | Not started |
| I9 | Claude Code hooks configuration | Must | Not started |
| I10 | Settings backup before patching | Must | Not started |
| I11 | Success message with next steps | Must | Not started |
| I12 | `--help` flag | Should | Not started |
| I13 | `--version` flag | Nice | Not started |
| I14 | Clean uninstall script | Must | Not started |
| I15 | Update script (preserve config) | Should | Not started |

### Landing Page & Branding

| # | Feature | Priority | Status |
|---|---------|----------|--------|
| L1 | Hero section with animated terminal | Must | Not started |
| L2 | One-line install command with copy button | Must | Not started |
| L3 | Feature cards (voices, status line, configurator) | Must | Not started |
| L4 | Screenshots (real terminal captures) | Must | Not started |
| L5 | Demo GIF/video (30-second install-to-working) | Should | Not started |
| L6 | "Customize yours" CTA to /configure | Must | Not started |
| L7 | GitHub link with star badge | Must | Not started |
| L8 | "Built by Chase" footer | Must | Not started |
| L9 | Dark theme, monospace typography | Must | Not started |
| L10 | Mobile responsive | Must | Not started |
| L11 | OG image for social sharing | Should | Not started |
| L12 | Favicon | Nice | Not started |

### Infrastructure

| # | Feature | Priority | Status |
|---|---------|----------|--------|
| X1 | Vercel routing (`/configure`, `/install.sh`) | Must | Not started |
| X2 | Git repository initialized | Must | Not started |
| X3 | Repo restructure (site/, scripts/) | Must | Not started |
| X4 | README.md | Must | Not started |
| X5 | LICENSE (MIT) | Must | Not started |
| X6 | CHANGELOG.md | Should | Not started |
| X7 | Duplicate file cleanup (`chime-picker.html`) | Must | Not started |

---

## Effort Estimates

| Phase | Scope | Sessions |
|-------|-------|----------|
| Phase 1: Cleanup & Config | Dedup files, create conf spec, refactor both shell scripts | 1 |
| Phase 2: Installer | `install.sh`, `uninstall.sh`, `update.sh` | 1 |
| Phase 3: Web Configurator | Status line panel, live preview, unified script gen, export/import | 1-2 |
| Phase 4: Landing Page & Structure | Landing page, repo restructure, Vercel routing, README | 1 |
| Phase 5: Testing & Polish | End-to-end testing, performance, error handling, launch checklist | 1 |
| **Total** | | **5-6 sessions** |

---

## Recommended Execution Order

```
Phase 1 (Cleanup & Config)
    │
    ▼
Phase 2 (Installer)        ← this is the unlock; everything before is prep
    │
    ├──► Phase 3 (Web Configurator)    ← can run in parallel with Phase 4
    │
    └──► Phase 4 (Landing Page & Repo Structure)
              │
              ▼
         Phase 5 (Testing & Polish)
              │
              ▼
           v1.0 🚀
```

Phase 1 must come first — the config layer is a dependency for everything. Phase 2 is the core unlock that makes the tool installable. Phases 3 and 4 can be done in either order or in parallel. Phase 5 is the final gate.

---

## Post-v1.0 (Not in scope, but noted)

These are explicitly out of scope for v1.0 but tracked for later:

- Linux support (`espeak-ng` / `piper`)
- Windows/WSL support
- Cursor / Windsurf / Codex CLI integration
- Desktop notifications (macOS native)
- Slack/webhook notifications
- Session analytics and task duration tracking
- Voice summaries (agent reads what it did)
- Multi-machine config sync
- Homebrew formula (`brew install terminal-voice`)
- Theme gallery (community themes)
- Screenshot generator (shareable image of your config)
- Install counter / analytics dashboard
- Discord or GitHub Discussions community
- Blog / changelog website section
