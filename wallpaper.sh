#!/usr/bin/env bash
set -euo pipefail

EDITED_WALLPAPER="$HOME/.cache/wallpaper_modified.png"
mkdir -p "$(dirname "$EDITED_WALLPAPER")"

# Skip if already generated today (pass --force to bypass)
if [ "${1:-}" != "--force" ] && [ -f "$EDITED_WALLPAPER" ]; then
    LAST_MODIFIED=$(date -r "$EDITED_WALLPAPER" +%Y-%m-%d)
    TODAY=$(date +%Y-%m-%d)

    if [ "$LAST_MODIFIED" = "$TODAY" ]; then
        echo "Wallpaper was already generated today ($TODAY). Exiting."
        exit 0
    fi
fi

# Detect ImageMagick binary (v7 'magick' vs v6 'convert')
if command -v magick >/dev/null 2>&1; then
    IM_CMD="magick"
elif command -v convert >/dev/null 2>&1; then
    IM_CMD="convert"
else
    echo "Error: ImageMagick is not installed." >&2
    exit 1
fi

# Temporary files with automatic cleanup
TMP_GRID=$(mktemp --suffix=.png)
TMP_LEFT=$(mktemp --suffix=.png)
TMP_RIGHT=$(mktemp --suffix=.png)
TMP_TEXT=$(mktemp --suffix=.png)
trap 'rm -f "$TMP_GRID" "$TMP_LEFT" "$TMP_RIGHT" "$TMP_TEXT"' EXIT

# 1. Date calculations (base-10)
CURRENT_DAY=$(date +%-j)
TOTAL_DAYS=$(date -d "Dec 31" +%-j)
DAYS_LEFT=$((TOTAL_DAYS - CURRENT_DAY))
PERCENTAGE=$(awk "BEGIN {printf \"%.0f\", ($CURRENT_DAY / $TOTAL_DAYS) * 100}")

# 2. Canvas & dot-grid layout (1920x1080)
WIDTH=1920
HEIGHT=1080
COLS=25
ROWS=$(( (TOTAL_DAYS + COLS - 1) / COLS ))

RADIUS=15
SPACING_X=60
SPACING_Y=60

COLOR_BG="#000000"
COLOR_PAST="#e5e5e5"
COLOR_TODAY="#fe8019"
COLOR_FUTURE="#2b2b2b"
COLOR_MUTED="#666666"

GRID_HEIGHT=$(( (ROWS - 1) * SPACING_Y ))
START_Y=$(( (HEIGHT - GRID_HEIGHT) / 2 - 20 ))

# 3. Build ImageMagick MVG draw instructions (centers the last row)
MVG=""
for (( i=1; i<=TOTAL_DAYS; i++ )); do
    idx=$(( i - 1 ))
    row=$(( idx / COLS ))
    col=$(( idx % COLS ))

    if (( row == ROWS - 1 )); then
        dots_in_row=$(( TOTAL_DAYS - row * COLS ))
    else
        dots_in_row=$COLS
    fi

    row_width=$(( (dots_in_row - 1) * SPACING_X ))
    row_start_x=$(( (WIDTH - row_width) / 2 ))

    cx=$(( row_start_x + col * SPACING_X ))
    cy=$(( START_Y + row * SPACING_Y ))
    rx=$(( cx + RADIUS ))

    if (( i < CURRENT_DAY )); then
        color="$COLOR_PAST"
    elif (( i == CURRENT_DAY )); then
        color="$COLOR_TODAY"
    else
        color="$COLOR_FUTURE"
    fi

    MVG+="fill $color circle $cx,$cy $rx,$cy "
done

# 4. Render dot grid
"$IM_CMD" -size "${WIDTH}x${HEIGHT}" "xc:${COLOR_BG}" \
    -draw "$MVG" \
    "$TMP_GRID"

# 5. Render left and right text segments, append horizontally, and center cleanly
FONT_PATH=$(fc-match -f '%{file}\n' Hack 2>/dev/null || true)
FONT_ARG="${FONT_PATH:-DejaVu-Sans-Mono}"

"$IM_CMD" -background none -font "$FONT_ARG" -pointsize 22 -fill "$COLOR_TODAY" \
    "label:${DAYS_LEFT}d left" "$TMP_LEFT"

"$IM_CMD" -background none -font "$FONT_ARG" -pointsize 22 -fill "$COLOR_MUTED" \
    "label: · ${PERCENTAGE}%" "$TMP_RIGHT"

"$IM_CMD" "$TMP_LEFT" "$TMP_RIGHT" +append "$TMP_TEXT"

"$IM_CMD" "$TMP_GRID" "$TMP_TEXT" \
    -gravity South \
    -geometry +0+40 \
    -composite \
    "$EDITED_WALLPAPER"

# 6. Cross-DE / Cross-WM Wallpaper Setter
set_wallpaper() {
    local img="$1"
    local uri="file://${img}"
    local desktop="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-}}"
    desktop="${desktop,,}" # lowercase

    # --- Desktop Environments ---
    if [[ "$desktop" == *gnome* || "$desktop" == *ubuntu* || "$desktop" == *pop* ]]; then
        gsettings set org.gnome.desktop.background picture-uri "$uri"
        gsettings set org.gnome.desktop.background picture-uri-dark "$uri" 2>/dev/null || true
        return 0
    elif [[ "$desktop" == *kde* || "$desktop" == *plasma* ]]; then
        if command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
            plasma-apply-wallpaperimage "$img" >/dev/null 2>&1 && return 0
        fi
    elif [[ "$desktop" == *xfce* ]]; then
        if command -v xfconf-query >/dev/null 2>&1; then
            for prop in $(xfconf-query -c xfce4-desktop -l | grep -E 'last-image$|image-path$'); do
                xfconf-query -c xfce4-desktop -p "$prop" -s "$img"
            done
            return 0
        fi
    elif [[ "$desktop" == *cinnamon* ]]; then
        gsettings set org.cinnamon.desktop.background picture-uri "$uri" && return 0
    elif [[ "$desktop" == *mate* ]]; then
        gsettings set org.mate.background picture-filename "$img" && return 0
    fi

    # --- Wayland Window Managers (Sway, Hyprland, River, Niri, etc.) ---
    if [ -n "${WAYLAND_DISPLAY:-}" ]; then
        if command -v swww >/dev/null 2>&1 && pgrep -x swww-daemon >/dev/null 2>&1; then
            swww img "$img" && return 0
        elif command -v hyprctl >/dev/null 2>&1 && pgrep -x hyprpaper >/dev/null 2>&1; then
            hyprctl hyprpaper preload "$img" >/dev/null 2>&1
            hyprctl hyprpaper wallpaper ",$img" >/dev/null 2>&1 && return 0
        elif command -v swaybg >/dev/null 2>&1; then
            # Find Sway socket if running under Sway
            if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -z "${SWAYSOCK:-}" ]; then
                SWAYSOCK=$(find "$XDG_RUNTIME_DIR" -maxdepth 1 -name 'sway-ipc.*.sock' 2>/dev/null | head -n1 || true)
                [ -n "$SWAYSOCK" ] && export SWAYSOCK
            fi
            OLD_PIDS=$(pgrep -x swaybg || true)
            swaybg -i "$img" -m fill >/dev/null 2>&1 &
            sleep 0.2
            if [ -n "$OLD_PIDS" ]; then
                # shellcheck disable=SC2086
                kill $OLD_PIDS 2>/dev/null || true
            fi
            return 0
        elif command -v wpaperctl >/dev/null 2>&1; then
            wpaperctl set "$img" && return 0
        fi
    fi

    # --- X11 Window Managers (i3, bspwm, dwm, awesome, openbox, etc.) ---
    if [ -n "${DISPLAY:-}" ]; then
        if command -v feh >/dev/null 2>&1; then
            feh --bg-fill "$img" && return 0
        elif command -v nitrogen >/dev/null 2>&1; then
            nitrogen --set-zoom-fill "$img" --save && return 0
        elif command -v xwallpaper >/dev/null 2>&1; then
            xwallpaper --zoom "$img" && return 0
        elif command -v hsetroot >/dev/null 2>&1; then
            hsetroot -cover "$img" && return 0
        fi
    fi

    echo "Warning: No supported wallpaper setter found for your environment." >&2
    echo "Generated wallpaper is saved at: $img" >&2
    return 1
}

set_wallpaper "$EDITED_WALLPAPER"
