# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Installs Renkatsu with a finished setup over an installation of the
# setup Renkatsu had up to 0.4.3, starts what was installed, installs it
# again, opens the setup's window and removes Renkatsu.
#
#   packaging\windows\check-setup.ps1 SETUP PICTURE

param([string]$Setup, [string]$Picture)
$ErrorActionPreference = "Stop"

function Run([string]$Program, [string[]]$Arguments) {
    $p = Start-Process $Program $Arguments -Wait -PassThru -NoNewWindow `
        -RedirectStandardOutput out.txt -RedirectStandardError err.txt
    Get-Content out.txt, err.txt
    if ($p.ExitCode -ne 0) { throw "$Program $Arguments ended with $($p.ExitCode)" }
}
function Check([bool]$Right, [string]$What) {
    if (-not $Right) { throw "wrong: $What" }
}

$app = "$env:LOCALAPPDATA\Programs\Renkatsu"
$entry = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Renkatsu Studio"
$earlier = "Software\Microsoft\Windows\CurrentVersion\Uninstall\{6F2E7C1A-4B8D-4E2F-9A57-3C1D8B0E5A21}_is1"
$menu = "$([Environment]::GetFolderPath('Programs'))\Renkatsu Studio.lnk"

$iscc = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe"
if (-not (Test-Path $iscc)) { choco install innosetup -y --no-progress }
Run $iscc @("/Q", "/O$PWD", "/Fearlier", "$PSScriptRoot\earlier.iss")
Run ".\earlier.exe" @("/VERYSILENT", "/SUPPRESSMSGBOXES")
Check ((Test-Path "HKLM:\$earlier") -or (Test-Path "HKCU:\$earlier")) "the earlier setup installs"

Run $Setup @("--silent")
Check (-not ((Test-Path "HKLM:\$earlier") -or (Test-Path "HKCU:\$earlier"))) "the earlier version is gone"
Run "$app\rk.exe" @("python", "--bundled")
Run "$app\renkatsu-player.exe" @("--project", "$PSScriptRoot\..\check", "--headless", "--trust-once")
$target = (New-Object -ComObject WScript.Shell).CreateShortcut($menu).TargetPath
Check ($target -eq "$app\renkatsu.exe") "the Start menu leads to the studio, not to '$target'"
Check ((Get-ItemProperty $entry).InstallLocation -eq $app) "the list of apps knows the folder"

New-Item "$app\kept.txt" | Out-Null
Run $Setup @("--silent")

$window = Start-Process $Setup -PassThru
Start-Sleep 12
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bitmap = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
[System.Drawing.Graphics]::FromImage($bitmap).CopyFromScreen(0, 0, 0, 0, $bitmap.Size)
$bitmap.Save($Picture)
Check (-not $window.HasExited) "the window stays open"
$window.Kill()

# The uninstaller goes on in a copy of itself.
Run "$app\uninstall.exe" @("--uninstall", "--silent")
for ($i = 0; $i -lt 60 -and (Test-Path $entry); $i++) { Start-Sleep -Milliseconds 500 }
Check (-not (Test-Path $entry)) "the list of apps forgets Renkatsu"
Check (-not (Test-Path $menu)) "the Start menu forgets Renkatsu"
$left = (Get-ChildItem $app).Name
Check ("$left" -eq "kept.txt") "only the user's file stays, not: $left"
