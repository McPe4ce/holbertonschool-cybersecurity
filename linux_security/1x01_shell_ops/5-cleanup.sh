#!/bin/bash
while read -r user; do
    if id "$user" 2>/dev/null 1>&2; then
        usermod -L "$user"
        echo "User $user locked"
    else
        echo "User $user not found"
    fi
done < "$1"