Unicode true
!include "MUI2.nsh"
Name "NeuralCord"
RequestExecutionLevel user
SetCompressor /SOLID lzma
!define PRODUCT "NeuralCord"
!define ICON "..\Source\apps\rustcord\assets\rustcord.ico"
!ifdef QA
OutFile "Setup-QA.exe"
InstallDir "$TEMP\AMBACROD-QA\App"
!define LINKS "$TEMP\AMBACROD-QA"
!define KEY "Software\AMBACRODInstallerQA\Personal"
!else
OutFile "..\Rilis\AMBACROD-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\NeuralCord"
!define LINKS "$SMPROGRAMS"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\AMBACROD"
!endif
!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define /file PERSONAL_VERSION "..\Source\apps\rustcord\personal-version.txt"
VIProductVersion "${PERSONAL_VERSION}"
VIAddVersionKey ProductName "${PRODUCT}"
VIAddVersionKey FileDescription "Installer NeuralCord"
VIAddVersionKey FileVersion "${PERSONAL_VERSION}"
VIAddVersionKey LegalCopyright "RustCord (c) 2026 VRonGitHub. NeuralCord personal edition."
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Indonesian"
Section
 SetShellVarContext current
 SetOutPath "$INSTDIR"
 StrCpy $R0 "NeuralCord.exe"
 IfFileExists "$INSTDIR\AMBACROD.exe" 0 +2
 StrCpy $R0 "AMBACROD.exe"
 File /oname=$R0 "AMBACROD.exe"
 File "Pembaruan.ps1"
 File /oname=package-version.txt "..\Source\apps\rustcord\personal-version.txt"
 File "release-public.xml"
 File "ClearVision-Comfy-Orange.theme.css"
 File "ClearVision-Comfy-Aqua.theme.css"
 !ifdef QA
 SetOutPath "$TEMP\AMBACROD-QA\Profile"
 !else
 SetOutPath "$APPDATA\AMBACROD\AMBACROD\config"
 !endif
 SetOverwrite off
 File /oname=rencord.json "default-theme.json"
 SetOverwrite on
 SetOutPath "$INSTDIR"
 File "..\Source\LICENSE"
 File "..\Source\THIRD_PARTY_NOTICES.md"
 SetOutPath "$INSTDIR\crates\voice"
 File "..\Source\crates\voice\NOTICE.md"
 File "..\Source\crates\voice\LICENSE-MIT"
 File "..\Source\crates\voice\LICENSE-APACHE"
 SetOutPath "$INSTDIR"
 WriteUninstaller "$INSTDIR\Uninstall.exe"
 Delete "${LINKS}\AMBACROD.lnk"
 CreateShortCut "${LINKS}\NeuralCord.lnk" "$INSTDIR\$R0" "" "$INSTDIR\$R0" 0
 WriteRegStr HKCU "${KEY}" "DisplayName" "${PRODUCT}"
 WriteRegStr HKCU "${KEY}" "DisplayVersion" "${PERSONAL_VERSION}"
 WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\$R0,0"
 WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
 WriteRegDWORD HKCU "${KEY}" "NoModify" 1
 WriteRegDWORD HKCU "${KEY}" "NoRepair" 1
SectionEnd
Section "Uninstall"
 Delete "${LINKS}\NeuralCord.lnk"
 SetShellVarContext current
 Delete "${LINKS}\AMBACROD.lnk"
 Delete "$INSTDIR\ClearVision-Comfy-Orange.theme.css"
 Delete "$INSTDIR\ClearVision-Comfy-Aqua.theme.css"
 Delete "$INSTDIR\NeuralCord.exe"
 Delete "$INSTDIR\AMBACROD.exe"
 Delete "$INSTDIR\Pembaruan.ps1"
 Delete "$INSTDIR\package-version.txt"
 Delete "$INSTDIR\release-public.xml"
 Delete "$INSTDIR\LICENSE"
 Delete "$INSTDIR\THIRD_PARTY_NOTICES.md"
 Delete "$INSTDIR\crates\voice\NOTICE.md"
 Delete "$INSTDIR\crates\voice\LICENSE-MIT"
 Delete "$INSTDIR\crates\voice\LICENSE-APACHE"
 RMDir "$INSTDIR\crates\voice"
 RMDir "$INSTDIR\crates"
 Delete "$INSTDIR\Uninstall.exe"
 RMDir "$INSTDIR"
 DeleteRegKey HKCU "${KEY}"
SectionEnd
