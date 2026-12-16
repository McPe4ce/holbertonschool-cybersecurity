#!/bin/bash
# prints the first root server that answered the request
dig "$1" +trace | grep '.root-servers.' | tail -1 | grep -Eo '[0-9]+.[0-9]+.[0-9]+.[0-9]+'
