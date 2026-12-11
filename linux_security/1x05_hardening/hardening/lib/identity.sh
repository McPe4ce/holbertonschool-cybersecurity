#!/bin/bash

REPORT_USER=()

#Checks the password policy for users
identity_passwd_policy() {
    if set_config "PASS_MAX_DAYS" "$PASS_MAX_DAYS" "$LOGIN_DEFS" " "; then
        log "ID" "INFO" "Max days set"
    else
        log "ID" "ERROR" "Couldnt set Max days password"
    fi

    if set_config "PASS_MIN_LEN" "$PASS_MIN_LEN" "$LOGIN_DEFS" " "; then
        log "ID" "INFO" "Password min length set"
    else
        log "ID" "ERROR" "Couldnt set password min length"
    fi
}

#Checks the attempts before fail lock
identity_faillock() {
    if set_config "deny" "$FAIL_LOCK_ATTEMPTS" "$FAILLOCK_CONF" " = "; then
        log "ID" "INFO" "Faillock denial set"
    else
        log "ID" "ERROR" "Faillock denial not set"
    fi
}

#Deletes the specified users 
identity_delusers() {
    local allowed_users=("nobody" "$SUDO_USER" $ALLOWED_SSH_USERS)
    local skip
    local name
    local uid
    local user

    while IFS=: read -r name _ uid _; do
        (( uid > 1000 )) || continue
        skip=0

        for user in "${allowed_users[@]}"; do
            [[ $user == "$name" ]] && skip=1
        done
        (( skip )) && continue

        id -nG "$name" | grep -qwE 'sudo|wheel' && continue

        if userdel -r "$name"; then
            REPORT_USER+=("$name")
            log "ID" "INFO" "$name user was deleted"
        else
            log "ID" "ERROR" "Couldnt delete $name"
        fi

    done < <(getent passwd)
    log "ID" "INFO" "${#REPORT_USER[@]} users removed: ${REPORT_USER[*]}"
}

#locks the root password 
identity_root_lock() {
    if passwd -l root >/dev/null 2>&1; then
        if [[ $(passwd -S root | awk '{print $2}') == "L" ]]; then
            log "ID" "INFO" "Root password is locked"
        else
            log "ID" "ERROR" "Root password is not locked"
        fi
    else
        log "ID" "ERROR" "Failed to lock root password"
    fi
}

#Checks the pamwquality config in "/etc/pam.d/common-password"
identity_pamwquality() {
    local line="password requisite pam_pwquality.so retry=3 minlen=$PASS_MIN_LEN ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1"

    if ! grep -Eq '^[[:space:]]*password[[:space:]].*pam_pwquality\.so' "$PAM_PASSWORD"; then
        log "ID" "ERROR" "pam_pwquality line not found in $PAM_PASSWORD (is libpam-pwquality installed?)"
        return 1
    fi

    if [[ ! -f "$PAM_PASSWORD.bak" ]]; then
        if cp "$PAM_PASSWORD" "$PAM_PASSWORD.bak"; then
            log "ID" "INFO" "$PAM_PASSWORD has been copied for backup"
        else
            log "ID" "ERROR" "$PAM_PASSWORD failed to be copied, not editing it"
            return 1
        fi
    fi

    if sed -Ei "s|^[[:space:]]*password[[:space:]].*pam_pwquality\.so.*|${line}|" "$PAM_PASSWORD"; then
        if grep -qxF "$line" "$PAM_PASSWORD"; then
            log "ID" "INFO" "Password quality line has been set"
        else
            log "ID" "ERROR" "Password quality line not found after replacing it"
        fi
    else
        log "ID" "ERROR" "Password quality line couldn't be replaced"
    fi
}
