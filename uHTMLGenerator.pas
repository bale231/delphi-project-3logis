unit uHTMLGenerator;

interface

uses
  System.SysUtils, System.Classes, uScontrinoData;

type
  THTMLGenerator = class
  private
    class function CaricaTemplate(const NomeFile: string): string;
    class function SostituisciPlaceholder(const Template: string; 
      Scontrino: TScontrino): string;
    class function GeneraCapiHTML(Scontrino: TScontrino): string;
    class function GeneraPagamentiHTML(Scontrino: TScontrino): string;
    class function GeneraNoteHTML(const Note: string): string;
    class function EscapeHTML(const Text: string): string;
  public
    class function GeneraHTML(Scontrino: TScontrino): string;
  end;

implementation

uses
  System.StrUtils;

{ THTMLGenerator }

class function THTMLGenerator.EscapeHTML(const Text: string): string;
begin
  Result := StringReplace(Text, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
  Result := StringReplace(Result, '''', '&#39;', [rfReplaceAll]);
end;

class function THTMLGenerator.CaricaTemplate(const NomeFile: string): string;
var
  TemplatePath: string;
  FileStream: TStringList;
begin
  TemplatePath := ExtractFilePath(ParamStr(0)) + 'templates\' + NomeFile;
  
  if not FileExists(TemplatePath) then
    raise Exception.Create('Template non trovato: ' + TemplatePath);
  
  FileStream := TStringList.Create;
  try
    FileStream.LoadFromFile(TemplatePath);
    Result := FileStream.Text;
  finally
    FileStream.Free;
  end;
end;

class function THTMLGenerator.GeneraCapiHTML(Scontrino: TScontrino): string;
var
  HTML: TStringBuilder;
  Capo: TCapo;
  Lavorazione: TLavorazione;
  CapoInfo, LavInfo: string;
begin
  HTML := TStringBuilder.Create;
  try
    for Capo in Scontrino.Capi do
    begin
      CapoInfo := Format('%s|%s|%s', [
        EscapeHTML(Capo.Tipo),
        EscapeHTML(Capo.Colore),
        EscapeHTML(Capo.Marca)
      ]);
      
      HTML.Append('<div class="capo" data-type="CAPO" data-info="' + CapoInfo + '">');
      HTML.AppendLine;
      HTML.Append('  <div class="capo-header">');
      HTML.Append('<strong>' + EscapeHTML(Capo.Tipo) + '</strong> - ');
      HTML.Append(EscapeHTML(Capo.Colore) + ' - ');
      HTML.Append(EscapeHTML(Capo.Marca));
      HTML.Append('</div>');
      HTML.AppendLine;
      
      HTML.Append('  <div class="lavorazioni">');
      HTML.AppendLine;
      for Lavorazione in Capo.Lavorazioni do
      begin
        LavInfo := Format('%s|€%.2f|%s', [
          EscapeHTML(Lavorazione.Tipo),
          Lavorazione.Prezzo,
          EscapeHTML(Capo.Tipo)
        ]);
        
        HTML.Append('    <div class="lavorazione" data-type="LAVORAZIONE" data-info="' + LavInfo + '">');
        HTML.AppendLine;
        HTML.Append('      <span class="lavorazione-tipo">➤ ' + EscapeHTML(Lavorazione.Tipo) + '</span>');
        HTML.AppendLine;
        HTML.Append('      <span class="lavorazione-prezzo">€' + FormatFloat('0.00', Lavorazione.Prezzo) + '</span>');
        HTML.AppendLine;
        HTML.Append('    </div>');
        HTML.AppendLine;
      end;
      HTML.Append('  </div>');
      HTML.AppendLine;
      HTML.Append('</div>');
      HTML.AppendLine;
    end;
    
    Result := HTML.ToString;
  finally
    HTML.Free;
  end;
end;

class function THTMLGenerator.GeneraPagamentiHTML(Scontrino: TScontrino): string;
var
  HTML: TStringBuilder;
  Pagamento: TPagamento;
  PagInfo: string;
begin
  HTML := TStringBuilder.Create;
  try
    for Pagamento in Scontrino.Pagamenti do
    begin
      PagInfo := Format('%s|€%.2f', [
        EscapeHTML(Pagamento.Tipo),
        Pagamento.Importo
      ]);
      
      HTML.Append('<div class="pagamento" data-type="PAGAMENTO" data-info="' + PagInfo + '">');
      HTML.Append(EscapeHTML(Pagamento.Tipo) + ': €' + FormatFloat('0.00', Pagamento.Importo));
      HTML.Append('</div>');
      HTML.AppendLine;
    end;
    
    Result := HTML.ToString;
  finally
    HTML.Free;
  end;
end;

class function THTMLGenerator.GeneraNoteHTML(const Note: string): string;
begin
  if Note = '' then
    Result := ''
  else
  begin
    Result := '<div class="note-box">' + sLineBreak +
              '  <span class="note-icon">📝</span>' + sLineBreak +
              '  <span class="note-text"><strong>Note:</strong> ' + EscapeHTML(Note) + '</span>' + sLineBreak +
              '</div>';
  end;
end;

class function THTMLGenerator.SostituisciPlaceholder(const Template: string;
  Scontrino: TScontrino): string;
begin
  Result := Template;
  
  Result := StringReplace(Result, '{{NUMERO_SCONTRINO}}', 
    EscapeHTML(Scontrino.NumeroScontrino), [rfReplaceAll]);
  Result := StringReplace(Result, '{{DATA}}', 
    EscapeHTML(Scontrino.Data), [rfReplaceAll]);
  Result := StringReplace(Result, '{{ORA}}', 
    EscapeHTML(Scontrino.Ora), [rfReplaceAll]);
    
  Result := StringReplace(Result, '{{COD_CLIENTE}}', 
    EscapeHTML(Scontrino.Cliente.Codice), [rfReplaceAll]);
  Result := StringReplace(Result, '{{NOME_CLIENTE}}', 
    EscapeHTML(Scontrino.Cliente.Nome), [rfReplaceAll]);
  Result := StringReplace(Result, '{{TEL_CLIENTE}}', 
    EscapeHTML(Scontrino.Cliente.Telefono), [rfReplaceAll]);
    
  Result := StringReplace(Result, '{{CAPI_HTML}}', 
    GeneraCapiHTML(Scontrino), [rfReplaceAll]);
  Result := StringReplace(Result, '{{PAGAMENTI_HTML}}', 
    GeneraPagamentiHTML(Scontrino), [rfReplaceAll]);
    
  Result := StringReplace(Result, '{{TOTALE}}', 
    FormatFloat('0.00', Scontrino.Totale), [rfReplaceAll]);
  Result := StringReplace(Result, '{{TOTALE_FORMATTATO}}', 
    FormatFloat('0.00', Scontrino.Totale), [rfReplaceAll]);
  Result := StringReplace(Result, '{{IVA}}', 
    IntToStr(Scontrino.IVA), [rfReplaceAll]);
    
  Result := StringReplace(Result, '{{NOTE_HTML}}', 
    GeneraNoteHTML(Scontrino.Note), [rfReplaceAll]);
end;

class function THTMLGenerator.GeneraHTML(Scontrino: TScontrino): string;
var
  Template: string;
  CSS: string;
  JS: string;
begin
  Template := CaricaTemplate('scontrino.html');
  CSS := CaricaTemplate('styles.css');
  JS := CaricaTemplate('receipt.js');
  
  // Inline CSS e JS
  Template := StringReplace(Template, '<link rel="stylesheet" href="styles.css">', 
    '<style>' + CSS + '</style>', [rfReplaceAll]);
  Template := StringReplace(Template, '<script src="receipt.js"></script>', 
    '<script>' + JS + '</script>', [rfReplaceAll]);
  
  Result := SostituisciPlaceholder(Template, Scontrino);
end;

end.