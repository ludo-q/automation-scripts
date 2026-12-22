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
        Write-Host ""
        Write-Host "Error: File '$File' not found." -ForegroundColor Red
        return
    }

    # Auto-detect file extension (falls back to current $fileType if none)
    $ext = [System.IO.Path]::GetExtension($File)
    if ([string]::IsNullOrWhiteSpace($ext)) {
        $ext = $fileType
    }

    if ($ext.ToLower() -ne ".txt") {
        Write-Host ""
        Write-Host "Notice: '$ext' files are not supported yet. Currently only .txt is handled." -ForegroundColor Yellow
        return
    }

    # Extract links
    $content = Get-Content -LiteralPath $File
    $links = foreach ($line in $content) {
        [regex]::Matches($line, '(?:^|\s+)(https://\S+)') | ForEach-Object {
            $_.Groups[1].Value
        }
    }

    if (-not $links) {
        Write-Host ""
        Write-Host "No https:// links found in '$File'." -ForegroundColor Yellow
        return
    }

    $firstLink = $true
    Write-Host ""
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

    Write-Host ""
    Write-Host "Done! All links have been sent to your browser." -ForegroundColor Green
}

# Main interactive loop
while ($true) {
    Clear-Host
    Write-Host "=========================================="
    Write-Host "        Auto-Open Links Tool"
    Write-Host "=========================================="
    Write-Host "Current file type: $fileType"
    Write-Host "------------------------------------------"
    Write-Host "1. Open links from a file (path or drag & drop)"
    Write-Host "2. Change file type (default: .txt)"
    Write-Host "0. Exit"
    Write-Host "------------------------------------------"
    $choice = Read-Host "Choose an option"

    switch ($choice) {
        "1" {
            Write-Host ""
            $inputFile = Read-Host "Enter file path (or drag & drop)"
            Open-LinksFromFile -File $inputFile
            Write-Host ""
            Read-Host "Press Enter to return to the menu"
        }
        "2" {
            Write-Host ""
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
            Write-Host ""
            Read-Host "Press Enter to return to the menu"
        }
        "0" {
            Write-Host "Goodbye!"
            exit 0
        }
        default {
            Write-Host ""
            Write-Host "Invalid option. Please enter 1, 2, or 0." -ForegroundColor Red
            Read-Host "Press Enter to try again"
        }
    }
}