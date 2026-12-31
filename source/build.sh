#!/bin/bash
# Nevara Linux 1.0 build. GPL-3.0-or-later. Credits and licenses: README.md
# Usage (Cubic terminal)
# THIS IS EXPERIMENTAL!!#
set -e

LINK=$1
[[ $LINK =~ ^https://(discord\.gg|discord\.com/invite)/[A-Za-z0-9-]+$ && $LINK != */YOURCODE ]] ||
  { echo "Usage: bash build.sh https://discord.gg/yourcode"; exit 1; }
[ "$(id -u)" = 0 ] || { echo "Run this in the Cubic terminal."; exit 1; }
ASSETS="$(dirname "$(readlink -f "$0")")/assets"
[ -d "$ASSETS" ] || { echo "The assets folder is missing."; exit 1; }
medium_off() { sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list; }
medium_on() { sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list; }
trap medium_on EXIT

step_nevara_0_2() (
set -e
cd "$ASSETS/01"
for f in logo.svg nevara-wallpaper.png; do
  [ -f "$f" ] || { echo "Missing file: $f"; exit 1; }
done

trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update
apt install -y papirus-icon-theme
apt clean

install -Dm644 logo.svg /usr/share/icons/hicolor/scalable/apps/nevara-logo.svg
install -Dm644 nevara-wallpaper.png /usr/share/wallpapers/nevara.png

mkdir -p /etc/skel/.config
[ ! -f nordic.tar.gz ] || [ ! -f nordic-config.tar.gz ] || tar -xzf nordic.tar.gz -C /usr/share --no-same-owner
[ ! -f nordic.tar.gz ] || [ ! -f nordic-config.tar.gz ] || tar -xzf nordic-config.tar.gz -C /etc/skel/.config --no-same-owner
kwriteconfig6 --file /etc/skel/.config/kdeglobals --group Icons --key Theme Papirus-Dark

d=/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates
mkdir -p "$d"
cat > "$d/nevara-icon.js" <<'EOF'
panels().forEach(function (p) {
  p.widgets().forEach(function (w) {
    if (w.type === "org.kde.plasma.kickoff") {
      w.currentConfigGroup = ["General"];
      w.writeConfig("icon", "nevara-logo");
      w.reloadConfig();
    }
  });
});
EOF
cat > "$d/nevara-wallpaper.js" <<'EOF'
desktops().forEach(function (desk) {
  desk.wallpaperPlugin = "org.kde.image";
  desk.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
  desk.writeConfig("Image", "file:///usr/share/wallpapers/nevara.png");
});
EOF
cat > "$d/nevara-panel.js" <<'EOF'
panels().forEach(function (p) {
  p.location = "left";
});
EOF

cp --remove-destination /usr/lib/os-release /etc/os-release
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Nevara Linux 0.2 (based on Debian 13)"/; s/^NAME=.*/NAME="Nevara Linux"/' /etc/os-release
sed -i 's/Install Debian/Install Nevara Linux/g' /usr/share/applications/*install-debian*.desktop
cat > /etc/skel/.config/kcm-about-distrorc <<'EOF'
[General]
Name=Nevara Linux
Version=0.2
Variant=Based on Debian 13
LogoPath=/usr/share/icons/hicolor/scalable/apps/nevara-logo.svg
Website=
EOF

echo "Nevara 0.2 setup done."
)

step_nevara_0_3() (
set -e
cd "$ASSETS/02"
b=/etc/calamares/branding/debian

for f in logo.svg nevara.txt nevara-wallpaper.png nevara-installer-logo.png nevara-welcome.png; do
  [ -f "$f" ] || { echo "Missing file: $f"; exit 1; }
done

trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update
apt install -y fastfetch papirus-icon-theme
apt clean

install -Dm644 logo.svg /usr/share/icons/hicolor/scalable/apps/nevara-logo.svg
install -Dm644 nevara-wallpaper.png /usr/share/wallpapers/nevara.png
cp nevara-installer-logo.png $b/debian-logo.png
cp nevara-welcome.png $b/welcome.png
cp nevara-welcome.png $b/slide1.png
gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true

cat > /usr/local/bin/nevara-theme <<'EOF'
#!/bin/sh
flag="$HOME/.config/nevara-theme-done"
[ -e "$flag" ] && exit 0
sleep 5
plasma-apply-lookandfeel -a Nordic || exit 1
icons=$(find /usr/lib -name plasma-changeicons -type f | head -n 1)
"$icons" Papirus-Dark || exit 1
plasma-apply-wallpaperimage /usr/share/wallpapers/nevara.png
touch "$flag"
EOF
chmod 755 /usr/local/bin/nevara-theme
mkdir -p /etc/skel/.config/autostart /etc/skel/.config/fastfetch
cat > /etc/skel/.config/autostart/nevara-theme.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Nevara Theme Setup
Exec=/usr/local/bin/nevara-theme
OnlyShowIn=KDE;
EOF

install -Dm644 nevara.txt /usr/share/fastfetch/nevara.txt
cat > /etc/skel/.config/fastfetch/config.jsonc <<'EOF'
{
  "logo": { "type": "file", "source": "/usr/share/fastfetch/nevara.txt" },
  "modules": [
    "title", "separator",
    { "type": "os", "format": "Nevara Linux" },
    "host", "kernel", "uptime", "packages", "shell", "display",
    "de", "wm", "wmtheme", "theme", "icons", "terminal",
    "cpu", "gpu", "memory", "disk", "break", "colors"
  ]
}
EOF

echo nevara-debian > /etc/hostname
sed -i 's/^127\.0\.1\.1.*/127.0.1.1\tnevara-debian/' /etc/hosts
sed -i 's/Nevara Linux 0\.2/Nevara Linux 0.3/' /etc/os-release
sed -i 's/^Version=.*/Version=0.3/' /etc/skel/.config/kcm-about-distrorc

echo "Nevara 0.3 setup done."
)

step_nevara_0_4() (
set -e
cd "$ASSETS/03"
for f in nevara-wallpaper.png nevara-face.png nevara-art.txt nevara-clock.plasmoid; do
  [ -f "$f" ] || { echo "Missing file: $f"; exit 1; }
done

trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update
apt install -y kitty unzip
apt clean

install -Dm644 nevara-wallpaper.png /usr/share/wallpapers/nevara.png

install -m644 nevara-face.png /etc/skel/.face
install -m644 nevara-face.png /etc/skel/.face.icon
install -Dm644 nevara-face.png /usr/share/sddm/faces/.face.icon

w=/usr/share/plasma/plasmoids/org.kde.plasma.bettermodernclock
rm -rf "$w"
mkdir -p "$w"
unzip -q nevara-clock.plasmoid -d "$w"
chmod -R a+rX "$w"
cat > /usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/nevara-clock.js <<'EOF'
desktops().forEach(function (d) {
  var g = screenGeometry(d.screen);
  d.addWidget("org.kde.plasma.bettermodernclock", Math.round(g.width / 2 - 220), 40, 440, 200);
});
EOF

mkdir -p /etc/skel/.config/fastfetch
kwriteconfig6 --file /etc/skel/.config/kdeglobals --group General --key TerminalApplication kitty
kwriteconfig6 --file /etc/skel/.config/kdeglobals --group General --key TerminalService kitty.desktop
kwriteconfig6 --file /etc/skel/.config/kglobalshortcutsrc --group services --group org.kde.konsole.desktop --key _launch none
kwriteconfig6 --file /etc/skel/.config/kglobalshortcutsrc --group services --group kitty.desktop --key _launch "Ctrl+Alt+T"
update-alternatives --set x-terminal-emulator /usr/bin/kitty

install -Dm644 nevara-art.txt /usr/share/fastfetch/nevara.txt
cat > /etc/skel/.config/fastfetch/config.jsonc <<'EOF'
{
  "logo": {
    "type": "file",
    "source": "/usr/share/fastfetch/nevara.txt",
    "color": { "1": "38;5;248", "2": "38;5;240" }
  },
  "display": {
    "color": { "keys": "97", "title": "97", "output": "97", "separator": "97" }
  },
  "modules": [
    "title", "separator",
    { "type": "os", "format": "Nevara Linux" },
    "host", "kernel", "uptime", "packages", "shell", "display",
    "de", "wm", "wmtheme", "theme", "icons", "terminal",
    "cpu", "gpu", "memory", "disk", "break", "colors"
  ]
}
EOF

sed -i 's/Nevara Linux 0\.3/Nevara Linux 0.4/' /etc/os-release
sed -i 's/^Version=.*/Version=0.4/' /etc/skel/.config/kcm-about-distrorc

echo "Nevara 0.4 setup done."
)

step_nevara_0_5() (
set -e
cd "$ASSETS/04"
for f in nevara-wallpaper.png nevara-boot.png nevara-splash.png; do
  [ -f "$f" ] || { echo "Missing file: $f"; exit 1; }
done

trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update
apt install -y systemd-timesyncd plymouth plymouth-themes
apt clean

install -Dm644 nevara-wallpaper.png /usr/share/wallpapers/nevara.png
install -Dm644 nevara-boot.png /usr/share/wallpapers/nevara-boot.png
mkdir -p /etc/default/grub.d
cat > /etc/default/grub.d/nevara.cfg <<'EOF'
GRUB_DISTRIBUTOR="Nevara"
GRUB_BACKGROUND="/usr/share/wallpapers/nevara-boot.png"
EOF

t=/usr/share/plymouth/themes/spinner
install -m644 nevara-splash.png $t/watermark.png
sed -i 's/^WatermarkVerticalAlignment=.*/WatermarkVerticalAlignment=.45/; s/^VerticalAlignment=.*/VerticalAlignment=.75/' $t/spinner.plymouth
plymouth-set-default-theme spinner
update-initramfs -u

cat > /usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/nevara-pins.js <<'EOF'
panels().forEach(function (p) {
  p.widgets().forEach(function (w) {
    if (w.type === "org.kde.plasma.icontasks") {
      w.currentConfigGroup = ["General"];
      w.writeConfig("launchers", [
        "applications:systemsettings.desktop",
        "applications:org.kde.discover.desktop",
        "preferred://filemanager",
        "applications:firefox-esr.desktop"
      ]);
      w.reloadConfig();
    }
  });
});
EOF

sed -i 's/Nevara Linux 0\.4/Nevara Linux 0.5/' /etc/os-release
sed -i 's/^Version=.*/Version=0.5/' /etc/skel/.config/kcm-about-distrorc

echo "Nevara 0.5 setup done."
)

step_nevara_0_6() (
set -e
cd "$ASSETS/05"
[ -f nevara-splash.png ] || { echo "Missing file: nevara-splash.png"; exit 1; }

trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update
apt install -y --no-install-recommends nemo gvfs-backends gvfs-fuse
apt install -y kate

apt-mark showauto | xargs -r apt-mark manual >/dev/null

rm_list=$(dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' dolphin 'debian-reference*' xterm 'xiterm+thai' 2>/dev/null | awk '$1=="ii"{print $2}')
if [ -n "$rm_list" ]; then
  if apt-get -s purge $rm_list | grep -E '^(Purg|Remv) (plasma-desktop|plasma-workspace|sddm|calamares|kate|nemo) '; then
    echo "Stopped: that would remove something important."; exit 1
  fi
  apt-get purge -y $rm_list
fi
apt clean

cat > /etc/xdg/mimeapps.list.nevara <<'EOF'
[Default Applications]
inode/directory=nemo.desktop
EOF
mkdir -p /etc/skel/.config
cp /etc/xdg/mimeapps.list.nevara /etc/skel/.config/mimeapps.list
rm /etc/xdg/mimeapps.list.nevara
kwriteconfig6 --file /etc/skel/.config/kglobalshortcutsrc --group services --group nemo.desktop --key _launch "Meta+E"
cat > /usr/share/glib-2.0/schemas/99_nevara.gschema.override <<'EOF'
[org.cinnamon.desktop.default-applications.terminal]
exec='kitty'
EOF
glib-compile-schemas /usr/share/glib-2.0/schemas
sed -i 's|preferred://filemanager|applications:nemo.desktop|' /usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/nevara-pins.js

t=/usr/share/plymouth/themes/nevara
rm -rf $t
cp -rL /usr/share/plymouth/themes/spinner $t
mv $t/spinner.plymouth $t/nevara.plymouth
sed -i "s|^Name=.*|Name=Nevara|; s|^ImageDir=.*|ImageDir=$t|" $t/nevara.plymouth
install -m644 nevara-splash.png $t/watermark.png
rm -f $t/bgrt-fallback.png
plymouth-set-default-theme nevara
update-initramfs -u

sed -i 's/Nevara Linux 0\.5/Nevara Linux 0.6/' /etc/os-release
sed -i 's/^Version=.*/Version=0.6/' /etc/skel/.config/kcm-about-distrorc

echo "Nevara 0.6 setup done."
)

step_nevara_0_6_patch() (
set -e
cd "$ASSETS/05"
b=/etc/calamares/branding/debian
w=/etc/calamares/modules/welcome.conf
[ -f $b/branding.desc ] || { echo "Missing: $b/branding.desc"; exit 1; }

[ -f /root/branding.desc.orig ] || cp $b/branding.desc /root/branding.desc.orig
[ ! -f $w ] || [ -f /root/welcome.conf.orig ] || cp $w /root/welcome.conf.orig

sed -i -E 's/^([[:space:]]*(supportUrl|knownIssuesUrl|releaseNotesUrl):).*/\1 ""/' $b/branding.desc
[ ! -f $w ] || sed -i -E 's/^([[:space:]]*(showSupportUrl|showKnownIssuesUrl|showReleaseNotesUrl):).*/\1 false/' $w

awk '/^style:/{s=1;next} s && /^[^ \t#]/{s=0} !s' $b/branding.desc > /tmp/branding.new
cat >> /tmp/branding.new <<'EOF'

style:
   SidebarBackground:        "#3a3a3a"
   SidebarText:              "#e0e0e0"
   SidebarTextCurrent:       "#ffffff"
   SidebarBackgroundCurrent: "#5a5a5a"
EOF
cat /tmp/branding.new > $b/branding.desc
rm /tmp/branding.new

cat > $b/stylesheet.qss <<'EOF'
#mainApp, #mainApp QWidget { background-color: #000000; color: #e0e0e0; }
#mainApp QLineEdit, #mainApp QComboBox, #mainApp QSpinBox, #mainApp QListView, #mainApp QTreeView {
  background-color: #1e1e1e; border: 1px solid #555555; padding: 3px;
}
#mainApp QPushButton { background-color: #2b2b2b; border: 1px solid #555555; padding: 5px 14px; }
#mainApp QPushButton:hover { background-color: #444444; }
#mainApp QPushButton:disabled { color: #666666; }
#mainApp QAbstractItemView::item:selected { background-color: #555555; }
QDialog, QMessageBox { background-color: #1e1e1e; color: #e0e0e0; }
EOF

echo "Nevara 0.6 patch done."
)

step_nevara_0_7() (
set -e
cd "$ASSETS/06"
b=/etc/calamares/branding/debian
[ -f nevara-branding_0.7_all.deb ] || { echo "Missing file: nevara-branding_0.7_all.deb"; exit 1; }
[ -f $b/branding.desc ] || { echo "Missing: $b/branding.desc"; exit 1; }

trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update
apt install -y ./nevara-branding_0.7_all.deb cava btop cmatrix tmux
apt clean

awk '/^style:/{s=1;next} s && /^[^ \t#]/{s=0} !s' $b/branding.desc > /tmp/branding.new
cat >> /tmp/branding.new <<'EOF'

style:
   SidebarBackground:        "#000000"
   SidebarText:              "#ffffff"
   SidebarTextCurrent:       "#ffffff"
   SidebarBackgroundCurrent: "#3a3a3a"
EOF
cat /tmp/branding.new > $b/branding.desc
rm /tmp/branding.new
cat > $b/stylesheet.qss <<'EOF'
#mainApp, #mainApp QWidget { background-color: #2b2b2b; color: #ffffff; }
#mainApp QLineEdit, #mainApp QComboBox, #mainApp QSpinBox, #mainApp QListView, #mainApp QTreeView {
  background-color: #1e1e1e; border: 1px solid #666666; padding: 3px;
}
#mainApp QPushButton { background-color: #3a3a3a; border: 1px solid #666666; padding: 5px 14px; }
#mainApp QPushButton:hover { background-color: #555555; }
#mainApp QPushButton:disabled { color: #888888; }
#mainApp QAbstractItemView::item:selected { background-color: #666666; }
QDialog, QMessageBox { background-color: #2b2b2b; color: #ffffff; }
EOF

sed -i 's/Nevara Linux 0\.6/Nevara Linux 0.7/' /etc/os-release
sed -i 's/^Version=.*/Version=0.7/' /etc/skel/.config/kcm-about-distrorc

echo "Nevara 0.7 setup done."
echo "----- splash check -----"
plymouth-set-default-theme || true
lsinitramfs /boot/initrd.img-* | grep -E 'themes/|plymouthd' || echo "no splash theme found in initrd"
)

step_nevara_0_7_grubfix() (
set -e
cd "$ASSETS/06"
wide=/usr/share/wallpapers/nevara-boot.png
tall=nevara-grub-4x3.png
[ -f $wide ] && [ -f $tall ] || { echo "Missing: $wide or $tall"; exit 1; }

list=$(find /usr/share/desktop-base -type f -path '*grub*' -name '*.png')
[ -n "$list" ] || { echo "No Debian GRUB images found"; exit 1; }

for f in $list; do
  dpkg-divert --local --rename --divert "$f.debian" --add "$f"
  case "$f" in
    *4x3*) install -m644 $tall "$f" ;;
    *)     install -m644 $wide "$f" ;;
  esac
  echo "replaced: $f"
done
echo "Boot menu fix done."
)

step_nevara_0_8() (
set -e
cd "$ASSETS/07"
[ -f NevaraDark.colors ] || { echo "NevaraDark.colors is missing."; exit 1; }

install -Dm644 NevaraDark.colors /usr/share/color-schemes/NevaraDark.colors
cat > /usr/local/bin/nevara-theme <<'EOT'
#!/bin/sh
flag="$HOME/.config/nevara-theme-done"
[ -e "$flag" ] && exit 0
sleep 5
plasma-apply-lookandfeel -a org.kde.breezedark.desktop || exit 1
plasma-apply-colorscheme NevaraDark || exit 1
icons=$(find /usr/lib -name plasma-changeicons -type f | head -n 1)
"$icons" Papirus-Dark || exit 1
plasma-apply-wallpaperimage /usr/share/wallpapers/nevara.png
touch "$flag"
EOT
chmod 755 /usr/local/bin/nevara-theme

trap "rm -rf /tmp/corners; sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update

dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' | awk '$1=="ii"{print $2}' | sort > /root/before.txt
apt install -y git cmake g++ make extra-cmake-modules kwin-dev qt6-base-private-dev qt6-base-dev-tools libkf6kcmutils-dev libdrm-dev

rm -rf /tmp/corners
git clone --depth 1 https://github.com/matinlotfali/KDE-Rounded-Corners /tmp/corners
cmake -S /tmp/corners -B /tmp/corners/build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build /tmp/corners/build -j2
cmake --install /tmp/corners/build

dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' | awk '$1=="ii"{print $2}' | sort > /root/after.txt
added=$(comm -13 /root/before.txt /root/after.txt)
rm /root/before.txt /root/after.txt
if [ -n "$added" ]; then
  if apt-get -s purge $added | grep -E '^(Purg|Remv) (plasma-desktop|plasma-workspace|kwin-wayland|sddm|calamares) '; then
    echo "Build tools kept: removing them would remove something important."
  else
    apt-get purge -y $added
  fi
fi
apt clean

kwriteconfig6 --file /etc/skel/.config/kwinrc --group Plugins --key kwin4_effect_shapecornersEnabled true

update-initramfs -u -k all

sed -i 's/Nevara Linux 0\.7/Nevara Linux 0.8/' /etc/os-release
sed -i 's/^Version=.*/Version=0.8/' /etc/skel/.config/kcm-about-distrorc

for f in /boot/initrd.img-*; do
  echo "$f"
  lsinitramfs "$f" | grep -E "themes/nevara/|scripts/live" || echo "WARNING: check this file"
done
echo "Nevara 0.8 done. Now pick the /boot kernel in Cubic's Kernel tab."
)

step_nevara_panel() (
set -e
cd "$ASSETS/08"
if [ "$(id -u)" = 0 ]; then
  dir=/usr/share/plasma/desktoptheme/nevara
else
  dir="$HOME/.local/share/plasma/desktoptheme/nevara"
fi
mkdir -p "$dir"

cat > "$dir/metadata.json" <<'EOF'
{
  "KPlugin": { "Id": "nevara", "Name": "Nevara", "Version": "0.9", "License": "GPL-3.0" },
  "X-Plasma-API-Minimum-Version": "6.0"
}
EOF

pieces() {
  cat <<EOF
  <path id="$1topleft" style="$2" d="M0 8A8 8 0 0 1 8 0V8Z"/>
  <rect id="$1top" style="$2" x="8" y="0" width="32" height="8"/>
  <path id="$1topright" style="$2" d="M40 0A8 8 0 0 1 48 8H40Z"/>
  <rect id="$1left" style="$2" x="0" y="8" width="8" height="32"/>
  <rect id="$1center" style="$2" x="8" y="8" width="32" height="32"/>
  <rect id="$1right" style="$2" x="40" y="8" width="8" height="32"/>
  <path id="$1bottomleft" style="$2" d="M0 40H8V48A8 8 0 0 1 0 40Z"/>
  <rect id="$1bottom" style="$2" x="8" y="40" width="32" height="8"/>
  <path id="$1bottomright" style="$2" d="M40 40H48A8 8 0 0 1 40 48Z"/>
EOF
}
for v in widgets translucent/widgets opaque/widgets solid/widgets; do
  mkdir -p "$dir/$v"
  {
    echo '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48">'
    pieces "" "fill:#2b2b2b;fill-opacity:0.75"
    pieces "mask-" "fill:#000000"
    echo '</svg>'
  } > "$dir/$v/panel-background.svg"
done

if [ "$(id -u)" = 0 ]; then
  t=/usr/local/bin/nevara-theme
  if [ -f $t ] && ! grep -q plasma-apply-desktoptheme $t; then
    sed -i '/^touch "\$flag"/i plasma-apply-desktoptheme nevara' $t
  fi
  grep -q "plasma-apply-desktoptheme nevara" $t && echo "Panel style set as default."
else
  plasma-apply-desktoptheme nevara
  echo "Applied. To undo: plasma-apply-desktoptheme breeze-dark"
fi
)

step_nevara_buttons() (
set -e
cd "$ASSETS/08"
if [ "$(id -u)" = 0 ]; then
  dir=/usr/share/aurorae/themes/Nevara
else
  dir="$HOME/.local/share/aurorae/themes/Nevara"
fi
mkdir -p "$dir"

cat > "$dir/metadata.desktop" <<'EOF'
[Desktop Entry]
Name=Nevara
X-KDE-PluginInfo-Name=Nevara
X-KDE-PluginInfo-Version=0.9
X-KDE-PluginInfo-License=GPL-3.0
EOF

cat > "$dir/Nevararc" <<'EOF'
[General]
ActiveTextColor=255,255,255,255
InactiveTextColor=160,160,160,255
TitleAlignment=Center
TitleVerticalAlignment=Center
Shadow=false

[Layout]
BorderLeft=0
BorderRight=0
BorderBottom=0
TitleEdgeTop=4
TitleEdgeBottom=4
TitleEdgeLeft=8
TitleEdgeRight=8
TitleBorderLeft=8
TitleBorderRight=8
TitleHeight=24
ButtonWidth=24
ButtonHeight=24
ButtonSpacing=6
ExplicitButtonSpacer=10
PaddingTop=0
PaddingBottom=0
PaddingLeft=0
PaddingRight=0
EOF

{
  echo '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="96">'
  y=0
  for p in "decoration:#000000" "decoration-inactive:#161616"; do
    name=${p%:*}; c=${p#*:}
    for row in "top 0 8" "mid 8 32" "bottom 40 8"; do
      set -- $row; r=$1; ry=$(($2 + y)); h=$3
      for col in "left 0 8" "mid 8 32" "right 40 8"; do
        set -- $col
        case "$r-$1" in
          mid-mid) part=center ;;
          mid-*) part=$1 ;;
          *-mid) part=$r ;;
          *) part=$r$1 ;;
        esac
        echo "<rect id=\"$name-$part\" x=\"$2\" y=\"$ry\" width=\"$3\" height=\"$h\" fill=\"$c\"/>"
      done
    done
    y=48
  done
  echo '</svg>'
} > "$dir/decoration.svg"

button() {
  {
    echo '<svg xmlns="http://www.w3.org/2000/svg" width="168" height="24">'
    x=0
    for s in "active none 1" "hover $3 1" "pressed $4 1" "inactive none .5" \
             "hover-inactive $3 1" "pressed-inactive $4 1" "deactivated none .25"; do
      set -- "$1" "$2" "$3" "$4" $s
      echo "<g id=\"$5-center\" transform=\"translate($x,0)\">"
      echo '<rect width="24" height="24" fill="#000000" fill-opacity="0"/>'
      [ "$6" != none ] && echo "<circle cx=\"12\" cy=\"12\" r=\"11\" fill=\"$6\"/>"
      echo "<g fill=\"none\" stroke=\"#ffffff\" stroke-width=\"1.3\" stroke-linecap=\"round\" opacity=\"$7\">$2</g>"
      echo '</g>'
      x=$((x + 24))
    done
    echo '</svg>'
  } > "$dir/$1.svg"
}
button minimize '<path d="M7 12H17"/>' '#3a3a3a' '#5a5a5a'
button maximize '<rect x="7.5" y="7.5" width="9" height="9" rx="1"/>' '#3a3a3a' '#5a5a5a'
button restore '<rect x="7.5" y="9.5" width="7" height="7" rx="1"/><path d="M9.5 7.5H16.5V14.5"/>' '#3a3a3a' '#5a5a5a'
button close '<path d="M8 8L16 16M16 8L8 16"/>' '#d94a4a' '#b03a3a'

if [ "$(id -u)" = 0 ]; then
  t=/usr/local/bin/nevara-theme
  if [ -f $t ] && ! grep -q __aurorae__svg__Nevara $t; then
    sed -i '/^touch "\$flag"/i \
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae\
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__Nevara\
dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure' $t
  fi
  [ -f $t ] && sed -i 's/dbus-send --session --dest=/dbus-send --session --type=method_call --dest=/' $t
  grep -q __aurorae__svg__Nevara $t && echo "Window buttons set as default."
else
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__Nevara
  dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure
  echo "Applied. To undo: System Settings > Window Decorations > Breeze"
fi
)

step_nevara_welcome() (
set -e
cd "$ASSETS/08"
if [ "$(id -u)" = 0 ]; then
  app=/usr/bin/nevara-welcome
  trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
  sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
  apt-get update
  apt-get install -y python3-pyqt6 pkexec polkit-kde-agent-1
  apt-get clean
else
  app="$HOME/.local/bin/nevara-welcome"
  { python3 -c "import PyQt6.QtWidgets" 2>/dev/null && command -v pkexec >/dev/null; } || sudo sh -c 'apt-get update && apt-get install -y python3-pyqt6 pkexec polkit-kde-agent-1'
fi
mkdir -p "$(dirname "$app")"
cat > "$app" <<'NEVARA_PY'
#!/usr/bin/env python3
"""Nevara Welcome - first-launch setup for Nevara Linux (GPL-3.0)."""
import os
import subprocess
import sys
from pathlib import Path

CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
HIDDEN = CONFIG / "nevara-welcome-hidden"
APPS = [  # (name, Debian package, what it is)
    ("VLC", "vlc", "Play almost any video or music"),
    ("LibreOffice", "libreoffice", "Documents, spreadsheets, slides"),
    ("Thunderbird", "thunderbird", "Email"),
    ("GIMP", "gimp", "Photo editing"),
    ("Inkscape", "inkscape", "Vector drawing"),
    ("Kdenlive", "kdenlive", "Video editing"),
    ("OBS Studio", "obs-studio", "Screen recording and streaming"),
]


def run(*cmd):
    """Run a command; return True if it worked."""
    try:
        return subprocess.run(cmd, stdout=subprocess.DEVNULL, timeout=60).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False


def read(file, group, key):
    try:
        return subprocess.run(
            ["kreadconfig6", "--file", file, "--group", group, "--key", key],
            capture_output=True, text=True, timeout=20).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return ""


def write(file, group, key, value):
    return run("kwriteconfig6", "--file", file, "--group", group, "--key", key, value)


def reload_kwin():
    return run("dbus-send", "--session", "--type=method_call", "--dest=org.kde.KWin", "/KWin",
               "org.kde.KWin.reconfigure")


def data_exists(relative):
    bases = [Path.home() / ".local/share", Path("/usr/share")]
    return any((base / relative).exists() for base in bases)


def apply_theme():
    ok = run("plasma-apply-lookandfeel", "-a", "org.kde.breezedark.desktop")
    ok = run("plasma-apply-colorscheme", "NevaraDark") and ok
    if data_exists("plasma/desktoptheme/nevara"):
        ok = run("plasma-apply-desktoptheme", "nevara") and ok
    if data_exists("aurorae/themes/Nevara"):
        group = "org.kde.kdecoration2"
        write("kwinrc", group, "library", "org.kde.kwin.aurorae")
        write("kwinrc", group, "theme", "__aurorae__svg__Nevara")
        reload_kwin()
    # Changing the look resets icons, so put Papirus back
    icons = next(Path("/usr/lib").rglob("plasma-changeicons"), None)
    if icons:
        run(str(icons), "Papirus-Dark")
    return ok


def move_panel(side):
    if side not in ("left", "bottom", "top"):
        return False
    script = f"panels().forEach(function(p) {{ p.location = '{side}'; }});"
    return run("dbus-send", "--session", "--print-reply", "--dest=org.kde.plasmashell",
               "/PlasmaShell", "org.kde.PlasmaShell.evaluateScript", f"string:{script}")


APT = "apt-get -o DPkg::Lock::Timeout=120"
REFRESH = APT + " -o APT::Update::Error-Mode=any update"


def admin(script):
    """Command that runs a shell script as root, asking for the password."""
    setup = "export LC_ALL=C DEBIAN_FRONTEND=noninteractive; "
    return ["pkexec", "/bin/sh", "-c", setup + script]


def check_command():
    return admin(REFRESH + " && apt list --upgradable")


def upgrade_command():
    # "upgrade --with-new-pkgs" never removes anything
    return admin(APT + " -y -o Dpkg::Options::=--force-confold upgrade --with-new-pkgs")


def install_command(packages):
    allowed = {package for _, package, _ in APPS}
    chosen = [p for p in packages if p in allowed]
    return admin(f"{REFRESH}; {APT} -y install " + " ".join(chosen))


def count_upgrades(output):
    return sum("[upgradable from:" in line for line in output.splitlines())


def installed(package):
    try:
        result = subprocess.run(["dpkg-query", "-W", "-f=${db:Status-Status}", package],
                                capture_output=True, text=True, timeout=20)
    except (OSError, subprocess.TimeoutExpired):
        return False
    return result.stdout == "installed"


def set_hidden(hidden):
    if hidden:
        HIDDEN.parent.mkdir(parents=True, exist_ok=True)
        HIDDEN.touch()
    else:
        HIDDEN.unlink(missing_ok=True)


def main():
    if "--autostart" in sys.argv and HIDDEN.exists():
        return 0

    from PyQt6.QtCore import QProcess, Qt
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (QApplication, QCheckBox, QHBoxLayout, QLabel,
                                 QListWidget, QMessageBox, QPlainTextEdit,
                                 QPushButton, QStackedWidget, QVBoxLayout, QWidget)

    app = QApplication(sys.argv)
    app.setApplicationName("Nevara Welcome")
    app.setDesktopFileName("nevara-welcome")

    job = {"process": None, "output": ""}

    class Window(QWidget):
        def closeEvent(self, event):
            # Closing during an install could break the package system
            if job["process"] is None:
                event.accept()
            else:
                event.ignore()
                QMessageBox.information(self, "Nevara Welcome",
                                        "Please wait until the installation finishes.")

    window = Window()
    window.setWindowTitle("Nevara Welcome")
    window.setWindowIcon(QIcon.fromTheme("nevara-logo"))
    window.resize(760, 600)
    nav, pages = QListWidget(), QStackedWidget()
    nav.setFixedWidth(150)
    log = QPlainTextEdit()
    log.setReadOnly(True)
    log.setMaximumHeight(150)
    log.hide()
    status = QLabel()
    status.setWordWrap(True)
    task_buttons = []

    def page(name, title, text):
        widget = QWidget()
        box = QVBoxLayout(widget)
        box.setContentsMargins(24, 20, 24, 20)
        box.setSpacing(10)
        heading = QLabel(title)
        font = heading.font()
        font.setPointSize(18)
        heading.setFont(font)
        body = QLabel(text)
        body.setWordWrap(True)
        box.addWidget(heading)
        box.addWidget(body)
        nav.addItem(name)
        pages.addWidget(widget)
        return box

    def button(box, label, action):
        item = QPushButton(label)
        item.clicked.connect(lambda _=False: action())
        box.addWidget(item)
        return item

    def check_result(ok):
        if not ok:
            QMessageBox.warning(window, "Nevara Welcome",
                                "That didn't work completely. You can change it "
                                "in System Settings.")

    def busy(running):
        for item in task_buttons:
            item.setEnabled(not running)

    def start_job(command, message, done):
        """Run a command, show its output, then call done(success, output)."""
        process = QProcess(window)
        process.setProcessChannelMode(QProcess.ProcessChannelMode.MergedChannels)
        job["process"], job["output"] = process, ""
        log.clear()
        log.show()
        status.setText(message)
        busy(True)

        def read_output():
            text = bytes(process.readAllStandardOutput()).decode(errors="replace")
            job["output"] += text
            log.appendPlainText(text.rstrip())

        def finish(code):
            if job["process"] is None:
                return
            read_output()
            job["process"] = None
            busy(False)
            if code in (126, 127):
                status.setText("Cancelled, or the password was not accepted.")
            else:
                done(code == 0, job["output"])

        def failed(error):
            if error == QProcess.ProcessError.FailedToStart:
                job["process"] = None
                busy(False)
                status.setText("Could not start. The pkexec package is missing.")

        process.readyReadStandardOutput.connect(read_output)
        process.finished.connect(lambda code, _status: finish(code))
        process.errorOccurred.connect(failed)
        process.start(command[0], command[1:])

    box = page("Welcome", "Welcome to Nevara Linux",
               "Set up your desktop in a few clicks. You can change all of this "
               "later in System Settings.")
    box.addStretch()
    icon = QIcon.fromTheme("nevara-logo",
                           QIcon("/usr/share/icons/hicolor/scalable/apps/nevara-logo.svg"))
    logo = QLabel()
    logo.setPixmap(icon.pixmap(160, 160))
    logo.setAlignment(Qt.AlignmentFlag.AlignCenter)
    box.addWidget(logo)
    box.addStretch()
    credit = QLabel("Nevara Linux is based on Debian. It is not affiliated with "
                    "or endorsed by the Debian project.")
    credit.setWordWrap(True)
    box.addWidget(credit)

    box = page("Look", "Look and layout", "Nevara is made to be dark.")
    button(box, "Restore the Nevara Dark look", lambda: check_result(apply_theme()))
    box.addWidget(QLabel("Panel position"))
    row = QHBoxLayout()
    for side in ("left", "bottom", "top"):
        button(row, side.title(), lambda s=side: check_result(move_panel(s)))
    box.addLayout(row)
    box.addStretch()

    box = page("Updates", "Keep your system updated",
               "First check, then install. You need internet and your password.")

    def checked(ok, output):
        count = count_upgrades(output)
        if not ok:
            status.setText("Could not check for updates. See the details below.")
        elif count:
            status.setText(f"{count} updates available.")
            upgrade_button.show()
        else:
            status.setText("Your system is up to date.")

    def upgraded(ok, output):
        if ok:
            upgrade_button.hide()
            status.setText("Updates finished. Restart if the system kernel changed.")
        else:
            status.setText("The update failed. See the details below.")

    def check_updates():
        upgrade_button.hide()
        start_job(check_command(), "Checking for updates...", checked)

    task_buttons.append(button(box, "Check for updates", check_updates))
    upgrade_button = button(box, "Install updates",
                            lambda: start_job(upgrade_command(),
                                              "Installing updates...", upgraded))
    upgrade_button.hide()
    task_buttons.append(upgrade_button)
    box.addStretch()

    box = page("Apps", "Recommended apps",
               "Tick what you want. Apps you already have are greyed out.")
    checks = []
    for name, package, about in APPS:
        check = QCheckBox(f"{name}  -  {about}")
        checks.append((check, name, package))
        box.addWidget(check)

    def mark_installed():
        for check, name, package in checks:
            if installed(package):
                check.setChecked(True)
                check.setEnabled(False)

    def install():
        chosen = [(name, package) for check, name, package in checks
                  if check.isChecked() and check.isEnabled()]
        if not chosen:
            status.setText("Tick at least one app first.")
            return

        def done(ok, output):
            mark_installed()
            missing = [name for name, package in chosen if not installed(package)]
            if missing:
                status.setText("Not installed: " + ", ".join(missing)
                               + ". See the details below.")
            else:
                status.setText("Installed: " + ", ".join(n for n, _ in chosen) + ".")

        start_job(install_command([p for _, p in chosen]), "Installing apps...", done)

    task_buttons.append(button(box, "Install selected", install))
    box.addStretch()
    mark_installed()

    back, forward = QPushButton("Back"), QPushButton("Next")

    def show_page(index):
        pages.setCurrentIndex(index)
        back.setEnabled(index > 0)
        forward.setText("Finish" if index == pages.count() - 1 else "Next")

    def go_next():
        if nav.currentRow() == pages.count() - 1:
            window.close()
        else:
            nav.setCurrentRow(nav.currentRow() + 1)

    nav.currentRowChanged.connect(show_page)
    back.clicked.connect(lambda _=False: nav.setCurrentRow(nav.currentRow() - 1))
    forward.clicked.connect(lambda _=False: go_next())
    nav.setCurrentRow(0)
    show_page(0)

    middle = QHBoxLayout()
    middle.addWidget(nav)
    middle.addWidget(pages, 1)
    layout = QVBoxLayout(window)
    layout.addLayout(middle, 1)
    layout.addWidget(status)
    layout.addWidget(log)
    bottom = QHBoxLayout()
    startup = QCheckBox("Show this window at startup")
    startup.setChecked(not HIDDEN.exists())
    startup.toggled.connect(lambda on: set_hidden(not on))
    bottom.addWidget(startup)
    bottom.addStretch()
    bottom.addWidget(back)
    bottom.addWidget(forward)
    layout.addLayout(bottom)

    window.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
NEVARA_PY
chmod 755 "$app"

if [ "$(id -u)" = 0 ]; then
  cat > /usr/share/applications/nevara-welcome.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Nevara Welcome
Comment=Set up your Nevara desktop
Exec=nevara-welcome
Icon=nevara-logo
Categories=System;
DESK
  mkdir -p /etc/skel/.config/autostart
  cat > /etc/skel/.config/autostart/nevara-welcome.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Nevara Welcome
Exec=/usr/bin/nevara-welcome --autostart
Icon=nevara-logo
OnlyShowIn=KDE;
DESK
  sed -i 's/Nevara Linux 0\.8/Nevara Linux 0.9/' /etc/os-release
  sed -i 's/^Version=.*/Version=0.9/' /etc/skel/.config/kcm-about-distrorc
  echo "Nevara Welcome installed (version 0.9)."
else
  "$app"
fi
)

step_nevara_0_95_extras() (
set -e
cd "$ASSETS/09"
trap "sed -i '/run\/live\/medium/s/^#deb/deb/' /etc/apt/sources.list" EXIT
sed -i '/run\/live\/medium/s/^deb/#deb/' /etc/apt/sources.list
apt update

apt install -y flatpak plasma-discover-backend-flatpak
flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

apt install -y timeshift

apt install -y firmware-iwlwifi firmware-realtek firmware-atheros firmware-mediatek \
  firmware-brcm80211 firmware-amd-graphics firmware-misc-nonfree firmware-sof-signed \
  intel-microcode amd64-microcode

apt clean
echo "Nevara 0.95 extras installed."
flatpak remotes
)

step_nevara_icons() (
set -e
cd "$ASSETS/09"
src=/usr/share/icons/Papirus-Dark
if [ "$(id -u)" = 0 ]; then
  dir=/usr/share/icons/Papirus-Grey
else
  dir="$HOME/.local/share/icons/Papirus-Grey"
fi
[ -d "$src" ] || { echo "Papirus Dark is not installed."; exit 1; }
rm -rf "$dir"
echo "Making gray icons, this can take a few minutes..."

python3 - "$src" "$dir" <<'PY'
import os, re, sys

src, out = sys.argv[1], sys.argv[2]
# a hex color, but not a reference such as url(#abc) or href="#abc"
COLOR = re.compile(r'''(?<!url\()(?<!href=")(?<=[:"' ])#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})(?![\w-])''')


def gray(match):
    h = match.group(1)
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    y = round(0.299 * r + 0.587 * g + 0.114 * b)
    return "#%02x%02x%02x" % (y, y, y)


dirs, sections, total = [], [], 0
contexts = {"apps": "Applications", "places": "Places", "mimetypes": "MimeTypes",
            "devices": "Devices", "categories": "Categories"}
for size in (16, 22, 24, 32, 48, 64):
    for folder, context in contexts.items():
        source = os.path.join(src, f"{size}x{size}", folder)
        if not os.path.isdir(source):
            continue
        source = os.path.realpath(source)
        target = os.path.join(out, f"{size}x{size}", folder)
        os.makedirs(target, exist_ok=True)
        for name in os.listdir(source):
            path = os.path.join(source, name)
            if not name.endswith(".svg") or not os.path.exists(path):
                continue
            if os.path.islink(path) and "/" not in os.readlink(path):
                os.symlink(os.readlink(path), os.path.join(target, name))
                continue
            with open(path, encoding="utf-8", errors="surrogateescape") as f:
                data = f.read()
            with open(os.path.join(target, name), "w", encoding="utf-8",
                      errors="surrogateescape") as f:
                f.write(COLOR.sub(gray, data))
            total += 1
        entry = f"{size}x{size}/{folder}"
        kind = "Type=Scalable\nMinSize=64\nMaxSize=512" if size == 64 else "Type=Fixed"
        dirs.append(entry)
        sections.append(f"[{entry}]\nContext={context}\nSize={size}\n{kind}\n")

if not total:
    sys.exit("No icons found.")
with open(os.path.join(out, "index.theme"), "w") as f:
    f.write("[Icon Theme]\nName=Papirus-Grey\nComment=Gray version of Papirus Dark\n"
            "Inherits=Papirus-Dark,breeze-dark,hicolor\n"
            f"Directories={','.join(dirs)}\n\n" + "\n".join(sections))
print(f"{total} icons turned gray.")
PY

if [ "$(id -u)" = 0 ]; then
  chmod -R a+rX "$dir"
  command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -qf "$dir" || true
  for f in /usr/local/bin/nevara-theme /usr/bin/nevara-welcome /usr/share/plasma/look-and-feel/org.nevara.desktop/contents/defaults; do
    [ -f $f ] && sed -i 's/Papirus-Dark\([" ]\|$\)/Papirus-Grey\1/' $f
  done
  printf '[org.cinnamon.desktop.interface]\nicon-theme="Papirus-Grey"\n[org.gnome.desktop.interface]\nicon-theme="Papirus-Grey"\n' \
    > /usr/share/glib-2.0/schemas/90_nevara-icons.gschema.override
  glib-compile-schemas /usr/share/glib-2.0/schemas
  grep -q Papirus-Grey /usr/local/bin/nevara-theme && echo "Gray icons set as default."
else
  changer=$(find /usr/lib -name plasma-changeicons -type f | head -n 1)
  "$changer" breeze-dark || true
  rm -f "$HOME/.cache/icon-cache.kcache"
  "$changer" Papirus-Grey
  gsettings set org.cinnamon.desktop.interface icon-theme Papirus-Grey 2>/dev/null || true
  gsettings set org.gnome.desktop.interface icon-theme Papirus-Grey 2>/dev/null || true
  nemo -q 2>/dev/null || true
  [ -f "$HOME/.local/bin/nevara-welcome" ] && sed -i 's/Papirus-Dark"/Papirus-Grey"/' "$HOME/.local/bin/nevara-welcome"
  echo "Applied. Log out and back in if some icons still have color."
fi
)

step_nevara_screens() (
set -e
cd "$ASSETS/09"
for f in login-bg.png splash-logo.png; do
  [ -f "$f" ] || { echo "Missing file: $f"; exit 1; }
done

if [ "$(id -u)" = 0 ]; then
  sddm=/usr/share/sddm/themes/nevara
  laf=/usr/share/plasma/look-and-feel/org.nevara.desktop
else
  sddm="$HOME/.local/share/nevara-login-preview"
  laf="$HOME/.local/share/plasma/look-and-feel/org.nevara.desktop"
fi
mkdir -p "$sddm" "$laf/contents/splash/images"
icons=Papirus-Dark
for d in /usr/share/icons/Papirus-Grey "$HOME/.local/share/icons/Papirus-Grey"; do
  [ -d "$d" ] && icons=Papirus-Grey
done

cat > "$laf/metadata.json" <<'EOF'
{
  "KPackageStructure": "Plasma/LookAndFeel",
  "KPlugin": { "Id": "org.nevara.desktop", "Name": "Nevara", "Version": "0.95", "License": "GPL-3.0" },
  "X-Plasma-APIVersion": "2"
}
EOF
cat > "$laf/contents/defaults" <<EOF
[kdeglobals][KDE]
widgetStyle=Breeze

[kdeglobals][General]
ColorScheme=NevaraDark

[kdeglobals][Icons]
Theme=$icons

[plasmarc][Theme]
name=nevara

[kcminputrc][Mouse]
cursorTheme=breeze_cursors

[kwinrc][org.kde.kdecoration2]
library=org.kde.kwin.aurorae
theme=__aurorae__svg__Nevara

[ksplashrc][KSplash]
Theme=org.nevara.desktop
EOF

install -m644 splash-logo.png "$laf/contents/splash/images/logo.png"
cat > "$laf/contents/splash/Splash.qml" <<'EOF'
import QtQuick 2.15

Rectangle {
    id: root
    color: "#333333"
    property int stage

    Image {
        id: logo
        anchors.centerIn: parent
        height: Math.round(root.height * 0.19)
        width: height
        source: "images/logo.png"
        smooth: true
    }

    // Loading bar: fills as Plasma starts
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: logo.bottom
        anchors.topMargin: Math.round(root.height * 0.07)
        width: Math.round(root.width * 0.14)
        height: 4
        radius: 2
        color: "#161616"

        Rectangle {
            height: parent.height
            radius: 2
            color: "#a0a0a0"
            width: parent.width * Math.min(1, root.stage / 6)
            Behavior on width { NumberAnimation { duration: 300 } }
        }
    }
}
EOF

install -m644 login-bg.png "$sddm/background.png"
qtline=""
command -v sddm-greeter-qt6 >/dev/null && qtline="QtVersion=6"
cat > "$sddm/metadata.desktop" <<EOF
[SddmGreeterTheme]
Name=Nevara
Description=Nevara Linux login screen
Type=sddm-theme
Version=0.95
MainScript=Main.qml
Theme-Id=nevara
$qtline
EOF
cat > "$sddm/Main.qml" <<'EOF'
import QtQuick 2.15

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#161616"
    property int session: sessionModel.lastIndex

    function login() { message.text = ""; sddm.login(user.text, password.text, session) }

    Connections {
        target: sddm
        function onLoginFailed() {
            message.text = "Wrong user name or password"
            password.text = ""
            password.focusInput()
        }
    }

    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
    }

    component Field: Rectangle {
        property alias text: edit.text
        property alias echoMode: edit.echoMode
        signal accepted()
        function focusInput() { edit.forceActiveFocus() }
        property string hint
        width: 320; height: 40; radius: 8
        color: "#000000"
        border.color: edit.activeFocus ? "#a0a0a0" : "#3a3a3a"
        TextInput {
            id: edit
            anchors.fill: parent
            anchors.leftMargin: 14; anchors.rightMargin: 14
            verticalAlignment: TextInput.AlignVCenter
            color: "#ffffff"; font.pixelSize: 15; clip: true
            selectionColor: "#5a5a5a"
            activeFocusOnTab: true
            onAccepted: parent.accepted()
        }
        Text {
            anchors.fill: edit
            verticalAlignment: Text.AlignVCenter
            visible: edit.text.length === 0
            text: parent.hint; color: "#777777"; font.pixelSize: 15
        }
    }

    component Button: Rectangle {
        property alias label: caption.text
        signal clicked()
        width: caption.implicitWidth + 32; height: 36; radius: 8
        color: area.containsMouse || activeFocus ? "#5a5a5a" : "#3a3a3a"
        activeFocusOnTab: true
        Keys.onReturnPressed: clicked()
        Keys.onSpacePressed: clicked()
        Text { id: caption; anchors.centerIn: parent; color: "#ffffff"; font.pixelSize: 14 }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
    }

    // Below the logo in the background picture
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.69)
        spacing: 10

        Field {
            id: user
            hint: "User name"
            text: userModel.lastUser
            onAccepted: password.focusInput()
        }
        Field {
            id: password
            hint: "Password"
            echoMode: TextInput.Password
            onAccepted: root.login()
        }
        Button {
            label: "Log in"
            width: 320
            onClicked: root.login()
        }
        Text {
            id: message
            width: 320
            horizontalAlignment: Text.AlignHCenter
            color: "#e06c6c"; font.pixelSize: 14
        }
    }

    // Click to switch between desktop sessions
    Row {
        anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 24
        Repeater {
            model: sessionModel
            delegate: Button {
                visible: index === root.session
                label: "Session: " + model.name
                onClicked: root.session = (root.session + 1) % sessionModel.rowCount()
            }
        }
    }

    Row {
        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 24
        spacing: 10
        Button { label: "Sleep"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Button { label: "Restart"; visible: sddm.canReboot; onClicked: sddm.reboot() }
        Button { label: "Shut down"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }

    Component.onCompleted: {
        if (user.text.length > 0) password.focusInput()
        else user.focusInput()
    }
}
EOF

if [ "$(id -u)" = 0 ]; then
  chmod -R a+rX "$sddm" "$laf"
  mkdir -p /etc/sddm.conf.d /etc/skel/.config
  printf '[General]\nInputMethod=\n\n[Theme]\nCurrent=nevara\n' > /etc/sddm.conf.d/zz-nevara.conf
  [ -f /etc/sddm.conf ] && sed -i 's/^InputMethod=.*/InputMethod=/' /etc/sddm.conf
  [ -f /etc/sddm.conf ] && sed -i 's/^Current=.*/Current=nevara/' /etc/sddm.conf
  kwriteconfig6 --file /etc/skel/.config/ksplashrc --group KSplash --key Engine KSplashQML
  kwriteconfig6 --file /etc/skel/.config/ksplashrc --group KSplash --key Theme org.nevara.desktop
  for f in /usr/local/bin/nevara-theme /usr/bin/nevara-welcome; do
    [ -f $f ] && sed -i 's/org\.kde\.breezedark\.desktop/org.nevara.desktop/' $f
  done
  sed -i 's/Nevara Linux 0\.9\b/Nevara Linux 0.95/' /etc/os-release
  sed -i 's/^Version=0\.9$/Version=0.95/' /etc/skel/.config/kcm-about-distrorc
  echo "Nevara screens installed and set as default."
else
  echo "Opening the splash preview. Close it to see the login screen."
  ksplashqml org.nevara.desktop --test --window || true
  greeter=$(command -v sddm-greeter-qt6 || command -v sddm-greeter)
  "$greeter" --test-mode --theme "$sddm"
fi
)

step_nevara_installer() (
set -e
cd "$ASSETS/09"
[ "$(id -u)" = 0 ] || { echo "Run with sudo: sudo bash $0"; exit 1; }
b=/etc/calamares/branding/debian
[ -f $b/branding.desc ] || { echo "Installer branding not found."; exit 1; }
[ -f /root/show.qml.orig ] || cp $b/show.qml /root/show.qml.orig

cat > $b/show.qml <<'EOF'
import QtQuick 2.5

Rectangle {
    color: "#2b2b2b"

    function onActivate() {}
    function onLeave() {}

    Column {
        anchors.centerIn: parent
        width: parent.width - 40
        spacing: 24

        Image {
            source: "slide1.png"
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(sourceSize.width, parent.width)
            fillMode: Image.PreserveAspectFit
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: "#ffffff"
            font.pixelSize: 14
            text: "Welcome to Nevara Linux.<br/>The rest of the installation is automated and should complete in a few minutes."
        }
    }
}
EOF

if ! grep -q "Nevara progress bar" $b/stylesheet.qss 2>/dev/null; then
  cat >> $b/stylesheet.qss <<'EOF'
/* Nevara progress bar */
QProgressBar { background-color: #1e1e1e; border: 1px solid #3a3a3a; color: #ffffff; text-align: center; }
QProgressBar::chunk { background-color: #6a6a6a; }
EOF
fi
echo "Installer colors updated."
)

step_keyring() (
set -e
cd "$ASSETS/09"
apt-get install -y ./nevara-archive-keyring_1.0_all.deb
apt-get update
apt-get upgrade -y
)

step_nevara_1_0() (
set -e
cd "$ASSETS"
link=$1
[[ $link =~ ^https://(discord\.gg|discord\.com/invite)/[A-Za-z0-9-]+$ ]] || {
  echo "Give your Discord invite, like: bash $0 https://discord.gg/abc123"; exit 1; }
[ "$link" != "https://discord.gg/YOURCODE" ] || { echo "Replace YOURCODE with your own invite."; exit 1; }
b=/etc/calamares/branding/debian/branding.desc
w=/etc/calamares/modules/welcome.conf

sed -i -E "s|^([[:space:]]*supportUrl:).*|\1 \"$link\"|" $b
sed -i -E 's/^([[:space:]]*(knownIssuesUrl|releaseNotesUrl):).*/\1 ""/' $b
sed -i -E 's/^([[:space:]]*showSupportUrl:).*/\1 true/' $w
sed -i -E 's/^([[:space:]]*(showKnownIssuesUrl|showReleaseNotesUrl):).*/\1 false/' $w
sed -i -E 's/^([[:space:]]*(version|shortVersion):).*/\1 "1.0"/' $b
sed -i -E 's/^([[:space:]]*(versionedName|shortVersionedName):).*/\1 "Nevara Linux 1.0"/' $b

mkdir -p /etc/sddm.conf.d
printf '[General]\nInputMethod=\n\n[Theme]\nCurrent=nevara\n' > /etc/sddm.conf.d/zz-nevara.conf

sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Nevara Linux 1.0 (based on Debian 13)"/' /etc/os-release
sed -i 's/^Version=.*/Version=1.0/' /etc/skel/.config/kcm-about-distrorc

apt-get clean
rm -f /root/.bash_history /root/*.orig /root/*.deb /root/*.sh.save

echo "----- check -----"
grep PRETTY /etc/os-release
grep -E 'supportUrl|version|Version' $b
cat /etc/sddm.conf.d/zz-nevara.conf
echo "Nevara 1.0 ready. Delete this script, then generate."
)

echo "=== nevara-0.2"
medium_off
step_nevara_0_2
echo "=== nevara-0.3"
medium_off
step_nevara_0_3
echo "=== nevara-0.4"
medium_off
step_nevara_0_4
echo "=== nevara-0.5"
medium_off
step_nevara_0_5
echo "=== nevara-0.6"
medium_off
step_nevara_0_6
echo "=== nevara-0.6-patch"
medium_off
step_nevara_0_6_patch
echo "=== nevara-0.7"
medium_off
step_nevara_0_7
echo "=== nevara-0.7-grubfix"
medium_off
step_nevara_0_7_grubfix
echo "=== nevara-0.8"
medium_off
step_nevara_0_8
echo "=== nevara-panel"
medium_off
step_nevara_panel
echo "=== nevara-buttons"
medium_off
step_nevara_buttons
echo "=== nevara-welcome"
medium_off
step_nevara_welcome
echo "=== nevara-0.95-extras"
medium_off
step_nevara_0_95_extras
echo "=== nevara-icons"
medium_off
step_nevara_icons
echo "=== nevara-screens"
medium_off
step_nevara_screens
echo "=== nevara-installer"
medium_off
step_nevara_installer
echo "=== keyring"
medium_off
step_keyring
echo "=== nevara-1.0"
medium_off
step_nevara_1_0 "$LINK"

echo "Build finished. Now do the boot menu step, then pick the /boot kernel. thankyou for using our script."
