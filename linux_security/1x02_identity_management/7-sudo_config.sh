#!/bin/bash
echo "$1 ALL=(root) /usr/bin/systemctl restart apache2, /usr/bin/journalctl" > "/etc/sudoers.d/$1"
chmod 0440 "/etc/sudoers.d/$1"
visudo -c 