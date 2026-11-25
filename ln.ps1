[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0)]
    [string]$Link,

    [Parameter(Mandatory, Position = 1)]
    [string]$Real,

    [ValidateSet('SymbolicLink', 'Symbolic', 'DirectoryJunction', 'Directory', 'Junction', 'HardLink', 'Hard')]
    [string]$LinkType = 'SymbolicLink'
)

$ErrorActionPreference = 'Stop'

# Normalise aliases to the ItemType values New-Item actually understands
$typeMap = @{
    SymbolicLink      = 'SymbolicLink'
    Symbolic          = 'SymbolicLink'
    Junction          = 'Junction'
    DirectoryJunction = 'Junction'
    Directory         = 'Junction'
    HardLink          = 'HardLink'
    Hard              = 'HardLink'
}
$itemType = $typeMap[$LinkType]

# Link: may be relative or absolute, and must not exist (it doesn't have to be resolvable)
$Link = $PSCmdlet.GetUnresolvedProviderPathFromPSPath($Link)

# Get-Item -Force also catches broken symlinks, which Test-Path reports as non-existent
if (Get-Item -LiteralPath $Link -Force -ErrorAction SilentlyContinue) {
    throw "Link path already exists: $Link"
}

$parent = Split-Path -Path $Link -Parent
if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
    throw "Parent directory does not exist: $parent"
}

# Real: must exist
if (-not (Test-Path -LiteralPath $Real)) {
    throw "Target does not exist: $Real"
}
$Real = (Resolve-Path -LiteralPath $Real).ProviderPath
$isDirectory = (Get-Item -LiteralPath $Real -Force).PSIsContainer

# Sanity-check target kind against link type
switch ($itemType) {
    'Junction' { if (-not $isDirectory) { throw "Junctions need a directory target: $Real" } }
    'HardLink' { if ($isDirectory)      { throw "Hard links need a file target: $Real" } }
}

if ($PSCmdlet.ShouldProcess($Link, "Create $itemType -> $Real")) {
    New-Item -ItemType $itemType -Path $Link -Value $Real
}
