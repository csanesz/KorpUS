object BuildActionForm: TBuildActionForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Compile / Build Notifier'
  ClientHeight = 200
  ClientWidth = 520
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = True
  Position = poScreenCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object InfoLabel: TLabel
    Left = 16
    Top = 16
    Width = 297
    Height = 13
    Caption = 'V'#225'lassza ki, hogy melyik m'#369'velet fusson le:'
  end
  object TargetLabel: TLabel
    Left = 16
    Top = 44
    Width = 488
    Height = 40
    AutoSize = False
    Caption = 'Leford'#237'tott f'#225'jl:'
    WordWrap = True
  end
  object CompileButton: TButton
    Left = 16
    Top = 152
    Width = 150
    Height = 30
    Caption = 'Compile m'#369'velet'
    TabOrder = 0
    OnClick = CompileButtonClick
  end
  object BuildButton: TButton
    Left = 178
    Top = 152
    Width = 150
    Height = 30
    Caption = 'Build m'#369'velet'
    TabOrder = 1
    OnClick = BuildButtonClick
  end
  object CancelButton: TButton
    Left = 429
    Top = 154
    Width = 75
    Height = 25
    Caption = 'M'#233'gse'
    ModalResult = 2
    TabOrder = 2
  end
end
