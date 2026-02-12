unit Config.Ini;

interface

uses
  System.SysUtils,
  System.IniFiles;

const
  CSecDatabase = 'Database';
  CSecPaths = 'Paths';
  CKeyServer = 'Server';
  CKeyDatabase = 'Database';
  CKeyUser = 'User_Name';
  CKeyPassword = 'Password';
  CKeyCodigoEmpresa = 'CodigoEmpresa';
  CKeyImagesPath = 'ImagesPath';
  CKeyLogsPath = 'LogsPath';

  CDefServer = 'localhost';
  CDefDatabase = '';
  CDefUser = 'SYSDBA';
  CDefPassword = 'masterkey';
  CDefCodigoEmpresa = '1';
  CDefImagesPath = 'uploads';
  CDefLogsPath = 'logs';

function ConfigPath: string;
function GetConfigStr(const ASection, AKey, ADefault: string): string;
procedure SetConfigStr(const ASection, AKey, AValue: string);
function GetConfigInt(const ASection, AKey: string; ADefault: Integer): Integer;
procedure SetConfigInt(const ASection, AKey: string; AValue: Integer);

implementation

function ConfigPath: string;
var
  S: string;
begin
  S := GetEnvironmentVariable('APPDATA');
  if S = '' then
    S := ExtractFilePath(ParamStr(0));
  Result := IncludeTrailingPathDelimiter(S) + 'Ensicom';
  if not DirectoryExists(Result) then
    ForceDirectories(Result);
  Result := IncludeTrailingPathDelimiter(Result) + 'ApiServer.ini';
end;

function GetConfigStr(const ASection, AKey, ADefault: string): string;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ConfigPath);
  try
    Result := Ini.ReadString(ASection, AKey, ADefault);
  finally
    Ini.Free;
  end;
end;

procedure SetConfigStr(const ASection, AKey, AValue: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ConfigPath);
  try
    Ini.WriteString(ASection, AKey, AValue);
  finally
    Ini.Free;
  end;
end;

function GetConfigInt(const ASection, AKey: string; ADefault: Integer): Integer;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ConfigPath);
  try
    Result := Ini.ReadInteger(ASection, AKey, ADefault);
  finally
    Ini.Free;
  end;
end;

procedure SetConfigInt(const ASection, AKey: string; AValue: Integer);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ConfigPath);
  try
    Ini.WriteInteger(ASection, AKey, AValue);
  finally
    Ini.Free;
  end;
end;

end.
