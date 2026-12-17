#!/usr/bin/env bash
# Raspberry Pi 4 display layout helper for the tested Waveshare + BenQ setup.
# HDMI-A-2: BenQ 2560x1440 (left, unchanged)
# HDMI-A-1: Waveshare 1024x600 (right)
# Does not modify /boot/firmware/config.txt or cmdline.txt.

set -Eeuo pipefail

WAVESHARE_OUTPUT="${WAVESHARE_OUTPUT:-HDMI-A-1}"
WAVESHARE_MODE="${WAVESHARE_MODE:-1024x600@60Hz}"
WAVESHARE_POSITION="${WAVESHARE_POSITION:-2560,0}"

usage() {
    cat <<'EOF'
Usage:
  ./setup-display.sh          Apply the Waveshare display layout
  ./setup-display.sh --check  Show connected display outputs
  ./setup-display.sh --install
                              Install and add to labwc autostart
  ./setup-display.sh --help   Show help

Overrides:
  WAVESHARE_OUTPUT=HDMI-A-1
  WAVESHARE_MODE=1024x600@60Hz
  WAVESHARE_POSITION=2560,0

The default places the Waveshare panel to the right of the 2560-pixel-wide
BenQ monitor. Change WAVESHARE_POSITION if your physical arrangement differs.
Run from the Raspberry Pi labwc Wayland desktop session.
EOF
}

need_wlr_randr() {
    if ! command -v wlr-randr >/dev/null 2>&1; then
        echo "ERROR: wlr-randr is missing. Install with:" >&2
        echo "  sudo apt update && sudo apt install wlr-randr" >&2
        exit 1
    fi
}

show_outputs() {
    need_wlr_randr
    wlr-randr
}

apply_layout() {
    need_wlr_randr
    if [[ -z "${WAYLAND_DISPLAY:-}" ]]; then
        echo "ERROR: No Wayland session detected. Run from the labwc desktop." >&2
        exit 1
    fi

    local outputs
    outputs="$(wlr-randr)"
    if ! grep -qE "^${WAVESHARE_OUTPUT}([[:space:]]|$)" <<<"$outputs"; then
        echo "ERROR: ${WAVESHARE_OUTPUT} not found. Detected outputs:" >&2
        printf '%s\n' "$outputs" >&2
        exit 1
    fi

    echo "Setting ${WAVESHARE_OUTPUT} to ${WAVESHARE_MODE} at ${WAVESHARE_POSITION}"
    wlr-randr --output "$WAVESHARE_OUTPUT" \
        --custom-mode "$WAVESHARE_MODE" \
        --pos "$WAVESHARE_POSITION"

    echo
    echo "Resulting display layout:"
    wlr-randr
}

install_autostart() {
    local source target autostart marker
    source="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/$(basename -- "${BASH_SOURCE[0]}")"
    target="${HOME}/.local/bin/setup-display.sh"
    autostart="${HOME}/.config/labwc/autostart"
    marker="# Raspberry Pi Waveshare display setup"

    mkdir -p "${HOME}/.local/bin" "${HOME}/.config/labwc" "${HOME}/.local/state"
    install -m 0755 "$source" "$target"
    touch "$autostart"

    if ! grep -Fq "$marker" "$autostart"; then
        {
            printf '\n%s\n' "$marker"
            printf '%s\n' '"$HOME/.local/bin/setup-display.sh" >> "$HOME/.local/state/setup-display.log" 2>&1'
        } >> "$autostart"
    fi

    echo "Installed: $target"
    echo "labwc autostart: $autostart"
    echo "Log: $HOME/.local/state/setup-display.log"
    echo "Log out and back in (or reboot) to test."
}

case "${1:-}" in
    "") apply_layout ;;
    --check) show_outputs ;;
    --install) install_autostart ;;
    --help|-h) usage ;;
    *) usage >&2; exit 2 ;;
esac
