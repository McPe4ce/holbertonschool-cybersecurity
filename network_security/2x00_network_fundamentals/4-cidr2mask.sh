#!/bin/bash

#!/bin/bash

# echo -n "$(( 0xFFFFFFFF << (32 - $1) >> 24 & 255 )).$(( 0xFFFFFFFF << (32 - $1) >> 16 & 255 )).$(( 0xFFFFFFFF << (32 - $1) >> 8 & 255 )).$(( 0xFFFFFFFF << (32 - $1) & 255 ))"

cdr2mask() {
    local ipbin=""
    local parts=()
    local IFS=.
    local mask=()
    local count=0

    # Adds 1 until the given number is reached
    # Then fills to 32 with 0

    while (( count < 32 )); do
        if (( count < $1 )); then
            ipbin+="1"
        else
            ipbin+="0"
        fi
        (( count++ ))
    done

    # Cuts the string each 8 character
    for (( i = 0; i < ${#ipbin}; i += 8 )); do
        parts+=("${ipbin:i:8}")
    done
    
    #Transforms each Binary parts into Decimal
    for oct in "${parts[@]}"; do
        mask+=("$(echo "ibase=2; $oct" | bc)")
    done
    
    # "${mask[*]}" joins the elements with the first character of IFS
    echo "${mask[*]}"
}

cdr2mask "$1"