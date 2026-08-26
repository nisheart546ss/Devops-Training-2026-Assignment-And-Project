#!/bin/bash

path=$(find / -name "conf.d" 2>/dev/null | head -1)

echo "Original path:"
echo "$path"

echo
echo "Modified path:"
echo "$path" | sed 's/\//-/g'
