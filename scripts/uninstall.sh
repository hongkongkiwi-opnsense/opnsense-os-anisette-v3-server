#!/bin/sh
# Cleanly uninstall os-anisette-v3-server from OPNsense.
# Usage: sh scripts/uninstall.sh [--purge]
set -eu

PURGE=0
if [ "${1:-}" = "--purge" ]; then
    PURGE=1
fi

echo "==> Stopping Anisette v3 server..."
[ -x /usr/local/etc/rc.d/os-anisette ] && /usr/local/etc/rc.d/os-anisette stop </dev/null >/dev/null 2>&1 || true

echo "==> Removing plugin files..."
rm -f /usr/local/sbin/anisette-v3-server
rm -f /usr/local/etc/rc.d/os-anisette
rm -f /etc/rc.conf.d/osanisette
rm -f /usr/local/etc/rc.syshook.d/start/91-anisette
rm -f /usr/local/etc/inc/plugins.inc.d/anisette.inc
rm -f /usr/local/opnsense/version/anisette-v3-server
rm -f /usr/local/opnsense/service/conf/actions.d/actions_anisette.conf
rm -rf /usr/local/opnsense/service/templates/OPNsense/Anisette
rm -rf /usr/local/opnsense/mvc/app/models/OPNsense/Anisette
rm -rf /usr/local/opnsense/mvc/app/controllers/OPNsense/Anisette
rm -rf /usr/local/opnsense/mvc/app/views/OPNsense/Anisette
rm -rf /usr/local/opnsense/scripts/OPNsense/Anisette

if [ "$PURGE" -eq 1 ]; then
    echo "==> Purging state and logs (/var/db/anisette-v3, /var/log/anisette-v3.log)..."
    rm -rf /var/db/anisette-v3 /var/run/anisette-v3 /var/log/anisette-v3.log
fi

echo "==> Flushing OPNsense plugin & menu caches..."
[ -f /usr/local/etc/rc.d/configd ] && /usr/local/etc/rc.d/configd restart >/dev/null 2>&1 || true
[ -f /usr/local/etc/rc.configure_plugins ] && /usr/local/etc/rc.configure_plugins POST_DEINSTALL >/dev/null 2>&1 || true
echo "==> os-anisette-v3-server uninstalled."
