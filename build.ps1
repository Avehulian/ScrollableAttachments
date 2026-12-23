[CmdletBinding()]
param(
    [string]$SPTPath = $env:SPT_PATH,
    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Release',
    [switch]$NoDeploy,
    [switch]$NoRestore,
    [switch]$NonInteractive
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

# --- locate the SPT 5.0.0 (IL2CPP) install -------------------------------------------------------
if ([string]::IsNullOrWhiteSpace($SPTPath)) {
    $SPTPath = 'C:\SPTarkov-5.0.0'
}

$SPTPath = $SPTPath.Trim().Trim('"')
if (-not (Test-Path -LiteralPath $SPTPath -PathType Container)) {
    throw "SPT 5.0.0 install not found at '$SPTPath'. Pass -SPTPath <path-to-your-SPT-install>."
}

$install = (Resolve-Path -LiteralPath $SPTPath -ErrorAction Stop).Path
Write-Host "Using SPT 5.0.0 install: $install"

# SPT 5.0.0 is an IL2CPP build: the plugin compiles against the Il2CppInterop assemblies the
# install generates, plus BepInEx 6 and the SPTushonka client helpers.
$requiredRefs = @(
    'BepInEx\core\BepInEx.Unity.IL2CPP.dll',
    'BepInEx\core\BepInEx.Core.dll',
    'BepInEx\core\0Harmony.dll',
    'BepInEx\core\Il2CppInterop.Runtime.dll',
    'BepInEx\interop\Assembly-CSharp.dll',
    'BepInEx\interop\UnityEngine.CoreModule.dll',
    'BepInEx\interop\UnityEngine.UI.dll',
    'BepInEx\plugins\sptushonka\SPTushonka.Reflection.dll'
)

foreach ($ref in $requiredRefs) {
    $refPath = Join-Path $install $ref
    if (-not (Test-Path -LiteralPath $refPath -PathType Leaf)) {
        throw "Reference assembly '$ref' is missing from $install. Point -SPTPath at a complete SPT 5.0.0 install."
    }
}

# --- build --------------------------------------------------------------------------------------
$dotnetCommand = Get-Command dotnet -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($null -eq $dotnetCommand) {
    throw 'The .NET SDK was not found. Install the .NET 10 SDK, reopen the terminal, then run build.cmd again.'
}

$installedSdks = @(& $dotnetCommand.Source --list-sdks)
if ($LASTEXITCODE -ne 0 -or $installedSdks.Count -eq 0) {
    throw 'No .NET SDK is available. Install the .NET 10 SDK (not just the runtime), then run build.cmd again.'
}

# Forward slashes preserve filesystem roots and avoid PowerShell 5.1 escaping
# a closing native-argument quote when a spaced path ends in a backslash.
$msbuildPath = $install.Replace('\', '/')
$buildArguments = @(
    'build',
    (Join-Path $repoRoot 'ScrollableAttachments\ScrollableAttachments.csproj'),
    '--configuration',
    $Configuration,
    "-p:SPTPath=$msbuildPath"
)

if (-not $NoDeploy) {
    $buildArguments += '-p:DeployToSpt=true'
}

if ($NoRestore) {
    $buildArguments += '--no-restore'
}

& $dotnetCommand.Source @buildArguments
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
