# Lumen 1.4.0

A GNOME-style desktop shell for **XFCE (X11)** and **labwc (Wayland)**: top bar, dock, app grid, Quick Settings,
Settings, workspace overview, lock screen, notifications, screenshots and screen recording. Rust, standard library
only, **one binary** (`lumen`: shell, Bluetooth, Lumen Connect). Light on memory and battery.

## What is new in 1.4.0
**Fixed and changed**
- **Date & Time:** the weather feature is gone (it never worked); its code, settings and calendar line are removed.
- **Lockscreen:** the *Lock the Screen Automatically* switch is gone: *Automatic Screen Lock* (Never, 1 min ... ) is the one
  control. Style is **Lumen** or **Ring** (the duplicate Cinnamon style, its away message and media widgets are removed).
  The second *Security > Screen Locker* group (Automatic / Lumen / System swaylock) is removed; *Grace Period* moved into
  the top *Screen Lock* group. Lumen's own lock is used whenever the compositor supports it, otherwise the system locker
  is the fallback, with no setting to get wrong.
- **Themes > Bar and Dock Theme:** no *System* entry any more: Matugen-Labwc and the themes you installed. A config that
  still said `system` starts with Matugen-Labwc.
- **Charge-level notification** is critical: it stays until you close it (also through `notify-send -u critical` when
  no notification service runs).
- **Autotile** moved from the top bar into **Quick Settings** (a tile, after the tray-style tiles). The popup, the
  *Floating window* switch, the shortcut texts (Super+Y, Super+Space) and *Window Management Settings* are gone; the
  keys still work on labwc. Settings > Windows has an **Autotile** switch (and Window Gap on XFCE).
- **Search boxes** (app grid and workspace overview): the pointer turns into a hand over the box (labwc through
  cursor-shape, XFCE through a font cursor) and the text caret shows while the box is empty.
- **App folders:** right-click on an app no longer offers *Add to <folder>* (GNOME does not). A folder is made by
  dropping an app on another one, which asks for the folder name; the drop zone in the middle of an icon is larger.
- **Displays:** every resolution is listed, not only the recommended one. Besides the modes the display reports,
  standard sizes up to its native one (1920x1080, 1600x900, 1280x720, 1024x768 ...) are offered: labwc gets a custom
  mode through wlr-output-management, XFCE a CVT reduced-blanking mode through RandR (like `xrandr --newmode`).
- **About:** *Desktop* shows **Lumen Desktop 1.4.0**. For fastfetch use `fastfetch -c /usr/share/lumen/fastfetch.jsonc`;
  for neofetch put `prin "DE" "Lumen Desktop"` in place of `info "DE" de` in `~/.config/neofetch/config.conf`.
  (`XDG_CURRENT_DESKTOP` is left alone: Lumen, portals and apps use it to find labwc or XFCE.)
- **Battery icon** is drawn like GNOME's: outline, level fill, nub, and while charging a bolt with a gap cut around it.

**Lighter:** about 900 lines removed (weather, Cinnamon lock layout and MPRIS widget, popup, folder menu, system locker
choice); the binary has no new dependency.

## Features

**Everywhere (XFCE and labwc)**
- Top bar (activities, workspace dots, clock, tray, status icons), floating dock with favourites and running apps,
  full-screen app grid with folders, Quick Settings (Wi-Fi, Bluetooth, volume, brightness, Night Light, Dark Style,
  Caffeine, Autotile, power profile, Lumen Connect), calendar with events, notification banners and history.
- Quick Settings and the status icons always use GNOME's default icon theme (Adwaita) when installed, whatever
  icon theme the desktop uses. Messages ("Volume 40%", errors) show as a banner under the bar; the clock keeps its place.
- Caffeine: tile switches it on and off; the page offers 5 minutes to 2 hours.
- Workspace overview: a row of workspace buttons shows exactly the workspaces the window manager has (XFCE's
  workspace count; on labwc the desktops of rc.xml) and switches between them. Window cards with close buttons,
  neighbours as strips, type to search every window, scroll or arrow keys to switch.
- Notifications: Chromium and Brave web apps (WhatsApp Web) show their own name and icon.
- Screenshots, no extra programs: **Super+S**, drag over the area, let go: saved to `~/Screenshots`. Enter takes the
  whole screen, Esc or right click cancels.
- Screen recording, no extra programs: **Super+R**, drag over the area, let go: recording starts. Super+R pauses,
  Super+R resumes, and while paused **S saves** (Esc resumes). Saved to the Videos folder (default `~/Videos`) as an
  AVI (Motion JPEG) that every player opens. Own JPEG encoder and AVI writer, encoded on a worker thread, only the
  chosen area is copied, the pointer is recorded. No sound. The Quick Settings buttons do the same.
- Keep Awake on XFCE uses xfce4-power-manager's Presentation mode; labwc uses the screensaver service and a logind inhibitor.

**labwc only**
- Lock screen: clock, password field, optional ring style, screenshot background with blur, pixelate, greyscale and
  vignette. Settings > Lockscreen: Automatic Screen Lock, lock when put to sleep, delay after the screen turns off,
  lock on request, grace period, style (Lumen, Ring), fade-in. `loginctl lock-session` locks with Lumen.
- Desktop icons like xfdesktop: Home, File System, Trash and the Desktop folder in a grid, double click opens,
  drag moves (the place is remembered), right click for Open / Move to Trash / Empty Trash. Only the icons take
  input, so labwc's root menu still works. Switches in Settings > Appearance.
- Auto-tiling like Hyprland (Super+Y, the Autotile tile in Quick Settings, Settings > Windows): see "What is new". labwc has no
  tiling, so Lumen writes the regions into rc.xml (marked blocks, your file is backed up as `rc.xml.lumen.bak`) and
  presses a hidden key per window on a virtual keyboard. The first time, labwc needs about a second and a half to read
  the new regions.
- Frosted glass (Settings > Appearance > Transparency): the top bar and dock show a blurred, tinted copy of Lumen's
  own wallpaper, like COSMIC's glass panels. COSMIC Dark and Light schemes are included.
- Window themes: Matugen-Labwc and the other bundled themes are written to `~/.local/share/themes` at start, so
  labwc and the Window Borders list see them as installed themes.

## Packages (Release section only)

The Arch (`.pkg.tar.zst`), Debian (`.deb`) and Fedora (`.rpm`) packages are **not** distributed from this page.
They are published only in the repository's **Release section** (`dists/stable/` + `pool/`). Add the repo to your
package manager and install `lumen` from there, or download the package files directly from `pool/main/l/lumen/`.

## How to run

Download the `lumen` binary, make it executable, and move it to `~/.local/bin` (or any directory on your `PATH`).
`cargo build --release` builds it from source (std-only, no extra crates).

## Shell Detection

lumen detects your shell type (bash, zsh, fish) and works accordingly. Make sure the binary is executable before running:

```bash
chmod +x lumen
mv lumen ~/.local/bin/
lumen --version
```
