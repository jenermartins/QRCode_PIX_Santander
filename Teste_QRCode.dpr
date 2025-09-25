program Teste_QRCode;

uses
  Forms,
  uPixSantander in 'uPixSantander.pas' {frmPixSantander};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfrmPixSantander, frmPixSantander);
  Application.Run;
end.
