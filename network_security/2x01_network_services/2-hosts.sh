#!/bin/bash
awk '$2 == "localhost" && $1 !~ /:/ {print $1}' /etc/hosts