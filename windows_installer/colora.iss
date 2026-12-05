; Installer di Pictura per Windows (Inno Setup 6)
#define AppVer GetEnv("COLORA_VERSION")
#if AppVer == ""
  #define AppVer "1.0.0"
#endif

[Setup]
AppId={{6F3C2A51-7B8E-4C1D-9A2F-C0102A000001}
AppName=Pictura
AppVersion={#AppVer}
AppPublisher=Pictura
DefaultDirName={autopf}\Pictura
DefaultGroupName=Pictura
DisableProgramGroupPage=yes
; Installazione senza diritti di amministratore (si può scegliere "per tutti" nella finestra)
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=Pictura-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\Pictura.exe

[Languages]
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Pictura"; Filename: "{app}\Pictura.exe"
Name: "{autodesktop}\Pictura"; Filename: "{app}\Pictura.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Pictura.exe"; Description: "{cm:LaunchProgram,Pictura}"; Flags: nowait postinstall skipifsilent
