unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls,
  Winapi.ShellAPI,
  uScontrinoData, uHTMLGenerator;

type
  TFormMain = class(TForm)
    PanelTop: TPanel;
    BtnCaricaScontrino: TButton;
    PanelInfo: TPanel;
    LabelInfo: TLabel;
    OpenDialog1: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnCaricaScontrinoClick(Sender: TObject);
  private
    FScontrinoCorrente: TScontrino;
    FUltimoFile: string;
    procedure CaricaScontrino(const FileName: string);
  public
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

procedure TFormMain.FormCreate(Sender: TObject);
begin
  FScontrinoCorrente := nil;
  FUltimoFile := '';

  Caption := 'Visualizzatore Scontrini - Express Clean';
  Width := 800;
  Height := 600;
  Position := poScreenCenter;

  // Panel superiore con bottone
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

  // Panel centrale con info
  PanelInfo.Align := alClient;
  PanelInfo.BevelOuter := bvNone;
  PanelInfo.Color := clWhite;
  PanelInfo.ParentBackground := False;

  LabelInfo.Parent := PanelInfo;
  LabelInfo.Align := alClient;
  LabelInfo.Alignment := taCenter;
  LabelInfo.Layout := tlCenter;
  LabelInfo.Font.Size := 14;
  LabelInfo.Font.Color := clGray;
  LabelInfo.WordWrap := True;
  LabelInfo.Caption := '📋 Clicca "Carica Scontrino" per aprire un file JSON' +
                       sLineBreak + sLineBreak +
                       'Lo scontrino verrà visualizzato nel browser';

  OpenDialog1.Filter := 'File JSON (*.json)|*.json|Tutti i file (*.*)|*.*';
  OpenDialog1.Title := 'Seleziona file scontrino JSON';
  OpenDialog1.Options := [ofFileMustExist, ofEnableSizing];
end;

procedure TFormMain.FormDestroy(Sender: TObject);
begin
  if Assigned(FScontrinoCorrente) then
    FScontrinoCorrente.Free;
end;

procedure TFormMain.BtnCaricaScontrinoClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
    CaricaScontrino(OpenDialog1.FileName);
end;

procedure TFormMain.CaricaScontrino(const FileName: string);
var
  HTML: string;
  HTMLFile: string;
  FileList: TStringList;
begin
  try
    Screen.Cursor := crHourGlass;
    Application.ProcessMessages;

    if Assigned(FScontrinoCorrente) then
      FreeAndNil(FScontrinoCorrente);

    // DATA LAYER - Carica e parsea JSON
    FScontrinoCorrente := TScontrinoParser.CaricaDaFile(FileName);

    // BUSINESS LOGIC - Genera HTML da template
    HTML := THTMLGenerator.GeneraHTML(FScontrinoCorrente);

    // SALVA HTML con nome dello scontrino
    HTMLFile := ExtractFilePath(ParamStr(0)) + 'scontrino_' +
                FScontrinoCorrente.NumeroScontrino + '.html';
    FileList := TStringList.Create;
    try
      FileList.Text := HTML;
      FileList.SaveToFile(HTMLFile);
    finally
      FileList.Free;
    end;

    FUltimoFile := HTMLFile;

    // Aggiorna UI
    Caption := 'Visualizzatore Scontrini - ' + FScontrinoCorrente.NumeroScontrino;

    LabelInfo.Caption := '✅ SCONTRINO CARICATO' + sLineBreak + sLineBreak +
                         'Numero: ' + FScontrinoCorrente.NumeroScontrino + sLineBreak +
                         'Cliente: ' + FScontrinoCorrente.Cliente.Nome + sLineBreak +
                         'Totale: €' + FormatFloat('0.00', FScontrinoCorrente.Totale) +
                         sLineBreak + sLineBreak +
                         '🌐 Apertura browser...';
    LabelInfo.Font.Color := clGreen;
    Application.ProcessMessages;

    // APRI NEL BROWSER PREDEFINITO
    ShellExecute(Handle, 'open', PChar(HTMLFile), nil, nil, SW_SHOWNORMAL);

    // Messaggio finale
    ShowMessage('✅ Scontrino generato con successo!' + sLineBreak + sLineBreak +
                '📋 Dettagli:' + sLineBreak +
                '• Numero: ' + FScontrinoCorrente.NumeroScontrino + sLineBreak +
                '• Cliente: ' + FScontrinoCorrente.Cliente.Nome + sLineBreak +
                '• Totale: €' + FormatFloat('0.00', FScontrinoCorrente.Totale) +
                sLineBreak + sLineBreak +
                '🌐 HTML aperto nel browser!' + sLineBreak +
                'File: ' + HTMLFile + sLineBreak + sLineBreak +
                '💡 Nel browser puoi cliccare sugli elementi' + sLineBreak +
                'per vedere i dettagli nelle modal interattive.');

    LabelInfo.Caption := '✅ SCONTRINO VISUALIZZATO NEL BROWSER' + sLineBreak + sLineBreak +
                         'Numero: ' + FScontrinoCorrente.NumeroScontrino + sLineBreak +
                         'Cliente: ' + FScontrinoCorrente.Cliente.Nome + sLineBreak +
                         'Totale: €' + FormatFloat('0.00', FScontrinoCorrente.Totale) +
                         sLineBreak + sLineBreak +
                         'File: ' + HTMLFile + sLineBreak + sLineBreak +
                         '📂 Carica un nuovo scontrino per continuare';

  except
    on E: Exception do
    begin
      ShowMessage('❌ Errore nel caricamento dello scontrino:' + sLineBreak +
                  sLineBreak + E.Message + sLineBreak + sLineBreak +
                  'Verificare che il file JSON sia corretto.');
      Caption := 'Visualizzatore Scontrini - ERRORE';

      LabelInfo.Caption := '❌ ERRORE' + sLineBreak + sLineBreak + E.Message;
      LabelInfo.Font.Color := clRed;
    end;
  end;

  Screen.Cursor := crDefault;
end;

end.
