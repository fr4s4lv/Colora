; Installer di Colora per Windows (Inno Setup 6)
#define AppVer GetEnv("COLORA_VERSION")
#if AppVer == ""
  #define AppVer "1.0.0"
#endif

[Setup]
AppId={{6F3C2A51-7B8E-4C1D-9A2F-C0102A000001}
AppName=Colora
AppVersion={#AppVer}
AppPublisher=Colora
DefaultDirName={autopf}\Colora
DefaultGroupName=Colora
DisableProgramGroupPage=yes
; Installazione senza diritti di amministratore (si può scegliere "per tutti" nella finestra)
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=Colora-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\colora.exe

[Languages]
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Colora"; Filename: "{app}\colora.exe"
Name: "{autodesktop}\Colora"; Filename: "{app}\colora.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\colora.exe"; Description: "{cm:LaunchProgram,Colora}"; Flags: nowait postinstall skipifsilent
