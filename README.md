# Lumen 1.5.9 (fixes on 1.5.8)
- **Quick Settings has more tiles, like GNOME, KDE and COSMIC:** *Do Not Disturb*, *Airplane Mode* (kernel rfkill, `/dev/rfkill` like gnome-settings-daemon, `rfkill` as fallback; shown only where the machine has radio switches) and *Microphone* (mute; shown only when a microphone exists). *Settings > Quick Settings > Tiles* shows or hides each optional tile (also Night Light, Caffeine, Dark Style).
- **New Window Placement reaches Lumen Settings.** On XFCE the Settings / Lumen Connect window is put where the setting says (Center, or Under Pointer) and keeps that spot (USPosition). On labwc the policy list now has all four labwc policies (Center, Under Pointer, Cascade, Automatic); labwc's default, Cascade, was shown as "Center" before, so clicking "Center" wrote nothing.
- **Appearance:** new *Interface* group (Animations, Overlay Scrollbars, Middle Click Paste; XFCE through xsettings, labwc through settings.ini + gsettings) and, on xfwm4, *Window Effects* (Window Shadows, Popup Shadows; both switch the compositor on).
- **Transparent titlebar works.** *Transparent Windows* left the titlebar at 100 % (the saved 1.5.7 values had a solid frame) and never turned xfwm4's compositor on, so nothing changed. Now the frame is set below 100 %, the compositor is switched on, the slider is called *Titlebar and Border*, and a hint shows when compositing is off.
- **GPU switcher follows the Optimus GPU Switcher plasmoid** (enielrodriguez/optimus-gpu-switcher): `pkexec env DISPLAY=… XAUTHORITY=… envycontrol -s <mode> [--rtd3 2 | --force-comp | --coolbits]`; success is exit 0 or "Operation completed successfully"; exit 126 = password prompt closed, 127 = no root / no polkit agent; failures show stderr and stdout together (they showed only the first stderr line, often empty); no 5 minute kill during initramfs; switching back to the running mode needs no restart; the mode is read again after every switch; a failing `envycontrol --query` shows its message on the GPU page and the tile says *Unavailable*. The old hard stop when no polkit agent was found is gone: pkexec is tried and its answer shown.
- **Power profiles like Plasma:** over D-Bus as before, now also reading `PerformanceDegraded` (lap detected, hot) and `ActiveProfileHolds` (a program holds a profile) and showing them under the profile list and in Settings > Power; a switch is read back up to 4 times (slow daemons such as tuned-ppd).
- **Security:** a root action (GPU switch) only runs tools that are root-owned files in the system folders, never a copy in a user-writable PATH folder; DISPLAY / XAUTHORITY handed to the root helper are checked; the state cache is no longer written to a predictable file in /tmp when the session has no cache folder.
- Binary 2.81 MB (1.5.8: 2.81 MB). Tests: 256 in the shell (new: GPU result reading, switch command, power note, rfkill, tile list, opacity defaults).
- **Not tested here:** a real XFCE or labwc session, a real hybrid GPU switch, a real power-profiles-daemon with a hold, pixels of the new tiles.

# Lumen 1.5.8 (changes on 1.5.7)
- **Window Titlebars is now the one place for windows.** New first group **Window**: the window theme (was *Themes > Window Borders*; *Follow System Theme*, *GNOME Style* and your installed themes) and, on XFCE, **Transparent Windows** with its sliders (moved from Dock & Bar). Then **Window Placement** (*New Window Placement*: Center / Under Pointer, moved from Windows), **Titlebar Buttons** (*Button Placement* Left / Right, Maximize, Minimize) and **Titlebar Actions**. *Themes* keeps Applications, Icons and Cursor.
- **Windows start solid.** 1.5.7 could leave xfwm4's see-through values on. Once at start 1.5.8 makes every window solid and keeps the old values for the *Transparent Windows* switch.
- **Lumen Connect has its own folder: `~/.config/lumen-connect/`** (identity, certificates, paired phones, commands, `connect.ini`; owner only). Deleting `~/.config/lumen` no longer unpairs phones. An older `~/.config/lumen/connect` and `connect.ini` move over once at start.
- **Clock: AM / PM is the default** and the first entry of *Clock Format*. A config still on the old 24-hour default switches once; a 24-hour choice made afterwards is kept.
- **Quick Settings is its own page** after *Dock & Bar* (*Style*: **Lumen**, Modern, GNOME; *Media Controls*). The style called *Lingmo* is now **Lumen** (a stored `lingmo` reads as Lumen). The Wi-Fi, Bluetooth, power, GPU and phone pages opened from the tiles use the same look: round back button, each row on its own rounded card, round icon plates (accent when connected).
- **Dock & Bar is shorter.** Top Bar keeps its switches, then one **Widgets & Settings** row that opens the widget list. Dock keeps Show, Position, Visibility and Icon Size, then one **Widgets & Settings** row (floating, extend, trash, fullscreen, indicators, Pinned Apps).
- **Keyboard & Mouse, in this order:** Keyboard, Pointer, Touchpad, Mouse (clicks), **Screenshot & Screen Recorder** (one group, no *Save Location* rows: each row shows its folder with **Browse** on the right; needs zenity, kdialog or yad), then **Keyboard Shortcuts** last.
- **New keyboard and mouse options:** *Caps Lock Key* (Escape / Ctrl / Disabled) and *Compose Key* (setxkbmap on X11; `XKB_DEFAULT_OPTIONS` in labwc's `environment`, next login; your other xkb options stay), pointer *Acceleration* (Adaptive / Flat), *Middle Click Emulation*, touchpad *Click Method*, *Tap Buttons* and *Disable with an External Mouse*. Saved, re-applied at start, written to rc.xml `<libinput>` on labwc.
- **Settings window changes show first.** The Settings window is repainted before the bar, dock and popups, and a tweak updates its own cached value and titlebar before the system command runs.
- **Settings look like LingmoOS Settings** (checked against LingmoOS/lingmo-settings): 230 px sidebar with section headings (*Network and Connection, Hardware, Display and Appearance, System, About*), 36 px items with a round icon plate, the selected item filled with the accent colour, grey card headings, flatter cards, rows 52 / 60 px instead of 56 / 68.
- **Checked:** every folder the chooser returns must be an existing absolute path without control characters; the chooser and `setxkbmap` run without a shell (the option list is passed as `$1`); the moved Lumen Connect files keep their modes (folder 0700).
- Tests: 246 in the shell (11 new), 12 + 3 + 1 in Lumen Connect (new: own-folder move), 11 in Bluetooth. **Not tested on a real XFCE or labwc session, with a real phone, or by looking at the pixels of the new Quick Settings pages and sidebar.**
- **Do Not Disturb really holds notifications back.** It is checked when a banner is about to show, so phone, screenshot, system and app banners all wait (urgent ones, pairing questions and the shell's own toasts still show); the alert sound is skipped too. It is remembered across restarts. When another daemon owns notifications (xfce4-notifyd, dunst, swaync, mako), Lumen sets Do Not Disturb there as well.
- **GPU switcher works like the GNOME "GPU Profile Selector" extension** (read from its source, extensions.gnome.org/extension/5009): `envycontrol --query` for the mode, `pkexec envycontrol -s <mode>` to switch, the mode that was running at start is remembered and a changed one shows as **Hybrid\*** with *Restart to apply* and a **Restart Now** row; picking the mode already chosen or switching twice at once does nothing; a closed password prompt is silent. The tile shows whenever envycontrol is installed (in Integrated mode the NVIDIA chip is gone from /sys). New in *Quick Settings*: Hybrid *RTD3 Power Management*, NVIDIA *Force Composition Pipeline* and *Coolbits*, passed as `--rtd3 2`, `--force-comp`, `--coolbits`.
- **Power profiles stay where Settings put them.** After a plug or unplug the chosen profile is watched for a minute: laptop firmware often sets its own platform profile a moment later and power-profiles-daemon follows it, which looked like "it goes back to Balanced". Lumen sets the profile again (up to 8 times, 2 s apart); a switch made by hand ends the watch. Changing the *Plugged In* choice while on battery no longer changes the running profile.
- Tests since the 1.5.8 list above: 253 in the shell (DND, GPU command and restart marker, power-profile watch).
- **Not testable here:** a real GPU switch (no Optimus hardware), real firmware profile flips, real notification daemons.


# Lumen 1.5.7 (fixes on 1.5.5)
- **Screenshots keep the top bar and the dock.** Taking a screenshot or recording used to hide both panels first, so they were missing from the picture and from the frozen Super+S overlay; on XFCE hiding a panel also gave up its screen space, so windows jumped. Nothing of the shell is hidden any more; only menus, popups, the app grid and a notification banner close. Settings stays open too, so it can be captured.
- **`lumen --help` matches the commands.** It names the running version (it said 1.5.5 as a fixed text) and lists every capture command: `--shot-region` (`--screenshot`, `--shot-area`), `--shot-screen`, `--record-region` (`--record-area`; again = pause / resume), `--record-screen` (again = stop), `--record`, and `--shot [FILE]`. Commands are grouped; `--connect` is listed.
- **Quick Settings in the Lingmo OS control center look** (new default; *Settings > Dock & Bar > Quick Settings > Style* keeps Modern and GNOME): neutral cards with a soft shadow and a lit rim, a round icon plate that takes the accent colour when a tile is on, grey status line, the brightness / sound sliders each in their own card, a *Show more* row that folds everything after the first four tiles, round plates for the header buttons. Drawn by one small `Paint::card` helper; no new dependency.
- **App Notifications** no longer lists the shell's own notices (volume, screenshots, files from a phone).
- **Transparent Windows option (XFCE / xfwm4)** in *Dock & Bar > Transparency*: off keeps every window solid (it remembers your values), on shows sliders for the window frame, inactive, moving, resizing and popup opacity (20-100 %), written to xfwm4 when you let go. labwc has no window opacity of its own, so the option is not shown there.
- **Theme check:** a test now measures text, secondary text, bar text and accent buttons against their backgrounds for light and dark with all eight accent colours; all stay readable.
- **Safer file reading:** wallpapers, icons, cursors, thumbnails and the X authority file are read through one size-capped helper, so a device or endless file chosen as a picture cannot fill memory. Re-audited and bounded: PNG / JPEG size limits, D-Bus (depth, array and message sizes), Wayland message framing, X11 image reads, cursor files, caches (all have a size limit).
- **Lumen Connect has its own config file.** Phone settings (`lc.*`: on/off, per-device switches, commands) are kept in `~/.config/lumen/connect.ini` (owner only), not in `config.ini`. Existing ones move over once at start.
- **Quick Settings > Lumen Connect lists every device.** It showed only paired phones that were reachable right now, so a new or away phone left the list empty. Now: reachable paired phones with their actions, new devices with *Pair* (or *Accept pairing* / *Reject* when the phone asked, with the code), known phones that are away greyed out as *Not connected*. Opening the page announces again so phones answer at once.
- **Lumen Connect window fits its page.** 460 px wide and as tall as the page needs (it was a fixed 560 x 560 with empty space below); a longer device list scrolls.
- **Security:** `lumen --shot` without a file name wrote the whole screen to the world-readable `/tmp/shot.png`; it now writes `$XDG_RUNTIME_DIR/lumen-shot.png` with mode 0600 and never through a symlink. Lumen Connect no longer lets one panicking thread poison its locks and stop the service. The `notify-send` fallback passes `--` so a message starting with a dash is not read as an option. Re-checked: every `sh -c` line quotes its values with `shq`; links from a phone open only as http(s); private files are 0600 / 0700.
- Not tested on a real XFCE or labwc session, nor with a real phone; all unit tests pass (234 in the shell, 12 + 3 in Lumen Connect, 11 in Bluetooth).

# Lumen 1.5.5 (fixes on 1.5.4)
- **Power profiles work as set.** The profile you pick for Plugged In / On Battery / Low Battery was skipped at login: Lumen marked the state as done before the profile list had arrived. Fixed. Profiles are now read and switched over D-Bus (power-profiles-daemon and tuned-ppd) instead of starting the Python `powerprofilesctl` twice on every Quick Settings refresh, and each switch is read back: a refusal shows a toast naming the profile the daemon stayed on.
- **GPU tile does what it says.** It only appears on machines with two graphics chips (it showed on single-GPU machines whenever `prime-select` was installed). envycontrol and prime-select need an NVIDIA card; once a second GPU has been seen the tile stays even when integrated mode takes it off the PCI bus, so you can switch back. The built-in choice (no switching tool) now also reaches apps started through the GIO fallback. A mode name with an odd first character no longer crashes the page.
- **Password prompt for root actions.** pkexec needs a polkit agent; a bare labwc session often has none, so the GPU switch, the Bluetooth permission and the charge limit failed silently. Lumen starts an installed agent (polkit-gnome, xfce-polkit, mate, lxqt, lxpolkit, KDE) when none runs. The `sudo` fallback (no terminal, could never work) is gone; without pkexec or an agent a toast says what to install.
- **Settings memory.** Every redraw used to allocate a second window-sized canvas (2 to 3.5 MB) and a float buffer per rounded card. The canvas now has a view (offset and clip) and draws rounded shapes without a mask: redraw temporary memory 2 to 3.5 MB to 3 to 300 KB, redraws 3 to 5 times faster (Wi-Fi 14 to 3 ms, search 90 to 16 ms). Pixel output checked page by page against 1.5.4: identical, apart from live values (clock, uptime) and a rounding of 1 to 2 on a few pixels. The bar, dock and popups draw faster too.
- **Binary 2.97 to 2.74 MB:** relocations packed (DT_RELR, needs glibc 2.36, packages already need 2.39), one shared stable sort instead of 37 generated copies (keys computed once, not per comparison), unused fields and functions removed (no compiler warnings). Panic recovery is kept.
- New shared `Bus::call` in lumen-dbus (blocking call with timeout) replaces two private copies.
- Not tested on a real XFCE or labwc session, nor on a machine with a switchable GPU; all unit tests pass (221 in the shell, including a fake power-profiles-daemon on a private bus).

# Lumen 1.5.4 (fixes on 1.5.3)
- **Workspaces no longer switch at the screen corners (XFCE).** "Wrap Around" was wired to xfwm4 `wrap_workspaces`, which is the *edge flip*: push the pointer into a side and the workspace changes. It now uses `wrap_cycle` (switching past the last workspace goes to the first). The edge flip is turned off once on upgrade and has its own switch.
- **Hot Corners, like GNOME** (Settings > Windows > Hot Corners). Off by default. Each corner gets an action: Off, Activities Overview, Show Applications, Quick Settings, Next / Previous Workspace, Lock Screen. Fires once per visit (re-arms when the pointer leaves), not over fullscreen apps, the lock screen or the capture overlay. A 1×1 invisible catcher per used corner, nothing while idle. XFCE also gets *Switch Workspace at Screen Edge*.
- **Screenshot and recording keys:** Super+S region shot, **Super+Ctrl+S** full-screen shot, Super+R region recording, **Super+Ctrl+R** full-screen recording (press again to stop). New `lumen --record-screen`. Old Super+Shift defaults move over once (only if the new key is free).
  - **XFCE:** Lumen grabs its own capture keys itself (X11). No command line, install folder or user name is involved; any xfsettingsd entry on those keys is removed so the grab cannot be refused, and the keys are grabbed again after every change.
  - **labwc:** rc.xml gets `lumen --flag` with the system path, or `"$HOME"/…/lumen` for a home install, so the file holds no user name. Key and command are XML-escaped.
  - **IPC:** `lumen --flag` finds the running shell even when the caller has no `XDG_RUNTIME_DIR` (tries `/run/user/<uid>`, then `/tmp/lumen-<uid>`), and only uses folders you own with mode 0700.
- **Quick Settings, modern look** (DesertOS-style): sliders in one card with round icon buttons, tiles with softer corners and the icon in a disc, and a **media card** (title, artist, previous / play-pause / next) for any MPRIS player, over Lumen's own D-Bus code. New options in Settings > Dock & Bar > Quick Settings: *Style* (Modern / GNOME) and *Media Controls*.
- **Frost Glass shows in Quick Settings:** with Frost Glass on, the cards, hover and slider tracks are see-through, so the blur is actually visible (they were opaque and hid it).
- **Notifications settings:** *App Notifications* is the last group, like GNOME.
- **Lumen Connect** opens as a compact 560×560 window (it has no sidebar and short pages).
- **Security:** notification app rows capped at 50 (more would have reached other settings' ids); media player text is cleaned and cut to 120 characters, at most 16 players, no artwork URLs are opened; IPC socket ownership check; labwc key attribute escaped. Lumen Connect re-checked: commands only from paired devices and only ones you set, received file names stripped to a base name, partial files created exclusively, payload certificate pinned.
- **Smaller code:** dead `set_title` (both backends), unused fields and types removed; one flag table shared by the command line and shortcuts.
- Not tested on a real XFCE or labwc session here; all unit tests pass (218 in the shell).

# Lumen 1.5.3 (fixes on 1.5.2)
- **Wi-Fi:** saved networks in range show as soon as the Wi-Fi list opens (Quick Settings and Settings). NetworkManager forgets access points it has not heard lately; Lumen now asks for one quiet scan on open and re-reads the list 1.5 s later. No need to click *Scan*.
- **Launcher search:** the caret shows only after you click the search box or start typing. Typing is much faster: the pinned-app check was apps² string compares per keystroke (now one pass), icons on dark themes were re-scanned pixel by pixel on every repaint (now cached), and installing an app no longer throws away every rendered icon.
- **Esc always closes the launcher.** On X11 the launcher grabs the keyboard while open (the window manager could take focus back right after it opened). A key that arrives for a closed context menu goes to the launcher. Esc clears the search first, then leaves a folder, then closes, like GNOME. Same caret fix in the overview search.
- **Frost Glass covers Quick Settings, every popup, Lumen Settings and Lumen Connect.** Popups show the blurred wallpaper under a tint; the Settings and Connect windows get an opaque, Mica-style glass backdrop (works on X11 too). On XFCE the blurred copy is now made from xfdesktop's wallpaper (about 130 KB, built on a thread at 1/8 size), refreshed when Settings opens.
- **Screen recording is back in the capture overlay** (Quick Settings camera button, Super+S): a *Screenshot | Record* switch at the bottom, or press **V**. Dragging a selection is faster (the darkened screen is made once, not per mouse move).
- **Screenshot / record shortcuts work on XFCE and labwc.** xfsettingsd and labwc start commands without a shell, so the old `cd "$HOME"; lumen ...` lines did nothing. `lumen` is now written as the full path of your own install (e.g. `/home/<you>/.local/bin/lumen --shot-region`, since ~/.local/bin is often not on their PATH); other commands run through `sh -c`. Existing entries are rewritten once at start.
- **Memory:** launcher icons are released after it stays closed for a minute; symbolic icons are no longer stored twice; Quick Settings no longer copies the whole app list on each repaint.
- **Security pass:** new shell lines are quoted with `shq`, paths with quotes or spaces are never spliced into commands, the keyboard grab ends by itself when the launcher or capture overlay closes.
- Not tested on a real XFCE or labwc session here; all unit tests pass (216 in the shell).

# Lumen 1.5.1

A GNOME-style desktop shell for **XFCE (X11)** and **labwc (Wayland)**: top bar, dock, app grid, Quick Settings,
Settings, workspace overview, lock screen, notifications, screenshots and screen recording. Rust, standard library
only, **one binary** (`lumen`: shell, Bluetooth, Lumen Connect). Light on memory and battery.

Idle on labwc: about 9 MB resident (6.5 MB of it really its own), one thread, about 2 wakeups a minute. The Settings window adds about 10 MB while it is open and gives it back when closed.

## What is new in 1.5.1 (fixes on 1.5)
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
