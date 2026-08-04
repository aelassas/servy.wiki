# ==============================================================================
# Script Name: Normalize-MarkdownFormatting.ps1
# Description: Normalizes line endings, collapses excessive blank lines (4+ to 3
#              newlines max), ensures a trailing newline at EOF, and audits
#              trailing spaces across all Markdown (*.md) files in the current directory.
# Author:      Akram El Assas
# ==============================================================================

# Step 1: Collapse excessive blank lines (4+ consecutive newlines -> 3) and ensure EOF trailing newline
Get-ChildItem -Filter *.md | ForEach-Object {
    $filePath = $_.FullName

    # Read entire file content as a single raw string
    $content = [System.IO.File]::ReadAllText($filePath)

    # Collapse 4+ consecutive newlines (\r?\n) into at most 3 newlines (2 blank lines)
    $updated = [regex]::Replace($content, '(\r?\n){4,}', "$1$1$1")

    # Ensure file ends with a trailing newline if it's not empty
    if ($updated.Length -gt 0 -and -not $updated.EndsWith("`n")) {
        $updated += "`r`n"
    }

    # Write back using UTF-8 without BOM (preserves clean Git diffs)
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($filePath, $updated, $utf8NoBom)
}

# Step 2: Audit trailing spaces (keep deliberate two-space hard breaks in mind during review)
Get-ChildItem -Filter *.md | ForEach-Object {
    $file = $_
    $lineNumber = 1

    Get-Content -Path $file.FullName | ForEach-Object {
        if ($_ -match '\s+$') {
            Write-Host "$($file.Name):$($lineNumber): $_"
        }
        $lineNumber++
    }
}
