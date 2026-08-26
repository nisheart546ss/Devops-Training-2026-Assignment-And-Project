#!/bin/bash

folder=$1

file=$(ls -t "$folder" | head -1)

echo "Latest file: $file"

cp "$folder/$file" copy.txt

echo "Most occurring word:"
tr -cs '[:alnum:]' '\n' < copy.txt | sort | uniq -c | sort -nr | head -1
