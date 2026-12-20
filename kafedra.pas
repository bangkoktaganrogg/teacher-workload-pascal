unit Kafedra;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Teacher;

type
  EKafedraError = class(Exception);

  { Кафедра: очередь преподавателей на динамическом массиве со сдвигом }
  TKafedra = class
  private
    FStaff: array of TTeacher;
    FName: string;
    FNext: TKafedra;
  public
    constructor Create(AName: string);
    destructor Destroy; override;
    function GetKafedraName: string;
    procedure SetKafedraName(AValue: string);
    function GetNext: TKafedra;
    procedure SetNext(ANext: TKafedra);

    function GetStaffCount: Integer;
    function GetTeacher(Index: Integer): TTeacher;
    procedure AddTeacher(AFam, APost: string; AWorktime: Integer);
    function DelTeacher: TTeacher;
    function FindTeacher(AFam: string): TTeacher;
    function GetSum: Integer;
    function GetSrWorktime: Real;
    function GetAllKafedraData: string;

    property StaffCount: Integer read GetStaffCount;
  end;

implementation

constructor TKafedra.Create(AName: string);
begin
  AName := Trim(AName);
  if AName = '' then
    raise EKafedraError.Create('Название кафедры не может быть пустым');
  FName := AName;
  FNext := nil;
  SetLength(FStaff, 0);
end;

destructor TKafedra.Destroy;
var
  I: Integer;
begin
  for I := 0 to High(FStaff) do
    FStaff[I].Free;
  SetLength(FStaff, 0);
  inherited Destroy;
end;

function TKafedra.GetStaffCount: Integer;
begin
  Result := Length(FStaff);
end;

function TKafedra.GetKafedraName: string;
begin
  Result := FName;
end;

procedure TKafedra.SetKafedraName(AValue: string);
begin
  AValue := Trim(AValue);
  if AValue = '' then
    raise EKafedraError.Create('Название кафедры не может быть пустым');
  FName := AValue;
end;

function TKafedra.GetNext: TKafedra;
begin
  Result := FNext;
end;

procedure TKafedra.SetNext(ANext: TKafedra);
begin
  FNext := ANext;
end;

function TKafedra.GetTeacher(Index: Integer): TTeacher;
begin
  if (Index < 0) or (Index >= Length(FStaff)) then
    Result := nil
  else
    Result := FStaff[Index];
end;

procedure TKafedra.AddTeacher(AFam, APost: string; AWorktime: Integer);
var
  N: Integer;
begin
  AFam := Trim(AFam);
  APost := Trim(APost);
  if AFam = '' then
    raise EKafedraError.Create('Не указана фамилия преподавателя');
  if APost = '' then
    raise EKafedraError.Create('Не указана должность преподавателя');
  if AWorktime < 0 then
    raise EKafedraError.Create('Учебная нагрузка не может быть отрицательной');
  if FindTeacher(AFam) <> nil then
    raise EKafedraError.Create('Преподаватель с фамилией «' + AFam +
      '» уже есть в кафедре');

  N := Length(FStaff);
  SetLength(FStaff, N + 1);
  FStaff[N] := TTeacher.Create(AFam, APost, AWorktime);
end;

function TKafedra.DelTeacher: TTeacher;
var
  I: Integer;
begin
  if Length(FStaff) = 0 then
    Exit(nil);
  Result := FStaff[0];
  for I := 0 to High(FStaff) - 1 do
    FStaff[I] := FStaff[I + 1];
  SetLength(FStaff, Length(FStaff) - 1);
end;

function TKafedra.FindTeacher(AFam: string): TTeacher;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to High(FStaff) do
    if FStaff[I].GetFam = AFam then
      Exit(FStaff[I]);
end;

function TKafedra.GetSum: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FStaff) do
    Result := Result + FStaff[I].GetWorktime;
end;

function TKafedra.GetSrWorktime: Real;
begin
  if Length(FStaff) = 0 then
    Result := 0
  else
    Result := GetSum / Length(FStaff);
end;

function TKafedra.GetAllKafedraData: string;
var
  I: Integer;
begin
  Result := 'Кафедра: ' + FName + LineEnding;
  for I := 0 to High(FStaff) do
    Result := Result + '  ' + FStaff[I].GetData + LineEnding;
  Result := Result + '  Суммарная нагрузка: ' + IntToStr(GetSum) + ' ч';
end;

end.
