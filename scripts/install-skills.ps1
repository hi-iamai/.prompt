[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Position = 0)]
    [string]$Skill = "all",

    [Parameter(Position = 1)]
    [string]$TargetDir = (Join-Path $HOME ".cursor/skills")
)

$repoRoot = Split-Path -Parent $PSScriptRoot
$skillsRoot = Join-Path $repoRoot "skills"

if (-not (Test-Path -LiteralPath $skillsRoot -PathType Container)) {
    throw "Skills directory does not exist: $skillsRoot"
}

$available = @(Get-ChildItem -LiteralPath $skillsRoot -Directory | Where-Object {
    Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md") -PathType Leaf
})

if ($Skill -eq "all") {
    $selected = $available
} else {
    $selected = @($available | Where-Object Name -eq $Skill)
    if ($selected.Count -eq 0) {
        $names = ($available.Name | Sort-Object) -join ", "
        throw "Unknown skill '$Skill'. Available skills: $names"
    }
}

if ($selected.Count -eq 0) {
    throw "No installable skills found in $skillsRoot"
}

$targetPath = [System.IO.Path]::GetFullPath($TargetDir)
foreach ($skillDirectory in $selected) {
    $destination = Join-Path $targetPath $skillDirectory.Name
    if (Test-Path -LiteralPath $destination) {
        throw "Destination already exists: $destination. No skills were installed."
    }
}

if ($PSCmdlet.ShouldProcess($targetPath, "Create skill directory")) {
    New-Item -ItemType Directory -Path $targetPath -Force | Out-Null
}

foreach ($skillDirectory in $selected) {
    $destination = Join-Path $targetPath $skillDirectory.Name
    if ($PSCmdlet.ShouldProcess($destination, "Create symbolic link to $($skillDirectory.FullName)")) {
        New-Item -ItemType SymbolicLink -Path $destination -Target $skillDirectory.FullName | Out-Null
        Write-Host "Installed $($skillDirectory.Name) -> $destination"
    }
}
