#!/bin/bash
until (echo > /dev/tcp/"$1"/80) 2>/dev/null 1>&2;
do
    echo "Waiting...";
    sleep 1
done
echo "Service UP!"
exit 0    