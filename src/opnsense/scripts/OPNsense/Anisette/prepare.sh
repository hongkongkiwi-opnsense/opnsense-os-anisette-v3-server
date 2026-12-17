#!/bin/sh
set -u

RC="/etc/rc.conf.d/osanisette"
state="/var/db/anisette-v3"

if [ -r "$RC" ]; then
    . "$RC"
    state="${osanisette_path:-/var/db/anisette-v3}"
fi

user="_anisette"
group="_anisette"
runtime="/var/run/anisette-v3"
logfile="/var/log/anisette-v3.log"

if ! pw groupshow "$group" >/dev/null 2>&1; then
    pw groupadd "$group" >/dev/null
fi

if ! id -u "$user" >/dev/null 2>&1; then
    pw useradd "$user" -g "$group" -d "$state" -s /usr/sbin/nologin -c "Anisette v3 server" >/dev/null
fi

mkdir -p "$state" "$runtime"
chown -R "$user:$group" "$state" "$runtime"
chmod 750 "$state" "$runtime"

if [ ! -f "$logfile" ]; then
    touch "$logfile"
    chown "$user:$group" "$logfile"
    chmod 640 "$logfile"
fi
