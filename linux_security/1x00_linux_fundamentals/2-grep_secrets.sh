#!/bin/bash
grep -l -r "password =" "$1" 2>/dev/null
