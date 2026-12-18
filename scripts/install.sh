#!/bin/sh
# 1-line installer for os-anisette-v3-server on OPNsense (run as root).
set -eu

REPO_URL="${ANISETTE_PLUGIN_REPO_URL:-https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server}"
TMPDIR="$(mktemp -d /tmp/anisette-plugin-install.XXXXXX)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "==> Downloading opnsense-os-anisette-v3-server..."
fetch -o "$TMPDIR/src.tar.gz" "${REPO_URL}/archive/refs/heads/main.tar.gz"
tar -xzf "$TMPDIR/src.tar.gz" -C "$TMPDIR"
SRC_DIR="$(find "$TMPDIR" -maxdepth 1 -type d -name 'opnsense-os-anisette-v3-server-*' | head -n 1)"
if [ -z "$SRC_DIR" ]; then
    echo "ERROR: failed to extract source archive" >&2
    exit 1
fi

echo "==> Copying plugin files to /usr/local/..."
cp -R "$SRC_DIR/src/etc" "$SRC_DIR/src/opnsense" /usr/local/
chmod 0755 /usr/local/etc/rc.d/os-anisette \
           /usr/local/etc/rc.syshook.d/start/91-anisette \
           /usr/local/opnsense/scripts/OPNsense/Anisette/*

if [ ! -x /usr/local/sbin/anisette-v3-server ]; then
    if [ -f "$SRC_DIR/dist/anisette-v3-server-freebsd-amd64" ]; then
        echo "==> Installing bundled FreeBSD binary..."
        install -m 0755 "$SRC_DIR/dist/anisette-v3-server-freebsd-amd64" /usr/local/sbin/anisette-v3-server
    else
        echo "==> Fetching latest release binary..."
        fetch -o "$TMPDIR/anisette-v3-server.new" "${REPO_URL}/releases/latest/download/anisette-v3-server-freebsd-amd64" || {
            echo "ERROR: no anisette-v3-server binary installed. Use a release .pkg or run scripts/build-freebsd.sh." >&2
            exit 1
        }
        install -m 0755 "$TMPDIR/anisette-v3-server.new" /usr/local/sbin/anisette-v3-server
    fi
fi

if ! id -u _anisette >/dev/null 2>&1; then
    pw groupadd _anisette >/dev/null 2>&1 || true
    pw useradd _anisette -g _anisette -d /var/db/anisette-v3 -s /usr/sbin/nologin >/dev/null 2>&1 || true
fi
mkdir -p /var/db/anisette-v3 /var/run/anisette-v3
chown -R _anisette:_anisette /var/db/anisette-v3 /var/run/anisette-v3

if [ -f /usr/local/etc/rc.d/configd ]; then
    /usr/local/etc/rc.d/configd restart
fi
if [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then
    /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/Anisette
fi
if [ -x /usr/local/sbin/configctl ]; then
    /usr/local/sbin/configctl template reload OPNsense/Anisette >/dev/null 2>&1 || true
fi
if [ -f /usr/local/etc/rc.configure_plugins ]; then
    /usr/local/etc/rc.configure_plugins POST_INSTALL
fi
/usr/local/etc/rc.syshook.d/start/91-anisette >/dev/null 2>&1 || true

echo "==> os-anisette-v3-server installed! Open OPNsense GUI -> Services -> Anisette v3 Server"
