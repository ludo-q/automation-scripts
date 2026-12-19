#!/usr/bin/env bash

clear
echo "=========================================="
echo "        Auto-Open Links Tool"
echo "=========================================="
echo "This script scans a text file for https://"
echo "links and opens them in your default browser."
echo "The first link opens a window; the rest open"
echo "as new tabs."
echo "------------------------------------------"
echo

# 1. Get the file path (either from argument or interactively)
if [ -n "$1" ]; then
    FILE="$1"
else
    # -e enables Tab-completion for file paths
    read -er -p "Enter the path to your text file (or drag & drop): " FILE
fi

# Strip surrounding quotes/spaces (common when dragging a file into the terminal)
FILE="${FILE#\'}"
FILE="${FILE%\'}"
FILE="${FILE#\"}"
FILE="${FILE%\"}"
# Expand ~ to home directory if the user typed ~/Documents/...
FILE="${FILE/#\~/$HOME}"

if [ ! -f "$FILE" ]; then
    echo
    echo "Error: File '$FILE' not found."
    read -rp "Press Enter to exit..."
    exit 1
fi

# 2. Extract links
# End of file (EOF) automatically ends the match even without a trailing space or newline
links=$(grep -Eo '(^|[[:space:]]+)https://[^[:space:]]+' "$FILE" | sed -E 's/^[[:space:]]+//')

if [ -z "$links" ]; then
    echo
    echo "No https:// links found in '$FILE'."
    read -rp "Press Enter to exit..."
    exit 0
fi

# 3. Open links in the default browser
first_link=true

echo
while IFS= read -r url; do
    [ -z "$url" ] && continue
    echo "Opening: $url"
    xdg-open "$url" >/dev/null 2>&1 &

    if [ "$first_link" = true ]; then
        sleep 2
        first_link=false
    else
        sleep 0.5
    fi
done <<< "$links"

echo
echo "Done! All links have been sent to your browser."
read -rp "Press Enter to close..."