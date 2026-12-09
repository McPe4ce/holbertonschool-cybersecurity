#!/bin/bash

REPORT_REMOVED=()
REPORT_INSTALLED=()

system_update() {
    export DEBIAN_FRONTEND=noninteractive

    if apt-get update >/dev/null 2>&1; then
        log "SYS" "INFO" "Repositories updated"
    else
        log "SYS" "ERROR" "Repositories update failed"
        return
    fi

    if apt-get -y upgrade -o Dpkg::Options::="--force-confold" >/dev/null 2>&1; then
        log "SYS" "INFO" "Packages upgraded"
    else
        log "SYS" "ERROR" "Packages upgrade failed"
    fi
}

system_remove_bloat() {
    local pkg

    for pkg in "${PACKAGES_REMOVE[@]}"; do
        if dpkg -s "$pkg" >/dev/null 2>&1; then
            if apt-get purge -y "$pkg" >/dev/null 2>&1; then
                log "SYS" "INFO" "$pkg was removed"
                REPORT_REMOVED+=("$pkg")
            else 
                log "SYS" "ERROR" "$pkg failed to be removed"
            fi
        fi
    done
    log "SYS" "INFO" "${#REPORT_REMOVED[@]} packages removed: ${REPORT_REMOVED[*]}"
}

system_install() {
    local pkg

    for pkg in "${PACKAGES_INSTALL[@]}"; do
        if ! dpkg -s "$pkg" >/dev/null 2>&1; then
            if apt-get install -y "$pkg" >/dev/null 2>&1; then
                log "SYS" "INFO" "$pkg installed"
                REPORT_INSTALLED+=("$pkg")
            else
                log "SYS" "ERROR" "$pkg failed to install"
            fi
        fi
    done
    log "SYS" "INFO" "${#REPORT_INSTALLED[@]} packages installed: ${REPORT_INSTALLED[*]}"
}
