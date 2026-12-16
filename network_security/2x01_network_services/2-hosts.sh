#!/bin/bash
# prints the IP of the hosts here named localhost
awk '$2 == "localhost" && $1 !~ /:/ {printf "%s", $1}' /etc/hosts