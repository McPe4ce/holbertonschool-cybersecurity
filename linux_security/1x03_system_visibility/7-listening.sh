#!/bin/bash
ss -tln4H | awk '{print $4}' | awk -F: '{print $NF}' | sort -n
