#!/bin/bash
echo "junior ALL=(root) /usr/bin/systemctl restart apache2, /usr/bin/journalctl" > "/etc/sudoers.d/junior"
chmod 0440 "/etc/sudoers.d/junior"
visudo -c 