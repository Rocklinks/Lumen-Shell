# Lumen 1.1

A GNOME-style desktop shell for **XFCE (X11)** and **labwc (Wayland)**

## version 1.1


## What changed in this update
**Fixed**
- **Lock Now did nothing in Settings** (the flaw on labwc). The button on the Lockscreen and Power pages sent its action to a
  handler that ignored it; only the Quick Settings button, Super+L and `lumen --lock` worked. It now locks. Checked on a
  live labwc: lock, wrong password, right password, idle lock and the Settings button all work.
- Lockscreen page: a **Screen Lock** switch on top. On means idle, screen-off and sleep locking are armed (5 minutes if no
  time was set); off means Lumen never locks by itself. **Lock Now** is a button at the end of the page.
- Auto-Tiling moved from Settings to a **button in the top bar** (next to the status icons), like COSMIC. It also works on
  XFCE now. A new window is tiled at once: the focused window is placed first and only the window before it moves, instead
  of waiting and re-snapping every window. On XFCE windows are placed directly (no keys, no rc.xml).
- Workspace boxes: clicking one only switches to it. On labwc every window used to count as "on all workspaces", so
  all apps showed up on the workspace you clicked. Lumen now remembers each window's workspace.
- Refresh rate (and the rest of the display layout) set to 60 Hz is brought back at login. It is checked again a few
  times, because labwc or an autostart script can reset the mode after the shell starts.
- Dock: a window whose class is its app plus a suffix (VirtualBoxVM, "VirtualBox Machine") now finds the app's icon and
  joins its group. Several windows of one app share one icon with a dot per window.
- Bar and Dock theme: one **Theme** list: System, Matugen-Labwc and every labwc theme you install (`~/.themes`,
  `~/.local/share/themes`, `/usr/share/themes`, with a `labwc/themerc`). Like a GNOME Shell theme, the bar, dock and
  popups take their colours from the theme's themerc; on labwc the window borders follow. The old schemes and special
  themes are gone.

## Build, test, run
    cargo build --release            # target/release/lumen
    cargo test --release --workspace # 179 shell tests
    lumen                            # start the shell (autostart it in your session)

Commands for a running shell (bind them to keys): `lumen --overview`, `--toggle-grid`, `--settings`, `--lock`,
`--calendar`, `--quick`, `--shot-area` (Super+S), `--shot-screen`, `--record-area` (Super+R), `--record`,
`--tile` (Super+Y), `--volume-up|down|mute`, `--brightness-up|down`, `--reload`, `--quit`.
Settings > Keyboard writes the shortcuts into labwc's rc.xml for you.

## Features

**Everywhere (XFCE and labwc)**
- Top bar (activities, workspace dots, clock, tray, status icons), floating dock with favourites and running apps,
  full-screen app grid with folders, Quick Settings (Wi-Fi, Bluetooth, volume, brightness, Night Light, Dark Style,
  Caffeine, power profile, Lumen Connect), calendar with weather and events, notification banners and history.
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
- Lock screen in the Cinnamon screen locker layout: floating clock with away message, media widget (any MPRIS
  player: art, title, previous/play/next), unlock dialog that appears on a key or mouse move. Settings > Power:
  lock when put to sleep, delay before locking after the screen turns off, away message, floating widgets, media
  controls, style (Cinnamon, Lumen, Ring), grace period, fade-in, screenshot background with blur, pixelate,
  greyscale, vignette. `loginctl lock-session` locks with Lumen.
- Desktop icons like xfdesktop: Home, File System, Trash and the Desktop folder in a grid, double click opens,
  drag moves (the place is remembered), right click for Open / Move to Trash / Empty Trash. Only the icons take
  input, so labwc's root menu still works. Switches in Settings > Appearance.
- Auto-tiling like COSMIC (Settings > Appearance > Window Tiling, or Super+Y): the windows of a workspace split the
  screen as a binary tree, up to 6 per workspace. labwc has no tiling, so Lumen writes one region per layout into
  rc.xml (marked blocks, your file is backed up as `rc.xml.lumen.bak`) and presses a hidden key (F13 to F33) per
  window on a virtual keyboard. The first time, labwc needs about a second and a half to read the new regions.
- Frosted glass (Settings > Appearance > Transparency): the top bar and dock show a blurred, tinted copy of Lumen's
  own wallpaper, like COSMIC's glass panels. COSMIC Dark and Light schemes are included.
- Window themes: Matugen-Labwc and the other bundled themes are written to `~/.local/share/themes` at start, so
  labwc and the Window Borders list see them as installed themes.

## What changed in this version
- Workspace overview follows the window manager's own workspace count and gained the workspace buttons.
- Lock screen redesigned (Cinnamon layout) with its settings page; the lock now follows the screen-off timer.
- Fixed: the lock screen settings (Background, Blur, Pixelate, Greyscale, Vignette, Style, Ring Size) shared their
  ids with the mouse page and changed pointer settings instead.
- Added: desktop icons, auto-tiling, frosted glass, Matugen-Labwc install, native Super+S / Super+R capture.
- Quick Settings icons fixed to Adwaita; toasts moved to banners; Caffeine page trimmed.
- Fixed: Chromium web-app notifications named after the browser instead of the app.
- Memory and battery: fonts memory-mapped (about 4 MB less), theme and font changes by inotify instead of polling
  every 2 seconds, no second copy of the wallpaper or the desktop-icon surface, region-only screen copies,
  spare window buffers and freed heap handed back to the system whenever the shell goes idle.
  Binary about 2.7 MB.

## How to run

Download the `lumen` binary, make it executable, and move it to `~/.local/bin` (or any directory on your `PATH`). `cargo build --release` builds it from source (std-only, no extra crates).

## Shell Detection

lumen detects your shell type (bash, zsh, fish) and works accordingly. Make sure the binary is executable before running:

```bash
chmod +x lumen
mv lumen ~/.local/bin/
lumen --version
```


