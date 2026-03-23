#!/bin/bash

# -i = case-insensitive, -E = extended regex for alternation
filtered_lines=$(grep -iE "ERROR|CRITICAL|FATAL" sys_log.txt)

# Replace spaces with newlines (one word per line)
# then remove punctuation
tokens=$(echo "$filtered_lines" \
| tr '[:space:]' '\n' \
| sed 's/[^a-zA-Z0-9]//g' \
| grep -v '^$') # remove empty lines produced by double spaces

# sort alphabetically first so identical words are adjacent,
# then uniq -c counts consecutive duplicates,
# then sort -rn sorts by count descending

# Redirect output to the file
echo "$tokens" | sort | uniq -c | sort -rn | head -10 \
> top10_critical.txt
# Confirm the file was created
cat top10_critical.txt

echo "Results saved to top10_critical.txt"