#!/bin/bash

if [[ ! -f "sentinel.conf" ]]; then
echo "config file not found" >&2
exit 1
fi

source sentinel.conf
if (( ${#SERVICES[@]} == 0 )); then
echo "SERVICES is not defined in sentinel.conf" >&2
exit 1
fi

if (( ${#FILES_TO_WATCH[@]} == 0 )); then
echo "FILES_TO_WATCH is not defined in sentinel.conf" >&2
exit 1
fi


check_services() {
    for svc in "${SERVICES[@]}"; do
        if pgrep -f "$svc" > /dev/null; then
            echo "OK: $svc is running" 
        else
            if eval "$svc"; then
                echo "FIXED: Restarted $svc"
            else
                echo "Failed to restart $svc" >&2
            fi
        fi
    done
}

main() {
    check_services
}

main "$@"