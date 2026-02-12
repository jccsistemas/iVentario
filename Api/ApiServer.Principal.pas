unit ApiServer.Principal;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Math,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  Vcl.FileCtrl,
  System.Skia,
  Vcl.Buttons,
  Vcl.Skia,
  Horse,
  System.ImageList,
  Vcl.ImgList,
  Config.Ini;

type
  TFrmPrincipal = class(TForm)
    Panel1: TPanel;
    PanelTools: TPanel;
    PanelStatus: TPanel;
    PageControl1: TPageControl;
    TabSheetLog: TTabSheet;
    TabSheetConfiguracao: TTabSheet;
    ScrollBoxConfig: TScrollBox;
    GroupBoxDatabase: TGroupBox;
    lblDbServer: TLabel;
    lblDbPath: TLabel;
    lblDbUser: TLabel;
    lblDbPassword: TLabel;
    lblCodigoEmpresa: TLabel;
    edtDbServer: TEdit;
    edtDbPath: TEdit;
    btnDbBrowse: TButton;
    edtDbUser: TEdit;
    edtDbPassword: TEdit;
    edtCodigoEmpresa: TEdit;
    btnTestarConexao: TButton;
    GroupBoxImagens: TGroupBox;
    lblImagesPath: TLabel;
    edtImagesPath: TEdit;
    btnImagesBrowse: TButton;
    GroupBoxLogs: TGroupBox;
    lblLogsPath: TLabel;
    edtLogsPath: TEdit;
    btnLogsBrowse: TButton;
    btnSalvarConfig: TButton;
    MemoLog: TMemo;
    SkSvg1: TSkSvg;
    btnStart: TSpeedButton;
    btnStop: TSpeedButton;
    SpeedButton3: TSpeedButton;
    ImageList1: TImageList;
    SkSvg2: TSkSvg;
    procedure FormCreate(Sender: TObject);
    procedure btnStartClick(Sender: TObject);
    procedure btnStopClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure SpeedButton3Click(Sender: TObject);
    procedure btnDbBrowseClick(Sender: TObject);
    procedure btnImagesBrowseClick(Sender: TObject);
    procedure btnLogsBrowseClick(Sender: TObject);
    procedure btnSalvarConfigClick(Sender: TObject);
    procedure btnTestarConexaoClick(Sender: TObject);
  private
    procedure CarregarConfig;
    procedure GravarConfig;
  public
    { Public declarations }
    procedure Servicos;
    procedure Status;
    procedure Start;
    procedure Stop;
    function IIf(AValue: Boolean; const ATrue: String; const AFalse: String): String;
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

{$R *.dfm}

{ TFrmPrincipal }

procedure TFrmPrincipal.btnStartClick(Sender: TObject);
begin
  Start;
end;

procedure TFrmPrincipal.btnStopClick(Sender: TObject);
begin
 Stop;
end;

procedure TFrmPrincipal.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if THorse.IsRunning then
    Stop;
end;

procedure TFrmPrincipal.FormCreate(Sender: TObject);
begin
  CarregarConfig;
  Servicos;
end;

procedure TFrmPrincipal.CarregarConfig;
begin
  edtDbServer.Text := GetConfigStr(CSecDatabase, CKeyServer, CDefServer);
  edtDbPath.Text := GetConfigStr(CSecDatabase, CKeyDatabase, CDefDatabase);
  edtDbUser.Text := GetConfigStr(CSecDatabase, CKeyUser, CDefUser);
  edtDbPassword.Text := GetConfigStr(CSecDatabase, CKeyPassword, CDefPassword);
  edtCodigoEmpresa.Text := GetConfigStr(CSecDatabase, CKeyCodigoEmpresa, CDefCodigoEmpresa);
  edtImagesPath.Text := GetConfigStr(CSecPaths, CKeyImagesPath, ExtractFilePath(ParamStr(0)) + CDefImagesPath);
  edtLogsPath.Text := GetConfigStr(CSecPaths, CKeyLogsPath, ExtractFilePath(ParamStr(0)) + CDefLogsPath);
end;

procedure TFrmPrincipal.GravarConfig;
begin
  SetConfigStr(CSecDatabase, CKeyServer, edtDbServer.Text);
  SetConfigStr(CSecDatabase, CKeyDatabase, edtDbPath.Text);
  SetConfigStr(CSecDatabase, CKeyUser, edtDbUser.Text);
  SetConfigStr(CSecDatabase, CKeyPassword, edtDbPassword.Text);
  SetConfigStr(CSecDatabase, CKeyCodigoEmpresa, edtCodigoEmpresa.Text);
  SetConfigStr(CSecPaths, CKeyImagesPath, edtImagesPath.Text);
  SetConfigStr(CSecPaths, CKeyLogsPath, edtLogsPath.Text);
  ShowMessage('Configura'#231#227'o salva.');
end;

procedure TFrmPrincipal.btnDbBrowseClick(Sender: TObject);
var
  D: TOpenDialog;
begin
  D := TOpenDialog.Create(nil);
  try
    D.Filter := 'Firebird (*.fdb)|*.fdb|Todos|*.*';
    D.FileName := edtDbPath.Text;
    if D.Execute then
      edtDbPath.Text := D.FileName;
  finally
    D.Free;
  end;
end;

procedure TFrmPrincipal.btnImagesBrowseClick(Sender: TObject);
var
  Dir: string;
begin
  Dir := edtImagesPath.Text;
  if SelectDirectory('Pasta de imagens', '', Dir) then
    edtImagesPath.Text := Dir;
end;

procedure TFrmPrincipal.btnLogsBrowseClick(Sender: TObject);
var
  Dir: string;
begin
  Dir := edtLogsPath.Text;
  if SelectDirectory('Pasta de logs', '', Dir) then
    edtLogsPath.Text := Dir;
end;

procedure TFrmPrincipal.btnSalvarConfigClick(Sender: TObject);
begin
  if THorse.IsRunning then
    ShowMessage('Pare o servidor antes de alterar a configura'#231#227'o.')
  else
    GravarConfig;
end;

procedure TFrmPrincipal.btnTestarConexaoClick(Sender: TObject);
begin
  ShowMessage('Teste de conex'#227'o com Firebird ser'#225' implementado na etapa do backend (FireDAC).');
end;

function TFrmPrincipal.IIf(AValue: Boolean; const ATrue,
  AFalse: String): String;
begin
  if AValue then
    Result := ATrue
  else
    Result := AFalse;
end;

procedure TFrmPrincipal.Servicos;
begin
  THorse.Get('ping',
    procedure(Req: THorseRequest; Res: THorseResponse)
    begin
      Res.Send('pong');
    end);
end;

procedure TFrmPrincipal.SpeedButton3Click(Sender: TObject);
begin
  Close;
end;

procedure TFrmPrincipal.Start;
begin
  THorse.Listen(9000);
  Status;
end;

procedure TFrmPrincipal.Status;
begin
  btnStop.Enabled  := THorse.IsRunning;
  btnStart.Enabled := not THorse.IsRunning;
  //edtPort.Enabled := not THorse.IsRunning;
  PanelStatus.Caption := IIf(THorse.IsRunning,
    'Servidor Rodando na Porta 9000','Serviudor Parado');
end;

procedure TFrmPrincipal.Stop;
begin
  THorse.StopListen;
end;

end.
