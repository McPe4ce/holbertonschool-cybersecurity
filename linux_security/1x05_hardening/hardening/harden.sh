#!/bin/bash
if [[ $EUID != 0 ]]; then
    echo "Error: harden.sh must be run as root (use sudo)." >&2
    exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$BASE_DIR/config/harden.cfg"

if [[ ! -f $CONFIG ]]; then
    echo "$CONFIG file not found" >&2
    exit 1
fi

source "$CONFIG"


log() {

    printf "{\"timestamp\": \"%s\", \"target\": \"%s\", \"status\": \"[%s]\", \"message\": \"%s\"}\n" \
    "$(date -u +%FT%TZ)" "$1" "$2" "$3"  >> "$LOG_FILE"
}

log "SYS" "INFO" "Hardening framework initialized"

#Helper to append or replace a line
set_config () {
    local key="$1"; local value="$2"; local file="$3"; local separator="${4:-=}"; local pattern="^[#[:space:]]*${key}[[:space:]=]"

    if grep -Eq "$pattern" "$file" 2>/dev/null; then
        if sed -Ei "s|$pattern.*|${key}${separator}${value}|" "$file"; then
            return 0
        else
            return 1

        fi
    else
        if echo "${key}${separator}${value}" >> "$file"; then
            return 0
        else
            return 1
        fi
    fi
}


source "$BASE_DIR/lib/identity.sh"
source "$BASE_DIR/lib/network.sh"
source "$BASE_DIR/lib/ssh.sh"
source "$BASE_DIR/lib/system.sh"

main() {
    system_update
    system_remove_bloat
    system_install
    network_firewall
    network_kernel
    ssh_harden
    identity_faillock
    identity_passwd_policy
    identity_delusers
    identity_root_lock
    identity_pamwquality
    identity_pamwquality
}

main "$@"