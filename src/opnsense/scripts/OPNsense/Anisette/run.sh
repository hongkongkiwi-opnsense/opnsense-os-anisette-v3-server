#!/bin/sh
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/var/run}"
exec /usr/local/sbin/anisette-v3-server "$@"
