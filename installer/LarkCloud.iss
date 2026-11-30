; Installer for Lark Cloud Drive: LarkCloud.exe + IT's config.json in one file staff can double-click.
; Built by scripts\build.bat (needs Inno Setup 6). Output: dist\LarkCloud-Setup.exe
;
; The installer contains the real config.json (with app_secret). Share it only inside the company,
; never on the public GitHub release. The GitHub release holds only LarkCloud.exe, for the auto-updater.
;
; Installs per person, by default into %LOCALAPPDATA%\Programs\LarkCloud: no admin rights needed.
; People can pick another folder, but only one they can write to (so the auto-updater can swap
; LarkCloud.exe): Program Files and other protected folders are refused on the folder page.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef DistDir
  #define DistDir "..\dist\LarkCloud"
#endif

[Setup]
AppId={{1D4A8C50-7D64-4435-B29C-CCCCCC54FC1D}
AppName=Lark Cloud Drive
AppVersion={#AppVersion}
AppVerName=Lark Cloud Drive
AppPublisher=Revion Land IT
DefaultDirName={localappdata}\Programs\LarkCloud
PrivilegesRequired=lowest
DisableDirPage=no
UsePreviousAppDir=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
CloseApplications=no
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
WizardStyle=modern
SetupIconFile=..\src\LarkCloud.App\Assets\app.ico
UninstallDisplayIcon={app}\LarkCloud.exe
UninstallDisplayName=Lark Cloud Drive
OutputDir=..\dist
OutputBaseFilename=LarkCloud-Setup
Compression=lzma2
SolidCompression=yes

[Files]
; No ignoreversion on the exe: if the auto-updater already put a newer LarkCloud.exe here, an older installer keeps it.
Source: "{#DistDir}\LarkCloud.exe"; DestDir: "{app}"
Source: "{#DistDir}\config.json"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Lark Cloud Drive"; Filename: "{app}\LarkCloud.exe"

[Run]
Filename: "{app}\LarkCloud.exe"; Description: "Open Lark Cloud Drive"; Flags: nowait postinstall

[UninstallDelete]
Type: files; Name: "{app}\LarkCloud.exe.old"
Type: files; Name: "{app}\LarkCloud.exe.new"

[Code]
procedure CloseApp();
var
  rc: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/im LarkCloud.exe /f', '', SW_HIDE, ewWaitUntilTerminated, rc);
  Sleep(1500);
end;

// True when this Windows user can create files in Dir (creating it if needed). A folder created
// only for the test is removed again.
function CanWrite(Dir: String): Boolean;
var
  Existed: Boolean;
  Probe: String;
begin
  Existed := DirExists(Dir);
  Result := Existed or ForceDirectories(Dir);
  if not Result then Exit;
  Probe := AddBackslash(Dir) + 'larkcloud-write-test.tmp';
  Result := SaveStringToFile(Probe, 'x', False);
  if Result then DeleteFile(Probe);
  if not Existed then RemoveDir(Dir);
end;

function IsUnder(Dir, Parent: String): Boolean;
begin
  Dir := Lowercase(AddBackslash(Dir));
  Parent := Lowercase(AddBackslash(Parent));
  Result := Copy(Dir, 1, Length(Parent)) = Parent;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Dir: String;
begin
  Result := True;
  if CurPageID <> wpSelectDir then Exit;
  Dir := WizardDirValue;
  if IsUnder(Dir, ExpandConstant('{%USERPROFILE}\Lark Cloud')) then
  begin
    MsgBox('Please choose a folder outside "Lark Cloud". That folder is where your Lark files appear, so the app can''t live there.', mbError, MB_OK);
    Result := False;
  end
  else if not CanWrite(Dir) then
  begin
    MsgBox('You can''t save files in this folder, so Lark Cloud Drive couldn''t update itself there.' + #13#10#13#10 +
      'Please choose a folder in your own user folder, for example the one suggested.', mbError, MB_OK);
    Result := False;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  CloseApp();
  Result := '';
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    CloseApp();
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'LarkCloud');
  end;
end;
