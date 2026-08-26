#!/bin/bash

echo "Interface        IPv4 Address        Mask              Broadcast"
echo "----------------------------------------------------------------"

ip addr | grep -E "^[0-9]+:|inet " | awk '
/^[0-9]+:/ {
    interface=$2
    sub(":", "", interface)
}
/inet / {
    split($2, ip, "/")
    split($4, broad, "")
    print interface, ip[1], $2, $4
}' | column -t
