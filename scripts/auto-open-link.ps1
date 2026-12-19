param(
    [string]$File
)

Clear-Host
Write-Host "=========================================="
Write-Host "        Auto-Open Links Tool"
Write-Host "=========================================="
Write-Host "This script scans a text file for https://"
Write-Host "links and opens them in your default browser."
Write-Host "The first link opens a window; the rest open"
Write-Host "as new tabs."
Write-Host "------------------------------------------"
Write-Host ""

# 1. Get the file path (either from argument or interactively)
if ([string]::IsNullOrWhiteSpace($File)) {
    $File = Read-Host "Enter the path to your text file (or drag & drop)"
}

# Strip surrounding quotes and extra spaces (common when dragging a file into PowerShell)
$File = $File.Trim().Trim("'", '"')

# Expand ~ to the user's home directory if used
if ($File.StartsWith("~")) {
    $File = $File -replace '^~', $env:USERPROFILE
}

if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
    Write-Host ""
    Write-Host "Error: File '$File' not found." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# 2. Extract links matching the exact same rules:
#    (^|\s+) -> start of the line OR preceded by one or more spaces/tabs
#    https://\S+ -> matches https:// until the next space, newline, or end of file
$content = Get-Content -LiteralPath $File
$links = foreach ($line in $content) {
    [regex]::Matches($line, '(?:^|\s+)(https://\S+)') | ForEach-Object {
        $_.Groups[1].Value
    }
}

if (-not $links) {
    Write-Host ""
    Write-Host "No https:// links found in '$File'." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 0
}

# 3. Open links in the default browser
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
Read-Host "Press Enter to close"