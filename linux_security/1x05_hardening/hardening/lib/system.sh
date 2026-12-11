#!/bin/bash

REPORT_REMOVED=()
REPORT_INSTALLED=()


system_is_installed() {
    [[ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" == *" ok installed" ]]
}

system_update() {
    export DEBIAN_FRONTEND=noninteractive

    if apt-get update >/dev/null 2>&1; then
        log "SYS" "INFO" "Repositories updated"
    else
        log "SYS" "WARN" "Repositories update failed, skipping upgrade"
        return
    fi

    if apt-get -y upgrade -o Dpkg::Options::="--force-confold" >/dev/null 2>&1; then
        log "SYS" "INFO" "Packages upgraded"
    else
        log "SYS" "WARN" "Packages upgrade failed"
    fi
}

system_remove_bloat() {
    local pkg

    for pkg in "${PACKAGES_REMOVE[@]}"; do
        if system_is_installed "$pkg"; then
            if apt-get purge -y "$pkg" >/dev/null 2>&1; then
                log "SYS" "INFO" "$pkg was removed"
                REPORT_REMOVED+=("$pkg")
            else 
                log "SYS" "ERROR" "$pkg failed to be removed"
            fi
        else
            log "SYS" "INFO" "$pkg was already removed"
        fi
    done
    log "SYS" "INFO" "${#REPORT_REMOVED[@]} packages removed: ${REPORT_REMOVED[*]}"
}

system_install() {
    local pkg

    for pkg in "${PACKAGES_INSTALL[@]}"; do
        if ! system_is_installed "$pkg"; then
            if apt-get install -y "$pkg" >/dev/null 2>&1; then
                log "SYS" "INFO" "$pkg installed"
                REPORT_INSTALLED+=("$pkg")
            else
                log "SYS" "ERROR" "$pkg failed to install"
            fi
        else 
            log "SYS" "INFO" "$pkg was already installed"
        fi
    done
    log "SYS" "INFO" "${#REPORT_INSTALLED[@]} packages installed: ${REPORT_INSTALLED[*]}"
}
