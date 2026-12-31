# Nevara Linux 1.0: one-script build

In the Cubic terminal (Debian 13 KDE live ISO, internet on), copy in `build.sh` and the `assets` folder, then run:

    bash build.sh

Afterwards, outside the terminal:
## 3. Boot menu (outside the terminal)
- In the project's `custom-disk` folder, replace `boot/grub/splash.png` with `boot-menu/boot-grub.png` and `isolinux/splash.png` with `boot-menu/boot-isolinux.png` (keep the name `splash.png`).
- Replace any remaining "Debian" menu titles in `boot/grub/grub.cfg`, `boot/grub/live-theme/theme.txt` and `isolinux/live.cfg`.
- On Cubic's **Boot** tab, add to the live boot lines: `username=nevaralive user-fullname=NevaraLive hostname=nevara-debian`

## 4. Generate
- **Kernel** tab: pick the kernel from the customized system's `/boot`, not the original disk.
- Compression: **gzip** for test builds, **xz** for releases.

This merged script has **not been tested** from a fresh ISO.

If you make your own distro from this, use your own name, logo, wallpapers, signing key and update repository. The Nevara artwork is all rights reserved.

## Licenses and third-party sources

- Nevara scripts: GPL-3.0-or-later (see `LICENSE`)
- Nevara logo, wallpapers and other artwork: all rights reserved
- Debian packages: https://sources.debian.org
- KDE-Rounded-Corners (GPL-3.0): https://github.com/matinlotfali/KDE-Rounded-Corners
- Papirus icons (GPL-3.0), shipped also as a gray version made by `build.sh`: https://github.com/PapirusDevelopmentTeam/papirus-icon-theme
- Better Modern Clock (GPL-3.0) by ProRick2358Y, v'Karas and Prayag Jain. Modified for Nevara on 31 December 2026: the Anurati font was replaced with Poppins.
- Poppins font (SIL Open Font License 1.1) by The Poppins Project Authors: https://github.com/itfoundry/Poppins

Nevara Linux is based on Debian. It is not affiliated with or endorsed by the Debian project.
