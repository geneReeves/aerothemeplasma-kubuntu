#!/bin/bash
# Prepare an ubuntu:26.10 container to build every package.
. "$(dirname "$0")/common.sh"
sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/ubuntu.sources
apt-get update -q
apt-get install -y -q --no-install-recommends build-essential devscripts debhelper dpkg-dev quilt \
  git ca-certificates cmake ninja-build extra-cmake-modules pkg-kde-tools
apt-get build-dep -y -q libplasma
# Union of ATP's "Ubuntu 25.10" list (INSTALL.md) plus names found in the components' find_package calls.
WANT="libkdecorations3-dev libkf6colorscheme-dev libkf6i18n-dev libkf6iconthemes-dev libkf6kcmutils-dev
 libkirigami-dev libkf6kio-dev libkf6notifications-dev libkf6svg-dev libkf6crash-dev libkf6globalaccel-dev
 libplasmaactivities-dev libxcb-composite0-dev libxcb-randr0-dev libxcb-shm0-dev libxcb-damage0-dev libepoxy-dev
 libqt6svg6-dev kwin-dev plasma-wayland-protocols libkf6qqc2desktopstyle-dev libplasma5support-dev libkf6auth-dev
 libkf6newstuff-dev libkf6notifyconfig-dev libkf6attica-dev libkf6runner-dev libkf6dbusaddons-dev libkf6sonnet-dev
 libkf6xmlgui-dev libkf6coreaddons-dev libkf6widgetsaddons-dev libkf6guiaddons-dev qt6-base-dev qt6-base-private-dev
 qt6-5compat-dev qt6-declarative-dev qt6-declarative-private-dev qt6-wayland-dev qt6-multimedia-dev
 libplasmaactivitiesstats-dev plasma-workspace-dev libkf6statusnotifieritem-dev libkf6config-dev libkf6windowsystem-dev
 libkf6package-dev libkf6archive-dev libkf6itemmodels-dev libkf6kcmutils-dev libpolkit-qt6-1-dev libkf6parts-dev
 libkf6configwidgets-dev libkf6service-dev libkf6jobwidgets-dev libkf6solid-dev libkf6bookmarks-dev libkf6completion-dev
 libdrm-dev libwayland-dev wayland-protocols libksysguard-dev libkf6texteditor-dev libkf6itemviews-dev
 kwin-wayland qml6-module-org-kde-kirigamiaddons-sounds"
HAVE=(); MISSING=()
for p in $WANT; do if apt-cache show "$p" >/dev/null 2>&1; then HAVE+=("$p"); else MISSING+=("$p"); fi; done
echo "Build deps not in archive (skipped): ${MISSING[*]:-none}"
apt-get install -y -q --no-install-recommends "${HAVE[@]}"
