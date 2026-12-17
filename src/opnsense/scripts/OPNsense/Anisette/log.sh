#!/bin/sh
logfile="/var/log/anisette-v3.log"

if [ -r "$logfile" ]; then
    tail -n 200 "$logfile"
else
    echo "Log file not found: $logfile"
fi
