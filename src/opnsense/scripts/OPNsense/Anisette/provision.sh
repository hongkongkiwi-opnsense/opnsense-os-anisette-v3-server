#!/bin/sh
set -u

RC="/etc/rc.conf.d/osanisette"
host="0.0.0.0"
port="6969"
timeout="3000"
state="/var/db/anisette-v3"

if [ -r "$RC" ]; then
    . "$RC"
    host="${osanisette_host:-$host}"
    port="${osanisette_port:-$port}"
    timeout="${osanisette_timeout:-$timeout}"
    state="${osanisette_path:-$state}"
fi

/usr/local/opnsense/scripts/OPNsense/Anisette/prepare.sh || exit 1

was_running=0
if /usr/local/etc/rc.d/os-anisette status >/dev/null 2>&1; then
    was_running=1
    /usr/local/etc/rc.d/os-anisette stop >/dev/null 2>&1
fi

out=$(su -m _anisette -c "/usr/local/opnsense/scripts/OPNsense/Anisette/run.sh --host ${host} --port ${port} --timeout ${timeout} --adi-path ${state} --skip-server-startup" 2>&1)
status=$?

echo "$out"

if [ "$was_running" -eq 1 ]; then
    /usr/local/etc/rc.d/os-anisette start >/dev/null 2>&1
fi

if [ "$status" -ne 0 ]; then
    echo "Provisioning failed with exit code $status."
    exit "$status"
fi

echo "Provisioning completed."
