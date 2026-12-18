#!/bin/sh
# Build a native FreeBSD/OPNsense .pkg archive (os-anisette-v3-server-<version>.pkg).
# Run scripts/build-freebsd.sh first (dist/anisette-v3-server-freebsd-amd64),
# or run this on FreeBSD where the binary can be built in place.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEFAULT_ABI="$(pkg config ABI 2>/dev/null || echo FreeBSD:14:amd64)"
ABI="${ANISETTE_ABI:-${DEFAULT_ABI}}"
DEFAULT_VERSION="$(awk -F= '/^PLUGIN_VERSION/ {gsub(/[ \t]/, "", $2); print $2; exit}' "$REPO_ROOT/Makefile" 2>/dev/null || echo 1.0.0)"
VERSION="${ANISETTE_VERSION:-${DEFAULT_VERSION:-1.0.0}}"
STAGE="$REPO_ROOT/dist/pkg-stage"
OUT_DIR="$REPO_ROOT/dist"
BIN_SRC="$REPO_ROOT/dist/anisette-v3-server-freebsd-amd64"

if [ ! -f "$BIN_SRC" ]; then
    echo "ERROR: $BIN_SRC not found. Run scripts/build-freebsd.sh first." >&2
    exit 1
fi

rm -rf "$STAGE"
mkdir -p "$STAGE/usr/local/sbin" "$OUT_DIR"

cp -R "$REPO_ROOT/src/etc" "$REPO_ROOT/src/opnsense" "$STAGE/usr/local/"
install -m 0755 "$BIN_SRC" "$STAGE/usr/local/sbin/anisette-v3-server"

chmod 0755 "$STAGE/usr/local/etc/rc.d/os-anisette" \
           "$STAGE/usr/local/etc/rc.syshook.d/start/91-anisette" \
           "$STAGE/usr/local/opnsense/scripts/OPNsense/Anisette/"* 2>/dev/null || true

(cd "$STAGE" && find usr -type f | sed 's|^|/|' | sort) > "$STAGE/plist"

cat >"$STAGE/+MANIFEST" <<EOF
name: "os-anisette-v3-server"
version: "${VERSION}"
origin: "sysutils/os-anisette-v3-server"
categories: ["sysutils"]
licenses: ["BSD2CLAUSE"]
comment: "Anisette v3 Server for SideStore, LiveContainer and AltServer"
www: "https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server"
maintainer: "andy@starship.nexus"
prefix: "/"
abi: "${ABI}"
desc: "OPNsense plugin for running a self-hosted Anisette v3 server on the firewall. Provides config.xml settings, service controls, provisioning, logs, optional TLS, and a bundled native anisette-v3-server binary for SideStore, LiveContainer and AltServer clients."
scripts: {
  post-install: "if ! id -u _anisette >/dev/null 2>&1; then pw groupadd _anisette >/dev/null 2>&1 || true; pw useradd _anisette -g _anisette -d /var/db/anisette-v3 -s /usr/sbin/nologin >/dev/null 2>&1 || true; fi\nmkdir -p /var/db/anisette-v3 /var/run/anisette-v3\nchown -R _anisette:_anisette /var/db/anisette-v3 /var/run/anisette-v3\nif [ -f /usr/local/etc/rc.d/configd ]; then /usr/local/etc/rc.d/configd restart; fi\nif [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/Anisette; fi\nif [ -x /usr/local/sbin/configctl ]; then /usr/local/sbin/configctl template reload OPNsense/Anisette >/dev/null 2>&1 || true; fi\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_INSTALL; fi\n/usr/local/etc/rc.syshook.d/start/91-anisette >/dev/null 2>&1 || true"
  pre-deinstall: "[ -x /usr/local/etc/rc.d/os-anisette ] && /usr/local/etc/rc.d/os-anisette stop >/dev/null 2>&1 || true"
  post-deinstall: "rm -f /etc/rc.conf.d/osanisette\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_DEINSTALL; fi"
}
EOF

if command -v pkg >/dev/null 2>&1 && [ "$(uname -s)" = "FreeBSD" ]; then
    pkg create -M "$STAGE/+MANIFEST" -r "$STAGE" -p "$STAGE/plist" -o "$OUT_DIR"
    ls -lh "$OUT_DIR/os-anisette-v3-server-${VERSION}.pkg"
else
    echo "==> Staged FreeBSD package manifest & plist in $STAGE (run on FreeBSD with 'pkg create' to emit .pkg)"
fi
