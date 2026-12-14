#!/usr/bin/env bash
# Lumen 1.5.9 installer / session setup.
#
#  1. Install the `lumen` binary into $HOME/.local/bin (next to this script).
#  2. Make sure the screenshot / screen-record shortcuts are configured for the
#     desktop in use, but only if they are not already there:
#       - XFCE (X11): Lumen grabs its own capture keys, so remove any
#         xfsettingsd binding on them that would block the grab.
#       - labwc (Wayland): add Lumen's marked keybind block to rc.xml if it is
#         missing (Lumen writes the very same block itself at startup).
#  3. Start Lumen (and replace the XFCE panel when running on XFCE).
#
# Safe to run more than once.
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
bindir="$HOME/.local/bin"
target="$bindir/lumen"

say() { printf '[lumen] %s\n' "$*"; }

# --- 1. install the binary ------------------------------------------------
mkdir -p "$bindir"
if [ -f "$here/lumen" ]; then
    if [ ! -f "$target" ] || ! cmp -s "$here/lumen" "$target"; then
        install -m 0755 "$here/lumen" "$target"
        say "Installed $target"
    fi
elif [ ! -x "$target" ] && ! command -v lumen >/dev/null 2>&1; then
    say "No lumen binary found: put 'lumen' next to this script." >&2
    exit 1
fi
chmod 0755 "$target" 2>/dev/null || true

# The command line stored in configs. Same form Lumen itself writes: the
# binary under "$HOME" (so no user name is stored) and a plain flag.
exe='&quot;$HOME&quot;/.local/bin/lumen'

# --- 2a. XFCE -------------------------------------------------------------
xfce_setup() {
    command -v xfconf-query >/dev/null 2>&1 || return 0
    # Lumen grabs these keys itself; drop any xfsettingsd entry on them so the
    # X11 grab cannot be refused (both GTK spellings of Ctrl are covered).
    for accel in '<Primary><Super>s' '<Control><Super>s' \
                 '<Primary><Super>r' '<Control><Super>r'; do
        xfconf-query -c xfce4-keyboard-shortcuts \
            -p "/commands/custom/$accel" -r >/dev/null 2>&1 || true
    done
    say "XFCE screenshot/record keys left to Lumen's own grabs"
}

# --- 2b. labwc ------------------------------------------------------------
labwc_setup() {
    cfgdir="${XDG_CONFIG_HOME:-$HOME/.config}/labwc"
    rc="$cfgdir/rc.xml"
    # Only act where labwc is present or already configured.
    [ -d "$cfgdir" ] || pgrep -x labwc >/dev/null 2>&1 || return 0
    [ -f "$rc" ] || printf '<?xml version="1.0"?>\n<labwc_config>\n</labwc_config>\n' > "$rc"

    # Already configured (by Lumen or a previous run): leave it untouched.
    if grep -q 'lumen-shortcuts-begin' "$rc" 2>/dev/null; then
        say "labwc screenshot/record shortcuts already configured"
        return 0
    fi

    [ -f "$rc.lumen.bak" ] || cp -p -- "$rc" "$rc.lumen.bak"

    begin='<!-- lumen-shortcuts-begin -->'
    end='<!-- lumen-shortcuts-end -->'
    block="$begin
    <keybind key=\"W-s\"><action name=\"Execute\" command=\"sh -c '$exe --shot-region'\" /></keybind>
    <keybind key=\"W-C-s\"><action name=\"Execute\" command=\"sh -c '$exe --shot-screen'\" /></keybind>
    <keybind key=\"W-r\"><action name=\"Execute\" command=\"sh -c '$exe --record-region'\" /></keybind>
    <keybind key=\"W-C-r\"><action name=\"Execute\" command=\"sh -c '$exe --record-screen'\" /></keybind>
    $end"

    if grep -q '</keyboard>' "$rc"; then
        # Insert just before the </keyboard> tag, even when it shares a line
        # with the opening tag. index/substr keep the '&quot;' in b literal.
        awk -v b="$block" '!ins { i = index($0, "</keyboard>"); if (i > 0) { $0 = substr($0, 1, i-1) b "\n" substr($0, i); ins = 1 } } { print }' "$rc" > "$rc.tmp"
    else
        awk -v b="$block" '!ins { i = index($0, "</labwc_config>"); if (i > 0) { $0 = substr($0, 1, i-1) "<keyboard>\n" b "\n</keyboard>\n" substr($0, i); ins = 1 } } { print }' "$rc" > "$rc.tmp"
    fi
    mv -- "$rc.tmp" "$rc"
    say "Added screenshot/record shortcuts to $rc (backup: $rc.lumen.bak)"
    command -v labwc >/dev/null 2>&1 && labwc --reconfigure >/dev/null 2>&1 || true
}

xfce_setup
labwc_setup

# --- 3. launch ------------------------------------------------------------
if [[ ${XDG_CURRENT_DESKTOP:-} == *XFCE* ]] || pgrep -x xfce4-panel >/dev/null 2>&1; then
    pkill -x xfce4-panel >/dev/null 2>&1 || true
fi
nohup "$target" >/dev/null 2>&1 &
disown 2>/dev/null || true
say "Started Lumen ($target)"
