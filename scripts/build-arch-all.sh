#!/bin/bash
# build-arch-all.sh OUTDIR [META_VERSION] : aerothemeplasma-assets + kde-aeroplasma meta (needs component debs already in OUTDIR)
. "$(dirname "$0")/common.sh"
OUT=$(realpath -m "${1:-out}"); MV=${2:-1.0.0~beta1}; W=$(mktemp -d)
# assets
A="$W/assets"; mkdir -p "$A/DEBIAN" "$A/usr/share/aerothemeplasma-assets" "$A/usr/share/doc/aerothemeplasma-assets"
cat > "$A/usr/share/aerothemeplasma-assets/assets.lock" <<L
ICONS_URL=https://gitgud.io/aeroshell/atp/aerothemeplasma-icons.git
ICONS=$ICONS
ICONS_TREE_SHA256=$ICONS_TREE_SHA256
SOUNDS_URL=https://gitgud.io/aeroshell/atp/aerothemeplasma-sounds.git
SOUNDS=$SOUNDS
SOUNDS_TREE_SHA256=$SOUNDS_TREE_SHA256
L
cp "$ROOT/NOTICE" "$A/usr/share/doc/aerothemeplasma-assets/"
install -m755 "$ROOT/pkg-files/assets/postinst" "$ROOT/pkg-files/assets/postrm" "$A/DEBIAN/"
cat > "$A/DEBIAN/control" <<C
Package: aerothemeplasma-assets
Version: 6.6.1+git.${ICONS:0:7}.${SOUNDS:0:7}-0aero1
Architecture: all
Maintainer: $MAINT
Depends: git, ca-certificates
Section: kde
Priority: optional
Homepage: https://gitgud.io/aeroshell/atp
Description: Windows 7 icon and sound themes for AeroThemePlasma (downloaded at install)
 Fetches aerothemeplasma-icons and aerothemeplasma-sounds from gitgud.io at
 pinned commits and verifies their checksums during installation. These
 assets belong to Microsoft Corporation and are not hosted by this package.
C
dpkg-deb --root-owner-group -b "$A" "$OUT/aerothemeplasma-assets_$(sed -n 's/^Version: //p' "$A/DEBIAN/control")_all.deb"
# meta
DEPS="sddm, aerothemeplasma-assets"
for d in "$OUT"/*.deb; do
  p=$(dpkg-deb -f "$d" Package); v=$(dpkg-deb -f "$d" Version)
  case "$p" in libplasma7|libplasmaquick7|plasma-desktoptheme|aeroshell-*|uac-polkit-agent|aerothemeplasma-desktop) DEPS="$DEPS, $p (= $v)";; esac
done
M="$W/meta"; mkdir -p "$M/DEBIAN" "$M/usr/share/doc/kde-aeroplasma"
cp "$ROOT/NOTICE" "$M/usr/share/doc/kde-aeroplasma/"
install -m755 "$ROOT/pkg-files/meta/postinst" "$ROOT/pkg-files/meta/postrm" "$M/DEBIAN/"
cat > "$M/DEBIAN/control" <<C
Package: kde-aeroplasma
Version: $MV
Architecture: all
Maintainer: $MAINT
Depends: $DEPS
Section: kde
Priority: optional
Homepage: https://github.com/geneReeves/aerothemeplasma-kubuntu
Description: AeroThemePlasma (Windows 7 desktop for KDE Plasma) for Kubuntu
 Installs the full AeroThemePlasma by wackyideas and the ATP contributors
 (https://gitgud.io/aeroshell/atp/aerothemeplasma) and pins the
 AeroShell-patched libplasma. Removing this package removes the pin.
C
dpkg-deb --root-owner-group -b "$M" "$OUT/kde-aeroplasma_${MV}_all.deb"
