#!/bin/bash

user=$(whoami)

echo "Logged in user: $user"

echo
echo "Files owned by $user:"
find "$HOME" -type f -user "$user"

echo
echo "Total login time:"
ac "$user"
