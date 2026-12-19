#!/bin/sh
# Installs Lumen for this user (no root): binary, icon, desktop entry, autostart for XFCE and labwc.
set -e
here=$(cd "$(dirname "$0")" && pwd)
[ -f "$here/lumen" ] || { echo "lumen binary not next to this script" >&2; exit 1; }
if [ -f "$here/lumen.sha256" ]; then (cd "$here" && sha256sum -c lumen.sha256 >/dev/null) || { echo "checksum mismatch" >&2; exit 1; }; fi
bin=$HOME/.local/bin
data=${XDG_DATA_HOME:-$HOME/.local/share}
cfg=${XDG_CONFIG_HOME:-$HOME/.config}
mkdir -p "$bin" "$data/applications" "$data/icons/hicolor/scalable/apps" "$cfg/autostart"
install -m 0755 "$here/lumen" "$bin/lumen.new" && mv -f "$bin/lumen.new" "$bin/lumen"
[ -f "$here/lumen.svg" ] && install -m 0644 "$here/lumen.svg" "$data/icons/hicolor/scalable/apps/lumen.svg"
cat > "$data/applications/lumen.desktop" <<D
[Desktop Entry]
Type=Application
Name=Lumen Shell
Exec=$bin/lumen
Icon=lumen
Categories=System;Settings;
Terminal=false
NoDisplay=true
D
cat > "$cfg/autostart/lumen-shell.desktop" <<D
[Desktop Entry]
Type=Application
Name=Lumen Shell
Exec=$bin/lumen
Icon=lumen
X-GNOME-Autostart-enabled=true
D
if [ -d "$cfg/labwc" ] || command -v labwc >/dev/null 2>&1; then
  mkdir -p "$cfg/labwc"
  grep -qs "$bin/lumen" "$cfg/labwc/autostart" || echo "$bin/lumen &" >> "$cfg/labwc/autostart"
fi
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$data/icons/hicolor" 2>/dev/null || true
echo "$("$bin/lumen" --version) installed in $bin. Log out and in, or run: $bin/lumen &"
