# Copyright (c) Microsoft Corporation
# Licensed under the MIT license.

# Extract through the actual installer without registering an uninstaller, creating
# shortcuts, or starting a second PowerToys instance on a development machine.
param(
    [Parameter(Mandatory)][string]$Installer,
    [Parameter(Mandatory)][string]$Destination
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$path = (Resolve-Path -LiteralPath $Installer).Path
if (!(Test-Path -LiteralPath $path -PathType Leaf) -or (Test-Path -LiteralPath $Destination)) {
    throw 'Supply the installer executable and a new verification directory.'
}

$Destination = [IO.Path]::GetFullPath($Destination)
$arguments = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/VERIFY=1', "/DIR=""$Destination""")
$process = Start-Process -FilePath $path -ArgumentList $arguments -WindowStyle Hidden -Wait -PassThru
if ($process.ExitCode) { throw "Installation failed ($($process.ExitCode))" }

$modules = Select-String -LiteralPath "$repo\src\runner\main.cpp" -Pattern '^\s*\{\s*L"[^"]+",\s*L"([^"]+\.dll)"' |
    ForEach-Object { $_.Matches[0].Groups[1].Value.Replace('\\', '\') }
if (!$modules) { throw 'No Runner modules found' }
$cmdpal = 'WinUI3Apps\CmdPal'
$required = @('PowerToys.exe', 'WinUI3Apps\PowerToys.Settings.exe', "$cmdpal\Microsoft.CmdPal.UI.exe",
    "$cmdpal\Microsoft.CmdPal.UI.dll", "$cmdpal\Microsoft.CmdPal.Ext.WindowWalker.dll",
    "$cmdpal\Microsoft.CmdPal.Ext.WebSearch.dll", "$cmdpal\EnglishChinese\LICENSE.txt") + $modules
foreach ($file in $required) {
    $built = (Get-FileHash -LiteralPath "$repo\x64\Release\$file").Hash
    if ((Get-FileHash -LiteralPath "$Destination\$file").Hash -ne $built) { throw "Mismatch in $file" }
}

$pri = (Get-FileHash -LiteralPath "$repo\x64\Release\$cmdpal\Microsoft.CmdPal.UI.pri").Hash
if ((Get-FileHash -LiteralPath "$Destination\$cmdpal\resources.pri").Hash -ne $pri) {
    throw 'The Command Palette resource index is missing or stale'
}

$buckets = Get-ChildItem "$repo\x64\Release\$cmdpal\EnglishChinese" -Filter '*.tsv'
if (!$buckets) { throw 'Dictionary was not built' }
foreach ($bucket in $buckets) {
    $actual = (Get-FileHash -LiteralPath "$Destination\$cmdpal\EnglishChinese\$($bucket.Name)").Hash
    if ($actual -ne (Get-FileHash -LiteralPath $bucket.FullName).Hash) { throw "Mismatch in $($bucket.Name)" }
}

$unexpected = Get-ChildItem -LiteralPath $Destination -File -Recurse |
    Where-Object { $_.Extension -in '.pdb', '.pfx', '.key', '.msix', '.appxrecipe', '.lib' -or $_.Name -eq 'settings.json' }
if ($unexpected) { throw "Unexpected payload files: $($unexpected.FullName)" }
Write-Host "Verified $($modules.Count) Runner modules and $($buckets.Count) dictionary files."
