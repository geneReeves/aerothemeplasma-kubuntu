#!/bin/bash
# smoke.sh DEBDIR : install / check / uninstall+restore / reinstall in a fresh ubuntu:26.10 container (root).
. "$(dirname "$0")/common.sh"
D=$(realpath "${1:-out}"); R=$ROOT/smoke-report.txt; : > "$R"
ok() { echo "PASS: $*" | tee -a "$R"; }
apt-get update -q
apt-get install -y -q "$D"/*.deb; ok "apt install ./*.deb exit 0"
for d in "$D"/*.deb; do p=$(dpkg-deb -f "$d" Package)
  [ "$(dpkg-query -W -f='${db:Status-Abbrev}' "$p")" = "ii " ] || { echo "FAIL: $p not ii"; exit 1; }; done
ok "all $(ls "$D"/*.deb | wc -l) packages in ii state"
test -f /etc/apt/preferences.d/kde-aeroplasma-libplasma.pref; ok "libplasma pin present"
POL=$(apt-cache policy libplasma7); grep -q 'Candidate: .*+aero' <<<"$POL"; ok "pinned candidate is +aero ($(dpkg-query -W -f='${Version}' libplasma7))"
S=$(ls /usr/share/wayland-sessions/*aero* 2>/dev/null | head -1); [ -n "$S" ] || { echo "FAIL: no ATP wayland session file"; exit 1; }
E=$(sed -n 's/^Exec=//p' "$S" | cut -d' ' -f1); test -x "$E"; ok "session $S Exec $E exists"
for x in $(grep -oE '/usr/[^ ]*(plasma-dbus-run-session-if-needed|startplasma-wayland)' "$E"); do test -x "$x" || { echo "FAIL: $E calls missing $x"; exit 1; }; done
ok "startatp-wayland helper paths exist"
U=$(dpkg -L uac-polkit-agent | grep -m1 'plasma-polkit-agent.service.d/.*conf$')
for x in $(grep -oE '/usr/[^ ;"]*(uac-polkit-agent|polkit-kde-authentication-agent-1)' "$U"); do test -x "$x" || { echo "FAIL: $U references missing $x"; exit 1; }; done
ok "uac-polkit-agent ExecStart paths exist"
test -f "/usr/share/icons/Windows 7 Aero/index.theme" && test -d "/usr/share/sounds/Windows 7"; ok "assets downloaded and verified"
test -d /usr/share/plasma/shells/io.gitgud.wackyideas.desktop; ok "ATP shell package installed"
bash "$ROOT/scripts/uninstall-kde-aeroplasma.sh"
test ! -e /etc/apt/preferences.d/kde-aeroplasma-libplasma.pref; ok "pin removed on uninstall"
case "$(dpkg-query -W -f='${Version}' libplasma7)" in *+aero*) echo "FAIL: libplasma7 still patched"; exit 1;; esac
ok "stock libplasma7 restored ($(dpkg-query -W -f='${Version}' libplasma7))"
LEFT=$(dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' 'aeroshell-*' 'aerothemeplasma-*' kde-aeroplasma 2>/dev/null || true); if grep -q '^ii' <<<"$LEFT"; then echo "FAIL: ATP packages left"; exit 1; fi; ok "no ATP packages left"
test ! -e "/usr/share/icons/Windows 7 Aero/index.theme"; ok "assets removed"
apt-get install -y -q "$D"/*.deb; ok "reinstall after uninstall exit 0"
