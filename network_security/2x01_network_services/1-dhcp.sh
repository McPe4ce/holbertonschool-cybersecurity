#!/bin/bash
#Shows the ip of the DHCP server identifier
nmcli -f DHCP4 device show | awk '/dhcp_server_identifier/ {print $NF}'
