; installer.nsi - installer for npp-exxos, an unofficial Notepad++ fork. Called by package.sh.
; Goes over an existing 64-bit Notepad++ (keeping settings, open tabs and plugins), or makes a new install.
Unicode true
SetCompressor /SOLID lzma
!include MUI2.nsh
!include x64.nsh

!define TITLE "npp-exxos ${VER} build ${BUILD}"
!define UNINST "Software\Microsoft\Windows\CurrentVersion\Uninstall\Notepad++"
Name "${TITLE}"
OutFile "${OUTFILE}"
InstallDir "$PROGRAMFILES64\Notepad++"
RequestExecutionLevel admin
BrandingText "Unofficial Notepad++ fork - github.com/exxosuk/npp-exxos"
VIProductVersion "${VER4}"
VIAddVersionKey ProductName "npp-exxos (unofficial Notepad++ fork)"
VIAddVersionKey FileDescription "npp-exxos installer"
VIAddVersionKey FileVersion "${VER}-${BUILD}"
VIAddVersionKey LegalCopyright "GPL v3. Notepad++ by Don Ho and contributors, changes by exxos"

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "This is an unofficial fork of Notepad++ with fixes for slow, removable and network drives. It is not made or supported by the Notepad++ team.$\r$\n$\r$\nIf Notepad++ is already installed, it is replaced by this version. Your settings, open tabs and plugins stay as they are.$\r$\n$\r$\nTo go back, run the official Notepad++ installer."
!define MUI_FINISHPAGE_RUN "$INSTDIR\notepad++.exe"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${APP}/LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

!macro CloseNpp un
Function ${un}CloseNpp
  again:
    FindWindow $0 "Notepad++"
    StrCmp $0 0 done
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Please close Notepad++, then click Retry." /SD IDCANCEL IDRETRY again
    Abort
  done:
FunctionEnd
!macroend
!insertmacro CloseNpp ""
!insertmacro CloseNpp "un."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "This needs 64-bit Windows." /SD IDOK
    Abort
  ${EndIf}
  SetRegView 64
  ReadRegStr $0 HKLM "Software\Notepad++" ""
  ${If} $0 != ""
  ${AndIf} ${FileExists} "$0\notepad++.exe"
  ${AndIf} $INSTDIR == "$PROGRAMFILES64\Notepad++"
    StrCpy $INSTDIR $0
  ${EndIf}
FunctionEnd

Section
  Call CloseNpp
  SetRegView 64
  SetShellVarContext all
  SetOutPath "$INSTDIR"
  File /r "${APP}/*"

  WriteRegStr HKLM "Software\Notepad++" "" "$INSTDIR"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\App Paths\notepad++.exe" "" "$INSTDIR\notepad++.exe"

  ; An official install keeps its own uninstaller, which also knows about its plugins and Explorer menu
  ${IfNot} ${FileExists} "$INSTDIR\uninstall.exe"
    WriteUninstaller "$INSTDIR\uninstall.exe"
    WriteRegStr HKLM "${UNINST}" "UninstallString" '"$INSTDIR\uninstall.exe"'
    WriteRegStr HKLM "${UNINST}" "DisplayIcon" "$INSTDIR\notepad++.exe"
    CreateShortCut "$SMPROGRAMS\Notepad++.lnk" "$INSTDIR\notepad++.exe"
  ${EndIf}
  WriteRegStr HKLM "${UNINST}" "DisplayName" "Notepad++ (npp-exxos unofficial, 64-bit)"
  WriteRegStr HKLM "${UNINST}" "DisplayVersion" "${VER}-${BUILD}"
SectionEnd

Section Uninstall
  Call un.CloseNpp
  SetRegView 64
  SetShellVarContext all
  ; Only what this installer put there. Settings in the user's profile are left alone.
  RMDir /r "$INSTDIR\autoCompletion"
  RMDir /r "$INSTDIR\functionList"
  RMDir /r "$INSTDIR\localization"
  RMDir /r "$INSTDIR\themes"
  RMDir /r "$INSTDIR\userDefineLangs"
  Delete "$INSTDIR\notepad++.exe"
  Delete "$INSTDIR\change.log"
  Delete "$INSTDIR\readme.txt"
  Delete "$INSTDIR\README-exxos.txt"
  Delete "$INSTDIR\LICENSE"
  Delete "$INSTDIR\disableNppAutoUpdate.xml"
  Delete "$INSTDIR\langs.model.xml"
  Delete "$INSTDIR\stylers.model.xml"
  Delete "$INSTDIR\tabContextMenu_example.xml"
  Delete "$INSTDIR\toolbarButtonsConf_example.xml"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\Notepad++.lnk"
  DeleteRegKey HKLM "${UNINST}"
  DeleteRegKey HKLM "Software\Notepad++"
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\App Paths\notepad++.exe"
SectionEnd
