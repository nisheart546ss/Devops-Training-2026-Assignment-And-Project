#!/bin/bash

user=$(whoami)

echo "Logged in user: $user"

echo "Files owned by $user:"
find "$HOME" -type f -user "$user" 2>/dev/null

echo
echo "Total login time:"
ac -p "$user"
