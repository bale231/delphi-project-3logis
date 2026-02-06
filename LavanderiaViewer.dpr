program LavanderiaViewer;

uses
  Vcl.Forms,
  uMain in 'uMain.pas' {FormMain},
  uScontrinoData in 'uScontrinoData.pas',
  uHTMLGenerator in 'uHTMLGenerator.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.