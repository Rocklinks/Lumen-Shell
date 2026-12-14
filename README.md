# Lumen 1.5.9 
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




- `lumen` the binary (x86-64 Linux, stripped Rust, runs on glibc 2.39+: Arch/CachyOS, Fedora 40+, Debian 13, Ubuntu 24.04+)
- `README.md` this file
- `lumen-1.4.0-src.tar.gz` the source (Cargo workspace: lumen-shell, lumen-bt, lumen-connect, lumen-dbus, plus `packaging/`)
- `arch/` `lumen-1.4.0-1-x86_64.pkg.tar.zst` (ready to install) and `PKGBUILD` (builds from source)
- `debian/` `lumen_1.4.0-1_amd64.deb`
- `fedora/` `lumen-1.4.0-1.x86_64.rpm` (ready to install) and `lumen.spec` (builds from source)

## How to install
Pick one. Then start Lumen in your session: labwc, add `lumen &` to `~/.config/labwc/autostart`; XFCE, Settings >
Session and Startup > Application Autostart > add the command `lumen`.



Nothing else is needed to run it. Wi-Fi uses NetworkManager and Bluetooth uses BlueZ when present.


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



**Not tested on real hardware or full sessions:** an XFCE session, the lock screen on a real labwc session (unlock
with a real password), suspend and lock-before-sleep, MPRIS media widget with a real player, Keep Awake with a real
xfce4-power-manager, a second monitor. Recordings of very large areas (4K) encode on the CPU and may drop frames; the
playback speed stays right because the real frame rate is written into the file.
