#!/bin/bash
sed -i.bak -E\
 -e 's/^PermitRootLogin .*/PermitRootLogin no/' \
 -e 's/^PasswordAuthentication .*/PasswordAuthentication no/' \
 -e 's/^PubkeyAuthentication .*/PubkeyAuthentication yes/' "$1"
if sshd -t -f "$1"; then
    service ssh reload
else
    echo "Invalid config"
    exit 1
fi
