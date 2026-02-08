object FormMain: TFormMain
  Left = 0
  Top = 0
  Caption = 'Visualizzatore Scontrini - Express Clean'
  ClientHeight = 600
  ClientWidth = 800
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 13
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 800
    Height = 60
    Align = alTop
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    object BtnCaricaScontrino: TButton
      Left = 20
      Top = 10
      Width = 200
      Height = 40
      Caption = #55357#56450' Carica Scontrino'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = BtnCaricaScontrinoClick
    end
  end
  object PanelInfo: TPanel
    Left = 0
    Top = 60
    Width = 800
    Height = 540
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 1
    object LabelInfo: TLabel
      Left = 0
      Top = 0
      Width = 800
      Height = 540
      Align = alClient
      Alignment = taCenter
      Caption = 'Info'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -19
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
      Layout = tlCenter
      WordWrap = True
      ExplicitWidth = 34
      ExplicitHeight = 23
    end
  end
  object OpenDialog1: TOpenDialog
    Filter = 'File JSON (*.json)|*.json|Tutti i file (*.*)|*.*'
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Title = 'Seleziona file scontrino JSON'
    Left = 104
    Top = 128
  end
end
