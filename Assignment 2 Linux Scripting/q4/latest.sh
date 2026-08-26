#!/bin/bash

folder=$1

file=$(find "$folder" -type f -printf '%T@ %p\n' | sort -nr | head -1 | cut -d' ' -f2-)

echo "Latest file: $file"

cp "$file" copy.txt
echo "File copied to copy.txt"

echo "Most occurring word:"
tr -cs '[:alnum:]' '\n' < "$file" | tr '[:upper:]' '[:lower:]' | sort | uniq -c | sort -nr | head -1
