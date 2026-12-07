
# Stop the script when an error occurs.
$ErrorActionPreference = "Stop"

# Locate the repository root and README.
$RepositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
$ReadmePath = Join-Path $RepositoryRoot "README.md"

# Exclude unnecessary directories and sensitive file types.
$ExcludedDirectories = @(
    ".git",
    ".terraform",
    "node_modules"
)

$ExcludedExtensions = @(
    ".tfstate",
    ".pem",
    ".key",
    ".pfx",
    ".p12"
)

# Store the generated directory tree.
$TreeLines = [System.Collections.Generic.List[string]]::new()

# Recursively build the repository directory tree.
function Add-DirectoryTree {
    param (
        [string]$Directory,
        [string]$Prefix,
        [System.Collections.Generic.List[string]]$Lines
    )

    # Retrieve and sort the directory contents.
    $Items = @(
        Get-ChildItem -LiteralPath $Directory -Force |
        Where-Object {
            if ($_.PSIsContainer) {
                $_.Name -notin $ExcludedDirectories
            }
            else {
                $_.Extension -notin $ExcludedExtensions -and
                $_.Name -notmatch '^\.env($|\.)' -and
                $_.Name -notmatch 'terraform\.tfstate'
            }
        } |
        Sort-Object @{
            Expression = { if ($_.PSIsContainer) { 0 } else { 1 } }
        }, Name
    )

    # Add each file or folder to the tree.
    for ($Index = 0; $Index -lt $Items.Count; $Index++) {
        $Item = $Items[$Index]
        $IsLast = $Index -eq ($Items.Count - 1)

$Branch = if ($IsLast) {
    [char]0x2514 + [char]0x2500 + [char]0x2500 + " "
}
else {
    [char]0x251C + [char]0x2500 + [char]0x2500 + " "
}        $Lines.Add("$Prefix$Branch$($Item.Name)")

        # Recursively inspect subdirectories.
        if ($Item.PSIsContainer) {
            $NextPrefix = if ($IsLast) {
    "$Prefix    "
}
else {
    "$Prefix$([char]0x2502)   "
}
            Add-DirectoryTree -Directory $Item.FullName -Prefix $NextPrefix -Lines $Lines
        }
    }
}

# Add the repository root and generate its directory tree.
$TreeLines.Add("Villestar-Infrastructure/")

Add-DirectoryTree -Directory $RepositoryRoot -Prefix "" -Lines $TreeLines

# Format the tree as a Markdown code block.
$NewSection = @(
    "# Repository Structure"
    ""
    '```text'
    ($TreeLines -join "`n")
    '```'
) -join "`n"

# Read the existing README content.
$ReadmeContent = Get-Content -LiteralPath $ReadmePath -Raw

# Locate the Repository Structure section.
$Pattern = '(?ms)^#{1,6}[ \t]+Repository Structure[ \t]*\r?\n.*?(?=^#{1,6}[ \t]+|\z)'
$Match = [regex]::Match($ReadmeContent, $Pattern)

# Stop if the section cannot be found.
if (-not $Match.Success) {
    throw "Could not find the Repository Structure section in README.md."
}

# Replace only the Repository Structure section.
$UpdatedReadme = $ReadmeContent.Substring(0, $Match.Index) +
    $NewSection +
    "`n`n" +
    $ReadmeContent.Substring($Match.Index + $Match.Length)

# Save the README using UTF-8 encoding.
[System.IO.File]::WriteAllText(
    $ReadmePath,
    $UpdatedReadme,
    [System.Text.UTF8Encoding]::new($false)
)

# Confirm successful completion.
Write-Host "Repository structure updated successfully." -ForegroundColor Green

