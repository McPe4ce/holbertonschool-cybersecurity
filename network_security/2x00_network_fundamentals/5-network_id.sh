#!/bin/bash
ip="$1"
mask="$2"

#I give the ip and mask to read which splits it in 4 distinct parts
IFS=. read -r ip1 ip2 ip3 ip4 <<< "$ip"
IFS=. read -r mask1 mask2 mask3 mask4 <<< "$mask"

#I compare the binaries 
ipnet1=$(( ip1 & mask1 ))
ipnet2=$(( ip2 & mask2 ))
ipnet3=$(( ip3 & mask3 ))
ipnet4=$(( ip4 & mask4 ))

echo -n "$ipnet1.$ipnet2.$ipnet3.$ipnet4"