## Nevara Linux 1.3 - 2027-01-01 (Happy New YEars 2027)

Includes the work from the unreleased 1.1 and 1.2 test versions.
Update the distro from Nevara Welcome

### Added
- Light gray cursor
- Keyboard button on the login screen
- Gray theme for GTK 3 apps and muted gray Kitty colors
- Three new wallpapers
- Lock screen using the login background
- Welcome pages: Wallpaper, Care (cleanup), Tour and What's new
- "Report a bug" button in Welcome
- `nevara-update`, `nevara-reset` and `nevara-apply-mine` commands
- Flatpak with Flathub
- zram (compressed swap)
- Screenshot thumbnail for the Nevara global theme

### Fixed
- Colored icons instead of gray icons for new users
- Panel and colors falling back to Breeze Dark at first login
- Desktop clock placed in the wrong spot
- IBus popup at login
- Shutdown delayed by upower (10-second limit)
- GRUB menu now waits 2 seconds

### Removed (new installs)
- Extra language packs, dictionaries, help manuals and fonts
- Server network firmware
- KMail, KOrganizer, Akregator and JuK
 (can be installed manually)

### Updating from 1.0
Update from Nevara Welcome, restart, then run `nevara-apply-mine` in a terminal (without sudo).

### Known issues
- The desktop clock is not perfectly symmetrical with the wallpaper
