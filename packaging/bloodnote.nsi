; Bloodnote - per-user Windows installer (NSIS 3, Unicode, no admin required)
;
; Build from the repo root with scripts\package.ps1 (it runs scripts\build.ps1
; first, so dist\bloodnote.exe and dist\bloodnote.com exist). The installer:
;   * copies bloodnote.exe (GUI) and bloodnote.com (CLI/MCP) into
;     %LOCALAPPDATA%\Programs\Bloodnote
;   * writes an uninstaller and registers it under HKCU Uninstall
;   * adds a Start Menu folder with Bloodnote + Uninstall shortcuts
;   * appends the install folder to the per-user PATH (HKCU\Environment)
;   * adds "Open folder with Bloodnote" to the Explorer folder context menu
;     (HKCU\Software\Classes\Directory\shell\Bloodnote, no admin)
;
; Code signing is done by CI (SignPath Foundation) on the inner binaries
; before this script runs and on the produced setup .exe afterwards.

Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"
!include "WinMessages.nsh"
!include "StrFunc.nsh"

${StrStr}
${UnStrStr}
${UnStrRep}

!define APP_NAME "Bloodnote"
!define APP_VERSION "0.1.0"
!define APP_PUBLISHER "Bloodnote contributors"
!define MUI_ICON "..\assets\bloodnote.ico"
!define MUI_UNICON "..\assets\bloodnote.ico"
!define APP_EXE "bloodnote.exe"
!define APP_CLI "bloodnote.com"
!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}"

Name "${APP_NAME} ${APP_VERSION}"
OutFile "..\dist\Bloodnote-${APP_VERSION}-setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Bloodnote"
InstallDirRegKey HKCU "Software\${APP_NAME}" "InstallDir"
RequestExecutionLevel user
ShowInstDetails show
ShowUninstDetails show
SetCompressor /SOLID lzma

!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\${APP_EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Launch Bloodnote"
!define MUI_FINISHPAGE_SHOWREADME ""
!define MUI_WELCOMEPAGE_TITLE "${APP_NAME} ${APP_VERSION}"
!define MUI_WELCOMEPAGE_TEXT "Bloodnote is a local-first, Obsidian-compatible Markdown notes app for Windows.$\r$\n$\r$\nIt installs for your user account only (no administrator needed) into:$\r$\n$LOCALAPPDATA\Programs\Bloodnote$\r$\n$\r$\nYour notes stay as plain Markdown files in whichever folder you open."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section "Bloodnote (required)" SecMain
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "..\dist\${APP_EXE}"
  File "..\dist\${APP_CLI}"
  WriteUninstaller "$INSTDIR\uninstall.exe"

  WriteRegStr HKCU "Software\${APP_NAME}" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\${APP_NAME}" "Version" "${APP_VERSION}"

  WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "${APP_PUBLISHER}"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\${APP_EXE}"
  WriteRegStr HKCU "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1

  ; Start Menu shortcuts
  CreateDirectory "$SMPROGRAMS\${APP_NAME}"
  CreateShortCut "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}"
  CreateShortCut "$SMPROGRAMS\${APP_NAME}\Uninstall ${APP_NAME}.lnk" "$INSTDIR\uninstall.exe"

  ; Explorer context menu: "Open folder with Bloodnote" (per-user, no admin)
  WriteRegStr HKCU "Software\Classes\Directory\shell\Bloodnote" "" "Open folder with Bloodnote"
  WriteRegStr HKCU "Software\Classes\Directory\shell\Bloodnote" "Icon" "$INSTDIR\${APP_EXE},0"
  WriteRegStr HKCU "Software\Classes\Directory\shell\Bloodnote\command" "" '"$INSTDIR\${APP_EXE}" "%1"'
  WriteRegStr HKCU "Software\Classes\Directory\Background\shell\Bloodnote" "" "Open folder with Bloodnote"
  WriteRegStr HKCU "Software\Classes\Directory\Background\shell\Bloodnote" "Icon" "$INSTDIR\${APP_EXE},0"
  WriteRegStr HKCU "Software\Classes\Directory\Background\shell\Bloodnote\command" "" '"$INSTDIR\${APP_EXE}" "%V"'

  ; Add $INSTDIR to the per-user PATH exactly once
  ReadRegStr $0 HKCU "Environment" "Path"
  ${StrStr} $1 "$0" "$INSTDIR"
  ${If} $1 == ""
    ${If} $0 == ""
      WriteRegExpandStr HKCU "Environment" "Path" "$INSTDIR"
    ${Else}
      WriteRegExpandStr HKCU "Environment" "Path" "$0;$INSTDIR"
    ${EndIf}
    SendMessage ${HWND_BROADCAST} ${WM_SETTINGCHANGE} 0 "STR:Environment" /TIMEOUT=5000
  ${EndIf}
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\${APP_EXE}"
  Delete "$INSTDIR\${APP_CLI}"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"

  Delete "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk"
  Delete "$SMPROGRAMS\${APP_NAME}\Uninstall ${APP_NAME}.lnk"
  RMDir "$SMPROGRAMS\${APP_NAME}"

  DeleteRegKey HKCU "${UNINST_KEY}"
  DeleteRegKey HKCU "Software\${APP_NAME}"
  DeleteRegKey HKCU "Software\Classes\Directory\shell\Bloodnote"
  DeleteRegKey HKCU "Software\Classes\Directory\Background\shell\Bloodnote"

  ; Remove $INSTDIR from the per-user PATH if present
  ReadRegStr $0 HKCU "Environment" "Path"
  ${UnStrStr} $1 "$0" "$INSTDIR"
  ${If} $1 != ""
    ${UnStrRep} $2 "$0" "$INSTDIR;" ""
    ${UnStrRep} $3 "$2" ";$INSTDIR" ""
    ${UnStrRep} $4 "$3" "$INSTDIR" ""
    WriteRegExpandStr HKCU "Environment" "Path" "$4"
    SendMessage ${HWND_BROADCAST} ${WM_SETTINGCHANGE} 0 "STR:Environment" /TIMEOUT=5000
  ${EndIf}
SectionEnd
