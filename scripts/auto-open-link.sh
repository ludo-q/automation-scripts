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
        echo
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
        echo
        echo "Notice: '$ext' files are not supported yet. Currently only .txt is handled."
        return
    fi

    # Extract links
    local links
    links=$(grep -Eo '(^|[[:space:]]+)https://[^[:space:]]+' "$FILE" | sed -E 's/^[[:space:]]+//')

    if [ -z "$links" ]; then
        echo
        echo "No https:// links found in '$FILE'."
        return
    fi

    local first_link=true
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
}

# Main interactive loop
while true; do
    clear
    echo "=========================================="
    echo "        Auto-Open Links Tool"
    echo "=========================================="
    echo "Current file type: $file_type"
    echo "------------------------------------------"
    echo "1. Open links from a file (path or drag & drop)"
    echo "2. Change file type (default: .txt)"
    echo "0. Exit"
    echo "------------------------------------------"
    read -rp "Choose an option: " choice

    case "$choice" in
        1)
            echo
            read -er -p "Enter file path (or drag & drop): " input_file
            open_links_from_file "$input_file"
            echo
            read -rp "Press Enter to return to the menu..."
            ;;
        2)
            echo
            read -rp "Enter file type (e.g. .txt, .md, .csv) [default: .txt]: " new_type
            if [ -z "$new_type" ]; then
                file_type=".txt"
            else
                # Add a leading dot if the user forgot it
                [[ "$new_type" != .* ]] && new_type=".$new_type"
                file_type="$new_type"
            fi
            echo "File type set to: $file_type"
            if [ "${file_type,,}" != ".txt" ]; then
                echo "Note: Only .txt extraction is currently implemented."
            fi
            echo
            read -rp "Press Enter to return to the menu..."
            ;;
        0)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo
            echo "Invalid option. Please enter 1, 2, or 0."
            read -rp "Press Enter to try again..."
            ;;
    esac
done