#!/bin/bash
# Fake implant for practice. Harmless: a local web server + a heartbeat log.
trap '' TERM                                       # ignore polite kill requests
trap 'logger -t beacon "HUP received, reloading"' HUP
(exec -a "[kworker/u8:1]" python3 -m http.server 4444 --bind 127.0.0.1) >/dev/null 2>&1 &
while true; do
    logger -t beacon "heartbeat pid=$$ c2=127.0.0.1:4444"
    sleep 20
done
