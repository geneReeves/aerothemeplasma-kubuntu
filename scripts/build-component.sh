#!/bin/bash
# build-component.sh NAME OUTDIR : build one upstream component as a .deb (definitions in packages/components.conf)
. "$(dirname "$0")/common.sh"
NAME=$1; OUT=$(realpath -m "${2:-out}"); mkdir -p "$OUT"
IFS='|' read -r N LOCKVAR REPO BRANCH CMAKE_ARGS CONF_ENV DEPENDS DESC < <(grep "^$NAME|" "$ROOT/packages/components.conf")
[ -n "${N:-}" ] || { echo "unknown component $NAME"; exit 1; }
SHA=${!LOCKVAR}; W=$(mktemp -d); S="$W/$NAME"
fetch_sha "$REPO" "$SHA" "$S"
UPV=$(grep -oP 'set\(PROJECT_VERSION "\K[0-9.]+' "$S/CMakeLists.txt" | head -1)
CDATE=$(git -C "$S" log -1 --format=%cd --date=format:%Y%m%d)
VER="${UPV:-0}+git${CDATE}.${SHA:0:7}-0aero1~${KUBUNTU_SERIES}"
LPV=$(dpkg-query -W -f='${Version}' libplasma7)
case "$LPV" in *+aero*) ;; *) echo "patched libplasma7 not installed in builder ($LPV)"; exit 1;; esac
mkdir -p "$S/debian/source"; echo "3.0 (native)" > "$S/debian/source/format"
# Kubuntu packaging fixes: packages/patches/NAME/*.patch, applied with quilt as in build-libplasma.sh
if compgen -G "$ROOT/packages/patches/$NAME/*.patch" >/dev/null; then
  mkdir -p "$S/debian/patches"; cp "$ROOT/packages/patches/$NAME/"*.patch "$S/debian/patches/"
  (cd "$S/debian/patches" && ls *.patch > series)
  (cd "$S" && QUILT_PATCHES=debian/patches quilt push -a -q)
fi
cat > "$S/debian/control" <<C
Source: $NAME
Section: kde
Priority: optional
Maintainer: $MAINT
Build-Depends: debhelper-compat (= 13)
Standards-Version: 4.7.0
Homepage: ${REPO%.git}
Rules-Requires-Root: no

Package: $NAME
Architecture: any
Depends: \${shlibs:Depends}, \${misc:Depends}, libplasma7 (>= $LPV), $DEPENDS
Description: $DESC
 Part of AeroThemePlasma by wackyideas and the ATP contributors
 (https://gitgud.io/aeroshell/atp/aerothemeplasma), packaged for Kubuntu.
 Built from ${REPO%.git} at commit $SHA ($BRANCH).
C
printf '%s (%s) %s; urgency=medium\n\n  * Build of %s@%s (%s).\n\n -- %s  %s\n' \
  "$NAME" "$VER" "$KUBUNTU_SERIES" "${REPO%.git}" "$SHA" "$BRANCH" "$MAINT" "$(date -R)" > "$S/debian/changelog"
cat > "$S/debian/copyright" <<C
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: $NAME
Source: ${REPO%.git}

Files: *
Copyright: wackyideas and the AeroShell / AeroThemePlasma contributors
License: AGPL-3.0-or-later
 See the LICENSE / LICENSES files in the upstream source (commit $SHA).
 Full text: https://www.gnu.org/licenses/agpl-3.0.txt
C
printf '#!/usr/bin/make -f\nexport DEB_BUILD_MAINT_OPTIONS = hardening=+all\ninclude /usr/share/dpkg/architecture.mk\n%%:\n\tdh $@ --buildsystem=cmake\noverride_dh_auto_configure:\n\t%s dh_auto_configure -- -DBUILD_TESTING=OFF %s\noverride_dh_auto_test:\noverride_dh_shlibdeps:\n\tdh_shlibdeps -- --ignore-missing-info\n' \
  "$CONF_ENV" "$CMAKE_ARGS" > "$S/debian/rules"
chmod +x "$S/debian/rules"
cd "$S" && DEB_BUILD_OPTIONS="nocheck parallel=$(nproc)" dpkg-buildpackage -b -us -uc -d
cp "$W"/*.deb "$OUT/"; dpkg-deb -c "$OUT/${NAME}_"*.deb | wc -l | xargs echo "files in $NAME:"
