; Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
; SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
;
; Stands in for the setup Renkatsu had up to 0.4.3, for check-setup.ps1.

[Setup]
AppId={{6F2E7C1A-4B8D-4E2F-9A57-3C1D8B0E5A21}
AppName=Renkatsu Studio
AppVersion=0.4.3
DefaultDirName={autopf}\Renkatsu
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequiredOverridesAllowed=dialog

[Files]
Source: "renkatsu.ico"; DestDir: "{app}"; Flags: ignoreversion
