#!/bin/bash
# Remove AeroThemePlasma for Kubuntu and put Kubuntu's stock libplasma back.
set -euo pipefail
SUDO=""; [ "$(id -u)" = 0 ] || SUDO=sudo
PKGS=$(dpkg-query -W -f='${Package}\n' 'kde-aeroplasma' 'aerothemeplasma-*' 'aeroshell-*' 'uac-polkit-agent' 2>/dev/null | sort -u || true)
[ -n "$PKGS" ] && $SUDO apt-get purge -y $PKGS
$SUDO rm -f /etc/apt/preferences.d/kde-aeroplasma-libplasma.pref
$SUDO apt-get update -q
RESTORE=()
for p in libplasma7 libplasmaquick7 plasma-desktoptheme libplasma-dev libplasma-doc; do
  cur=$(dpkg-query -W -f='${Version}' "$p" 2>/dev/null || true)
  case "$cur" in *+aero*)
    stock=$(apt-cache madison "$p" | awk '{print $3}' | grep -v '+aero' | head -1)
    [ -n "$stock" ] || { echo "No stock version of $p found in apt sources"; exit 1; }
    RESTORE+=("$p=$stock");;
  esac
done
[ ${#RESTORE[@]} -eq 0 ] || $SUDO apt-get install -y --allow-downgrades "${RESTORE[@]}"
echo "Stock libplasma restored. Log out and back in (choose the normal Plasma session)."
