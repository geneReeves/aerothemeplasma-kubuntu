#!/bin/bash
# Compare upstream heads and Kubuntu's libplasma version with upstream.lock; rewrite the lock if anything moved.
# Prints CHANGED=1/0 and NEEDS_HUMAN=... to $GITHUB_OUTPUT when set.
. "$(dirname "$0")/common.sh"
L="$ROOT/upstream.lock"; CHANGED=0; NOTE=""
head_of() { git ls-remote "$1" "refs/heads/$2" | cut -f1; }
upd() { local v=$1 new=$2; [ -n "$new" ] || { echo "cannot read $v"; exit 1; }
  if [ "${!v}" != "$new" ]; then sed -i "s|^$v=.*|$v=$new|" "$L"; CHANGED=1; NOTE+="$v ${!v:0:7}->${new:0:7}; "; fi; }
upd LIBPLASMA "$(head_of https://gitgud.io/aeroshell/libplasma.git "$ATP_BRANCH")"
upd UAC_POLKIT_AGENT "$(head_of https://gitgud.io/aeroshell/uac-polkit-agent.git "$ATP_BRANCH")"
upd SMOD "$(head_of https://gitgud.io/aeroshell/smod.git "$ATP_BRANCH")"
upd AEROSHELL_WORKSPACE "$(head_of https://gitgud.io/aeroshell/aeroshell-workspace.git "$ATP_BRANCH")"
upd AEROSHELL_KWIN_COMPONENTS "$(head_of https://gitgud.io/aeroshell/aeroshell-kwin-components.git "$ATP_BRANCH")"
upd AEROSHELL_SDDM_KCM "$(head_of https://gitgud.io/aeroshell/aeroshell-sddm-kcm.git master)"
upd AEROTHEMEPLASMA "$(head_of https://gitgud.io/aeroshell/atp/aerothemeplasma.git "$ATP_BRANCH")"
# Assets: only bump the commit when the content hash is recomputed (kept manual on purpose; reported only).
for a in ICONS:aerothemeplasma-icons SOUNDS:aerothemeplasma-sounds; do v=${a%%:*}
  h=$(head_of "https://gitgud.io/aeroshell/atp/${a#*:}.git" master); [ "$h" = "${!v}" ] || NOTE+="(asset $v has new commit ${h:0:7}, not auto-bumped) "; done
KV=$(docker run --rm "$KUBUNTU_IMAGE" bash -c 'apt-get update -qq >/dev/null && apt-cache policy libplasma7' | sed -n 's/^ *Candidate: //p')
NEEDS_HUMAN=""
case "$KV" in "${KDE_LIBPLASMA_TAG#v}"-*) upd KUBUNTU_LIBPLASMA "$KV";;
  *) NEEDS_HUMAN="Kubuntu libplasma is now $KV but the lock targets ${KDE_LIBPLASMA_TAG}; a new KDE tag / ATP branch is needed.";; esac
echo "CHANGED=$CHANGED  $NOTE $NEEDS_HUMAN"
if [ -n "${GITHUB_OUTPUT:-}" ]; then { echo "changed=$CHANGED"; echo "note=$NOTE"; echo "needs_human=$NEEDS_HUMAN"; } >> "$GITHUB_OUTPUT"; fi
