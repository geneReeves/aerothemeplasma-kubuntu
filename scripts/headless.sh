#!/bin/bash
# Best-effort headless start: virtual KWin Wayland + plasmashell with the ATP shell for 45 s.
set -uo pipefail
apt-get install -y -q dbus-x11 >/dev/null 2>&1 || true
export XDG_RUNTIME_DIR=/tmp/xdg; mkdir -p -m700 $XDG_RUNTIME_DIR
dbus-run-session -- bash -c '
  cp /usr/bin/kwin_wayland /tmp/kwin_nocap  # plain copy drops file capabilities, which containers refuse
  /tmp/kwin_nocap --virtual --no-lockscreen --socket wayland-9 >/tmp/kwin.log 2>&1 & sleep 8
  WAYLAND_DISPLAY=wayland-9 QT_QPA_PLATFORM=wayland timeout 45 plasmashell -p io.gitgud.wackyideas.desktop >/tmp/shell.log 2>&1
  echo $? > /tmp/shell.rc'
rc=$(cat /tmp/shell.rc 2>/dev/null || echo none)
grep -E 'is not installed|module .* not found|Error loading' /tmp/shell.log | head -20 > /tmp/qml-errors.txt || true
echo "plasmashell exit: $rc (124 = still running at 45 s)"; echo "QML import errors: $(wc -l < /tmp/qml-errors.txt)"; cat /tmp/qml-errors.txt
[ "$rc" = 124 ] && [ ! -s /tmp/qml-errors.txt ]
