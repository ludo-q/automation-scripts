$fileType = ".txt"

function Open-LinksFromFile {
    param([string]$File)

    # Strip surrounding quotes and extra spaces
    $File = $File.Trim().Trim("'", '"')

    # Expand ~ to the user's home directory if used
    if ($File.StartsWith("~")) {
        $File = $File -replace '^~', $env:USERPROFILE
    }

    if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
        Write-Host "Error: File '$File' not found." -ForegroundColor Red
        return
    }

    # Auto-detect file extension (falls back to current $fileType if none)
    $ext = [System.IO.Path]::GetExtension($File)
    if ([string]::IsNullOrWhiteSpace($ext)) {
        $ext = $fileType
    }

    if ($ext.ToLower() -ne ".txt") {
        Write-Host "Notice: '$ext' files are not supported yet. Currently only .txt is handled." -ForegroundColor Yellow
        return
    }

    # Extract links, skipping any link preceded by '//' (e.g. '// https://...')
    $content = Get-Content -LiteralPath $File
    $links = foreach ($line in $content) {
        if ($line -match '//\s*https://') {
            continue
        }
        [regex]::Matches($line, '(?:^|\s+)(https://\S+)') | ForEach-Object {
            $_.Groups[1].Value
        }
    }

    if (-not $links) {
        Write-Host "No active https:// links found in '$File' (all may be commented out with //)." -ForegroundColor Yellow
        return
    }

    $firstLink = $true
    foreach ($url in $links) {
        Write-Host "Opening: $url"
        Start-Process $url

        if ($firstLink) {
            Start-Sleep -Seconds 2
            $firstLink = $false
        } else {
            Start-Sleep -Milliseconds 500
        }
    }

    Write-Host "Done! All active links have been sent to your browser." -ForegroundColor Green
}

# Display header ONCE at startup
Clear-Host
Write-Host "=========================================="
Write-Host "        Auto-Open Links Tool"
Write-Host "=========================================="
Write-Host "Scans a file for https:// links and opens"
Write-Host "them in your default browser (first link in"
Write-Host "a window, the rest as new tabs)."
Write-Host ""
Write-Host "Tips:"
Write-Host " - Option 1 accepts a file path or drag & drop."
Write-Host " - To skip/omit a link, add '// ' before it"
Write-Host "   (e.g. // https://example.com)."
Write-Host "=========================================="

# Main interactive loop (no clearing, prints menu after every operation)
while ($true) {
    Write-Host ""
    Write-Host "------------------------------------------"
    Write-Host "Current file type: $fileType"
    Write-Host "1. Open links"
    Write-Host "2. Change file type (default: .txt)"
    Write-Host "0. Exit"
    Write-Host "------------------------------------------"
    $choice = Read-Host "Choose an option"

    switch ($choice) {
        "1" {
            $inputFile = Read-Host "Enter file path (or drag & drop)"
            Open-LinksFromFile -File $inputFile
        }
        "2" {
            $newType = Read-Host "Enter file type (e.g. .txt, .md, .csv) [default: .txt]"
            if ([string]::IsNullOrWhiteSpace($newType)) {
                $fileType = ".txt"
            } else {
                if (-not $newType.StartsWith(".")) {
                    $newType = ".$newType"
                }
                $fileType = $newType
            }
            Write-Host "File type set to: $fileType"
            if ($fileType.ToLower() -ne ".txt") {
                Write-Host "Note: Only .txt extraction is currently implemented." -ForegroundColor Yellow
            }
        }
        "0" {
            Write-Host "Goodbye!"
            exit 0
        }
        default {
            Write-Host "Invalid option. Please enter 1, 2, or 0." -ForegroundColor Red
        }
    }
}