#!/bin/bash
# prints the txt data: SPF DKIM domain verif DMARC
dig "$1" TXT +short