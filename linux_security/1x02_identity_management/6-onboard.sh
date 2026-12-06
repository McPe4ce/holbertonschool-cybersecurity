#!/bin/bash
useradd "$1"
passwd -l "$1" 
install -d -m 700 -o "$1" "/home/$1/.ssh"
chown -R "$1" "/home/$1/.ssh/authorized_keys"
chmod 700 "/home/$1/.ssh/"
chmod 600 "/home/$1/.ssh/authorized_keys"
