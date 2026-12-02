#!/bin/bash
cat "$1" | xargs -I{} sh -c 'if id "$1" 2>/dev/null 1>&2; then usermod -L "$1"; echo "User $1 locked"; else echo "User $1 not found"; fi' _ {}
