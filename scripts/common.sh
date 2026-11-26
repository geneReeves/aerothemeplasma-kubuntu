# Shared settings. Sourced by the other scripts.
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
. "$ROOT/upstream.lock"
export DEBFULLNAME="Gene Reeves plus the amazing Grok Bot"
export DEBEMAIL="1572098+geneReeves@users.noreply.github.com"
MAINT="$DEBFULLNAME <$DEBEMAIL>"
export DEBIAN_FRONTEND=noninteractive
SUDO=""; [ "$(id -u)" = 0 ] || SUDO=sudo
# fetch_sha URL SHA DIR : shallow checkout of one exact commit
fetch_sha() { rm -rf "$3"; git init -q "$3"; git -C "$3" fetch -q --depth 1 "$1" "$2"; git -C "$3" checkout -q FETCH_HEAD; }
