<div align="center">

# ● wallpaper.sh

**A minimal, dynamic Linux wallpaper that visualizes the passing year, one dot at a time.**

[Quick Run](#quick-run) •
[Features](#features) •
[Compatibility](#supported-environments) •
[Installation](#installation) •
[Customization](#customization) •
[Automation](#automation) •
[Contributing](#contributing)

![Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Linux](https://img.shields.io/badge/Platform-Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![ImageMagick](https://img.shields.io/badge/Powered_by-ImageMagick-000000?style=for-the-badge&logo=imagemagick&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-fe8019?style=for-the-badge)

<img src="./screenshot.png" alt="wallpaper.sh preview" width="85%" />

</div>

---

## Quick Run

Try it without cloning the repository (requires [ImageMagick](#prerequisites)):

```bash
curl -fsSL https://raw.githubusercontent.com/prinixoz/wallpaper.sh/main/wallpaper.sh | bash
```

To force a regeneration even if today's wallpaper already exists:

```bash
curl -fsSL https://raw.githubusercontent.com/prinixoz/wallpaper.sh/main/wallpaper.sh | bash -s -- --force
```

> Tip: piping a script straight into `bash` runs it without a review. Read [`wallpaper.sh`](./wallpaper.sh) first if you want to see what it does.

---

## Features

- **Daily Progress Grid**: renders a crisp 1920×1080 grid with one dot for every day of the year (leap-year aware).
- **Gruvbox-Inspired Palette**: today is warm orange (`#fe8019`), past days are soft white, and upcoming days are muted charcoal.
- **Smart Caching**: generates the image once per day to save CPU and disk writes (override anytime with `--force`).
- **Wide Linux Support**: detects common desktop environments, Wayland compositors, and X11 window managers and picks a matching wallpaper setter.
- **ImageMagick v6 and v7**: detects `magick` or `convert` automatically, so it runs on both rolling-release and LTS distros.

---

## Supported Environments

`wallpaper.sh` detects your active session and picks the right wallpaper setter:

| Environment Type | Supported DEs / WMs & Tools |
| --- | --- |
| **Desktop Environments** | GNOME · Ubuntu · Pop!_OS · KDE Plasma · XFCE · Cinnamon · MATE |
| **Wayland Compositors** | Sway (`swaybg`) · Hyprland (`hyprpaper`) · `swww` · `wpaperctl` |
| **X11 Window Managers** | i3 · bspwm · dwm · awesome · openbox (`feh`, `nitrogen`, `xwallpaper`, `hsetroot`) |

---

## Prerequisites

Install **ImageMagick**:

```bash
# Arch Linux
sudo pacman -S imagemagick

# Debian / Ubuntu
sudo apt install imagemagick

# Fedora
sudo dnf install ImageMagick
```

Optional: install `Hack` or `DejaVu Sans Mono` for crisp monospace text.

---

## Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/prinixoz/wallpaper.sh.git
   cd wallpaper.sh
   ```

2. **Make the script executable**

   ```bash
   chmod +x wallpaper.sh
   ```

3. **Run it**

   ```bash
   ./wallpaper.sh
   ```

   To force a regeneration even if today's wallpaper already exists:

   ```bash
   ./wallpaper.sh --force
   ```

---

## Customization

Open `wallpaper.sh` and edit the variables near the top to match your monitor and taste:

```bash
WIDTH=1920
HEIGHT=1080
COLS=25

RADIUS=15
SPACING_X=60
SPACING_Y=60

COLOR_BG="#000000"      # Canvas background
COLOR_PAST="#e5e5e5"    # Completed days
COLOR_TODAY="#fe8019"   # Today's highlight dot
COLOR_FUTURE="#2b2b2b"  # Remaining days
COLOR_MUTED="#666666"   # Percentage text
```

---

## Automation

Keep your wallpaper updated at login and after midnight.

### Option 1: Cron

Run `crontab -e` and add:

```cron
@daily /path/to/wallpaper.sh/wallpaper.sh
```

> Depending on your setup, you may need to export `DISPLAY` (X11) or `WAYLAND_DISPLAY` (Wayland), plus `DBUS_SESSION_BUS_ADDRESS`, in your crontab.

### Option 2: WM / DE Autostart

**Sway / i3**

```conf
exec_always /path/to/wallpaper.sh/wallpaper.sh
```

**Hyprland**

```conf
exec-once = /path/to/wallpaper.sh/wallpaper.sh
```

---

## Contributing

Contributions, issues, and feature requests are welcome.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/my-feature`)
3. Commit your changes (`git commit -m "Add my feature"`)
4. Push to the branch (`git push origin feature/my-feature`)
5. Open a Pull Request

---

## License

Distributed under the MIT License. See [`LICENSE`](./LICENSE) for details.
