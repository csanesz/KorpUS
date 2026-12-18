unit BuildActionForm;

{ Az EXE változat választó ablaka.

  A post-build eseményből indított EXE nem tudhatja, hogy Compile vagy
  Build történt, ezért itt a felhasználó választja ki a műveletet.
  A két gomb a közös CompileModeCore unit megfelelő ágát hívja meg
  (RunCompileAction / RunBuildAction).

  Ez a unit csak az EXE projektben van benne, a package nem
  használja (ott a mód automatikusan ismert). }

interface

uses
  System.Classes, Vcl.Controls, Vcl.StdCtrls, Vcl.Forms,
  CompileModeCore;

type
  TBuildActionForm = class(TForm)
    InfoLabel: TLabel;
    TargetLabel: TLabel;
    CompileButton: TButton;
    BuildButton: TButton;
    CancelButton: TButton;
    procedure FormCreate(Sender: TObject);
    procedure CompileButtonClick(Sender: TObject);
    procedure BuildButtonClick(Sender: TObject);
  private
    FSelectedMode: TBuildMode;
  public
    procedure SetBuildInfo(const ProjectName, Version, TargetFile: string);
    property SelectedMode: TBuildMode read FSelectedMode;
  end;

function SelectBuildAction(const ProjectName, Version, TargetFile: string;
  out SelectedMode: TBuildMode): Boolean;

implementation

uses
  System.SysUtils;

{$R *.dfm}

procedure TBuildActionForm.FormCreate(Sender: TObject);
begin
  FSelectedMode := bmUnknown;
end;

procedure TBuildActionForm.SetBuildInfo(const ProjectName, Version,
  TargetFile: string);
begin
  TargetLabel.Caption := Format(
    'Projekt: %s   |   Verzió: %s%sLefordított fájl: %s',
    [ProjectName, Version, sLineBreak, TargetFile]);
end;

procedure TBuildActionForm.CompileButtonClick(Sender: TObject);
begin
  FSelectedMode := bmCompile;
  ModalResult := mrOk;
end;

procedure TBuildActionForm.BuildButtonClick(Sender: TObject);
begin
  FSelectedMode := bmBuild;
  ModalResult := mrOk;
end;

function SelectBuildAction(const ProjectName, Version, TargetFile: string;
  out SelectedMode: TBuildMode): Boolean;
var
  ActionForm: TBuildActionForm;
begin
  SelectedMode := bmUnknown;
  ActionForm := TBuildActionForm.Create(nil);
  try
    ActionForm.SetBuildInfo(ProjectName, Version, TargetFile);
    Result := ActionForm.ShowModal = mrOk;
    if Result then
      SelectedMode := ActionForm.SelectedMode;
  finally
    ActionForm.Free;
  end;
end;

end.
