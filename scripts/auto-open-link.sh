#!/usr/bin/env bash

file_type=".txt"

open_links_from_file() {
    local FILE="$1"

    # Strip surrounding quotes/spaces (common when dragging a file into the terminal)
    FILE="${FILE#\'}"
    FILE="${FILE%\'}"
    FILE="${FILE#\"}"
    FILE="${FILE%\"}"
    FILE="${FILE/#\~/$HOME}"

    if [ ! -f "$FILE" ]; then
        echo "Error: File '$FILE' not found."
        return
    fi

    # Auto-detect file extension (falls back to current file_type if none)
    local ext="${FILE##*.}"
    if [ "$ext" != "$FILE" ]; then
        ext=".$ext"
    else
        ext="$file_type"
    fi

    if [ "${ext,,}" != ".txt" ]; then
        echo "Notice: '$ext' files are not supported yet. Currently only .txt is handled."
        return
    fi

    # Extract links, ignoring any line that has '//' before the https:// link
    local links
    links=$(grep -E '(^|[[:space:]]+)https://[^[:space:]]+' "$FILE" \
        | grep -Ev '//[[:space:]]*https://' \
        | grep -Eo '(^|[[:space:]]+)https://[^[:space:]]+' \
        | sed -E 's/^[[:space:]]+//')

    if [ -z "$links" ]; then
        echo "No active https:// links found in '$FILE' (all may be commented out with //)."
        return
    fi

    local first_link=true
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

    echo "Done! All active links have been sent to your browser."
}

# Display header ONCE at startup
clear
echo "=========================================="
echo "        Auto-Open Links Tool"
echo "=========================================="
echo "Scans a file for https:// links and opens"
echo "them in your default browser (first link in"
echo "a window, the rest as new tabs)."
echo
echo "Tips:"
echo " - Option 1 accepts a file path or drag & drop."
echo " - To skip/omit a link, add '// ' before it"
echo "   (e.g. // https://example.com)."
echo "=========================================="

# Main interactive loop (no clearing, prints menu after every operation)
while true; do
    echo
    echo "------------------------------------------"
    echo "Current file type: $file_type"
    echo "1. Open links"
    echo "2. Change file type (default: .txt)"
    echo "0. Exit"
    echo "------------------------------------------"
    read -rp "Choose an option: " choice

    case "$choice" in
        1)
            read -er -p "Enter file path (or drag & drop): " input_file
            open_links_from_file "$input_file"
            ;;
        2)
            read -rp "Enter file type (e.g. .txt, .md, .csv) [default: .txt]: " new_type
            if [ -z "$new_type" ]; then
                file_type=".txt"
            else
                [[ "$new_type" != .* ]] && new_type=".$new_type"
                file_type="$new_type"
            fi
            echo "File type set to: $file_type"
            if [ "${file_type,,}" != ".txt" ]; then
                echo "Note: Only .txt extraction is currently implemented."
            fi
            ;;
        0)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid option. Please enter 1, 2, or 0."
            ;;
    esac
done