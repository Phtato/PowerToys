# Copyright (c) Microsoft Corporation
# Licensed under the MIT license.

# Run in a VS 2026 x64 developer shell after build-essentials and submodule initialization.
param(
    [string]$Compiler = 'ISCC.exe',
    [ValidatePattern('^[0-9]+\.[0-9]+\.[0-9]+-preview\.[0-9]+$')]
    [string]$Version = '0.1.0-preview.1',
    [switch]$PackageOnly
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$previousImport = $env:ForceImportBeforeCppTargets
Push-Location $repo
try {
    if (!(Test-Path 'deps\ECDICT\ecdict.csv')) {
        throw 'Run git submodule update --init --depth 1 -- deps/ECDICT before building.'
    }

    if (!$PackageOnly) {
        $env:ForceImportBeforeCppTargets = "$PSScriptRoot\Distribution.targets"
        & .\tools\build\build.cmd -Platform x64 -Configuration Release -Path . /p:BuildTests=false /p:PhtatoDistribution=true
        if ($LASTEXITCODE) { throw "PowerToys build failed ($LASTEXITCODE)" }
    }

    $bin = "$repo\x64\Release"
    $modules = Select-String -LiteralPath 'src\runner\main.cpp' -Pattern '^\s*\{\s*L"[^"]+",\s*L"([^"]+\.dll)"' |
        ForEach-Object { $_.Matches[0].Groups[1].Value.Replace('\\', '\') }
    if (!$modules) { throw 'No Runner modules found' }
    foreach ($file in @('PowerToys.exe', 'WinUI3Apps\PowerToys.Settings.exe', 'WinUI3Apps\CmdPal\Microsoft.CmdPal.UI.exe',
            'WinUI3Apps\CmdPal\EnglishChinese\LICENSE.txt', 'WinUI3Apps\CmdPal\EnglishChinese\he.tsv') + $modules) {
        if (!(Test-Path -LiteralPath "$bin\$file" -PathType Leaf)) { throw "Missing $file" }
    }

    $module = [Text.Encoding]::Unicode.GetString([IO.File]::ReadAllBytes("$bin\PowerToys.CmdPalModuleInterface.dll"))
    if (!$module.Contains('Phtato.PowerToys.CmdPal.Exit')) { throw 'Build with PhtatoDistribution=true first' }
    $fileVersion = $Version.Replace('-preview.', '.')
    & $Compiler /Q "/DVersion=$Version" "/DFileVersion=$fileVersion" "$PSScriptRoot\PowerToys.iss"
    if ($LASTEXITCODE) { throw "Installer build failed ($LASTEXITCODE)" }
}
finally {
    $env:ForceImportBeforeCppTargets = $previousImport
    Pop-Location
}
