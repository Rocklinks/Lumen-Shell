#bin/bash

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

