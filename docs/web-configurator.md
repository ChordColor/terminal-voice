# Web Configurator

The web configurator at [terminalvoice.app/configure](https://terminalvoice.app/configure) lets you visually configure every aspect of Terminal Voice and generate an install script.

## Features

### Project Voice Cards

Each project gets a card where you can set:

- **Directory** — the folder name Terminal Voice matches against
- **Spoken word** — what the voice says
- **Voice** — which macOS TTS voice to use
- **Volume** — playback volume slider (0-100%)
- **Speed** — speech rate slider

Click **Preview** to hear the voice in your browser (uses Web Speech API — works best in Safari).

The **Default** card (directory `*`) handles any project that doesn't have its own voice clip.

### Voice Gallery

Browse all available voices organized by category:

- **Female voices** — Allison, Ava, Fiona, Karen, Kate, Moira, Samantha, Tessa, Veena
- **Male voices** — Alex, Daniel, Fred, Rishi, Tom
- **Novelty voices** — Whisper, Bells, Cellos, Boing, Bubbles, Zarvox

Click any voice chip to audition it. Voices currently assigned to a project show a checkmark.

The gallery is collapsible — click the header to toggle it.

### Status Line Settings

- **Theme** — Full (3 lines), Standard (2 lines), Minimal (1 line)
- **Weather Location** — type a city or click "Detect" to auto-detect via IP
- **Temperature Units** — toggle between °F and °C
- **Eye Break Interval** — slider from 15 to 60 minutes
- **Section toggles** — Weather, Sunrise/Sunset, Moon Phase, Eye Break, Git Changes, Quotes
- **Sound toggles** — Eye Break, Rate Limit, Milestones
- **Notification channels** — Audio, Bell, Push + Push URL input

### Live Terminal Preview

The terminal preview updates in real-time as you change settings. It shows exactly what your status line will look like with the current theme, toggles, and data.

The preview sticks to the top of the viewport as you scroll through settings, so you always see the effect of your changes.

### Custom Quotes

Add your own quotes to the built-in rotation. Quotes appear on the third line in the `full` theme. The section is collapsible.

### Install Script

The configurator generates a bash script based on your settings. Three modes:

| Mode | What it installs |
|------|-----------------|
| **Full Install** | Config + voice clips + chime script + instructions for status line |
| **Voices Only** | Voice clips + chime script |
| **Status Line Only** | Config file only |

Copy the script and run it in your terminal.

## Config Portability

### Export / Import

- **Export** — downloads your config as a `.json` file
- **Import** — load a previously exported `.json` file

### Share via URL

Click **Share** to generate a URL with your config encoded in the hash fragment (base64). Send it to someone and they'll see your exact setup in the configurator.

No server needed — the config lives entirely in the URL.

### Local Storage

The configurator saves your settings to `localStorage` automatically. Your config persists across browser sessions.

Click **Reset** to clear everything and restore defaults.

## Browser Compatibility

- Voice preview uses the **Web Speech API** — Safari provides the closest match to macOS system voices
- All other features work in any modern browser
- The configurator is fully responsive for mobile/tablet use
