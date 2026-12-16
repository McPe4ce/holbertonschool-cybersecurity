#!/bin/bash
nmcli -f DHCP4 device show | awk '/dhcp_server_identifier/ {print $NF}'
