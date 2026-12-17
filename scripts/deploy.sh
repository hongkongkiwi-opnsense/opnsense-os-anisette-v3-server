#!/usr/bin/env sh
# Deploy os-anisette-v3-server plugin files to an OPNsense host over SSH.
# Usage: ./scripts/deploy.sh [root@192.168.30.1]
set -eu

HOST="${1:-root@192.168.30.1}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BIN="${ANISETTE_BIN:-$REPO_ROOT/dist/anisette-v3-server-freebsd-amd64}"

CTL_DIR="$(mktemp -d /tmp/anisette-deploy.XXXXXX)"
CTL_SOCK="$CTL_DIR/ssh.sock"
SSH_OPTS="-o ControlMaster=auto -o ControlPath=$CTL_SOCK -o ControlPersist=60"
trap 'ssh -o ControlPath="$CTL_SOCK" -O exit "$HOST" >/dev/null 2>&1 || true; rm -rf "$CTL_DIR"' EXIT

echo "==> Syncing OPNsense plugin files to $HOST:/usr/local/ ..."
COPYFILE_DISABLE=1 tar --no-xattrs --no-mac-metadata --uid 0 --gid 0 --uname root --gname wheel -C "$REPO_ROOT/src" -cf - etc opnsense | \
    ssh $SSH_OPTS "$HOST" "tar --no-same-owner --no-same-permissions -C /usr/local -xf -"

if [ -f "$BIN" ]; then
    echo "==> Installing executable scripts & anisette-v3-server binary..."
    scp -o ControlPath="$CTL_SOCK" "$BIN" "$HOST:/usr/local/sbin/anisette-v3-server.new"
else
    echo "==> WARN: $BIN not found; keeping existing /usr/local/sbin/anisette-v3-server on $HOST (build it with scripts/build-freebsd.sh or install the release .pkg)."
fi

ssh $SSH_OPTS "$HOST" /bin/sh <<'EOF'
chmod 0755 \
    /usr/local/etc/rc.d/os-anisette \
    /usr/local/etc/rc.syshook.d/start/91-anisette \
    /usr/local/opnsense/scripts/OPNsense/Anisette/*
if [ -f /usr/local/sbin/anisette-v3-server.new ]; then
    chmod 0755 /usr/local/sbin/anisette-v3-server.new
    mv -f /usr/local/sbin/anisette-v3-server.new /usr/local/sbin/anisette-v3-server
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
EOF

echo "==> Done! Open OPNsense GUI -> Services -> Anisette v3 Server"
