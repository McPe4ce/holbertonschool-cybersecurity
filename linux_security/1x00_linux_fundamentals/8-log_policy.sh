#!/bin/bash
chown root:"$2" "$1" && chmod 2770 "$1"
printf "$1"'/*.log {
    create 0640 root '"$2"'
}' > /etc/logrotate.d/app
