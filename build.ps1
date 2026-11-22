[CmdletBinding()]
param(
    [string]$SPTPath = $env:SPT_PATH,
    [string]$RefsZip,
    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Release',
    [switch]$NoRestore,
    [switch]$NonInteractive
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$refsDir = Join-Path $repoRoot 'Refs'

# --- stage the SPT 4.1.6 managed reference assemblies -------------------------------------------
$haveRefs = Test-Path -LiteralPath (Join-Path $refsDir 'Assembly-CSharp.dll')

if (-not $haveRefs) {
    if ([string]::IsNullOrWhiteSpace($RefsZip)) {
        $defaultZip = Join-Path $repoRoot 'client-refs.zip'
        if (Test-Path -LiteralPath $defaultZip -PathType Leaf) {
            $RefsZip = $defaultZip
        }
    }

    New-Item -ItemType Directory -Force -Path $refsDir | Out-Null

    if (-not [string]::IsNullOrWhiteSpace($RefsZip)) {
        $resolvedZip = (Resolve-Path -LiteralPath $RefsZip -ErrorAction Stop).Path
        Write-Host "Staging SPT 4.1.6 reference assemblies from $resolvedZip"
        Expand-Archive -LiteralPath $resolvedZip -DestinationPath $refsDir -Force
    }
    elseif (-not [string]::IsNullOrWhiteSpace($SPTPath)) {
        $install = (Resolve-Path -LiteralPath $SPTPath.Trim().Trim('"') -ErrorAction Stop).Path
        Write-Host "Staging SPT 4.1.6 reference assemblies from $install"
        Copy-Item -Path (Join-Path $install 'EscapeFromTarkov_Data\Managed\*.dll') -Destination $refsDir -Force
        Copy-Item -Path (Join-Path $install 'BepInEx\core\*.dll') -Destination $refsDir -Force
        Copy-Item -Path (Join-Path $install 'BepInEx\plugins\spt\*.dll') -Destination $refsDir -Force
    }
    else {
        throw 'No SPT 4.1.6 reference assemblies found. Pass -RefsZip <client-refs.zip>, place client-refs.zip in the repo root, or pass -SPTPath <SPT 4.1.6 install>.'
    }
}

$requiredRefs = @(
    'Assembly-CSharp.dll',
    'BepInEx.dll',
    '0Harmony.dll',
    'spt-reflection.dll',
    'Sirenix.Serialization.dll',
    'UnityEngine.dll',
    'UnityEngine.CoreModule.dll',
    'UnityEngine.UI.dll',
    'UnityEngine.UIModule.dll'
)

foreach ($ref in $requiredRefs) {
    $refPath = Join-Path $refsDir $ref
    if (-not (Test-Path -LiteralPath $refPath -PathType Leaf)) {
        throw "Reference assembly '$ref' is missing from $refsDir. Re-stage the SPT 4.1.6 refs (-RefsZip / -SPTPath)."
    }
}

# --- build --------------------------------------------------------------------------------------
$dotnetCommand = Get-Command dotnet -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($null -eq $dotnetCommand) {
    throw 'The .NET SDK was not found. Install the .NET SDK, reopen the terminal, then run build.cmd again.'
}

$installedSdks = @(& $dotnetCommand.Source --list-sdks)
if ($LASTEXITCODE -ne 0 -or $installedSdks.Count -eq 0) {
    throw 'No .NET SDK is available. Install the .NET SDK (not just the runtime), then run build.cmd again.'
}

# Forward slashes preserve filesystem roots and avoid PowerShell 5.1 escaping
# a closing native-argument quote when a spaced path ends in a backslash.
$msbuildRefsDir = $refsDir.Replace('\', '/')
$buildArguments = @(
    'build',
    (Join-Path $repoRoot 'ScrollableAttachments\ScrollableAttachments.csproj'),
    '--configuration',
    $Configuration,
    "-p:RefsDir=$msbuildRefsDir"
)

if (-not [string]::IsNullOrWhiteSpace($SPTPath)) {
    $resolvedSptPath = (Resolve-Path -LiteralPath $SPTPath.Trim().Trim('"') -ErrorAction Stop).Path
    $buildArguments += "-p:SPTPath=$($resolvedSptPath.Replace('\', '/'))"
}

if ($NoRestore) {
    $buildArguments += '--no-restore'
}

& $dotnetCommand.Source @buildArguments
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
