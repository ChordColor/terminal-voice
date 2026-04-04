# Terminal Voice — Project Vision & Roadmap

> "Give your terminal a voice."

## What This Is

Terminal Voice is a free, open-source toolkit that transforms your AI coding terminal
into something personal, beautiful, and useful. One command installs:

1. **Voice Notifications** — Each project speaks its name in a unique voice when your
   AI agent finishes a task. No more tabbing back to check "is it done yet?"
2. **Rich Status Line** — A live-updating, color-coded dashboard showing context usage,
   rate limits, weather, eye break timer, moon phase, and rotating motivational quotes.
3. **Web Configurator** — A browser-based tool to customize everything: pick voices,
   adjust volumes, set your location, choose themes, and generate your personalized
   install script.

**One line. Full setup.**
```bash
curl -fsSL https://terminalvoice.app/install.sh | bash
```

---

## The Problem

AI coding tools (Claude Code, Codex CLI, Copilot CLI) run tasks that take seconds to
minutes. During that time you:

- **Tab away** and don't know when the agent is done
- **Have no idea** how close you are to rate limits until you hit them
- **Stare at code for hours** without break reminders
- **Context switch** to check weather, time, or other ambient info
- **Can't tell which project** you're in at a glance in multi-terminal setups

Terminal Voice solves all of these with zero ongoing effort after a 10-second install.

---

## Naming

The working name is **Terminal Voice**. The metaphor works on two levels:
- Literal: your terminal speaks to you (voice notifications)
- Figurative: your terminal gets a personality (status line, colors, quotes)

### Alternatives Considered

| Name | Domain Idea | Pros | Cons |
|------|-------------|------|------|
| **Terminal Voice** | terminalvoice.app | Clear, descriptive, already deployed on Vercel | Slightly long |
| **TermVox** | termvox.dev | Short, unique, Latin flair | Less immediately clear |
| **ShellVoice** | shellvoice.dev | Clean, technical | "Shell" less recognizable to non-devs |
| **CodeVox** | codevox.dev | Short, memorable, code-focused | Could be confused with a VS Code extension |
| **AgentGlow** | agentglow.dev | Captures the AI agent angle + visual glow | Doesn't convey audio |
| **DevPulse** | devpulse.app | "Pulse" = status + notifications | Generic, likely taken |

**Recommendation:** Stick with **Terminal Voice**. It's clear, the Vercel URL exists, and
"voice" carries both meanings. Buy `terminalvoice.app` or `terminalvoice.dev` when ready.

---

## Target Audience

1. **Claude Code users** (primary) — Growing fast, early adopters, love customization
2. **AI coding tool users** (secondary) — Codex CLI, Copilot CLI, Cursor terminal
3. **Terminal customization enthusiasts** — r/unixporn (800k+ members), dotfiles culture
4. **Developers who work in multiple projects** — Need quick project identification

---

## Platform Support

### V1: macOS Only
- `say` command for TTS (built-in, 20+ voices, zero dependencies)
- `afplay` for audio playback with volume control
- Claude Code hooks system for integration

### V2: Cross-Platform
- **Linux:** `espeak-ng` or `piper` for TTS, `paplay`/`aplay` for playback
- **Windows (WSL):** PowerShell `SpeechSynthesizer` or `espeak`
- The status line (pure bash + ANSI) already works anywhere with bash + jq + curl

---

## Feature Breakdown

### Tier 1 — Core (What Exists Today)

| Feature | Status | Description |
|---------|--------|-------------|
| Per-project voice notifications | DONE | Each project has a unique voice + word |
| Rich status line (3-line) | DONE | Context %, rate limits, weather, moon, eye breaks, quotes |
| Web voice configurator | DONE | Pick voices, volume, speed, preview, generate install script |
| Pre-generated voice clips | DONE | `.aiff` files for instant playback with volume control |
| Seasonal emoji celebrations | DONE | Spring/summer/fall/winter themed milestone markers |
| Eye break reminders | DONE | 25-min Pomodoro cycle with audio nudge |
| Rate limit audio warnings | DONE | Sound cue at 80%+ usage |

### Tier 2 — Make It Installable (Phase 1)

| Feature | Description |
|---------|-------------|
| `install.sh` one-liner | curl-pipe-bash installer with interactive prompts |
| Location prompt | Ask for city/region for weather (default: detect via IP) |
| Project auto-detection | Scan `~/` for common project directories |
| Voice selection wizard | Terminal-based voice preview during install |
| Uninstall script | Clean removal of all files and settings |
| Update script | Pull latest version without losing config |

### Tier 3 — Enhanced Web Configurator (Phase 2)

| Feature | Description |
|---------|-------------|
| Status line configurator | Toggle sections: weather, moon, eye breaks, quotes |
| Location picker | Set weather location from the web UI |
| Custom quotes | Add/remove/reorder motivational quotes |
| Eye break interval | Adjustable from 15-60 minutes |
| Theme presets | Minimal (1-line), Standard (2-line), Full (3-line), Compact |
| Live preview | CSS-rendered terminal preview of your status line |
| Config export/import | JSON export for backup and sharing |
| Sound mode | Option for traditional sounds instead of/alongside voices |

### Tier 4 — Landing Website (Phase 3)

| Feature | Description |
|---------|-------------|
| Hero section | Animated terminal showing the status line in action |
| Install command | Prominent, one-click copy |
| Feature cards | Voice notifications, status line, configurator |
| Screenshots | Real terminal screenshots (dark + light terminals) |
| Demo video | 30-second GIF/video of install-to-working |
| GitHub link | Star count badge, contribute CTA |
| Configurator link | "Customize yours" button |
| Built by section | Chase's developer brand / links |

### Tier 5 — Community & Polish (Phase 4)

| Feature | Description |
|---------|-------------|
| Theme gallery | Browse and install community status line themes |
| Screenshot generator | Render your config as a shareable image |
| Stats dashboard | "X installs this week" counter on website |
| Blog/changelog | Document updates and new features |
| Contribution guide | How to add voices, themes, integrations |
| Discord or GitHub Discussions | Community hub |

### Tier 6 — Stretch Goals (Phase 5+)

| Feature | Description |
|---------|-------------|
| Linux support | espeak-ng + paplay, auto-detected |
| Cursor/Windsurf integration | Hooks for other AI coding tools |
| Desktop notifications | Native macOS/Linux notifications as fallback |
| Slack/webhook notifications | "Agent finished in #dev-alerts" |
| Session analytics | Track tasks/day, context usage over time |
| Task duration tracking | "That task took 4m 32s" |
| Voice summaries | Agent reads a brief summary of what it did |
| Multi-machine sync | Config stored in a gist, synced across machines |
| Homebrew formula | `brew install terminal-voice` |

---

## Implementation Phases

### Phase 0: Foundation [COMPLETE]
- [x] Voice notification system (`chime.sh`)
- [x] Rich status line (`statusline-command.sh`)
- [x] Web voice configurator (`chime-picker.html`)
- [x] Deployed to terminal-voice.vercel.app
- [x] GitHub repo (ChordColor/terminal-voice)

### Phase 1: Make It Installable
**Goal:** Anyone can go from zero to working in one terminal command.

**Deliverables:**
1. **Parameterize `statusline-command.sh`**
   - Extract hardcoded values: weather location, quote list, eye break interval
   - Read from `~/.claude/terminal-voice.conf` (simple key=value file)
   - Graceful defaults if conf missing

2. **Write `install.sh`**
   - Detect OS (macOS required for V1, friendly error on Linux)
   - Detect Claude Code installation
   - Interactive prompts: weather location, project names, voice preferences
   - Copy scripts to `~/.claude/`
   - Generate voice clips via `say -o`
   - Patch Claude Code settings (hooks + statusLine)
   - Print success message with next steps

3. **Write `uninstall.sh`**
   - Remove scripts, voice clips, conf file
   - Restore original Claude Code settings
   - Clean and reversible

4. **Update web configurator**
   - Generated install script includes status line config
   - "Full install" vs "voices only" vs "status line only" modes

**Estimated effort:** One session

### Phase 2: Enhanced Web Configurator
**Goal:** The web tool becomes the central hub for all customization.

**Deliverables:**
1. **Status line configuration panel**
   - Weather location input (with IP-based auto-detect button)
   - Toggle switches for each status line section
   - Eye break interval slider (15-60 min)
   - Custom quotes editor (add/remove/reorder)
   - Theme preset selector

2. **Live terminal preview**
   - CSS-rendered fake terminal showing status line output
   - Updates in real-time as you change settings
   - Uses the same color palette as real output

3. **Unified install script generation**
   - Single "Generate Install Script" button
   - Combines voice + status line + settings configuration
   - Clipboard copy with one click

4. **Config export/import**
   - Download as JSON
   - Upload to restore settings
   - Share link (URL-encoded config in hash)

**Estimated effort:** One session

### Phase 3: Landing Website
**Goal:** A brandable website that sells the tool (for free) and Chase as a developer.

**Deliverables:**
1. **Single-page site structure:**
   ```
   terminalvoice.app (or .dev)
   ├── Hero: animated terminal + "give your terminal a voice" tagline
   ├── Install: prominent curl command with copy button
   ├── Features: 3 cards (voices, status line, configurator)
   ├── Screenshots: real terminal captures
   ├── Demo: embedded GIF or video
   ├── Configurator: link to /configure (or embed)
   ├── GitHub: repo link with star badge
   └── Footer: "Built by Chase" + socials
   ```

2. **Design direction:**
   - Dark theme (matches terminal aesthetic)
   - Monospace typography
   - Subtle glow effects (like the terminal colors)
   - Mobile responsive
   - No framework — pure HTML/CSS/JS (fast, no deps)

3. **Screenshot assets:**
   - Full terminal with status line visible
   - Voice configurator in action
   - Before/after comparison
   - Multiple project terminals side by side

4. **Routing:**
   ```
   /           → landing page
   /configure  → web configurator (existing tool, enhanced)
   /install.sh → raw install script (served as text/plain)
   ```

**Estimated effort:** One session for structure, one for polish

### Phase 4: GitHub & Launch Polish
**Goal:** Make the repo look professional and launch-ready.

**Deliverables:**
1. **README.md**
   - Hero image (terminal screenshot)
   - One-line install command
   - Feature list with GIFs
   - Configuration docs
   - Troubleshooting FAQ
   - Contributing guide link
   - License (MIT)

2. **Repository structure:**
   ```
   terminal-voice/
   ├── site/
   │   ├── index.html        (landing page)
   │   ├── configure.html    (web configurator)
   │   └── assets/           (screenshots, favicon)
   ├── scripts/
   │   ├── install.sh        (one-line installer)
   │   ├── uninstall.sh      (clean removal)
   │   ├── statusline.sh     (status line script)
   │   ├── chime.sh          (voice notification script)
   │   └── terminal-voice.conf.example
   ├── README.md
   ├── LICENSE
   ├── CHANGELOG.md
   └── vercel.json
   ```

3. **Vercel config:**
   - Serve `site/` as the web root
   - Route `/install.sh` to the raw script
   - Route `/configure` to the configurator

4. **Launch checklist:**
   - [ ] All features working end-to-end
   - [ ] README has real screenshots
   - [ ] Install tested on clean machine
   - [ ] Uninstall tested
   - [ ] Website loads fast, looks good on mobile
   - [ ] GitHub topics/description set
   - [ ] Open Graph image for social sharing

### Phase 5: Launch & Promotion
**Goal:** Get the tool in front of developers.

**Channels:**
1. **Reddit**
   - r/ClaudeAI — "I built a free tool to customize Claude Code notifications"
   - r/commandline — "Terminal Voice: per-project voice alerts + rich status line"
   - r/unixporn — screenshot post of the status line
   - r/programming — if it gets traction elsewhere first

2. **Twitter/X**
   - Thread: "I made my terminal talk to me. Here's how." + video
   - Tag @AnthropicAI, @ClaudeCode

3. **Hacker News**
   - "Show HN: Terminal Voice — voice notifications and status line for AI coding tools"

4. **Product Hunt**
   - Free tool launch (optional, good for visibility)

5. **Claude Code community**
   - GitHub Discussions on the Claude Code repo
   - Any Claude Code Discord/Slack communities

---

## Competitive Landscape

### Direct competitors: None
No one has built a combined voice notification + rich status line tool specifically for
AI coding agents. This is a genuinely new niche.

### Adjacent tools:
| Tool | What It Does | How We Differ |
|------|-------------|---------------|
| peon-ping (4.2k stars) | Sound notifications for long commands | We do voice, not just sound. Plus status line. |
| undistract-me | Notification after long commands | Desktop notification only, no voice, no status line |
| noti | Cross-platform notifications | Generic, no per-project identity, no status line |
| starship.rs | Custom shell prompt | Prompt only, no notifications, no AI-specific features |
| oh-my-zsh themes | Shell themes | Prompt only, no notifications, no AI-aware features |

**Our unique angle:** The only tool that combines project-aware voice identity +
AI-agent-specific status monitoring + web-based configuration. Built for the AI
coding workflow specifically.

---

## Monetization

**Strategy: Free forever, reputation-first.**

This is not a business. This is a developer tool that builds Chase's reputation as a
builder. The value is:

1. **GitHub stars** → developer credibility
2. **Website traffic** → portfolio piece
3. **Community** → network in the AI dev space
4. **Press/mentions** → name recognition

**Optional future revenue (not a priority):**
- "Buy me a coffee" link
- Premium theme packs (unlikely to be worth the effort)
- Consulting/freelance leads from visibility

---

## Technical Decisions

### Why bash (not a compiled CLI tool)?
- Zero dependencies on macOS (bash, jq, curl are pre-installed)
- Users can read, understand, and modify the scripts
- No build step, no package manager, no versioning headaches
- `curl | bash` is the simplest possible install UX

### Why a web configurator (not a TUI)?
- Prettier, more visual (voice gallery, live preview, progress bars)
- Shareable URL for configs
- Works from any device (configure on phone, apply on laptop)
- Lower barrier — no terminal skills needed to customize

### Why macOS-first?
- `say` command gives 20+ high-quality voices with zero setup
- 100% of Claude Code early adopters are on macOS (assumption, ~90% likely true)
- Linux support is achievable later with `espeak-ng` or `piper`

### Why Claude Code-specific?
- Hooks system makes integration trivial (no daemon, no polling)
- Status line JSON schema provides rich agent state data
- Growing platform = growing audience
- Can expand to Codex CLI, Copilot CLI later (different hook mechanisms)

---

## Brand Identity

### Tagline
> "Give your terminal a voice."

### Secondary taglines
- "Your AI agent, but make it personal."
- "One command. Voice alerts. Rich status. Total control."
- "Because you deserve to know when it's done."

### Visual identity
- **Colors:** Terminal rainbow palette (the 12-color cycle from the status line)
- **Typography:** Monospace (SF Mono / JetBrains Mono / Fira Code)
- **Logo concept:** Terminal cursor + sound wave, or a speech bubble with `>_` inside
- **Aesthetic:** Dark mode, glow effects, terminal-native feel

### Voice (brand tone)
- Casual, developer-to-developer
- Slightly playful ("your terminal talks now")
- Practical ("10-second install, zero config required")
- Not corporate, not cringe

---

## Success Metrics

| Metric | 30 days | 90 days | 6 months |
|--------|---------|---------|----------|
| GitHub stars | 50 | 200 | 500+ |
| Installs (curl hits) | 100 | 500 | 2,000+ |
| Website unique visitors | 500 | 2,000 | 5,000+ |
| Reddit/HN upvotes | 50+ | — | — |
| Contributors | 1 (Chase) | 3-5 | 10+ |

These are optimistic but achievable targets for a well-executed niche tool launch.

---

## Open Questions

1. **Domain:** Buy `terminalvoice.app` or `terminalvoice.dev`? Or keep `.vercel.app`?
2. **GitHub org:** Keep under `ChordColor` or create a `terminal-voice` org?
3. **License:** MIT (most permissive) or Apache 2.0?
4. **Voice on Linux:** `espeak-ng` (ugly but universal) or `piper` (neural TTS, requires download)?
5. **Multi-tool support timeline:** When to add Cursor/Codex CLI hooks?
6. **Analytics:** Add simple install counter? (Could be a Vercel edge function)

---

## Summary

Terminal Voice is a free, open-source toolkit that makes AI coding terminals personal
and beautiful. It combines voice notifications, a rich status line, and a web
configurator into a single one-line install. Built for Claude Code first, expandable
to all AI coding tools.

The tool already works — we just need to make it installable, configurable, and
discoverable. Five phases, each achievable in a single session, take it from "cool
hack on my machine" to "polished open-source tool with a website."

**The pitch in one sentence:**
"Your AI agent finishes a task and your terminal speaks your project name in a unique
voice — plus you get a live status line with rate limits, weather, and eye break
reminders. One command to install."
