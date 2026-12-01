# Lumen 1.4.0

A GNOME-style desktop shell for **XFCE (X11)** and **labwc (Wayland)**: top bar, dock, app grid, Quick Settings,
Settings, workspace overview, lock screen, notifications, screenshots and screen recording. Rust, standard library
only, **one binary** (`lumen`: shell, Bluetooth, Lumen Connect). Light on memory and battery.

## What is new in 1.4.0
**Fixed and changed**
- **Date & Time:** the weather feature is gone (it never worked); its code, settings and calendar line are removed.
- **Lockscreen:** the *Lock the Screen Automatically* switch is gone: *Automatic Screen Lock* (Never, 1 min ... ) is the one
  control. Style is **Lumen** or **Ring**. The second *Security > Screen Locker* group is removed; *Grace Period* moved into
  the top *Screen Lock* group.
- **Themes > Bar and Dock Theme:** no *System* entry any more: Matugen-Labwc and the themes you installed.
- **Charge-level notification** is critical: it stays until you close it.
- **Autotile** moved from the top bar into **Quick Settings**. Settings > Windows has an **Autotile** switch.
- **Search boxes:** the pointer turns into a hand over the box and the text caret shows while the box is empty.
- **App folders:** made by dropping an app on another one, which asks for the folder name.
- **Displays:** every resolution is listed, not only the recommended one.
- **About:** *Desktop* shows **Lumen Desktop 1.4.0**.
- **Battery icon** drawn like GNOME's.

**Lighter:** about 900 lines removed; the binary has no new dependency.

## Features

**Everywhere (XFCE and labwc)**
- Top bar (activities, workspace dots, clock, tray, status icons), floating dock with favourites and running apps,
  full-screen app grid with folders, Quick Settings, calendar with events, notification banners and history.
- Screenshots: **Super+S**, drag over the area. Screen recording: **Super+R**.
- Keep Awake on XFCE uses xfce4-power-manager's Presentation mode; labwc uses the screensaver service.

**labwc only**
- Lock screen, desktop icons, auto-tiling (Super+Y), frosted glass, Matugen-Labwc window themes.

## Release / packages

The **Arch (`.pkg.tar.zst`), Debian (`.deb`) and Fedora (`.rpm`) packages are not built here and are not listed on this page.**

They are generated from this binary using the recipe in [`packages.yml`](packages.yml) and published only as
**GitHub Release assets** (the "Release section"), never as main-page downloads.

See `packages.yml` for the package definitions and build commands.

## How to run

Download the `lumen` binary, make it executable, and move it to `~/.local/bin` (or any directory on your `PATH`).
`cargo build --release` builds it from source (std-only, no extra crates).

```bash
chmod +x lumen
mv lumen ~/.local/bin/
lumen --version
```

## Shell Detection

lumen detects your shell type (bash, zsh, fish) and works accordingly. Make sure the binary is executable before running.
