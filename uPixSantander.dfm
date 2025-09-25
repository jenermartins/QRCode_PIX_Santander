object frmPixSantander: TfrmPixSantander
  Left = 381
  Top = 106
  Width = 625
  Height = 681
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'Gerador de QR Code PIX - Santander (Corrigido)'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 617
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    Color = clNavy
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 16
      Width = 438
      Height = 29
      Caption = 'Gerador de QR Code PIX - Santander'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -24
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlDados: TPanel
    Left = 0
    Top = 65
    Width = 617
    Height = 256
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblTipoChave: TLabel
      Left = 16
      Top = 16
      Width = 73
      Height = 13
      Caption = 'Tipo de Chave:'
    end
    object lblChavePIX: TLabel
      Left = 180
      Top = 16
      Width = 54
      Height = 13
      Caption = 'Chave PIX:'
    end
    object lblNome: TLabel
      Left = 16
      Top = 62
      Width = 31
      Height = 13
      Caption = 'Nome:'
    end
    object lblCidade: TLabel
      Left = 16
      Top = 108
      Width = 37
      Height = 13
      Caption = 'Cidade:'
    end
    object lblValor: TLabel
      Left = 16
      Top = 154
      Width = 28
      Height = 13
      Caption = 'Valor:'
    end
    object lblMCC: TLabel
      Left = 160
      Top = 154
      Width = 26
      Height = 13
      Caption = 'MCC:'
    end
    object lblTxID: TLabel
      Left = 16
      Top = 200
      Width = 27
      Height = 13
      Caption = 'TxID:'
    end
    object cbxTipoChave: TComboBox
      Left = 16
      Top = 35
      Width = 150
      Height = 21
      Style = csDropDownList
      ItemHeight = 13
      TabOrder = 0
      OnChange = cbxTipoChaveChange
    end
    object edtChavePIX: TEdit
      Left = 180
      Top = 35
      Width = 250
      Height = 21
      TabOrder = 1
    end
    object btnValidarChave: TButton
      Left = 440
      Top = 33
      Width = 75
      Height = 25
      Caption = 'Validar'
      TabOrder = 2
      OnClick = btnValidarChaveClick
    end
    object edtNome: TEdit
      Left = 16
      Top = 81
      Width = 400
      Height = 21
      TabOrder = 3
    end
    object edtCidade: TEdit
      Left = 16
      Top = 127
      Width = 400
      Height = 21
      TabOrder = 4
    end
    object edtValor: TEdit
      Left = 16
      Top = 173
      Width = 121
      Height = 21
      TabOrder = 5
    end
    object edtMCC: TEdit
      Left = 160
      Top = 173
      Width = 121
      Height = 21
      TabOrder = 6
      Text = '0000'
    end
    object edtTxID: TEdit
      Left = 16
      Top = 219
      Width = 400
      Height = 21
      TabOrder = 7
    end
    object btnTestar: TButton
      Left = 520
      Top = 33
      Width = 75
      Height = 25
      Caption = 'Testar'
      TabOrder = 8
      OnClick = btnTestarClick
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 321
    Width = 617
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    object btnGerar: TButton
      Left = 200
      Top = 12
      Width = 100
      Height = 30
      Caption = 'Gerar QR Code'
      TabOrder = 0
      OnClick = btnGerarClick
    end
    object btnLimpar: TButton
      Left = 310
      Top = 12
      Width = 100
      Height = 30
      Caption = 'Limpar'
      TabOrder = 1
      OnClick = btnLimparClick
    end
  end
  object pnlQRCode: TPanel
    Left = 0
    Top = 371
    Width = 617
    Height = 229
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 3
    object imgQRCode: TImage
      Left = 225
      Top = 30
      Width = 150
      Height = 150
      Stretch = True
    end
    object lblInstrucoes: TLabel
      Left = 16
      Top = 0
      Width = 568
      Height = 26
      Alignment = taCenter
      AutoSize = False
      Caption = 
        'Ap'#243's gerar o QR Code, teste a leitura com um aplicativo de banco' +
        ' ou carteira digital'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = [fsItalic]
      ParentFont = False
      WordWrap = True
    end
    object lblInfo: TLabel
      Left = 0
      Top = 216
      Width = 617
      Height = 13
      Align = alBottom
      Alignment = taCenter
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGreen
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
    end
  end
  object memDebug: TMemo
    Left = 0
    Top = 600
    Width = 617
    Height = 50
    Align = alBottom
    ScrollBars = ssVertical
    TabOrder = 4
  end
end
