; Setup di G-Helper (Inno Setup 6). Installa l'exe originale firmato, che la pipeline scarica in dist\GHelper.exe:
;   ISCC /DAppVersion=0.291-fork /DFileVersion=0.291.0.1 /DDotNetMajor=10 installer\GHelper.iss
#if !defined(AppVersion) || !defined(FileVersion) || !defined(DotNetMajor)
  #error Passa /DAppVersion, /DFileVersion e /DDotNetMajor
#endif

[Setup]
AppId={{A3F0B9D2-57C4-4E1B-8B7E-2C9D4A61F0E5}
AppName=G-Helper
AppVersion={#AppVersion}
AppVerName=G-Helper {#AppVersion}
AppPublisher=vinciraia99 (setup non ufficiale di seerge/g-helper)
AppPublisherURL=https://github.com/vinciraia99/g-helper-setup
AppSupportURL=https://github.com/vinciraia99/g-helper-setup/issues
AppUpdatesURL=https://github.com/vinciraia99/g-helper-setup/releases
VersionInfoVersion={#FileVersion}
VersionInfoTextVersion={#AppVersion}
; Sempre in Program Files, scrivibile solo dagli amministratori: G-Helper registra un'attivita' (GHelperCharge) che avvia
; questo exe come SYSTEM, quindi chi potesse sostituirlo otterrebbe il controllo del PC.
PrivilegesRequired=admin
DefaultDirName={autopf}\GHelper
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
LicenseFile=..\LICENSE
SetupIconFile=..\app\favicon.ico
UninstallDisplayIcon={app}\GHelper.exe
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
OutputDir=..\dist
OutputBaseFilename=GHelper-{#AppVersion}-Setup

[Languages]
Name: "it"; MessagesFile: "compiler:Languages\Italian.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
it.DotNet=Installazione di .NET Desktop Runtime {#DotNetMajor}...
en.DotNet=Installing .NET Desktop Runtime {#DotNetMajor}...
it.DotNetFailed=Non è stato possibile installare .NET Desktop Runtime {#DotNetMajor}, necessario a G-Helper.%n%nPuoi installarlo da https://dotnet.microsoft.com/download/dotnet/{#DotNetMajor}.0%n%n%1
en.DotNetFailed=.NET Desktop Runtime {#DotNetMajor}, which G-Helper needs, could not be installed.%n%nYou can get it from https://dotnet.microsoft.com/download/dotnet/{#DotNetMajor}.0%n%n%1

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\dist\GHelper.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\G-Helper"; Filename: "{app}\GHelper.exe"
Name: "{autodesktop}\G-Helper"; Filename: "{app}\GHelper.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\GHelper.exe"; Description: "{cm:LaunchProgram,G-Helper}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallDelete]
; Resto di un aggiornamento integrato interrotto (app\AutoUpdate).
Type: files; Name: "{app}\GHelper.zip"

[Code]
procedure RunPowerShell(Command: String);
var
  Code: Integer;
begin
  Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), '-NoProfile -ExecutionPolicy Bypass -Command "' + Command + '"',
       '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

{ Chiede a G-Helper di uscire con il suo evento (app\Helpers\ProcessHelper.cs) e aspetta al massimo 5 secondi. }
procedure StopGHelper;
begin
  RunPowerShell('try { [void][Threading.EventWaitHandle]::OpenExisting(''Global\GHelperApp-Exit'').Set() } catch { }; ' +
                'for ($i = 0; $i -lt 50 -and (Get-Process GHelper -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 100 }');
end;

function DotNetMissing: Boolean;
var
  Found: TFindRec;
begin
  Result := not FindFirst(ExpandConstant('{commonpf64}\dotnet\shared\Microsoft.WindowsDesktop.App\{#DotNetMajor}.*'), Found);
  if not Result then
    FindClose(Found);
end;

procedure InstallDotNet;
var
  Code: Integer;
  Error: String;
begin
  WizardForm.PreparingLabel.Caption := CustomMessage('DotNet');
  WizardForm.PreparingLabel.Visible := True;
  WizardForm.Refresh;
  Error := '';
  try
    DownloadTemporaryFile('https://aka.ms/dotnet/{#DotNetMajor}.0/windowsdesktop-runtime-win-x64.exe', 'windowsdesktop-runtime.exe', '', nil);
    if not Exec(ExpandConstant('{tmp}\windowsdesktop-runtime.exe'), '/install /quiet /norestart', '', SW_HIDE, ewWaitUntilTerminated, Code) then
      Error := SysErrorMessage(Code)
    else if (Code <> 0) and (Code <> 3010) and (Code <> 1641) then
      Error := 'Exit code ' + IntToStr(Code)
    else if DotNetMissing then
      Error := 'Microsoft.WindowsDesktop.App {#DotNetMajor}';
  except
    Error := GetExceptionMessage;
  end;
  if Error <> '' then begin
    Log('.NET: ' + Error);
    SuppressibleMsgBox(FmtMessage(CustomMessage('DotNetFailed'), [Error]), mbError, MB_OK, IDOK);
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  StopGHelper;
  if DotNetMissing then
    InstallDotNet;
end;

{ Le attivita' pianificate di G-Helper (app\Helpers\Startup.cs) vanno tolte, ma solo se avviano questa copia. }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Exe: String;
begin
  if CurUninstallStep = usUninstall then begin
    StopGHelper;
    Exe := ExpandConstant('{app}\GHelper.exe');
    StringChangeEx(Exe, '''', '''''', True);
    RunPowerShell('Get-ScheduledTask -TaskPath ''\'' | Where-Object { $_.TaskName -like ''GHelper*'' -and ' +
                  '($_.Actions | Where-Object { $_.Execute -and $_.Execute.Trim([char]34) -eq ''' + Exe + ''' }) } | ' +
                  'Unregister-ScheduledTask -Confirm:$false');
  end;
end;
