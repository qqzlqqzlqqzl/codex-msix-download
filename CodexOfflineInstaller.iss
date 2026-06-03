#define MyAppName "Codex"
#define MyAppVersion "26.601.2237.0"
#define MyAppPublisher "OpenAI"
#define MyPackageName "OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0"
#define MyStageDir "D:\cx"
#define MyOutputDir "D:\codex-msix-download\dist"

[Setup]
AppId={{7F9BB88E-3C35-4D12-9F46-8E6545975C61}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\OpenAI\Codex
DefaultGroupName=Codex
DisableProgramGroupPage=yes
OutputDir={#MyOutputDir}
OutputBaseFilename=Codex-Offline-Installer-{#MyAppVersion}-x64
Compression=lzma2/ultra64
SolidCompression=yes
LZMAUseSeparateProcess=yes
LZMADictionarySize=65536
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
WizardStyle=modern
UninstallDisplayIcon={app}\app\Codex.exe
LicenseFile={#MyStageDir}\README-OFFLINE-INSTALLER.txt
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=Codex offline installer built from local installed application files

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"; Flags: unchecked
Name: "addtopath"; Description: "Add bundled Codex tools to the current user's PATH"; GroupDescription: "Command line:"

[Files]
Source: "{#MyStageDir}\p\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#MyStageDir}\README-OFFLINE-INSTALLER.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#MyStageDir}\manifest.json"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Codex"; Filename: "{app}\app\Codex.exe"; WorkingDir: "{app}\app"
Name: "{autodesktop}\Codex"; Filename: "{app}\app\Codex.exe"; WorkingDir: "{app}\app"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Environment"; ValueType: expandsz; ValueName: "Path"; ValueData: "{olddata};{app}\app\resources"; Check: NeedsAddPath(ExpandConstant('{app}\app\resources')); Tasks: addtopath

[Run]
Filename: "{app}\app\Codex.exe"; Description: "Launch Codex"; Flags: nowait postinstall skipifsilent

[Code]
function NeedsAddPath(PathToAdd: string): Boolean;
var
  CurrentPath: string;
begin
  if not RegQueryStringValue(HKCU, 'Environment', 'Path', CurrentPath) then
  begin
    Result := True;
    exit;
  end;

  Result := Pos(';' + Lowercase(PathToAdd) + ';', ';' + Lowercase(CurrentPath) + ';') = 0;
end;
