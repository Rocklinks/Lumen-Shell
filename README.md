# Lumen 1.6.5 (changes on 1.6.1)
- **Scroll works like niri on XFCE.** Columns that are off screen are no longer minimized: they stay real windows, put right beside the screen edge (columns further out wait together one column away), so nothing flickers in the dock and Alt+Tab, the dock and the focus keys bring a column in without a restore. When the focus moves, the row **slides** to its new place in about 150 ms (ease-out, like niri's view movement). Only windows that move sideways slide; a new window, or a change of *Columns on screen* or Window Gap, goes straight to its place. The timer runs only while something slides (16 ms steps), then the shell goes back to its idle sleep. If an XFCE window manager ever pulls such a window back on screen, Lumen notices once (it checks the first time) and falls back to minimizing, so Scroll still works. labwc keeps the 1.6.1 behaviour (regions and minimizing): labwc can put a window only into a region from rc.xml, so a slide is not possible there.
- **New Settings page: Tiling / Scrolling** (System, right before About; Windows keeps a short Autotile / Scroll group with a link to it). *Tiling* and *Scrolling* each have **Config: Default | Custom**.
  - *Default* uses the options on the page and Lumen writes them to `~/.config/lumen/tiling/default.conf` and `~/.config/lumen/scrolling/default.conf` (to read, not to edit). Scrolling: Columns on Screen, **Center Focused Column** (Never = the row moves as little as possible, Always, On Overflow = only when the column was not fully on screen; like niri), **Animation** (Off, Fast 90 ms, Normal 150 ms, Slow 260 ms), Window Gap.
  - *Custom* reads `custom.conf` (Settings starts it as a copy of default.conf; **Edit** opens it with `xdg-open`, **Reload**, **Reset to Default**). It is read again by itself when its date changes (one stat per window event, no timer), mistakes are listed on the page with their line number. Scrolling is written like niri's `config.kdl` (a subset: `layout { gaps; center-focused-column; default-column-width { proportion } }`, `animations { off | duration-ms }`, `window-rule { match app-id= title=; open-floating; open-focused; always-on-top; open-centered; open-size W H }`). Tiling like Hyprland (`general { gaps_in = N }`, `windowrule = float, class:x` / `windowrulev2`, with `float`, `tile`, `center`, `size W H`, `pin`, `front`; class and title may be globs `*` or `^(a|b)$`). Anything else in the file is ignored and shown as "Not understood".
  - **Window rules:** default.conf makes pavucontrol, nm-connection-editor, blueman-manager, gnome-calculator, galculator and xfce4-appfinder open floating (no column, no tile), in front and on top. A rule runs when a window is first seen after Autotile / Scroll was switched on.
  - Width of a column: *Columns on Screen* (1 to 3) or, in custom.conf, any `proportion` from 0.1 to 1 (0.6 = 60 % of the screen; the row then scrolls by a part of a column). A row that fits the screen fills it. Per-window widths, switch-preset-column-width and the key bindings of niri / Hyprland are **not** in the files: Lumen keeps its own keys.
  - Applies on XFCE (X11). labwc keeps its regions: it uses the gap and the window rules, not the centering, the column width or the animation.
- **Updates (Settings > Updates, before About).** *Check for Updates* asks github.com/Rocklinks/Lumen-Shell (raw files over https, with curl, else wget; the GitHub API is not used, it allows only 60 requests an hour). It reads `VERSION` (one line, e.g. `1.6.6`) from the `main` branch; without that file it downloads `lumen` and asks it (`--version`), and the install reuses that download. *Update to X* downloads `lumen`, checks it is a program for this machine (ELF header), matches `lumen.sha256` when you publish one, and answers `--version` with the announced version; only then the running binary is renamed to `lumen.old` and the new one renamed into its place (atomic; a folder owned by root is handled with pkexec). *Restart Lumen* starts the new version, *Go Back to the Previous Version* swaps `lumen.old` back. *Check Automatically* (off by default) looks once a day. To publish: upload `lumen` and, for a 10-byte check and a checksum, `VERSION` and `lumen.sha256` (`sha256sum lumen > lumen.sha256`); both files are in this zip.
- **GPU switcher has its own backend.** On an NVIDIA Optimus laptop the Quick Settings tile and Settings > GPU no longer need envycontrol or prime-select (supergfxctl is still used on ASUS, it knows their MUX). Choosing Integrated / Hybrid / NVIDIA runs `pkexec` once; a root-owned copy of Lumen (`/usr/lib/lumen/lumen-gpu --gpu-apply ...`, installed by the same polkit call) writes the modprobe (blacklist or options), udev (remove the NVIDIA chip, RTD3 power rules), Xorg (BusID, Coolbits, composition pipeline) and display-manager files (lightdm, sddm, gdm, plus a session autostart) and rebuilds the initramfs (update-initramfs, mkinitcpio or dracut); the mode starts at the next boot (the tile shows "Restart to apply"). The state is `/etc/lumen-gpu.conf`; the helper accepts only a mode and three 0/1 flags and writes only its fixed files. RTD3, Force Composition and Coolbits now apply at once when their mode is the one set (they were only saved before).
- **Power profiles follow the settings.** The loop slept up to 30 s, so plugging in or unplugging was noticed late and the 2 s check that puts the chosen profile back never ran on time. Now the kernel's uevents wake the loop at once (no polling), the first minute after a change is checked every 2 s, and after suspend the profile of the power state is chosen again.
- **Bluetooth reconnects known devices.** Devices that were connected come back by themselves when Bluetooth turns on or Lumen starts (a first try after 1.5 s, one more after 8 s, quietly: no spinner, no error messages); a device you disconnect or forget is not reconnected. Settings > Bluetooth > *Reconnect Known Devices* turns it off.
- **Wi-Fi list:** an empty list after the radio came on is scanned again every few seconds instead of waiting for a click on Scan. **Lumen Connect:** a paired phone that is not connected is looked for by itself (sweep now, after 4 s and 12 s) when Lumen starts, when the network changes and when Quick Settings opens.
- **No more "connected" notices** from NetworkManager, Bluetooth and Lumen Connect (Settings > Notifications > *Hide Connection Notices*; pairing requests with buttons stay), and the "Connected" toast is gone.
- **Caps Lock / Num Lock indicator** like Cinnamon's: a card with the key and On / Off in the lower middle of the screen for 1.4 s. X11 hears the keyboard through XKB (no polling); labwc reads the keyboard LEDs twice a second while the indicator is on (Settings > Keyboard > *Caps Lock and Num Lock Indicator* turns it off).
- **Appearance:** the accent colors are glittering: soft glow, gloss and sparkles.
- **Dock: new *Compact* switch** (Settings > Dock & Bar > Dock, under Icon Size). Tighter space around icons, a thinner dock, smaller gaps at the ends and before the launcher; icon size is unchanged. Works on every edge, floating or extended.
- **New Window Placement is a dropdown: Center, Under Mouse, Left, Right.** *Under Pointer* is now called *Under Mouse*. On XFCE, Left and Right put a new window against that edge of the work area, vertically centered, keeping its size (xfwm4 stays on Center and Lumen moves the window the first time it is listed; windows that were open stay where they are; Autotile and Scroll place their own windows and go first; dialogs and tool windows are left alone). The Settings window follows the choice too. On labwc the dropdown has its own four policies (Center, Under Mouse, Cascade, Automatic): labwc has no Left / Right.
- **Resources (measured with the real binary under Xvfb, no window manager):** 1 thread, idle 6.3 MB RSS / 4.6 MB PSS, one wake every 20 to 30 s (clock and status poll, about 60 syscalls each). New code adds no idle cost: no timer unless a slide runs, Left / Right keeps no list and does no work while it is off, and the scroll layout reads the window list once less per change.
- **Security:** with neither XDG_CONFIG_HOME nor HOME set, the config, state and screenshot-settings paths no longer fall back to the shared /tmp: they use the user's own runtime folder (`$XDG_RUNTIME_DIR` or `/run/user/<uid>`, owner only), and only without one /tmp. New code adds no shell command, no network input and no unsafe block; positions are plain integers and a failed window-manager request cannot take the shell down.
- Tests: 301 in the shell (1.6.1: 272; new: strip layout, columns beside the screen are not minimized, far columns wait together, fallback when the window manager pulls a window in, Compact dock size and switch, placement dropdown labels, both config parsers, window rules, centering, custom.conf read / reload / reset, the page before About, updater maths and install, connection notices, GPU files, own GPU switcher choice).
- **Not tested here:** a real XFCE session (the slide and the check of an off-screen window are tested against a mock window manager; xfwm4 may differ), a real labwc session, a multi-monitor setup. On XFCE with several monitors, columns put beside the work area could show on a neighbouring monitor that sits on that side: use one column more than you need or tell me and I add a minimize fallback per output.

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

## Files in this release
- `lumen` — the binary (x86-64 Linux, stripped Rust, runs on glibc 2.39+: Arch/CachyOS, Fedora 40+, Debian 13, Ubuntu 24.04+)
- `lumen.sh` — the installer / session setup script: **this is the one to run**
- `lumen-1.5.9-src.tar.gz` — the source (Cargo workspace: lumen-shell, lumen-bt, lumen-connect, lumen-dbus, plus `packaging/`)
- `README.md` — this file

## How to install

**Just run the script.** From this folder:

    chmod +x lumen.sh
    ./lumen.sh

That's all. The script does the whole setup:

1. Installs `lumen` into `~/.local/bin/`.
2. Sets up the screenshot / screen-record shortcuts for **XFCE** and **labwc**, but only if they are not already set up.
3. Adds Lumen to autostart for **both** XFCE (`~/.config/autostart/lumen-shell.desktop`) and labwc (`~/.config/labwc/autostart`), but only if it is not already there.
4. Starts Lumen (and replaces the XFCE panel on XFCE).

It is safe to run again: anything already in place is left alone. No sudo and no package manager are needed.

Nothing else is needed to run it. Wi-Fi uses NetworkManager and Bluetooth uses BlueZ when present.

