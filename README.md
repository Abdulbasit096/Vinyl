# Vinyl — Rainmeter Skin

A minimal, monochrome Rainmeter skin that displays a spinning vinyl record synced to whatever is playing on your system — Spotify, YouTube, or any media app.

![preview](preview.png)

---

## Features

- Spinning vinyl record that starts and stops with playback
- Album art auto-filled in the centre of the vinyl (handles both square and widescreen thumbnails)
- Song title (truncated to 12 characters)
- Prev / Play-Pause / Next controls
- Fully transparent — no background, no borders
- Works with **any** media player via Windows media transport (no API keys, no OAuth)

---

## Requirements

| Requirement                                                              | Notes                                      |
| ------------------------------------------------------------------------ | ------------------------------------------ |
| [Rainmeter 4.5+](https://www.rainmeter.net/)                             | Free desktop customisation tool            |
| [WindowsNowPlaying plugin](https://github.com/tjhrulz/WindowsNowPlaying) | Reads media info from Windows SMTC         |
| Windows 10 / 11                                                          | Required for Windows media transport API   |
| [Rajdhani font](https://fonts.google.com/specimen/Rajdhani) _(optional)_ | Falls back to system font if not installed |

---

## Installation

1. **Install Rainmeter** if you haven't already.

2. **Install the WindowsNowPlaying plugin:**
   - Download `WindowsNowPlaying.dll` from the [releases page](https://github.com/tjhrulz/WindowsNowPlaying/releases).
   - Copy it to `%APPDATA%\Rainmeter\Plugins\`.

3. **Install the skin:**
   - Copy the `Vinyl` folder into your Rainmeter Skins directory:
     ```
     %APPDATA%\Rainmeter\Skins\Vinyl\
     ```
   - Open Rainmeter → **Manage** → **Skins** tab → find `Vinyl` → load `Vinyl.ini`.

4. Play something in Spotify, YouTube, or any media app — the skin updates automatically.

---

## File Structure

```
Vinyl/
├── Vinyl.ini              — Rainmeter skin layout and meters
├── vinyl.lua              — Rotation, cover-fill sizing, play-pause toggle
├── vinyl.png              — Vinyl record graphic (transparent centre hole)
├── btn_prev.png           — Previous track icon
├── btn_play.png           — Play icon
├── btn_pause.png          — Pause icon
├── btn_next.png           — Next track icon
├── generate_vinyl.py      — Regenerate vinyl.png at a custom size (requires Pillow)
└── generate_buttons.py    — Regenerate button icons at a custom size (requires Pillow)
```

---

## Customisation

All tweaks are in two files.

### Vinyl size

In `Vinyl.ini`, change `[MeterVinyl]`:

```ini
W=150
H=150
```

Then update three values at the top of `vinyl.lua` to match:

```lua
local CX   = 100.0   -- 25 + W/2
local CY   = 85.0    -- 10 + H/2
local HOLE = 54      -- W * 0.36
```

Quick reference:

| Size | CX  | CY  | HOLE |
| ---- | --- | --- | ---- |
| 200  | 125 | 110 | 72   |
| 180  | 115 | 100 | 65   |
| 150  | 100 | 85  | 54   |
| 120  | 85  | 70  | 43   |

To regenerate `vinyl.png` at the new size:

```
pip install Pillow
python generate_vinyl.py
```

### Spin speed

In `vinyl.lua`:

```lua
local DEG_PER_FRAME = 0.9   -- degrees per 16ms frame; try 0.5–2.0
```

### Title length

In `vinyl.lua`:

```lua
if #t > 12 then t = t:sub(1, 12) .. "..." end
```

### Button icons

Edit the draw functions in `generate_buttons.py`, then run:

```
python generate_buttons.py
```

Copy the new `btn_*.png` files into the skin folder and refresh.

---

## How It Works

The skin uses Rainmeter's **WindowsNowPlaying** plugin, which reads from the Windows System Media Transport Controls (SMTC) — the same API used by the taskbar media flyout. Any app that reports to Windows media transport (Spotify, YouTube in browser, VLC, etc.) is picked up automatically. No Spotify API keys or authentication required.

The `vinyl.lua` script runs every 16 ms and handles:

- Smooth rotation via `TransformationMatrix`
- Dynamic album art sizing (cover-fill for any aspect ratio, parsed from the image file header)
- Song title truncation
- Play/pause icon swapping

---

## Troubleshooting

**Vinyl not spinning**

- Make sure something is actively playing (not paused). The vinyl only spins when the media state is "playing".
- Right-click the skin → **Refresh skin** to force a reload.
- Check that `WindowsNowPlaying.dll` is in `%APPDATA%\Rainmeter\Plugins\`.

**No album art / black circle**

- Some apps take a moment to report cover art after a track starts. Wait a few seconds and it should appear.
- Certain apps (older media players) may not report cover art via Windows SMTC at all.

**Wrong track showing / skin not updating**

- The skin reads from whatever Windows considers the "active" media session. If multiple apps are playing simultaneously, Windows picks one — usually the most recently active.
- Pause and resume the correct app to bring it to the foreground of the media session.

**Controls (prev/next/play-pause) not working**

- Not all apps support SMTC playback commands. Spotify and most modern players do; some browser tabs or older apps may not respond.

**Skin not appearing in Rainmeter**

- Make sure the folder is placed at `%APPDATA%\Rainmeter\Skins\Vinyl\` (not nested inside another folder).
- In Rainmeter Manage, click **Refresh all** if `Vinyl` doesn't appear in the list.

---

## Credits

- **[WindowsNowPlaying](https://github.com/tjhrulz/WindowsNowPlaying)** by [tjhrulz](https://github.com/tjhrulz) — the plugin that makes media info available to Rainmeter via Windows SMTC.
- **[Rainmeter](https://www.rainmeter.net/)** — the desktop customisation platform this skin runs on.

---

## License

MIT — free to use, modify, and distribute.
