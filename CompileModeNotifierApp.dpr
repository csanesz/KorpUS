program CompileModeNotifierApp;

{ Önálló EXE változat a Compile / Build Notifier-hez.

  A RAD Studio IDE PostBuild eseményéből hívva a projekt .dproj és a
  lefordított kimeneti fájl útvonalát kapja meg:

    CompileModeNotifierApp.exe "<PROJECTPATH>" "<OUTPUTPATH>" "[Config]" "[Platform]"

  Visszafelé kompatibilis módon 1 paraméterrel (<OUTPUTPATH> vagy <.dproj>)
  is elindul, és megkeresi a hozzá tartozó .dproj fájlt.

  Mivel a PostBuild esemény nem tudja megkülönböztetni a Compile és a
  Build műveletet, a választó ablakból a felhasználó indítja a közös
  CompileModeCore megfelelő ágát (RunCompileAction / RunBuildAction).

  Kilépési kód: 0 = lefutott / megszakítva, 1 = hiányzó paraméter. }

uses
  madExcept,
  madLinkDisAsm,
  madListHardware,
  madListProcesses,
  madListModules,
  System.SysUtils,
  System.IOUtils,
  Winapi.Windows,
  Vcl.Forms,
  CompileModeCore in '..\CompileModeCore.pas',
  CompileModeSettings in '..\CompileModeSettings.pas',
  CompileModeDatabase in '..\CompileModeDatabase.pas',
  CompileModeCrm in '..\CompileModeCrm.pas',
  GitSupport in '..\GitSupport.pas',
  CompileLogForm in '..\CompileLogForm.pas' {CompileLogForm},
  BuildCommitForm in '..\BuildCommitForm.pas' {BuildCommitForm},
  BuildActionForm in 'BuildActionForm.pas' {BuildActionForm};

{$R *.res}

var
  Param1, Param2, ConfigName, PlatformName: string;
  DprojFile, OutputFile: string;
  ProjSettings: TProjectRepoSettings;
  Info: TBuildInfo;
  SelectedMode: TBuildMode;
begin
  Application.Initialize;
  Application.Title := 'Compile / Build Notifier';

  Param1 := Trim(ParamStr(1));
  Param2 := Trim(ParamStr(2));
  ConfigName := Trim(ParamStr(3));
  PlatformName := Trim(ParamStr(4));

  if Param1 = '' then
  begin
    MessageBox(0,
      PChar('Haszn'#225'lat: CompileModeNotifierApp.exe "<PROJECTPATH>" "<OUTPUTPATH>" "[Config]" "[Platform]"'),
      'Compile / Build Notifier', MB_OK or MB_ICONWARNING);
    ExitCode := 1;
    Exit;
  end;

  if SameText(ExtractFileExt(Param1), '.dproj') and TFile.Exists(Param1) then
  begin
    DprojFile := Param1;
    OutputFile := Param2;
    if OutputFile = '' then
      OutputFile := DprojFile;
  end
  else
  begin
    OutputFile := Param1;
    if (Param2 <> '') and SameText(ExtractFileExt(Param2), '.dproj') and
       TFile.Exists(Param2) then
      DprojFile := Param2
    else
      DprojFile := FindDprojForPath(Param1);
  end;

  ProjSettings := Default(TProjectRepoSettings);
  if DprojFile <> '' then
    LoadProjectSettingsFromDproj(DprojFile, ProjSettings);

  Info := Default(TBuildInfo);
  Info.ProjectFileName := DprojFile;
  if DprojFile <> '' then
    Info.ProjectDir := ExtractFileDir(DprojFile)
  else
    Info.ProjectDir := ExtractFileDir(OutputFile);

  Info.ProjectName := Trim(ProjSettings.ProjectName);
  if (Info.ProjectName = '') and (DprojFile <> '') then
    Info.ProjectName := ChangeFileExt(ExtractFileName(DprojFile), '');
  if Info.ProjectName = '' then
    Info.ProjectName := ChangeFileExt(ExtractFileName(OutputFile), '');

  if (Trim(OutputFile) <> '') and (not TPath.IsPathRooted(OutputFile)) and
     (Info.ProjectDir <> '') then
    OutputFile := TPath.GetFullPath(TPath.Combine(Info.ProjectDir, OutputFile));
  Info.OutputFileName := OutputFile;
  Info.Config := ConfigName;
  Info.Platform := PlatformName;
  Info.Version := ReadVersionFromBinary(OutputFile);
  if (Info.Version = '') and (DprojFile <> '') then
    Info.Version := ReadProjectVersionFromDproj(DprojFile, ConfigName, PlatformName);
  if Info.Version = '' then
    Info.Version := '1.0.0.0';
  Info.Mode := bmUnknown;
  Info.Success := True;

  if SelectBuildAction(Info.ProjectName, Info.Version, Info.OutputFileName,
    SelectedMode) then
  begin
    Info.Mode := SelectedMode;
    if SelectedMode = bmBuild then
      RunBuildAction(Info)
    else
      RunCompileAction(Info);
  end;
end.
