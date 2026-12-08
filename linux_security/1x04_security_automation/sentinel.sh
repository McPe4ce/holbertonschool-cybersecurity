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
    echo "ALLOWED_PORTS is not defined in sentinel.conf" >&2
    exit 1
fi


log() {
    printf "{\"timestamp\": \"%s\", \"component\": \"%s\", \"target\": \"%s\", \"status\": \"%s\", \"details\": \"%s\"}\n" \
    "$(date -u +%FT%TZ)" "$1" "$2" "$3" "$4" >> /var/log/sentinel.log
}


check_services() {
    for svc in "${SERVICES[@]}"; do
        if pgrep -f "$svc" > /dev/null; then
            log "SERVICE" "$svc" "OK" "Service is running" 
        else
            if eval "$svc"; then
                log "SERVICE" "$svc" "FIXED" "Service restarted"
            else
                log "SERVICE" "$svc" "ALERT" "Failed to restart"
            fi
        fi
    done
}

check_integrity() {
    
    for file in "${FILES_TO_WATCH[@]}"; do
        local name="${file##*/}"
        local backup="/var/backups/sentinel/${name}.gold"

        if [[ ! -f "$backup" ]]; then
            log "INTEGRITY" "$file" "ALERT" "$file doesnt exist"
            continue
        fi
        
        local hash=$(md5sum "$file" | awk '{print $1}')
        local gold_hash=$(md5sum "$backup" | awk '{print $1}')

        if [[ "$hash" == "$gold_hash" ]]; then
            log "INTEGRITY" "$file" "OK" "File integrity verified"
        else
            cp "$backup" "$file"
            log "INTEGRITY" "$file" "FIXED" "Restored file"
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
                log "PORT" "$port" "ALERT" "Killed rogue process on port $port"
            else
                log "PORT" "$port" "ALERT" "Could not kill process on port $port"
            fi
        fi
    done < <(ss -tlnH | awk '{print $4}' | awk -F: '{print $NF}' | sort -un)
}

main() {
    check_services
    check_integrity
    check_ports
}

main "$@"