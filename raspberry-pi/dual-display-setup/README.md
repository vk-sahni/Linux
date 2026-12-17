# Raspberry Pi dual-display setup

A small `wlr-randr` helper for a Raspberry Pi 4 running Raspberry Pi OS
(Trixie), Wayland, and the labwc compositor.

## Tested display arrangement

| Display | Connector | Mode | Position |
|---|---|---:|---:|
| BenQ EW270Q | HDMI-A-2 | 2560×1440 | 0,0 (left) |
| Waveshare 7-inch HDMI LCD (C) | HDMI-A-1 | 1024×600 @ 60 Hz | 2560,0 (right) |

The script only configures the Waveshare output. It leaves the BenQ output
untouched and does not edit boot configuration files.

## Requirements

- Raspberry Pi 4 with a running Wayland/labwc desktop session.
- `wlr-randr` installed:

```bash
sudo apt update
sudo apt install wlr-randr
```

## Install and use

Download or clone this directory, then run:

```bash
chmod +x setup-display.sh
./setup-display.sh --check
./setup-display.sh
```

To install the script under `~/.local/bin` and add it to labwc autostart:

```bash
./setup-display.sh --install
```

Log out and back in, or reboot, to test automatic application. Output is logged
to `~/.local/state/setup-display.log`.

## Configuration overrides

Defaults are:

- `WAVESHARE_OUTPUT=HDMI-A-1`
- `WAVESHARE_MODE=1024x600@60Hz`
- `WAVESHARE_POSITION=2560,0`

Override them for a one-off run, for example:

```bash
WAVESHARE_POSITION=0,1440 ./setup-display.sh
```

Choose a position that matches the physical arrangement of your displays.
Run the script from the active labwc Wayland session.

## Safety and scope

This helper uses `wlr-randr` to apply a runtime display layout. It does not
modify `/boot/firmware/config.txt`, `/boot/firmware/cmdline.txt`, KMS
overlays, or initramfs settings. The default values reflect one tested
Waveshare + BenQ arrangement; verify connector names with `--check` before
applying on a different system.
