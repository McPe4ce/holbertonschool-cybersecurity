#!/bin/bash

CONFIG="$(dirname "$(readlink -f "$0")")/sentinel.conf"

if [[ ! -f "$CONFIG" ]]; then
echo "config file not found" >&2
exit 1
fi

source "$CONFIG"

if (( ${#SERVICES[@]} == 0 )); then
echo "SERVICES is not defined in sentinel.conf" >&2
exit 1
fi

if (( ${#FILES_TO_WATCH[@]} == 0 )); then
echo "FILES_TO_WATCH is not defined in sentinel.conf" >&2
exit 1
fi

if (( ${#ALLOWED_PORTS[@]} == 0 )); then
    echo "ALLOWED_PORTS is not defined in sentinel.conf"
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

check_ports() {

    while read -r port; do
        local found=0

        for p in "${ALLOWED_PORTS[@]}"; do
            if [[ "$port" == "$p" ]]; then
            found=1
                break
            fi
        done

            if [[ $found == 0 ]]; then
                ss -K -tln "sport = :$port" > /dev/null 2>&1

            if [[ -z "$(ss -tlnH "sport = :$port")" ]]; then
                echo "ALERT: Killed rogue process on port $port"
            else
                echo "ERROR: could not kill process on port $port" >&2
            fi
        fi
    done < <(ss -tlnH | awk '{print $4}' | awk -F: '{print $NF}' | sort -un)
}

log() {
    printf 'timestamp=%s component=%s target=%s ' 
}

main() {
    check_services
    check_integrity
    check_ports
}

main "$@"