#!/bin/bash
dig "$1" +trace | grep '.root-servers.' | tail -1 | grep -Eo '[0-9]+.[0-9]+.[0-9]+.[0-9]+'
