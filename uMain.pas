unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, 
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Edge,
  uScontrinoData, uHTMLGenerator;

type
  TFormMain = class(TForm)
    PanelTop: TPanel;
    BtnCaricaScontrino: TButton;
    EdgeBrowser1: TEdgeBrowser;
    OpenDialog1: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnCaricaScontrinoClick(Sender: TObject);
    procedure EdgeBrowser1CreateWebViewCompleted(Sender: TCustomEdgeBrowser;
      AResult: HRESULT);
    procedure EdgeBrowser1WebMessageReceived(Sender: TCustomEdgeBrowser;
      Args: TWebMessageReceivedEventArgs);
  private
    FBrowserReady: Boolean;
    FScontrinoCorrente: TScontrino;
    procedure CaricaScontrino(const FileName: string);
    procedure MostraDettaglio(const Messaggio: string);
  public
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

uses
  System.StrUtils;

procedure TFormMain.FormCreate(Sender: TObject);
begin
  FBrowserReady := False;
  FScontrinoCorrente := nil;
  BtnCaricaScontrino.Enabled := False;
  
  Caption := 'Visualizzatore Scontrini - Express Clean';
  Width := 1000;
  Height := 700;
  Position := poScreenCenter;
  
  PanelTop.Height := 60;
  PanelTop.Align := alTop;
  PanelTop.BevelOuter := bvNone;
  PanelTop.Color := clWhite;
  
  BtnCaricaScontrino.Caption := '📂 Carica Scontrino';
  BtnCaricaScontrino.Height := 40;
  BtnCaricaScontrino.Width := 200;
  BtnCaricaScontrino.Left := 20;
  BtnCaricaScontrino.Top := 10;
  BtnCaricaScontrino.Font.Size := 11;
  BtnCaricaScontrino.Font.Style := [fsBold];
  
  EdgeBrowser1.Align := alClient;
  
  OpenDialog1.Filter := 'File JSON (*.json)|*.json|Tutti i file (*.*)|*.*';
  OpenDialog1.Title := 'Seleziona file scontrino JSON';
  OpenDialog1.Options := [ofFileMustExist, ofEnableSizing];
end;

procedure TFormMain.FormDestroy(Sender: TObject);
begin
  if Assigned(FScontrinoCorrente) then
    FScontrinoCorrente.Free;
end;

procedure TFormMain.EdgeBrowser1CreateWebViewCompleted(
  Sender: TCustomEdgeBrowser; AResult: HRESULT);
begin
  FBrowserReady := True;
  BtnCaricaScontrino.Enabled := True;
  Caption := Caption + ' [PRONTO]';
end;

procedure TFormMain.BtnCaricaScontrinoClick(Sender: TObject);
begin
  if not FBrowserReady then
  begin
    ShowMessage('Attendere inizializzazione browser...');
    Exit;
  end;
  
  if OpenDialog1.Execute then
    CaricaScontrino(OpenDialog1.FileName);
end;

procedure TFormMain.CaricaScontrino(const FileName: string);
var
  HTML: string;
begin
  try
    Screen.Cursor := crHourGlass;
    
    if Assigned(FScontrinoCorrente) then
      FreeAndNil(FScontrinoCorrente);
    
    // DATA LAYER
    FScontrinoCorrente := TScontrinoParser.CaricaDaFile(FileName);
    
    // BUSINESS LOGIC
    HTML := THTMLGenerator.GeneraHTML(FScontrinoCorrente);
    
    // UI LAYER
    EdgeBrowser1.NavigateToString(HTML);
    
    Caption := 'Visualizzatore Scontrini - ' + FScontrinoCorrente.NumeroScontrino;
    
  except
    on E: Exception do
    begin
      ShowMessage('Errore nel caricamento:' + sLineBreak + E.Message);
      Caption := 'Visualizzatore Scontrini - ERRORE';
    end;
  end;
  
  Screen.Cursor := crDefault;
end;

procedure TFormMain.EdgeBrowser1WebMessageReceived(Sender: TCustomEdgeBrowser;
  Args: TWebMessageReceivedEventArgs);
begin
  MostraDettaglio(Args.WebMessageAsString);
end;

procedure TFormMain.MostraDettaglio(const Messaggio: string);
var
  Parts: TArray<string>;
  Testo: string;
begin
  Parts := Messaggio.Split(['|']);
  
  if Length(Parts) = 0 then Exit;
  
  case IndexStr(Parts[0], ['SCONTRINO', 'CLIENTE', 'CAPO', 'LAVORAZIONE', 'PAGAMENTO', 'TOTALE']) of
    0: Testo := '📋 SCONTRINO' + sLineBreak +
               '━━━━━━━━━━━━━━━━━━━' + sLineBreak +
               'Numero: ' + Parts[1] + sLineBreak +
               'Data/Ora: ' + Parts[2];
               
    1: Testo := '👤 CLIENTE' + sLineBreak +
               '━━━━━━━━━━━━━━━━━━━' + sLineBreak +
               'Codice: ' + Parts[1] + sLineBreak +
               'Nome: ' + Parts[2] + sLineBreak +
               'Tel: ' + Parts[3];
               
    2: Testo := '🧥 CAPO' + sLineBreak +
               '━━━━━━━━━━━━━━━━━━━' + sLineBreak +
               'Tipo: ' + Parts[1] + sLineBreak +
               'Colore: ' + Parts[2] + sLineBreak +
               'Marca: ' + Parts[3];
               
    3: Testo := '⚙️ LAVORAZIONE' + sLineBreak +
               '━━━━━━━━━━━━━━━━━━━' + sLineBreak +
               'Tipo: ' + Parts[1] + sLineBreak +
               'Prezzo: ' + Parts[2] + sLineBreak +
               'Capo: ' + Parts[3];
               
    4: Testo := '💳 PAGAMENTO' + sLineBreak +
               '━━━━━━━━━━━━━━━━━━━' + sLineBreak +
               'Metodo: ' + Parts[1] + sLineBreak +
               'Importo: ' + Parts[2];
               
    5: Testo := '💰 TOTALE' + sLineBreak +
               '━━━━━━━━━━━━━━━━━━━' + sLineBreak +
               Parts[1] + sLineBreak +
               Parts[2];
  else
    Testo := 'Elemento sconosciuto';
  end;
  
  ShowMessage(Testo);
end;

end.
```

---

## 📄 File 5: `uMain.dfm` (Form Layout Delphi)
```
object FormMain: TFormMain
  Left = 0
  Top = 0
  Caption = 'Visualizzatore Scontrini'
  ClientHeight = 700
  ClientWidth = 1000
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 1000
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
      TabOrder = 0
      OnClick = BtnCaricaScontrinoClick
    end
  end
  object EdgeBrowser1: TEdgeBrowser
    Left = 0
    Top = 60
    Width = 1000
    Height = 640
    Align = alClient
    TabOrder = 1
    OnCreateWebViewCompleted = EdgeBrowser1CreateWebViewCompleted
    OnWebMessageReceived = EdgeBrowser1WebMessageReceived
  end
  object OpenDialog1: TOpenDialog
    Filter = 'File JSON (*.json)|*.json|Tutti i file (*.*)|*.*'
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Title = 'Seleziona file scontrino JSON'
    Left = 104
    Top = 128
  end
end