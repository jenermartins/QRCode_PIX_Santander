unit uPixSantander;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, Buttons, DelphiZXingQRCode, Mask, StrUtils;

type
  TfrmPixSantander = class(TForm)
    pnlTop: TPanel;
    lblTitulo: TLabel;
    pnlDados: TPanel;
    lblChavePIX: TLabel;
    edtChavePIX: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCidade: TLabel;
    edtCidade: TEdit;
    lblValor: TLabel;
    edtValor: TEdit;
    lblTxID: TLabel;
    edtTxID: TEdit;
    pnlBotoes: TPanel;
    btnGerar: TButton;
    btnLimpar: TButton;
    pnlQRCode: TPanel;
    imgQRCode: TImage;
    lblInstrucoes: TLabel;
    lblMCC: TLabel;
    edtMCC: TEdit;
    btnValidarChave: TButton;
    lblInfo: TLabel;
    lblTipoChave: TLabel;
    cbxTipoChave: TComboBox;
    memDebug: TMemo;
    btnTestar: TButton;
    procedure btnGerarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btnValidarChaveClick(Sender: TObject);
    procedure cbxTipoChaveChange(Sender: TObject);
    procedure btnTestarClick(Sender: TObject);
  private
    function CRC16CCITT_UTF8(const S: string): Word;
    function GeneratePIXPayload(ChavePIX, Nome, Cidade, Valor, TxId, MCC: string): string;
    procedure GenerateQRCode(const Data: string);
    function ValidarCampos: Boolean;
    function ValidarChavePIX(Chave: string; Tipo: Integer): Boolean;
    function FormatValorPIX(pValor: String): string;
    function ValidarCNPJ(CNPJ: string): Boolean;
    function ValidarCPF(CPF: string): Boolean;
    function ByteLengthUTF8(const S: string): Integer;
    function TwoDigit(Num: Integer): string;
    function TruncateUTF8(const S: string; MaxBytes: Integer): string;
  public
  end;

var
  frmPixSantander: TfrmPixSantander;

implementation

{$R *.dfm}

{ === Helpers === }

function TfrmPixSantander.TwoDigit(Num: Integer): string;
begin
  if Num < 10 then Result := '0' + IntToStr(Num)
  else Result := IntToStr(Num);
end;

function TfrmPixSantander.ByteLengthUTF8(const S: string): Integer;
begin
  Result := Length(UTF8Encode(S));
end;

function TfrmPixSantander.TruncateUTF8(const S: string; MaxBytes: Integer): string;
var
  i, acc: Integer;
  ch: string;
  b: AnsiString;
begin
  Result := ''; acc := 0;
  for i := 1 to Length(S) do
  begin
    ch := S[i];
    b := UTF8Encode(ch);
    if acc + Length(b) > MaxBytes then Break;
    Result := Result + ch;
    Inc(acc, Length(b));
  end;
end;

function TfrmPixSantander.CRC16CCITT_UTF8(const S: string): Word;
const 
	Polynomial = $1021;
var
  Bytes: AnsiString;
  i, j: Integer;
  crc: Word;
  b: Byte;
begin
  Bytes := UTF8Encode(S);
  crc := $FFFF;
  for i := 1 to Length(Bytes) do
  begin
    b := Byte(Bytes[i]);
    crc := crc xor (Word(b) shl 8);
    for j := 0 to 7 do
    begin
      if (crc and $8000) <> 0 then crc := (crc shl 1) xor Polynomial
      else crc := crc shl 1;
      crc := crc and $FFFF;
    end;
  end;
  Result := crc;
end;

function TfrmPixSantander.FormatValorPIX(pValor: String): string;
var
  cents: Int64;
begin
  cents := StrToInt(pValor);
  Result := IntToStr(cents div 100) + '.' + TwoDigit(cents mod 100);
end;

{ === Validações de chave === }

function TfrmPixSantander.ValidarCNPJ(CNPJ: string): Boolean;
var i: Integer;
begin
  CNPJ := StringReplace(CNPJ,'.','',[rfReplaceAll]);
  CNPJ := StringReplace(CNPJ,'/','',[rfReplaceAll]);
  CNPJ := StringReplace(CNPJ,'-','',[rfReplaceAll]);
  Result := (Length(CNPJ)=14);
  if Result then
    for i := 1 to 14 do
      if not (CNPJ[i] in ['0'..'9']) then
        Exit;
end;

function TfrmPixSantander.ValidarCPF(CPF: string): Boolean;
var i: Integer;
begin
  CPF := StringReplace(CPF,'.','',[rfReplaceAll]);
  CPF := StringReplace(CPF,'-','',[rfReplaceAll]);
  Result := (Length(CPF)=11);
  if Result then
    for i := 1 to 11 do
      if not (CPF[i] in ['0'..'9']) then
        Exit;
end;

function TfrmPixSantander.ValidarChavePIX(Chave: string; Tipo: Integer): Boolean;
begin
  Result := False;
  Chave := Trim(Chave);
  if Chave='' then Exit;
  case Tipo of
    0: Result := ValidarCNPJ(Chave);
    1: Result := ValidarCPF(Chave);
    2: Result := (Length(Chave) >= 10);
    3: Result := (Pos('@',Chave)>0) and (Pos('.',Chave)>0);
    4: Result := (Length(Chave)>=5);
  end;
end;

function TfrmPixSantander.ValidarCampos: Boolean;
begin
  Result := False;
  if cbxTipoChave.ItemIndex=-1 then Exit;
  if not ValidarChavePIX(edtChavePIX.Text, cbxTipoChave.ItemIndex) then Exit;
  if Trim(edtNome.Text)='' then Exit;
  if Trim(edtCidade.Text)='' then Exit;
  if Trim(edtMCC.Text)='' then edtMCC.Text:='0000';
  Result := True;
end;

{ === Montagem Payload PIX === }

function TfrmPixSantander.GeneratePIXPayload(ChavePIX, Nome, Cidade, Valor, TxId, MCC: string): string;
var
  Payload, MerchantAccountValue, MerchantAccountField: string;
  AdditionalDataValue, AdditionalDataField: string;
  CRC: Word;
  ValorFormatado: string;
  lenMerchantValue, lenAdditionalValue: Integer;
  guiTag, chaveTag: string;
  nomeTrunc, cidadeTrunc: string;
  shortTxId, fullTxId: string;
begin
  // Formatar o valor recebido (usa sua função FormatValorPIX(Valor))
  ValorFormatado := FormatValorPIX(Valor);
  memDebug.Lines.Add('Valor formatado: ' + ValorFormatado);

  // Monta GUI e subtag 01 (chave)
  guiTag := '00' + TwoDigit(ByteLengthUTF8('br.gov.bcb.pix')) + 'br.gov.bcb.pix';
  chaveTag := '01' + TwoDigit(ByteLengthUTF8(ChavePIX)) + ChavePIX;

  MerchantAccountValue := guiTag + chaveTag;
  lenMerchantValue := ByteLengthUTF8(MerchantAccountValue);
  MerchantAccountField := '26' + TwoDigit(lenMerchantValue) + MerchantAccountValue;

  memDebug.Lines.Add('MerchantAccountField: ' + MerchantAccountField);

  // Tratamento do TxID:
  fullTxId := Trim(TxId);
  if fullTxId = '' then
    fullTxId := '***';

  // Sempre garantir que 62-05 tenha no máximo 25 bytes (truncamento seguro)
  shortTxId := TruncateUTF8(fullTxId, 25);
  AdditionalDataValue := '05' + TwoDigit(ByteLengthUTF8(shortTxId)) + shortTxId;

  // Se o TxID original for maior que 25 bytes, incluí-lo também em 62-50 (merchant-defined)
  // Observação: alguns bancos ignoram 62-50 — incluir não deve impedir leitura por bancos rígidos,
  // já que 62-05 contém a versão curta (<=25 bytes) que é o que a maioria exige.
  if ByteLengthUTF8(fullTxId) > 25 then
    AdditionalDataValue := AdditionalDataValue +
                           '50' + TwoDigit(ByteLengthUTF8(fullTxId)) + fullTxId;

  lenAdditionalValue := ByteLengthUTF8(AdditionalDataValue);
  AdditionalDataField := '62' + TwoDigit(lenAdditionalValue) + AdditionalDataValue;

  memDebug.Lines.Add('AdditionalDataField: ' + AdditionalDataField);

  // Montagem do payload EMVCo - BR Code
  Payload := '';
  Payload := Payload + '00' + '02' + '01'; // 000201 Payload Format Indicator
  Payload := Payload + '01' + '02' + '11'; // 010211 Point of Initiation Method (estático)
  Payload := Payload + MerchantAccountField;

  if MCC = '' then MCC := '0000';
  Payload := Payload + '52' + TwoDigit(ByteLengthUTF8(MCC)) + MCC; // MCC
  Payload := Payload + '53' + '03' + '986';                         // Moeda BRL

  // Incluir valor (tag 54) apenas se houver valor formatado válido
  if (Trim(ValorFormatado) <> '') and (ValorFormatado <> '0.00') then
    Payload := Payload + '54' + TwoDigit(ByteLengthUTF8(ValorFormatado)) + ValorFormatado;

  // País
  Payload := Payload + '58' + '02' + 'BR';

  // Nome (máx 25 bytes UTF-8)
  nomeTrunc := TruncateUTF8(Nome, 25);
  Payload := Payload + '59' + TwoDigit(ByteLengthUTF8(nomeTrunc)) + nomeTrunc;

  // Cidade (máx 15 bytes UTF-8)
  cidadeTrunc := TruncateUTF8(Cidade, 15);
  Payload := Payload + '60' + TwoDigit(ByteLengthUTF8(cidadeTrunc)) + cidadeTrunc;

  // Additional Data (62)
  Payload := Payload + AdditionalDataField;

  // Tag CRC (6304) - calcular incluindo '6304' antes do CRC
  Payload := Payload + '63' + '04';

  memDebug.Lines.Add('Payload before CRC (string): ' + Payload);

  CRC := CRC16CCITT_UTF8(Payload);

  memDebug.Lines.Add('CRC calculado: ' + IntToHex(CRC, 4));

  // Append CRC em maiúsculas (compatível EMVCo)
  Payload := Payload + UpperCase(IntToHex(CRC, 4));

  memDebug.Lines.Add('Payload final: ' + Payload);
  memDebug.Lines.Add('---');

  Result := Payload;
end;


{ === Geração QRCode === }

procedure TfrmPixSantander.GenerateQRCode(const Data: string);
var
  QRCode: TDelphiZXingQRCode;
  Row, Column: Integer;
  Bitmap: TBitmap;
  Scale: Integer;
begin
  QRCode := TDelphiZXingQRCode.Create;
  try
    QRCode.Data := Data;
    QRCode.Encoding := qrAuto;
    QRCode.QuietZone := 4;
    Scale := 4;
    Bitmap := TBitmap.Create;
    try
      Bitmap.Width := QRCode.Columns*Scale;
      Bitmap.Height:= QRCode.Rows*Scale;
      Bitmap.Canvas.Brush.Color := clWhite;
      Bitmap.Canvas.FillRect(Rect(0,0,Bitmap.Width,Bitmap.Height));
      for Row := 0 to QRCode.Rows-1 do
        for Column := 0 to QRCode.Columns-1 do
          if QRCode.IsBlack[Row,Column] then
          begin
            Bitmap.Canvas.Brush.Color := clBlack;
            Bitmap.Canvas.FillRect(Rect(Column*Scale,Row*Scale,(Column+1)*Scale,(Row+1)*Scale));
          end;
      imgQRCode.Picture.Assign(Bitmap);
    finally Bitmap.Free; end;
  finally QRCode.Free; end;
end;

{ === Eventos === }

procedure TfrmPixSantander.btnGerarClick(Sender: TObject);
var Payload: string;
begin
  memDebug.Clear;

  if not ValidarCampos then
    Exit;

  Payload := GeneratePIXPayload(
    edtChavePIX.Text,
    edtNome.Text,
    edtCidade.Text,
    StringReplace(StringReplace(edtValor.Text,'.','',[rfReplaceAll]),',','',[rfReplaceAll]),
    edtTxID.Text,
    edtMCC.Text
  );

  lblInfo.Caption := 'Payload: ' + Copy(Payload,1,80) + '...';
  GenerateQRCode(Payload);
end;

procedure TfrmPixSantander.btnTestarClick(Sender: TObject);
begin
  cbxTipoChave.ItemIndex := 0;
  edtChavePIX.Text := '';
  edtNome.Text := '';
  edtCidade.Text := '';
  edtMCC.Text := '0000';
  edtTxID.Text := ''; // <=25 chars
  btnGerar.Click;
end;

procedure TfrmPixSantander.btnLimparClick(Sender: TObject);
begin
  edtChavePIX.Clear; cbxTipoChave.ItemIndex:=-1;
  edtNome.Clear; edtCidade.Clear;
  edtValor.Text := '10,00';
  edtTxID.Clear; edtMCC.Text:='0000';
  imgQRCode.Picture:=nil; lblInfo.Caption:=''; memDebug.Clear;
end;

procedure TfrmPixSantander.FormCreate(Sender: TObject);
begin
  edtValor.Text := '10,00';
  edtMCC.Text := '0000';
  cbxTipoChave.Items.Text := 'CNPJ (14 dígitos)'#13'CPF (11 dígitos)'#13'Telefone'#13'E-mail'#13'Aleatória';
  edtTxID.Text := 'ID' + FormatDateTime('yymmddhhnnss', Now);
end;

procedure TfrmPixSantander.btnValidarChaveClick(Sender: TObject);
begin
  if cbxTipoChave.ItemIndex=-1 then Exit;
  if ValidarChavePIX(edtChavePIX.Text, cbxTipoChave.ItemIndex) then
    ShowMessage('Chave PIX válida!')
  else ShowMessage('Chave PIX inválida.');
end;

procedure TfrmPixSantander.cbxTipoChaveChange(Sender: TObject);
begin
  edtChavePIX.Clear;
end;

end.

