; Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
; SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
;
; The Windows installer, built by the release workflow with Inno Setup:
;   iscc /DVersion=0.1.1 packaging\windows\renkatsu.iss

#ifndef Version
  #define Version "0.0.0"
#endif

[Setup]
AppId={{6F2E7C1A-4B8D-4E2F-9A57-3C1D8B0E5A21}
AppName=Renkatsu Studio
AppVersion={#Version}
AppVerName=Renkatsu Studio {#Version}
AppPublisher=Mihnea Gîrbăcică (Mihnea8848)
AppPublisherURL=https://github.com/Mihnea8848/renkatsu
AppSupportURL=https://github.com/Mihnea8848/renkatsu/issues
DefaultDirName={autopf}\Renkatsu
DefaultGroupName=Renkatsu
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\renkatsu.exe
LicenseFile=..\..\LICENSE
SetupIconFile=renkatsu.ico
OutputDir=..\..\dist
OutputBaseFilename=Renkatsu-{#Version}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequiredOverridesAllowed=dialog

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "starter"; Description: "Download Starter Content: Characters && Clothing, Koikatsu's default characters as cards"; GroupDescription: "Content:"

[Files]
Source: "..\..\target\release\renkatsu.exe"; DestDir: "{app}"; Flags: ignoreversion
; Plays a project's game; the studio starts it too.
Source: "..\..\target\release\renkatsu-player.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\target\release\rk.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "renkatsu.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion
Source: "..\..\LICENSES\*"; DestDir: "{app}\LICENSES"; Flags: ignoreversion
Source: "..\..\README.md"; DestDir: "{app}"; Flags: ignoreversion
; The story scripts' Python: its DLLs beside the programs, its library in
; python (tools/python/bundle.sh).
Source: "..\..\target\release\package\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; The vanilla character content of Koikatsu and AiComi, built into
; Renkatsu: archives the release workflow puts in content\ with
; `rk package fetch-builtin --download-only`, packed already, and
; unpacked when Setup runs. Builds that are not releases go without them.
Source: "..\..\content\*.rkpkg"; DestDir: "{app}\content"; Flags: ignoreversion nocompression skipifsourcedoesntexist
Source: "..\..\content\builtin.toml"; DestDir: "{app}\content"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{group}\Renkatsu Studio"; Filename: "{app}\renkatsu.exe"; IconFilename: "{app}\renkatsu.ico"
Name: "{autodesktop}\Renkatsu Studio"; Filename: "{app}\renkatsu.exe"; IconFilename: "{app}\renkatsu.ico"; Tasks: desktopicon

[Run]
Filename: "{app}\rk.exe"; Parameters: "package install-builtin ""{app}\content"""; StatusMsg: "Unpacking the built-in characters..."; Flags: runhidden waituntilterminated
; Into the packages folder of the user who started Setup, not the
; administrator's.
Filename: "{app}\rk.exe"; Parameters: "package download starter-characters"; StatusMsg: "Downloading Starter Content: Characters and Clothing..."; Tasks: starter; Flags: runasoriginaluser waituntilterminated
Filename: "{app}\renkatsu.exe"; Description: "{cm:LaunchProgram,Renkatsu Studio}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; The content unpacked when Setup ran is no file Setup copied.
Type: filesandordirs; Name: "{app}\content"
