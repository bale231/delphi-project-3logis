unit uScontrinoData;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections, System.JSON;

type
  TLavorazione = class
  private
    FTipo: string;
    FPrezzo: Double;
  public
    property Tipo: string read FTipo write FTipo;
    property Prezzo: Double read FPrezzo write FPrezzo;
  end;

  TCapo = class
  private
    FId: Integer;
    FTipo: string;
    FColore: string;
    FMarca: string;
    FLavorazioni: TObjectList<TLavorazione>;
  public
    constructor Create;
    destructor Destroy; override;
    property Id: Integer read FId write FId;
    property Tipo: string read FTipo write FTipo;
    property Colore: string read FColore write FColore;
    property Marca: string read FMarca write FMarca;
    property Lavorazioni: TObjectList<TLavorazione> read FLavorazioni;
  end;

  TCliente = class
  private
    FCodice: string;
    FNome: string;
    FTelefono: string;
  public
    property Codice: string read FCodice write FCodice;
    property Nome: string read FNome write FNome;
    property Telefono: string read FTelefono write FTelefono;
  end;

  TPagamento = class
  private
    FTipo: string;
    FImporto: Double;
  public
    property Tipo: string read FTipo write FTipo;
    property Importo: Double read FImporto write FImporto;
  end;

  TScontrino = class
  private
    FNumeroScontrino: string;
    FData: string;
    FOra: string;
    FCliente: TCliente;
    FCapi: TObjectList<TCapo>;
    FPagamenti: TObjectList<TPagamento>;
    FTotale: Double;
    FIVA: Integer;
    FNote: string;
  public
    constructor Create;
    destructor Destroy; override;
    
    property NumeroScontrino: string read FNumeroScontrino write FNumeroScontrino;
    property Data: string read FData write FData;
    property Ora: string read FOra write FOra;
    property Cliente: TCliente read FCliente;
    property Capi: TObjectList<TCapo> read FCapi;
    property Pagamenti: TObjectList<TPagamento> read FPagamenti;
    property Totale: Double read FTotale write FTotale;
    property IVA: Integer read FIVA write FIVA;
    property Note: string read FNote write FNote;
  end;

  TScontrinoParser = class
  public
    class function CaricaDaFile(const FileName: string): TScontrino;
    class function ParseJSON(const JSONStr: string): TScontrino;
  end;

implementation

{ TCapo }

constructor TCapo.Create;
begin
  inherited;
  FLavorazioni := TObjectList<TLavorazione>.Create(True);
end;

destructor TCapo.Destroy;
begin
  FLavorazioni.Free;
  inherited;
end;

{ TScontrino }

constructor TScontrino.Create;
begin
  inherited;
  FCliente := TCliente.Create;
  FCapi := TObjectList<TCapo>.Create(True);
  FPagamenti := TObjectList<TPagamento>.Create(True);
end;

destructor TScontrino.Destroy;
begin
  FCliente.Free;
  FCapi.Free;
  FPagamenti.Free;
  inherited;
end;

{ TScontrinoParser }

class function TScontrinoParser.CaricaDaFile(const FileName: string): TScontrino;
var
  FileStream: TStringList;
  JSONStr: string;
begin
  if not FileExists(FileName) then
    raise Exception.Create('File non trovato: ' + FileName);
    
  FileStream := TStringList.Create;
  try
    FileStream.LoadFromFile(FileName);
    JSONStr := FileStream.Text;
    Result := ParseJSON(JSONStr);
  finally
    FileStream.Free;
  end;
end;

class function TScontrinoParser.ParseJSON(const JSONStr: string): TScontrino;
var
  JSONValue: TJSONValue;
  JSONObj: TJSONObject;
  ClienteObj: TJSONObject;
  CapiArray, LavorazioniArray, PagamentiArray: TJSONArray;
  I, J: Integer;
  Capo: TCapo;
  Lavorazione: TLavorazione;
  Pagamento: TPagamento;
  CapoObj, LavorazioneObj, PagamentoObj: TJSONObject;
begin
  Result := TScontrino.Create;
  
  try
    JSONValue := TJSONObject.ParseJSONValue(JSONStr);
    try
      if not (JSONValue is TJSONObject) then
        raise Exception.Create('JSON non valido');
        
      JSONObj := JSONValue as TJSONObject;
      
      // Dati principali
      Result.NumeroScontrino := JSONObj.GetValue<string>('numeroScontrino');
      Result.Data := JSONObj.GetValue<string>('data');
      Result.Ora := JSONObj.GetValue<string>('ora');
      Result.Totale := JSONObj.GetValue<Double>('totale');
      Result.IVA := JSONObj.GetValue<Integer>('iva');
      
      if not JSONObj.TryGetValue<string>('note', Result.FNote) then
        Result.FNote := '';
      
      // Cliente
      ClienteObj := JSONObj.GetValue<TJSONObject>('cliente');
      Result.Cliente.Codice := ClienteObj.GetValue<string>('codice');
      Result.Cliente.Nome := ClienteObj.GetValue<string>('nome');
      Result.Cliente.Telefono := ClienteObj.GetValue<string>('telefono');
      
      // Capi
      CapiArray := JSONObj.GetValue<TJSONArray>('capi');
      for I := 0 to CapiArray.Count - 1 do
      begin
        CapoObj := CapiArray.Items[I] as TJSONObject;
        Capo := TCapo.Create;
        
        Capo.Id := CapoObj.GetValue<Integer>('id');
        Capo.Tipo := CapoObj.GetValue<string>('tipo');
        Capo.Colore := CapoObj.GetValue<string>('colore');
        Capo.Marca := CapoObj.GetValue<string>('marca');
        
        // Lavorazioni
        LavorazioniArray := CapoObj.GetValue<TJSONArray>('lavorazioni');
        for J := 0 to LavorazioniArray.Count - 1 do
        begin
          LavorazioneObj := LavorazioniArray.Items[J] as TJSONObject;
          Lavorazione := TLavorazione.Create;
          Lavorazione.Tipo := LavorazioneObj.GetValue<string>('tipo');
          Lavorazione.Prezzo := LavorazioneObj.GetValue<Double>('prezzo');
          Capo.Lavorazioni.Add(Lavorazione);
        end;
        
        Result.Capi.Add(Capo);
      end;
      
      // Pagamenti
      PagamentiArray := JSONObj.GetValue<TJSONArray>('pagamenti');
      for I := 0 to PagamentiArray.Count - 1 do
      begin
        PagamentoObj := PagamentiArray.Items[I] as TJSONObject;
        Pagamento := TPagamento.Create;
        Pagamento.Tipo := PagamentoObj.GetValue<string>('tipo');
        Pagamento.Importo := PagamentoObj.GetValue<Double>('importo');
        Result.Pagamenti.Add(Pagamento);
      end;
      
    finally
      JSONValue.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.