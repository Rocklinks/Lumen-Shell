# Lumen 1.5.2 (fixes on 1.5.1)
- **Fixed (XFCE/X11): Settings window ignored every click.** The shell re-selected events on its own Settings window and wiped its mouse/key mask. Now skipped.

# Lumen 1.5.2

A GNOME-style desktop shell for **XFCE (X11)** and **labwc (Wayland)**: top bar, dock, app grid, Quick Settings,
Settings, workspace overview, lock screen, notifications, screenshots and screen recording. Rust, standard library
only, **one binary** (`lumen`: shell, Bluetooth, Lumen Connect). Light on memory and battery.

Idle on labwc: about 9 MB resident (6.5 MB of it really its own), one thread, about 2 wakeups a minute. The Settings window adds about 10 MB while it is open and gives it back when closed.

## What is new in 1.5.2 (fixes on 1.5)
- **XFCE shortcuts list:** xfwm4/xfce4 shortcuts are no longer listed; only Lumen's own (screenshot, screen record, launchers, your custom ones). labwc still lists its rc.xml keys.
- **Shortcut commands carry no folder:** when `lumen` is installed anywhere (PATH, /usr/bin, /usr/local/bin, ~/.local/bin) the shortcuts are `lumen --shot-region` and `lumen --record-region`. Old entries are rewritten at start. `--shot-area` / `--record-area` still work.
- **Autotile and Lumen Settings:** on X11 the Settings window is now a listed window, so Autotile tiles it (and the dock, overview and focus see it like on labwc). Tiles re-place when the work area changes (bar or dock size, edge, hide mode). **Window Gap now works on labwc too** (regions shrink by the gap). **Manual gap entry:** click the px value in the Autotile popup, type 0 to 32, Enter (Esc cancels); the − / + buttons step 1 px; Settings > Windows has a *Window Gap (px)* field.
- **Notifications:** one *Applications* group like GNOME (every sender by real name and icon, On/Off), *Do Not Disturb* first; "Other Sources" is gone.

## What is new in 1.5
- **View and Customize Shortcuts works like GNOME's.** Search box, then one group per category (Launchers, Navigation, Screenshots, System, Windows), then *Custom Shortcuts* with *Add Shortcut*. Click a row, press the keys; Esc cancels, Backspace disables, *Reset* puts a built-in one back; *Reset All…* restores every built-in. A key another shortcut already has is refused once and replaces it when pressed again. The window manager's own shortcuts (labwc `rc.xml` keybinds, XFCE xfconf) are listed and can be changed too.
- **Shortcut commands start in your home** (`/home/you`), not in the folder lumen was started from.
- **Hover pointer follows the cursor theme** on X11 (the hand is read from the installed Xcursor theme and size; labwc already used the compositor's theme).
- **GPU quick setting:** Integrated / Hybrid / Discrete. Hybrid sends only apps that ask for the discrete GPU. The tile takes the accent colour.
- **labwc themes:** XFCE's leftover settings are ignored on labwc; GTK theme, icons, font and dark mode come from `settings.ini` and gsettings; GTK4/libadwaita apps follow the theme (nwg-look style link in `~/.config/gtk-4.0`); titlebar buttons come from labwc's `rc.xml` only.
- **Notifications:** apps are listed with their real name and icon (installed apps first, other senders under *Other Sources*); no messages when an app is pinned or added to the desktop.
- Not tested on a real XFCE or labwc session here; 213 unit tests pass.

## What was new in 1.6
- **Window borders now load on labwc 0.7 (Linux Mint 22, Ubuntu 24.04).** labwc before 0.8.3 reads a theme only from `<theme>/openbox-3/`; Lumen wrote `labwc/` only, so *Matugen-Labwc* and every generated border theme (Nord, Lumen-Dark, ...) never showed. Lumen now links `openbox-3` to `labwc` for its own themes and for installed themes that have only a `labwc` folder. Restart Lumen once (or pick the theme again) and run `labwc --reconfigure`.
- **Matugen-Labwc is a window border theme only.** It is gone from *Themes > Bar and Dock Theme*, which starts with **System** again, then your installed labwc and GNOME Shell themes. A config that still had Matugen-Labwc as the bar theme starts with System.
- **Frost Glass switch is instant.** It used to change the setting without saving or repainting, so the bar and dock only changed at the next clock tick (and the setting was lost on restart).
- **Dock corners.** *Corner Radius* now rounds all four corners with Floating Dock off too (the dock on the screen edge used to round only its top corners).
- **Autotile button opens a popup** (like COSMIC's): the button's icon on a round chip, *Auto-tile* with its switch, then *Float / Tile focused window* (Super+Space), *Retile windows* and, on XFCE, the *Window gap* stepper. Super+Y still toggles it. Settings > Windows keeps its switch.
- 207 tests pass.

## What is new in 1.4.1
- **Autotile** is a button on the top bar again, right after the tray icons and before the Wi-Fi/status icons (GNOME's order). Click opens the Autotile popup (1.6). The Quick Settings tile is gone. *Settings > Dock & Bar > Top Bar Widgets* can move or hide the button. Existing configs get it once, in that place.
- **Autotile now tiles the Settings window** (other Lumen helper windows stay untiled).
- **Battery icons** are GNOME's own (Adwaita symbolic, vertical, charging and charged variants) built into the binary: the bar, Quick Settings and Settings show the same glyph whatever icon theme is set. The old hand-drawn battery is removed.
- **Launcher:** apps pinned to the dock no longer show in the app grid on XFCE either (one shared matcher, tolerant of `xfce4-terminal` / `xfce4_terminal` style ids, and of a second .desktop file for the same app).
- **"N new apps available" toast removed.** The launcher still refreshes quietly when apps are installed or removed.
- **HDMI / external displays on labwc:** output events (five or six per plug-in) are handled once, after 400 ms of quiet, instead of rebuilding the bar, dock and wallpaper for each; a display configuration the compositor cancels because the heads changed meanwhile is asked once more with the new serial; made-up resolutions are offered only on the laptop panel (eDP/LVDS/DSI), external screens list the modes they report.
- **Smaller binary:** 2.7 MB (1.4.0: 3.1 MB). The whole shell is built for size (`opt-level=z`) with unused sections dropped at link time (`.cargo/config.toml`). 204 tests pass.
- Icons: Adwaita battery glyphs, CC-BY-SA 3.0 / LGPL-3.0, GNOME Project.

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

**Security audit (1.4.0)**
- Custom display modes: only the fixed standard sizes can be asked for; RandR/wlr requests are built from those numbers,
  never from text. The new `RRCreateMode` name is `WxH` built from integers.
- Critical notifications and the charge alert pass their text as separate arguments (no shell).
- Re-checked: every `sh -c` with a value in it quotes it (`shq`); config values drop line breaks; theme names are one
  plain folder name; IPC socket 0600 in a 0700 folder; lock-screen input refused while locked; no password on a command
  line. The lock no longer depends on a setting that could turn the lock off by accident (the old master switch).
- 204 tests pass, including the fuzz tests for PNG, JPEG and SVG.


## What was new in 1.3.1
- **Auto-tiling works like Hyprland's dwindle layout.** Every workspace keeps a tree of its windows: a new window splits
  the window that has the focus (side by side when that window is wider than tall, stacked when it is taller), a closed
  window gives its space to its sibling, and nothing else moves. Up to 16 windows per workspace. **Super+Space**
  (`lumen --float`) floats the focused window, or tiles it again. A floated window stays out of the tree and is
  never snapped. Settings > Windows has an Auto-Tiling group: the switch and, on XFCE, the **Window Gap**.
  On labwc the regions are 63 tree nodes (private-use keys U+E000 and up on Lumen's own virtual keyboard, F13 to F33
  are free again). The key that lets a floated window out uses UnSnap on labwc 0.8.1 and later (the window gets
  the place it had before it was tiled); older labwc maximizes and unmaximizes it instead.
- **Workspaces: clicking a workspace only switches to it.** Windows no longer count as "on all workspaces" on labwc:
  every window sits on the workspace that was current when it appeared (corrected when it gets focus), so the overview
  no longer shows your apps on the workspace you click. A window that was already open when the shell started is not
  tiled until it has had focus once.
- **Power menu: Lock** is the last entry (Lumen's lock screen on labwc, `xflock4` on XFCE). Keep Awake still blocks
  the idle lock. **Lock Now** is gone from the Lockscreen and Power pages.
- **Floating Dock** (Settings > Appearance > Dock): on, the dock keeps a gap to the screen edge like Plasma's floating
  panel; off (the default), it sits on the edge with its inner corners round.
- **Wi-Fi popup:** a page whose content changes height ("Connecting to ..." line) is measured and the popup resized
  before drawing; the background no longer disappears.
- **Frost Glass** is an on/off switch, the first row of Settings > Themes > Bar and Dock Theme.
- **Back** in every Settings sub-page (picture picker, device pages, shortcuts) is a labelled pill, not only an arrow.
- **Security:** the capabilities file and the IPC fallback folder no longer use names in the shared /tmp that another
  user could plant.

## Files in the zip
- `lumen` the binary (x86-64 Linux, stripped Rust, runs on glibc 2.39+: Arch/CachyOS, Fedora 40+, Debian 13, Ubuntu 24.04+)
- `README.md` this file
- `lumen-1.4.0-src.tar.gz` the source (Cargo workspace: lumen-shell, lumen-bt, lumen-connect, lumen-dbus, plus `packaging/`)
- `arch/` `lumen-1.4.0-1-x86_64.pkg.tar.zst` (ready to install) and `PKGBUILD` (builds from source)
- `debian/` `lumen_1.4.0-1_amd64.deb`
- `fedora/` `lumen-1.4.0-1.x86_64.rpm` (ready to install) and `lumen.spec` (builds from source)

## How to install
Pick one. Then start Lumen in your session: labwc, add `lumen &` to `~/.config/labwc/autostart`; XFCE, Settings >
Session and Startup > Application Autostart > add the command `lumen`.

    # any distro: just the binary
    sudo install -Dm755 lumen /usr/local/bin/lumen

    # Arch / CachyOS
    sudo pacman -U arch/lumen-1.4.0-1-x86_64.pkg.tar.zst
    #   or build it: cp lumen-1.4.0-src.tar.gz arch/ && cd arch && makepkg -si

    # Debian / Ubuntu
    sudo apt install ./debian/lumen_1.4.0-1_amd64.deb

    # Fedora
    sudo dnf install ./fedora/lumen-1.4.0-1.x86_64.rpm
    #   or build it: rpmbuild -ba fedora/lumen.spec  (source tarball in ~/rpmbuild/SOURCES)

Nothing else is needed to run it. Wi-Fi uses NetworkManager and Bluetooth uses BlueZ when present.

## What changed in 1.3 (from 1.0)
**Fixed**
- **Workspace click moved apps along (labwc).** Lumen took "this window has focus" as "this window lives here" for as long
  as the old window still reported focus after a switch, so it landed on the new workspace. A window's workspace is now
  recorded only when focus arrives. Auto-tiling also no longer touches windows whose workspace is unknown.
- **Lock Now was slow.** The blur and the wallpaper decode ran before the lock was requested. Now the screenshot is
  taken, the lock is requested at once, and the background is prepared after (the blur runs on a quarter-size copy).
- **Auto-Tiling button** opens a COSMIC-style popup (Tile windows switch, Super+Y, Window Management Settings).
  Super+Y and `lumen --tile` still toggle directly.
- **Settings > Themes > Bar and Dock Theme**: installed GNOME Shell themes (`gnome-shell/gnome-shell.css`) are listed
  next to System, Matugen-Labwc and labwc themes; colours come from the panel, popup and accent rules, and the panel/dash opacity (frosted glass where Lumen can draw it), corner radius and panel height follow the theme too. New **Frost Glass**
  slider under the list (Off to 100%) frosts the bar and dock; the old Frosted Glass switch is gone.
- A theme name was lower-cased when the config was read, so "Matugen-Labwc" was lost after a restart. Fixed.
- **labwc wallpaper animation**, like awww (Settings > Appearance > Background, labwc only): Fade, Slide, Zoom, Wipe
  Left/Right/Top/Bottom, Diagonal Wipe, Wave, Grow, Outer, Random, and the time (0.1 to 2 s).

**Security audit** (bugs found and fixed)
- Theme names from the config are one plain folder name (no `/`, no `..`). GNOME Shell CSS imports stay inside the theme
  folder (no symlink out, no absolute path, no resource URL), at most 16 files of 512 KB.
- JPEG decoder: a damaged category value shifted past 32 bits (overflow). Fixed.
- Charge limit: the root step (`pkexec`) no longer gets a script built from text; level and file are passed as arguments
  and the file must be under /sys/class/power_supply.
- Phone file access (sshfs): the user name sent by the phone can no longer start with `-` (an sshfs option) or hold odd
  characters; path and password cannot hold line breaks.
- Fixed names in the shared /tmp (wallpaper preview, phone mount) fall back to a private 0700 directory.
- A name or path with a line break could add a setting to the config file when saved. Line breaks are now removed.
- Lock screen checks the password of the account that owns the process, not the `USER` variable. A missing surface
  or buffer while drawing no longer panics the shell.
- Lock: the lock is requested before anything slow runs, so the desktop is covered at once; input stays refused while locked.

## Changes in 1.0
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

**Security audit, fixed**
- rc.xml is written to a temporary file and renamed, so labwc never reads a half-written file. Values written into it are
  XML-escaped (a theme folder named with `&` or `<` could break the whole config).
- Theme names from disk are listed only when they are plain text; theme files over 256 KB are ignored.
- Text sent to a command's stdin (the lock password) is wiped from memory after the command read it.
- Checked and unchanged: IPC socket (0600 in a 0700 directory), no lock-screen bypass (IPC and Settings are refused while
  locked), password check through `unix_chkpwd` with no password on a command line.

**Size**: the binary is stripped, 3.0 MB (the build before was 12 MB because it still carried debug symbols).
Idle use is unchanged: one thread, no polling.

## Changes from the previous version (0.9 to 1.0)
**Fixed**
- Lock screen on labwc: the lock no longer waits for a screenshot of a screen that is off or going to sleep. That wait
  (up to 4 s per monitor) let a lid close or suspend finish before the screen was locked. Now the lock is requested at
  once, the wallpaper stands in for the screenshot (like swaylock without `--screenshots`), and a normal lock waits at
  most 0.8 s for the capture. Idle lock, lid/sleep lock, `loginctl lock-session`, Lock Now and Super+L share one path.
- Auto-tiling: `labwc --reconfigure` needs `LABWC_PID`, which exists only for programs labwc started itself. Started any
  other way, labwc never read the tiling keys and F13 to F33 landed in the focused window as text. Lumen now finds labwc
  itself. The snap key is also sent only after labwc reports the window as focused (no more blind 15 ms wait), so the
  right window is snapped. Windows re-tile when one closes.
- Removed the explanatory text under switches and groups across Settings (Frosted Glass line, Auto-Tiling, and the
  rest). Only status and error messages remain.

**Security audit (all functions), fixed**
- Lumen Connect: the phone sent the SFTP user name straight into `sshfs`; a name starting with `-` became an option
  (`ProxyCommand` = code execution). User, remote path and password are now validated before sshfs runs.
- PNG decoder (notification icons, wallpapers): a short or damaged header chunk crashed the shell. Fixed; invalid
  colour/bit-depth pairs are refused. New fuzz tests cover PNG, JPEG and SVG (4000 damaged files each).
- Wallpaper conversion used a fixed file name in `/tmp` when there was no runtime directory (symlink attack). It now
  uses only the private `XDG_RUNTIME_DIR`, with a per-process name, and refuses relative paths.
- Time and timezone commands are shell-quoted like every other script.
- Checked and found sound: IPC socket (0600, private runtime dir, 128-byte commands), Lumen Connect pairing (pinned
  certificates, only paired devices can run commands or send files, only commands from the list run, 4 MB packet cap,
  16 KB identity cap, 32 GB file cap, exclusive 0600 partial files), D-Bus codec (fuzzed), lock-screen password check
  (`unix_chkpwd`, password on stdin, delay after a wrong try), Wi-Fi/Bluetooth names (always quoted), image-data sizes.
- Known by design: sshfs to the phone uses `StrictHostKeyChecking=no` (the phone makes a new host key per pairing,
  as KDE Connect does) and a paired phone can run the commands you list in Lumen Connect (including Shutdown).

**Added** `lumen --help` / `-h` lists every command and works without a running desktop.

**Resources** idle on labwc: about 10 MB resident, one thread, no CPU in 20 s. Binary 3.6 MB stripped.

## Build, test, run
    cargo build --release            # target/release/lumen
    cargo test --release --workspace # 179 shell tests
    lumen                            # start the shell (autostart it in your session)

Commands for a running shell (bind them to keys): `lumen --overview`, `--toggle-grid`, `--settings`, `--lock`,
`--calendar`, `--quick`, `--shot-region` (Super+S), `--shot-screen`, `--record-region` (Super+R), `--record`,
`--tile` (Super+Y), `--float` (Super+Space), `--volume-up|down|mute`, `--brightness-up|down`, `--reload`, `--quit`.
Settings > Keyboard writes the shortcuts into labwc's rc.xml for you.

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

## What changed in this version
- Workspace overview follows the window manager's own workspace count and gained the workspace buttons.
- Lock screen has its own settings page; the lock follows the screen-off timer.
- Fixed: the lock screen settings (Background, Blur, Pixelate, Greyscale, Vignette, Style, Ring Size) shared their
  ids with the mouse page and changed pointer settings instead.
- Added: desktop icons, auto-tiling, frosted glass, Matugen-Labwc install, native Super+S / Super+R capture.
- Quick Settings icons fixed to Adwaita; toasts moved to banners; Caffeine page trimmed.
- Fixed: Chromium web-app notifications named after the browser instead of the app.
- Memory and battery: fonts memory-mapped (about 4 MB less), theme and font changes by inotify instead of polling
  every 2 seconds, no second copy of the wallpaper or the desktop-icon surface, region-only screen copies,
  spare window buffers and freed heap handed back to the system whenever the shell goes idle.
  Binary about 2.7 MB.

## Tested
203 unit tests pass. Run for real on a headless labwc 0.7.1: desktop icons, the lock-free parts of the shell, tiling
of windows through regions and the virtual keyboard (split the focused window, close, float, refocus), frosted glass bar and dock, the Super+S overlay, and a
Super+R recording (pause, S to save) that ffprobe and ffmpeg read (MJPEG, right size, frame count and duration).

**Not tested on real hardware or full sessions:** an XFCE session, the lock screen on a real labwc session (unlock
with a real password), suspend and lock-before-sleep, MPRIS media widget with a real player, Keep Awake with a real
xfce4-power-manager, a second monitor. Recordings of very large areas (4K) encode on the CPU and may drop frames; the
playback speed stays right because the real frame rate is written into the file.
