# TeraVolt Raspberry Pi Boot Splash

A Plymouth boot splash theme for Raspberry Pi OS (Trixie), displaying the TeraVolt logo centered on a black background.

## Hardware and software tested

- Raspberry Pi 4
- Raspberry Pi OS Trixie
- Linux kernel: `6.18.65+rpt-rpi-v8`
- Plymouth with the `script` theme module
- HDMI display: Waveshare 7-inch HDMI LCD (C), 1024×600
- KMS display driver: `vc4-kms-v3d`

The theme was installed successfully and the initramfs images for both Raspberry Pi kernel variants were regenerated.

## Installation

See [SETUP.md](./SETUP.md) for complete installation, verification, troubleshooting, and rollback instructions.

## Theme files

Place the logo image at:

`/usr/share/plymouth/themes/teravolt/teravolt-splash.png`

The PNG should use a black background and be sized for the target display. The tested display resolution is 1024×600.

The theme consists of:

- `teravolt.plymouth` — Plymouth theme metadata
- `teravolt.script` — centers the logo on the screen
- `teravolt-splash.png` — TeraVolt logo artwork (provided separately)

## Important notes

- This theme controls the Linux/Plymouth splash stage. The Raspberry Pi firmware may show its own screen before Plymouth starts.
- Keep the existing Raspberry Pi KMS and HDMI configuration intact unless you have a separate reason to change it.
- Regenerating initramfs updates the boot images used by the installed kernel packages.
- This documentation describes the tested Raspberry Pi 4 setup; other models and display configurations may need adjustments.
