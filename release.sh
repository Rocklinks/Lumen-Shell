#!/usr/bin/env bash
# ==============================================================================
# Lumen Shell Release Script
# ==============================================================================
# Usage: ./release.sh
#
# This script:
#   1. Asks for the new version number (e.g. 1.4.0)
#   2. Cleans the repo working tree (keeps .git)
#   3. Copies the binary + source tarball from the source directory
#   4. Builds the apt Release section (dists/ + pool/) with the 3 packages
#   5. GPG-signs the Release section
#   6. Commits and pushes to GitHub
#   7. Creates a git tag + GitHub Release (marked Latest)
#
# The Arch (.pkg.tar.zst), Debian (.deb) and Fedora (.rpm) packages live
# ONLY in the Release section (pool/ + dists/). They are NOT on the main page.
# ==============================================================================
set -euo pipefail

# ---------------- Configuration ----------------
REPO_DIR="/home/rocklin/Documents/Lumen-Shell"
GPG_KEY="06E7BEAB7B4C6FFD885715D27A275EB85D99AA5B"
GPG_KEY_NAME="Lumen Repository <lumen-repo@localhost>"
REMOTE="origin"
BRANCH="main"

# ---------------- Helpers ----------------
info()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()    { printf '\033[1;32mOK\033[0m  %s\n' "$*"; }
err()   { printf '\033[1;31mERROR\033[0m %s\n' "$*" >&2; }

die() { err "$*"; exit 1; }

# ---------------- 1. Ask for version ----------------
read -rp "Enter the new Lumen version (e.g. 1.4.0): " VERSION
VERSION="${VERSION// /}"
if [[ -z "$VERSION" ]]; then
    die "Version cannot be empty."
fi
RELEASE="${VERSION}-1"
SRC_DIR="/home/rocklin/Documents/Lumen-${VERSION}"

info "Preparing Lumen $VERSION release"

# ---------------- Prerequisite checks ----------------
for cmd in git gpg gh ar zstd python3 tar cpio; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing required tool: $cmd"
done
ok "All required tools present"

if [[ ! -d "$SRC_DIR" ]]; then
    die "Source directory not found: $SRC_DIR"
fi
ok "Source directory: $SRC_DIR"

if [[ ! -f "$SRC_DIR/lumen" ]]; then
    die "lumen binary not found in $SRC_DIR"
fi
if [[ ! -f "$SRC_DIR/lumen-${VERSION}-src.tar.gz" ]]; then
    die "source tarball not found in $SRC_DIR"
fi

# Verify the binary runs
info "Verifying lumen binary ..."
"$SRC_DIR/lumen" --version >/dev/null 2>&1 || die "lumen binary does not run"
ok "lumen binary runs: $("$SRC_DIR/lumen" --version)"

# Verify the 3 packages exist
for pkg in \
    "$SRC_DIR/debian/lumen_${VERSION}-1_amd64.deb" \
    "$SRC_DIR/arch/lumen-${VERSION}-1-x86_64.pkg.tar.zst" \
    "$SRC_DIR/fedora/lumen-${VERSION}-1.x86_64.rpm"; do
    [[ -f "$pkg" ]] || die "Package not found: $pkg"
done
ok "All 3 packages present in source dir"

# ---------------- 2. Clean repo working tree ----------------
info "Cleaning repo working tree (keeps .git) ..."
cd "$REPO_DIR" || die "Cannot cd to $REPO_DIR"
git checkout -- . 2>/dev/null || true
git clean -fxd --exclude='.git' 2>/dev/null || true
rm -rf dists pool
ok "Repo cleaned"

# ---------------- 3. Copy files to main page ----------------
info "Copying binary + source to main page ..."
cp "$SRC_DIR/lumen" ./lumen
chmod +x ./lumen
cp "$SRC_DIR/lumen-${VERSION}-src.tar.gz" ./

# Refresh main-page README (packages NOT listed here)
cat > README.md <<'READMEEOF'
# Lumen $VERSION

A GNOME-style desktop shell for **XFCE (X11)** and **labwc (Wayland)**: top bar, dock, app grid, Quick Settings,
Settings, workspace overview, lock screen, notifications, screenshots and screen recording. Rust, standard library
only, **one binary** (`lumen`: shell, Bluetooth, Lumen Connect). Light on memory and battery.

## Release / packages

The **Arch (`.pkg.tar.zst`), Debian (`.deb`) and Fedora (`.rpm`) packages are not built here and are not listed on
this page. They are published only in the repository's **Release section** (`dists/stable/` + `pool/`), generated
by this same `release.sh` script.

## How to run

Download the `lumen` binary, make it executable, and move it to `~/.local/bin` (or any directory on your `PATH`).
`cargo build --release` builds it from source (std-only, no extra crates).

```bash
chmod +x lumen
mv lumen ~/.local/bin/
lumen --version
```
READMEEOF

# Substitute the version into the README
sed -i "s/\$VERSION/$VERSION/g" README.md

ok "Main page files copied (lumen + source tarball + README)"

# ---------------- 4. Build Release section (dists/ + pool/) ----------------
info "Building Release section ..."
mkdir -p pool/main/l/lumen
mkdir -p dists/stable/main/binary-amd64
mkdir -p dists/stable/main/source

# Copy the 3 packages + source into pool/
cp "$SRC_DIR/debian/lumen_${VERSION}-1_amd64.deb"   pool/main/l/lumen/
cp "$SRC_DIR/arch/lumen-${VERSION}-1-x86_64.pkg.tar.zst" pool/main/l/lumen/
cp "$SRC_DIR/fedora/lumen-${VERSION}-1.x86_64.rpm"   pool/main/l/lumen/
cp "$SRC_DIR/lumen-${VERSION}-src.tar.gz"             pool/main/l/lumen/

DEB="pool/main/l/lumen/lumen_${VERSION}-1_amd64.deb"
SRC_TAR="pool/main/l/lumen/lumen-${VERSION}-src.tar.gz"

DEB_SIZE=$(stat -c%s "$DEB")
SRC_SIZE=$(stat -c%s "$SRC_TAR")

deb_md5=$(md5sum "$DEB"   | awk '{print $1}')
deb_sha1=$(sha1sum "$DEB" | awk '{print $1}')
deb_sha256=$(sha256sum "$DEB" | awk '{print $1}')
src_md5=$(md5sum "$SRC_TAR"   | awk '{print $1}')
src_sha1=$(sha1sum "$SRC_TAR" | awk '{print $1}')
src_sha256=$(sha256sum "$SRC_TAR" | awk '{print $1}')

# ---- Packages (deb) ----
cat > dists/stable/main/binary-amd64/Packages <<PKGEOF
Package: lumen
Version: ${RELEASE}
Section: x11
Priority: optional
Architecture: amd64
Depends: libc6 (>= 2.39), libgcc-s1
Recommends: labwc | xfce4-session, networkmanager, bluez, pipewire-pulse | pulseaudio-utils
Maintainer: Rocky Bhai <rocky@localhost>
Description: Lumen ${VERSION} - lightweight GNOME-style desktop shell for XFCE and labwc
 Top bar, dock, app grid, Quick Settings, Settings, lock screen, notifications,
 Bluetooth and Lumen Connect in one static-feeling Rust binary (std only).
Installed-Size: 3092
Filename: pool/main/l/lumen/lumen_${VERSION}-1_amd64.deb
Size: ${DEB_SIZE}
MD5sum: ${deb_md5}
SHA1: ${deb_sha1}
SHA256: ${deb_sha256}
PKGEOF
gzip -c dists/stable/main/binary-amd64/Packages > dists/stable/main/binary-amd64/Packages.gz

# ---- Sources ----
cat > dists/stable/main/source/Sources <<SRCEOF
Package: lumen
Version: ${RELEASE}
Section: x11
Priority: optional
Architecture: source
Maintainer: Rocky Bhai <rocky@localhost>
Description: Lumen ${VERSION} - lightweight GNOME-style desktop shell for XFCE and labwc
 Top bar, dock, app grid, Quick Settings, Settings, lock screen, notifications,
 Bluetooth and Lumen Connect in one static-feeling Rust binary (std only).
Filename: pool/main/l/lumen/lumen-${VERSION}-src.tar.gz
Size: ${SRC_SIZE}
MD5sum: ${src_md5}
SHA1: ${src_sha1}
SHA256: ${src_sha256}
SRCEOF
gzip -c dists/stable/main/source/Sources > dists/stable/main/source/Sources.gz

# ---- Release ----
REL_DATE=$(date -u "+%a, %d %b %Y %H:%M:%S UTC")
REL_FILES=(
    "main/binary-amd64/Packages"
    "main/binary-amd64/Packages.gz"
    "main/source/Sources"
    "main/source/Sources.gz"
)

{
    echo "Origin: Lumen"
    echo "Label: Lumen"
    echo "Suite: stable"
    echo "Version: ${VERSION}"
    echo "Codename: stable"
    echo "Architectures: amd64 source"
    echo "Components: main"
    echo "Description: APT repository for the Lumen desktop shell v${VERSION} (XFCE and labwc)"
    echo "Date: ${REL_DATE}"
    echo "Acquire-By-Hash: no"
    echo "MD5Sum:"
    for rel in "${REL_FILES[@]}"; do
        p="dists/stable/${rel}"
        m=$(md5sum "$p" | awk '{print $1}')
        s=$(stat -c%s "$p")
        printf ' %s %s %s\n' "$m" "$s" "$rel"
    done
    echo "SHA1:"
    for rel in "${REL_FILES[@]}"; do
        p="dists/stable/${rel}"
        s=$(sha1sum "$p" | awk '{print $1}')
        sz=$(stat -c%s "$p")
        printf ' %s %s %s\n' "$s" "$sz" "$rel"
    done
    echo "SHA256:"
    for rel in "${REL_FILES[@]}"; do
        p="dists/stable/${rel}"
        s=$(sha256sum "$p" | awk '{print $1}')
        sz=$(stat -c%s "$p")
        printf ' %s %s %s\n' "$s" "$sz" "$rel"
    done
} > dists/stable/Release

ok "Release section files generated"

# ---------------- 5. GPG-sign Release section ----------------
info "GPG-signing Release section ..."
gpg --batch --yes --default-key "$GPG_KEY" --clearsign -o dists/stable/InRelease dists/stable/Release
gpg --batch --yes --default-key "$GPG_KEY" --detach-sign -o dists/stable/Release.gpg dists/stable/Release

# Verify signatures
gpg --verify dists/stable/InRelease >/dev/null 2>&1 || die "InRelease signature verification failed"
gpg --verify dists/stable/Release.gpg dists/stable/Release >/dev/null 2>&1 || die "Release.gpg signature verification failed"
ok "Release section signed and verified (Good signature)"

# ---------------- 6. Commit and push ----------------
info "Committing and pushing to GitHub ..."
git add -A
git -c user.name="Rocklin K S" -c user.email="Rocklin2603@gmail.com" \
    commit -m "Lumen v${VERSION} release

- Update to Lumen ${VERSION} (binary + source tarball)
- Add Arch (.pkg.tar.zst), Debian (.deb) and Fedora (.rpm) packages
  to pool/main/l/lumen/ (Release section only, not on main page)
- Regenerate signed dists/stable/ Release section (Packages, Sources,
  Release, InRelease, Release.gpg) with GPG
- Main page README covers features/how-to-run; packages listed under
  'Release section only'" || die "git commit failed"

git push "$REMOTE" "$BRANCH" || die "git push failed"
ok "Pushed to $REMOTE/$BRANCH"

# ---------------- 7. Git tag + GitHub Release ----------------
TAG="v${VERSION}"
info "Creating git tag $TAG ..."
git tag -a "$TAG" -m "Lumen Shell v${VERSION}" "$BRANCH" || die "git tag failed"
git push "$REMOTE" "$TAG" || die "git tag push failed"
ok "Tag $TAG created and pushed"

info "Creating GitHub Release (Latest) ..."
gh release create "$TAG" \
    --title "Lumen Shell v${VERSION}" \
    --latest \
    --notes "## Lumen Shell v${VERSION}

A GNOME-style desktop shell for XFCE (X11) and labwc (Wayland).

### Release assets
- **lumen** — prebuilt standalone binary
- **lumen-${VERSION}-src.tar.gz** — source tarball
- **lumen_${VERSION}-1_amd64.deb** — Debian/Ubuntu package
- **lumen-${VERSION}-1-x86_64.pkg.tar.zst** — Arch Linux package
- **lumen-${VERSION}-1.x86_64.rpm** — Fedora package

### apt repository
The dists/stable/ Release section is signed and indexes the deb + source package.

### How to run
chmod +x lumen
mv lumen ~/.local/bin/
lumen --version

Full changelog: see README.md in this repo." \
    lumen \
    "lumen-${VERSION}-src.tar.gz" \
    "pool/main/l/lumen/lumen_${VERSION}-1_amd64.deb" \
    "pool/main/l/lumen/lumen-${VERSION}-1-x86_64.pkg.tar.zst" \
    "pool/main/l/lumen/lumen-${VERSION}-1.x86_64.rpm" || die "gh release create failed"

ok "GitHub Release v${VERSION} created as Latest"

# ---------------- Done ----------------
echo
ok "============================================="
ok "Lumen v${VERSION} release complete!"
ok "============================================="
echo
info "Summary:"
echo "  - Main page: lumen binary + source tarball (README lists no packages)"
echo "  - Release section: dists/stable/ + pool/main/l/lumen/"
echo "  - Packages: deb, arch pkg.tar.zst, fedora rpm (Release section only)"
echo "  - Git tag: $TAG"
echo "  - GitHub Release: v${VERSION} (Latest)"
echo
info "Verify: https://github.com/Rocklinks/Lumen-Shell/releases"
