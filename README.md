<div align="center">

# Eleven Quick Settings

<p align="center"><a href="https://flesheatingbug.github.io/elevenquick/"><b>🌐 Website</b></a></p>

**A sleek, modern quick settings panel and system tray for KDE Plasma 6**

Toggles, sliders, app shortcuts and your tray icons in one tidy, fully configurable widget.

![Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1d99f3?logo=kde&logoColor=white)
![License](https://img.shields.io/badge/license-GPL--2.0--or--later-blue)
![Release](https://img.shields.io/github/v/release/flesheatingbug/elevenquick)

<img src="docs/hero.png" alt="Eleven Quick Settings popup and system tray" width="820">

</div>

---

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### ⚡ Quick settings
- Network, Wi-Fi, Bluetooth, Airplane mode
- Power & battery, Night light, Dark mode
- Do not disturb, Microphone, Screenshot, Lock
- Live status on each tile, e.g. your connection name
- Click a tile to switch it, or its arrow to open its page (or let the whole tile open the page)
- **Media player card** with cover, playback buttons and a seek bar ★
- **Clipboard history**: search what you copied (text, files, and images if you allow them in *Clipboard settings*) and click to copy it again. It's Plasma's own history, so <kbd>Meta</kbd>+<kbd>V</kbd> shows the same list. Turn the tile on in *Configure → Tiles*
- Brightness and volume sliders, with scroll support
- **USB drives**: safe eject right from the popup ★
- Right-click any tile to open its System Settings page
- Tiles your PC can't use hide themselves, e.g. Wi-Fi on a desktop

</td>
<td width="50%" valign="top">

### 🧩 System tray
- App tray icons (Bitwarden, Steam, Discord, KDE Connect and so on) right in the panel
- Icons you don't pin hide behind a neat **overflow arrow**
- **Drag icons** onto the arrow to hide them, or out of the box onto the panel to pin them
- Or pin an icon with one click from the arrow box
- Per-app: *Show*, *Only when it needs attention*, or *Hide*
- Left-click, right-click menus, middle-click and scrolling all go to the app
- Icons pulse when an app needs your attention

</td>
</tr>
<tr>
<td valign="top">

### 📶 Network, VPN and Bluetooth
- **Pick a Wi-Fi network** and connect right in the popup, password box included
- Live ping, LAN and WAN address with a copy button, and a **speed test** ★
- **VPN and WireGuard** profiles ★
- Warnings for networks with outdated security ★
- **Connect Bluetooth devices**, and *Add device…* opens KDE's pairing wizard

</td>
<td valign="top">

### 🔋 Power and sound
- Battery page: watts, health, charge cycles ★
- **Power saver / Balanced / Performance**, by hand or automatically: on battery, while a game runs or under heavy load ★
- **Pick your sound output and microphone**, with a left/right speaker test ★

</td>
</tr>
<tr>
<td valign="top">

### 🚀 Shortcuts and custom tiles
- App shortcut grid: pick apps from a **searchable list**
- Custom toggle tiles with on, off and state commands (VPNs, services, Docker stacks…)

</td>
<td valign="top">

### 🔔 Notifications
- Your notifications right in the widget, so you don't need Plasma's Notifications widget
- Close, clear all, click to open, action buttons, Do not disturb
- Unread count in the panel
- **Pop-ups included**: shown automatically when Plasma's Notifications widget isn't there, so you never get two
- Picture and GIF previews, and two-step codes shown large with a copy button ★
- In the clock's popup, in quick settings or on a page of their own

</td>
</tr>
<tr>
<td valign="top">

### 🕒 Clock and calendar
- Optional panel clock: system, 24-hour, 12-hour or your own time and date formats, seconds, size, bold
- Click it for a calendar (with your notifications above it, Windows 11 style)
- Week numbers and first day of the week

</td>
<td valign="top">

### 🎨 Make it yours
- **Theme presets:** Modern, **Breeze** (matches Plasma's default look), Windows 11 and Minimal
- Pill or Windows 11-style tiles
- Columns, tile height, icon size, roundness, spacing, width
- System or custom accent colour
- **Built-in updater**: update from inside the widget

</td>
</tr>
</table>

<sub>★ From [KimpiegamesYT1's version](https://github.com/KimpiegamesYT1/elevenquick), see [Credits](#-credits).</sub>

## 📸 Screenshots

<div align="center">

| Quick settings | System tray overflow |
|:---:|:---:|
| <img src="docs/popup.png" width="400"> | <img src="docs/tray.png" width="400"> |

<img src="docs/settings.png" alt="Settings" width="700">

</div>

## 📦 Install

**Option 1: one line (easiest)**

```sh
curl -fsSL https://raw.githubusercontent.com/flesheatingbug/elevenquick/main/install.sh | sh
```

This downloads the latest release, checks its SHA-256, installs it and puts it on your panel. If you already had it, Plasma restarts to load the new version. Add options after `sh`, e.g. `| sh -s -- --no-panel`: `--no-panel`, `--no-restart` or `--uninstall`.

**Option 2: release file**

1. Download **[elevenquick.plasmoid](https://github.com/flesheatingbug/elevenquick/raw/main/releases/elevenquick.plasmoid)** (always the latest version).
2. Run:
   ```sh
   kpackagetool6 -t Plasma/Applet -i elevenquick.plasmoid
   ```
3. Right-click your panel → **Add Widgets** → **Eleven Quick Settings**.

**Option 3: from source**

```sh
git clone https://github.com/flesheatingbug/elevenquick
cd elevenquick
sh install.sh
```

> 💡 This widget can replace Plasma's own System Tray, Notifications widget and Digital Clock. If you keep Plasma's tray, app icons show up twice: either remove it, or hide its app entries (System Tray settings → Entries). Turn the clipboard on in *Configure → Tiles* and the clock on in *Configure → Clock & Notifications*.

### Requirements

**Plasma 6.4 or newer.** Almost everything comes from Plasma's own modules. `curl` is used for updates, `python3` for some tray icons and the speed test, `spectacle` for the Screenshot tile. If something is missing, only that feature hides.

### What it contacts online

- **GitHub**, to look for updates (can be turned off).
- **Cloudflare (1.1.1.1)**, for the ping and your WAN address, only while the network page is open.
- **OVHcloud**, only when you start a speed test.
- **Discord, Tenor, Giphy, Imgur or Klipy**, to load a preview when a notification links to a picture there (can be turned off).

## 🔄 Updating

When a new version comes out, a banner appears at the top of the popup. Click **Update**: Plasma restarts to load it, and a "What's new" window shows what changed.
You can also go to *Configure → Updates* to check now or turn off automatic checks.

To update by hand:

```sh
git pull && sh install.sh
rm -rf ~/.cache/plasmashell/qmlcache && systemctl --user restart plasma-plasmashell
```

### Uninstall

```sh
kpackagetool6 -t Plasma/Applet -r com.github.flesheatingbug.elevenquick
```

## 🛠️ Custom tile examples

| Name | On | Off | State check |
|---|---|---|---|
| VPN | `nmcli con up MyVPN` | `nmcli con down MyVPN` | `nmcli -t con show --active \| grep -q MyVPN` |
| Syncthing | `systemctl --user start syncthing` | `systemctl --user stop syncthing` | `systemctl --user is-active syncthing` |
| Caffeine | `systemd-inhibit --what=idle sleep infinity &` | `pkill -f "systemd-inhibit --what=idle"` | `pgrep -f "systemd-inhibit --what=idle"` |
| Cachy Update *(action)* | `cachy-update` | | |

## ⚙️ How it works

| Part | How |
|---|---|
| Tiles, sliders, battery, network | `package/contents/ui/backends/`: Plasma's own modules and D-Bus, updated when something changes |
| Actions and fallbacks | `package/contents/code/eqs.sh`: one readable shell script |
| System tray | `TrayModel.qml` talks to apps over D-Bus inside the widget; `code/tray.py` only helps with raw-image icons and Electron apps |
| Speed test | `package/contents/code/speedtest.py`: OVHcloud's public test server |
| App list | `package/contents/code/apps.py`: reads your installed `.desktop` files |
| Updates | `package/contents/code/update.sh`: checks the latest release on GitHub (no API, so no rate limit), verifies its SHA-256, installs with `kpackagetool6` |
| Checks | `sh check.sh`: the same checks and tests that run on GitHub |
| Clipboard | Plasma's own clipboard module (Klipper), so nothing is stored twice |

## 🚢 Releasing (maintainer)

First write what's new in `releases/notes.md` (`## New`, `## Changed`, `## Fixed`) and commit your changes. Then, on `main`:

```sh
sh make-release.sh 1.4.0
```

This bumps the version, builds `releases/elevenquick.plasmoid`, updates `releases/latest.json` with its checksum, runs the checks and pushes. Installed widgets offer the update from their popup and show the notes afterwards. A workflow also publishes it on the GitHub Releases page.

## 🙏 Credits

**[KimpiegamesYT1](https://github.com/KimpiegamesYT1)** built a large part of this widget in [their own version of it](https://github.com/KimpiegamesYT1/elevenquick), and that work is merged here with its full history: the features marked ★ above, the rewrite that made it much lighter in the background, the in-widget tray and notification pop-ups, the new settings pages, the one-line installer and the automated checks. Many thanks!

## 📄 Licence

GPL-2.0-or-later, see [LICENSE](LICENSE). Original work © flesheatingbug, merged changes © KimpiegamesYT1.
