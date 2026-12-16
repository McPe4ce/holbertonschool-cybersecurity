#!/bin/bash
awk '$2 == "localhost" && $1 !~ /:/ {printf "%s", $1}' /etc/hosts