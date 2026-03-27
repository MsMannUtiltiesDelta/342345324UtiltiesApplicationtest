; NSIS Installer for RustCraft
; This script creates a Windows installer for the RustCraft MCPE port

; Unicode support
Unicode True

; Modern UI
!include "MUI2.nsh"

; Basic metadata
!define PRODUCT_NAME "RustCraft"
!define PRODUCT_VERSION "0.1.0"
!define PRODUCT_PUBLISHER "RustCraft Contributors"
!define PRODUCT_WEB_SITE "https://github.com"
!define PRODUCT_DIR_REGKEY "Software\Microsoft\Windows\CurrentVersion\App Paths\rustcraft.exe"
!define PRODUCT_UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT_NAME}"
!define PRODUCT_UNINST_ROOT_KEY "HKLM"

; Check for required paths
!ifndef BINDIR
  !define BINDIR "dist\rustcraft.exe"
!endif

!ifndef DATADIR
  !define DATADIR "dist\data"
!endif

!ifndef OUTFILE
  !define OUTFILE "rustcraft-windows-x86_64-installer.exe"
!endif

; Installer and output settings
Name "${PRODUCT_NAME} ${PRODUCT_VERSION}"
OutFile "${OUTFILE}"
InstallDir "$PROGRAMFILES\RustCraft"
ShowInstDetails show
ShowUnInstDetails show

; Variables
Var StartMenuFolder

; MUI Settings
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_STARTMENU Application $StartMenuFolder
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_WELCOME
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

; Language
!insertmacro MUI_LANGUAGE "English"

; Macros to handle file existence
!macro CheckFileExists FilePath FileVar
  IfFileExists "${FilePath}" +2 0
  StrCpy ${FileVar} "NOT_FOUND"
!macroend

; Installer sections
Section "Install"
  SetOutPath "$INSTDIR"
  
  ; Copy binary and data
  File /r "${BINDIR}"
  File /r "${DATADIR}"
  
  ; Create program shortcuts
  !insertmacro MUI_STARTMENU_WRITE_BEGIN Application
    CreateDirectory "$SMPROGRAMS\$StartMenuFolder"
    CreateShortCut "$SMPROGRAMS\$StartMenuFolder\RustCraft.lnk" "$INSTDIR\rustcraft.exe"
    CreateShortCut "$SMPROGRAMS\$StartMenuFolder\Uninstall RustCraft.lnk" "$INSTDIR\uninstall.exe"
  !insertmacro MUI_STARTMENU_WRITE_END
  
  ; Desktop shortcut (optional)
  CreateShortCut "$DESKTOP\RustCraft.lnk" "$INSTDIR\rustcraft.exe"
  
  ; Create uninstaller
  WriteUninstaller "$INSTDIR\uninstall.exe"
  
  ; Registry entries
  WriteRegStr ${PRODUCT_UNINST_ROOT_KEY} "${PRODUCT_UNINST_KEY}" "DisplayName" "${PRODUCT_NAME} ${PRODUCT_VERSION}"
  WriteRegStr ${PRODUCT_UNINST_ROOT_KEY} "${PRODUCT_UNINST_KEY}" "UninstallString" "$INSTDIR\uninstall.exe"
  WriteRegStr ${PRODUCT_UNINST_ROOT_KEY} "${PRODUCT_UNINST_KEY}" "DisplayVersion" "${PRODUCT_VERSION}"
  WriteRegStr ${PRODUCT_UNINST_ROOT_KEY} "${PRODUCT_UNINST_KEY}" "Publisher" "${PRODUCT_PUBLISHER}"
  WriteRegStr ${PRODUCT_UNINST_ROOT_KEY} "${PRODUCT_UNINST_KEY}" "URLInfoAbout" "${PRODUCT_WEB_SITE}"
SectionEnd

; Uninstaller section
Section "Uninstall"
  ; Remove shortcuts
  !insertmacro MUI_STARTMENU_GETFOLDER Application $StartMenuFolder
  RMDir /r "$SMPROGRAMS\$StartMenuFolder"
  Delete "$DESKTOP\RustCraft.lnk"
  
  ; Remove program files and data
  RMDir /r "$INSTDIR\data"
  Delete "$INSTDIR\rustcraft.exe"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  
  ; Remove registry entries
  DeleteRegKey ${PRODUCT_UNINST_ROOT_KEY} "${PRODUCT_UNINST_KEY}"
SectionEnd
