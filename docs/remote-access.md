# Remote Access

If you access your Mac remotely — via SSH from an iPad, through tmux, or from another machine — audio notifications won't reach you because `afplay` and `say` play on the Mac's local speakers.

Terminal Voice solves this with three independent notification channels.

## Channels

| Channel | How it works | Best for |
|---------|-------------|----------|
| **Audio** | Plays `.aiff` clips via `afplay` | Sitting at the Mac |
| **Bell** | Sends terminal bell `\a` to `/dev/tty` | Active SSH/tmux session |
| **Push** | POST to ntfy.sh endpoint | Phone in pocket, app backgrounded |

Enable all three for full coverage:
```bash
NOTIFY_AUDIO=1
NOTIFY_BELL=1
NOTIFY_PUSH=1
NOTIFY_PUSH_URL="https://ntfy.sh/tv-yourname-secret"
```

## Bell Setup

The terminal bell works over SSH and tmux — your terminal app on the remote device receives the bell and can vibrate, play a sound, or show a badge.

### Step 1: Enable bell in config

```bash
# ~/.claude/terminal-voice.conf
NOTIFY_BELL=1
```

### Step 2: Configure tmux

Add to `~/.tmux.conf` on your Mac:
```
set-option -g visual-bell off
set-option -g bell-action any
```

Then reload: `tmux source-file ~/.tmux.conf`

- `visual-bell off` — don't show a visual flash (let the bell pass through)
- `bell-action any` — forward bells from any window, not just the current one

### Step 3: Configure your terminal app

**Terminus (iPad/iPhone):**
- Settings > Profiles > your profile > Notifications
- Enable "Bell" alerts

**iTerm2 (Mac):**
- Preferences > Profiles > Terminal
- Check "Notification center alerts" under Bell

**Terminal.app:**
- Preferences > Profiles > Advanced
- Set "Bell" to "Bounce dock icon" or "Visual bell"

### Why `/dev/tty`?

The bell character `\a` must be written to `/dev/tty`, not stdout. Writing to stdout would corrupt Claude Code's status line capture (it reads stdout to render the status bar). `/dev/tty` bypasses that and goes directly to the terminal.

## Push Notifications (ntfy.sh)

[ntfy.sh](https://ntfy.sh) is a free, open-source push notification service. No account required.

### Step 1: Pick a topic

Choose a unique, hard-to-guess topic name:
```
tv-yourname-secret-7x9k
```

Anyone who knows the topic name can send you notifications, so don't use something guessable.

### Step 2: Subscribe on your device

1. Install the ntfy app ([iOS](https://apps.apple.com/app/ntfy/id1625396347), [Android](https://play.google.com/store/apps/details?id=io.heckel.ntfy))
2. Open the app and tap "Subscribe to topic"
3. Enter your topic name

### Step 3: Enable in config

```bash
# ~/.claude/terminal-voice.conf
NOTIFY_PUSH=1
NOTIFY_PUSH_URL="https://ntfy.sh/tv-yourname-secret-7x9k"
```

### What gets sent

**From chime.sh (task completion):**
```
Title: Terminal Voice
Tags: white_check_mark
Body: Task complete: myproject
```

**From statusline-command.sh (alerts):**
```
Title: Terminal Voice
Body: Eye break — look away for 20 seconds
```
```
Title: Terminal Voice
Body: Rate limit: 85% of 5-hour limit
```

### Self-hosted ntfy

If you don't want to use the public ntfy.sh server:
```bash
# Run your own
docker run -p 8080:80 binwiederhier/ntfy serve

# Point config at it
NOTIFY_PUSH_URL="http://your-server:8080/your-topic"
```

## Example: iPad + Terminus + tmux

This is the workflow Terminal Voice was designed for:

1. Mac Studio running at home with tmux sessions
2. iPad with Terminus SSH app connecting to the Mac
3. Claude Code running inside tmux

**Setup:**
```bash
# On the Mac, edit config:
vim ~/.claude/terminal-voice.conf

# Enable all channels:
NOTIFY_AUDIO=1    # plays on Mac speakers (for when you're home)
NOTIFY_BELL=1     # bell reaches Terminus on iPad
NOTIFY_PUSH=1     # push notification for when Terminus is backgrounded
NOTIFY_PUSH_URL="https://ntfy.sh/tv-yourname-secret"
```

```bash
# tmux config on the Mac:
echo 'set-option -g visual-bell off' >> ~/.tmux.conf
echo 'set-option -g bell-action any' >> ~/.tmux.conf
tmux source-file ~/.tmux.conf
```

Install ntfy on the iPad and subscribe to your topic.

Now you'll get notified no matter what:
- **Active in Terminus** — bell triggers a sound/vibration
- **Terminus backgrounded** — push notification appears
- **Sitting at the Mac** — voice plays on speakers
