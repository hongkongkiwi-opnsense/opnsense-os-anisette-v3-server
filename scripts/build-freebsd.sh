#!/usr/bin/env sh
# Build anisette-v3-server natively for FreeBSD amd64 (OPNsense).
# Run on FreeBSD/OPNsense, or in CI via vmactions/freebsd-vm.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OUT_DIR="$REPO_ROOT/dist"
OUT_BIN="$OUT_DIR/anisette-v3-server-freebsd-amd64"
FILES_DIR="$REPO_ROOT/port/sysutils/anisette-v3-server/files"

GH_COMMIT="e270640b965b4dfb98270995aca6ce9fced47410"
PROVISION_COMMIT="7717ce1f7b3c9779fe9982005d07b6665071a239"
ANISETTE_URL="https://github.com/Dadoum/anisette-v3-server/archive/${GH_COMMIT}.tar.gz"
PROVISION_URL="https://github.com/Dadoum/Provision/archive/${PROVISION_COMMIT}.tar.gz"

if [ "$(uname -s)" != "FreeBSD" ]; then
    echo "ERROR: this build must run on FreeBSD (use scripts/build-pkg.sh with a released binary on other hosts, or run in the CI FreeBSD VM)." >&2
    exit 1
fi

for tool in ldc2 dub git patch tar; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "==> Installing build dependencies (ldc, dub, git, curl, ca_root_nss)..."
        env ASSUME_ALWAYS_YES=yes pkg install -y ldc dub git curl ca_root_nss
        break
    fi
done

fetch_url() {
    if command -v fetch >/dev/null 2>&1; then
        fetch -q -o "$2" "$1"
    else
        curl -fsSL "$1" -o "$2"
    fi
}

WORK="$(mktemp -d /tmp/anisette-build.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/home" "$OUT_DIR"

echo "==> Fetching anisette-v3-server ${GH_COMMIT}..."
fetch_url "$ANISETTE_URL" "$WORK/anisette.tar.gz"
tar -xzf "$WORK/anisette.tar.gz" -C "$WORK"
APP="$WORK/anisette-v3-server-${GH_COMMIT}"

echo "==> Fetching Provision ${PROVISION_COMMIT}..."
fetch_url "$PROVISION_URL" "$WORK/provision.tar.gz"
tar -xzf "$WORK/provision.tar.gz" -C "$WORK"
mv "$WORK/Provision-${PROVISION_COMMIT}" "$APP/provision"

echo "==> Applying FreeBSD compatibility patches..."
cp "$FILES_DIR/freebsd.d" "$APP/provision/lib/provision/compat/freebsd.d"
(
    cd "$APP/provision"
    patch -p1 < "$FILES_DIR/patch-provision-symbols.d"
    patch -p1 < "$FILES_DIR/patch-provision-androidlibrary.d"
)
cp "$FILES_DIR/dub.json" "$APP/dub.json"
cp "$FILES_DIR/dub.selections.json" "$APP/dub.selections.json"

echo "==> Building with ldc2 + dub..."
(
    cd "$APP"
    HOME="$WORK/home" dub build --compiler=ldc2 -c static --build-mode allAtOnce -b release
)

install -m 0755 "$APP/anisette-v3-server" "$OUT_BIN"
echo "==> Built $OUT_BIN"
ls -lh "$OUT_BIN"
