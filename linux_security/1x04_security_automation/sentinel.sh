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

check_integrity() {
    
    for file in "${FILES_TO_WATCH[@]}"; do
        local name="${file##*/}"
        local backup="/var/backups/sentinel/${name}.gold"

        if [[ ! -f "$backup" ]]; then
            echo "File doesnt exist" >&2
            continue
        fi
        
        local hash=$(md5sum "$file" | awk '{print $1}')
        local gold_hash=$(md5sum "$backup" | awk '{print $1}')

        if [[ "$hash" == "$gold_hash" ]]; then
            echo "OK: $file integrity verified"
        else
            cp "$backup" "$file"

            echo "FIXED: Restored $file"
        fi
    done
}

main() {
    check_services
    check_integrity
}

main "$@"