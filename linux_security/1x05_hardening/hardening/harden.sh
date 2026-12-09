#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$BASE_DIR/config/harden.cfg"

if [[ ! -f $CONFIG ]]; then
    echo "$CONFIG file not found"
    exit 1
fi

source "$CONFIG"

log() {

    printf "{\"timestamp\": \"%s\", \"target\": \"%s\", \"status\": \"%s\", \"message\": \"%s\"}\n" \
    "$(date -u +%FT%TZ)" "$1" "$2" "$3"  >> "$LOG_FILE"
}

log "SHELL" "INFO" "Hardening framework initialized"

