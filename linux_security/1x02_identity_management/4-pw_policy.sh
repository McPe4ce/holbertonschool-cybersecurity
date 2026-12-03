#!/bin/bash
if ! dpkg -s "$1" >/dev/null 2>&1; then
apt-get install -y "$1"
fi
if grep -q 'pam_pwquality\.so' "$2"; then
    sed -i.bak 's/.*pam_pwquality\.so.*/& minlen=12 minclass=3/' "$2"
else
    sed -i.bak '/pam_unix\.so/i password\trequisite\t\t\tpam_pwquality.so retry=3 minlen=12 minclass=3' "$2"
fi