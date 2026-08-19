<#
.SYNOPSIS
    Cleans up trailing whitespace in Markdown (.md) files while preserving line endings and removing zero-width characters.

.DESCRIPTION
    Iterates through all *.md files in the current or specified folder.
    - Preserves each file's original line ending (CRLF vs LF, defaulting to LF).
    - Removes zero-width characters (U+200B, U+FEFF) entirely rather than converting them to spaces.
    - Normalizes space-width Unicode spaces (U+00A0, U+2000-U+200A) to standard ASCII spaces.
    - Removes trailing spaces from empty/blank lines.
    - Strips trailing spaces on content lines (preserves 2-space hard breaks by default, or strips ALL with -Strict).
    - Normalizes multiple consecutive blank lines outside code blocks to a single blank line.

.PARAMETER Path
    Target directory containing .md files. Defaults to current directory.

.PARAMETER Strict
    If specified, removes ALL trailing spaces from every line, ignoring the 2-space Markdown hard break rule.

.EXAMPLE
    .\Clean-TrailingSpaces.ps1 -Path . -Strict

.NOTES
    File Name   : Clean-TrailingSpaces.ps1
    Language    : PowerShell 5.1 / 7+
#>

[CmdletBinding()]
param(
    [string]$Path,
    [switch]$Strict
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Resolve target directory
$targetDir = if (-not [string]::IsNullOrWhiteSpace($Path)) {
    $Path
} elseif (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    $PSScriptRoot
} else {
    $PWD.Path
}

Write-Host "Scanning for .md files in: $targetDir" -ForegroundColor Cyan
if ($Strict) {
    Write-Host "Mode: STRICT (Removing ALL trailing spaces)" -ForegroundColor Yellow
} else {
    Write-Host "Mode: STANDARD (Preserving 2-space Markdown hard breaks)" -ForegroundColor Gray
}

$mdFiles = Get-ChildItem -Path $targetDir -Filter "*.md" -File

if ($mdFiles.Count -eq 0) {
    Write-Host "No .md files found in '$targetDir'." -ForegroundColor Yellow
    exit 0
}

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

foreach ($file in $mdFiles) {
    $rawContent = [System.IO.File]::ReadAllText($file.FullName, $utf8NoBom)
    
    # Preserve original line ending style (default to LF if CRLF is not present)
    $eol = if ($rawContent -match "`r`n") { "`r`n" } else { "`n" }

    $lines = $rawContent -split "\r?\n"
    $modified = $false
    $updatedLines = [System.Collections.Generic.List[string]]::new()
    $inCodeBlock = $false
    $blankLineCount = 0

    foreach ($line in $lines) {
        # 1. Strip zero-width characters entirely (U+200B Zero-Width Space, U+FEFF Zero-Width No-Break Space / BOM)
        $cleanLine = [regex]::Replace($line, '[\u200B\uFEFF]', '')

        # 2. Normalize space-width Unicode spaces (U+00A0 Non-Breaking Space, U+2000-U+200A Em/En/Thin spaces) to standard ASCII space
        $cleanLine = [regex]::Replace($cleanLine, '[\u00A0\u2000-\u200A]', ' ')

        # 3. If line contains ONLY whitespace, clear it completely
        if ($cleanLine -match '^\s+$') {
            $cleanLine = ''
            $modified = $true
        }
        # 4. Handle trailing spaces on content lines
        elseif ($cleanLine -match '[ \t]+$') {
            if ($Strict) {
                # Strip all trailing spaces unconditionally
                $cleanLine = $cleanLine.TrimEnd()
                $modified = $true
            } else {
                $match = [regex]::Match($cleanLine, '[ \t]+$')
                $spaceCount = $match.Length

                # Strip trailing spaces if count is 1 or >= 3
                if ($spaceCount -eq 1 -or $spaceCount -ge 3) {
                    $cleanLine = $cleanLine.Substring(0, $cleanLine.Length - $spaceCount)
                    $modified = $true
                }
            }
        }

        if ($cleanLine -ne $line) {
            $modified = $true
        }

        # Track code block fences (3 or more backticks or tildes)
        if ($cleanLine -match '^\s*(\x60{3,}|~{3,})') {
            $inCodeBlock = -not $inCodeBlock
            $blankLineCount = 0
            $updatedLines.Add($cleanLine)
            continue
        }

        # 5. Collapse multiple consecutive blank lines outside code blocks
        if (-not $inCodeBlock) {
            if ($cleanLine -eq '') {
                $blankLineCount++
                if ($blankLineCount -gt 1) {
                    $modified = $true
                    continue
                }
            } else {
                $blankLineCount = 0
            }
        } else {
            $blankLineCount = 0
        }

        $updatedLines.Add($cleanLine)
    }

    if ($modified) {
        $newContent = $updatedLines -join $eol
        [System.IO.File]::WriteAllText($file.FullName, $newContent, $utf8NoBom)
        Write-Host "Cleaned: $($file.Name)" -ForegroundColor Green
    } else {
        Write-Host "Unchanged: $($file.Name)" -ForegroundColor Gray
    }
}

Write-Host "`nProcess complete." -ForegroundColor Cyan
