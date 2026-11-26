#!/bin/bash
# Kubuntu's libplasma source + debian/, plus the diff KDE v6.7.5 -> aeroshell/libplasma, rebuilt as <kubuntu-ver>+aero1.
. "$(dirname "$0")/common.sh"
OUT=$(realpath -m "${1:-out}"); mkdir -p "$OUT"; W=$(mktemp -d); cd "$W"
apt-get source -q "libplasma=$KUBUNTU_LIBPLASMA"
SRC=$(find . -maxdepth 1 -type d -name 'libplasma-*' | head -1)
KVER=$(cd "$SRC" && dpkg-parsechangelog -S Version)
[ "$KVER" = "$KUBUNTU_LIBPLASMA" ] || { echo "Kubuntu version $KVER != lock $KUBUNTU_LIBPLASMA"; exit 1; }
git clone -q --depth 1 -b "$KDE_LIBPLASMA_TAG" https://invent.kde.org/plasma/libplasma.git kde
fetch_sha https://gitgud.io/aeroshell/libplasma.git "$LIBPLASMA" aero
rc=0; diff -ruN kde/src aero/src > aeroshell-libplasma.patch || rc=$?
[ $rc -le 1 ] || exit $rc
echo "ATP libplasma patch: $(wc -l < aeroshell-libplasma.patch) lines, $(grep -c '^+++ ' aeroshell-libplasma.patch) files"
mkdir -p "$SRC/debian/patches"; cp aeroshell-libplasma.patch "$SRC/debian/patches/"
echo aeroshell-libplasma.patch >> "$SRC/debian/patches/series"
cd "$SRC"
QUILT_PATCHES=debian/patches quilt push -a -q
dch -v "${KVER}+aero1" -D "$KUBUNTU_SERIES" --force-distribution \
  "Apply AeroThemePlasma libplasma changes (gitgud.io/aeroshell/libplasma@${LIBPLASMA:0:12}) on KDE $KDE_LIBPLASMA_TAG."
export DPKG_GENSYMBOLS_CHECK_LEVEL=0 DEB_BUILD_OPTIONS="nocheck parallel=$(nproc)"
dpkg-buildpackage -b -us -uc
cp ../*.deb "$OUT/"; ls -l "$OUT"
