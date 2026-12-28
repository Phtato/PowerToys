; Copyright (c) Microsoft Corporation
; Licensed under the MIT license.
#ifndef Version
#define Version "0.1.0-preview.1"
#define FileVersion "0.1.0.1"
#endif
#define Product "PowerToys - Phtato Preview"
#define ReleaseDir "..\..\x64\Release"
#define CRT GetEnv("VCToolsRedistDir") + "x64\Microsoft.VC145.CRT"

[Setup]
AppId={{695AE02E-543A-456C-8C69-88E6A19B0441}
AppName={#Product}
AppVersion={#Version}
AppPublisher=Phtato
AppPublisherURL=https://github.com/Phtato/PowerToys
AppUpdatesURL=https://github.com/Phtato/PowerToys/releases
VersionInfoVersion={#FileVersion}
VersionInfoCompany=Phtato
VersionInfoDescription=Unofficial PowerToys x64 preview installer
DefaultDirName={localappdata}\Programs\Phtato\PowerToys
DisableDirPage=no
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.19041
OutputDir=..\..\artifacts\Phtato
OutputBaseFilename=Phtato-PowerToys-{#Version}-x64-Setup
Compression=lzma2/fast
SolidCompression=yes
UninstallDisplayIcon={app}\PowerToys.exe
Uninstallable=not IsVerification
CloseApplications=no
RestartApplications=no
SetupLogging=no
InfoBeforeFile=Preview.txt

[Files]
Source: "{#ReleaseDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs; Excludes: "tests,TemporaryBuild,StylesReportTool,AppPackages,SparsePackages,CmdPalExtensions\SamplePagesExtension,*.pdb,*.exp,*.lib,*.ilk,*.lastcodeanalysissucceeded,*.msix,*.msixbundle,*.appxrecipe,AppxManifest.xml,AppxBlockMap.xml,*.pfx,*.cer,*.key,*.user,*.log,*.obj,*.tlog,*.iobj,*.ipdb"
; WinUI locates the unpackaged PRI by executable name. ResourceLoaderInstance also opens resources.pri.
Source: "{#ReleaseDir}\WinUI3Apps\CmdPal\Microsoft.CmdPal.UI.pri"; DestDir: "{app}\WinUI3Apps\CmdPal"; DestName: "resources.pri"; Flags: ignoreversion
Source: "{#CRT}\*.dll"; DestDir: "{app}"; Flags: onlyifdoesntexist
Source: "{#CRT}\*.dll"; DestDir: "{app}\WinUI3Apps"; Flags: onlyifdoesntexist
Source: "{#CRT}\*.dll"; DestDir: "{app}\WinUI3Apps\CmdPal"; Flags: onlyifdoesntexist
Source: "..\..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\NOTICE.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "Preview.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\{#Product}"; Filename: "{app}\PowerToys.exe"; WorkingDir: "{app}"; Check: not IsVerification
Name: "{userprograms}\Command Palette - Phtato"; Filename: "{app}\WinUI3Apps\CmdPal\Microsoft.CmdPal.UI.exe"; WorkingDir: "{app}\WinUI3Apps\CmdPal"; Check: not IsVerification

[Run]
Filename: "{app}\PowerToys.exe"; WorkingDir: "{app}"; Description: "Start {#Product}"; Flags: nowait postinstall skipifsilent

[Code]
function IsVerification: Boolean;
begin
  Result := WizardSilent and (ExpandConstant('{param:VERIFY|0}') = '1');
end;
