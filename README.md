<div align="center">

  # ● wallpaper.sh

  **A minimal, dynamic Linux wallpaper that visualizes the passing year—one dot at a time.**

  <p>
    <a href="#-installation">Installation</a> •
    <a href="#-supported-environments">Compatibility</a> •
    <a href="#-customization">Customization</a> •
    <a href="#-automation">Automation</a> •
    <a href="#-support">Support</a>
  </p>

  ![Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
  ![Linux](https://img.shields.io/badge/Platform-Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
  ![ImageMagick](https://img.shields.io/badge/Powered_by-ImageMagick-000000?style=for-the-badge&logo=imagemagick&logoColor=white)
  ![License](https://img.shields.io/badge/License-MIT-fe8019?style=for-the-badge)

  <br />

  <!-- Replace with a screenshot of your actual generated wallpaper! -->
  <img src="./screenshot.png" alt="Year Dots Wallpaper Preview" width="85%" style="border-radius: 12px;" />

</div>

---

## ✨ Features

* **Daily Progress Grid** — Automatically renders a crisp 1920×1080 grid representing every day of the year (leap-year aware).
* **Gruvbox-Inspired Palette** — Highlights the current day in warm orange (`#fe8019`), past days in soft white, and upcoming days in muted charcoal.
* **Smart Caching** — Generates the image once per day to save CPU and disk writes (override anytime with `--force`).
* **Truly Linux-Agnostic** — Works across major desktop environments, Wayland compositors, and X11 window managers.
* **ImageMagick v6 & v7 Ready** — Automatically detects `magick` or `convert` so it runs cleanly on both rolling-release and LTS distros.

---

## 🖥️ Supported Environments

Year Dots automatically detects your active session and picks the right wallpaper setter:

| Environment Type | Supported DEs / WMs & Tools |
| :--- | :--- |
| **Desktop Environments** | GNOME · Ubuntu · Pop!\_OS · KDE Plasma · XFCE · Cinnamon · MATE |
| **Wayland Compositors** | Sway (`swaybg`) · Hyprland (`hyprpaper`) · `swww` · `wpaperctl` |
| **X11 Window Managers** | i3 · bspwm · dwm · awesome · openbox (`feh`, `nitrogen`, `xwallpaper`, `hsetroot`) |

---

## 📦 Prerequisites

Make sure **ImageMagick** is installed on your system:

```bash
# Arch Linux
sudo pacman -S imagemagick

# Debian / Ubuntu
sudo apt install imagemagick

# Fedora
sudo dnf install ImageMagick
