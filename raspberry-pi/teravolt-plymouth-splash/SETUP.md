# Setup — TeraVolt Plymouth Boot Splash

This guide installs a custom TeraVolt splash screen on Raspberry Pi OS Trixie using Plymouth.

## 1. Tested configuration

| Item | Tested configuration |
|---|---|
| Board | Raspberry Pi 4 |
| OS | Raspberry Pi OS Trixie |
| Kernel | `6.18.65+rpt-rpi-v8` |
| Display | Waveshare 7-inch HDMI LCD (C) |
| Display resolution | 1024×600 |
| Display driver | `vc4-kms-v3d` |
| Compositor | `labwc` |

The Pi also had a second HDMI display connected. The display configuration was left unchanged during splash installation.

## 2. Install Plymouth

Update package metadata and install Plymouth and its themes:

```bash
sudo apt update
sudo apt install plymouth plymouth-themes
```

Confirm the required commands are available:

```bash
command -v plymouth-set-default-theme
command -v update-initramfs
```

## 3. Install the artwork

Create the theme directory:

```bash
sudo mkdir -p /usr/share/plymouth/themes/teravolt
```

Copy the TeraVolt PNG artwork to the following exact path:

```bash
sudo cp ~/Downloads/teravolt-splash-1024x600.png \
  /usr/share/plymouth/themes/teravolt/teravolt-splash.png
```

The tested artwork is a 1024×600 PNG with a black background and a centered white logo. If your image has a different filename or location, adjust the source path in the copy command.

## 4. Create the Plymouth theme definition

Create `/usr/share/plymouth/themes/teravolt/teravolt.plymouth`:

```ini
[Plymouth Theme]
Name=TeraVolt
Description=TeraVolt Labs Boot Splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/teravolt
ScriptFile=/usr/share/plymouth/themes/teravolt/teravolt.script
```

One way to write the file:

```bash
sudo tee /usr/share/plymouth/themes/teravolt/teravolt.plymouth >/dev/null <<'EOF'
[Plymouth Theme]
Name=TeraVolt
Description=TeraVolt Labs Boot Splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/teravolt
ScriptFile=/usr/share/plymouth/themes/teravolt/teravolt.script
EOF
```

## 5. Create the centering script

Create `/usr/share/plymouth/themes/teravolt/teravolt.script`:

```javascript
logo_image = Image("teravolt-splash.png");
logo_sprite = Sprite(logo_image);

logo_sprite.SetX(
    (Window.GetWidth() - logo_image.GetWidth()) / 2
);

logo_sprite.SetY(
    (Window.GetHeight() - logo_image.GetHeight()) / 2
);
```

Write it using:

```bash
sudo tee /usr/share/plymouth/themes/teravolt/teravolt.script >/dev/null <<'EOF'
logo_image = Image("teravolt-splash.png");
logo_sprite = Sprite(logo_image);

logo_sprite.SetX(
    (Window.GetWidth() - logo_image.GetWidth()) / 2
);

logo_sprite.SetY(
    (Window.GetHeight() - logo_image.GetHeight()) / 2
);
EOF
```

## 6. Select the theme and rebuild initramfs

Run:

```bash
sudo plymouth-set-default-theme -R teravolt
```

The `-R` option selects the theme and rebuilds the initramfs. On the tested system, this generated both:

- `/boot/firmware/initramfs8`
- `/boot/firmware/initramfs_2712`

The system reported successful generation for both kernel variants.

## 7. Verify the installation

Check the selected theme:

```bash
plymouth-set-default-theme
```

Expected:

```text
teravolt
```

Check the theme files:

```bash
ls -lh /usr/share/plymouth/themes/teravolt/
```

Check the firmware boot configuration:

```bash
grep -nE 'initramfs|disable_fw_kms_setup|dtoverlay' /boot/firmware/config.txt
cat /boot/firmware/cmdline.txt
```

On the tested installation:

- `auto_initramfs=1` was enabled.
- `dtoverlay=vc4-kms-v3d` was present.
- `disable_fw_kms_setup=1` was enabled.
- The kernel command line already contained `quiet splash plymouth.ignore-serial-consoles`.

Do not copy or replace the entire boot configuration from another system. Preserve the existing root device, filesystem, display, and board-specific settings.

## 8. Reboot and test

Reboot:

```bash
sudo reboot
```

The TeraVolt logo should appear during the Linux boot stage, before the desktop starts.

The Raspberry Pi firmware may display its own output before Plymouth takes over. Plymouth does not necessarily replace that earliest firmware stage.

## 9. Troubleshooting

If the splash does not appear, inspect Plymouth logs:

```bash
sudo journalctl -b -u plymouth-start.service --no-pager
sudo journalctl -b | grep -i plymouth
```

Check the theme name and files:

```bash
plymouth-set-default-theme
sudo find /usr/share/plymouth/themes/teravolt -maxdepth 1 -type f -ls
```

If initramfs needs to be rebuilt again after correcting the theme:

```bash
sudo plymouth-set-default-theme -R teravolt
```

Then reboot and test again.

## 10. Rollback

To select the distribution's default theme, first inspect the available themes:

```bash
ls /usr/share/plymouth/themes/
```

Choose an installed theme (for example, `pix` if present) and set it:

```bash
sudo plymouth-set-default-theme -R pix
```

Replace `pix` with the actual theme name available on your system.

If you only want to disable the custom theme, select another installed theme and rebuild initramfs. Do not delete the theme directory before switching away from it.

## 11. Display safety

The tested setup uses the Raspberry Pi KMS driver and a custom 1024×600 mode for the Waveshare panel. The splash installation did not require changing the HDMI mode configuration.

Avoid changing these settings as part of splash troubleshooting unless you have separately diagnosed a display problem:

- `dtoverlay=vc4-kms-v3d`
- `disable_fw_kms_setup=1`
- Existing HDMI connector and mode configuration

Make one change at a time and keep a backup of `/boot/firmware/config.txt` before modifying it.
