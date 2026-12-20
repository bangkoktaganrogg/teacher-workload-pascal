unit Institution;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Teacher, Kafedra;

type
  EInstitutionError = class(Exception);

  { Учебное заведение: разомкнутый упорядоченный однонаправленный список
    с заголовком; элементы списка — кафедры }
  TUchZavedeniye = class
  private
    FName: string;
    FHeader: TKafedra;
    FCount: Integer;
    procedure Clear;
    function FindPrevious(const AName: string): TKafedra;
  public
    constructor Create(AName: string);
    destructor Destroy; override;

    function GetName: string;
    function GetCount: Integer;
    function FindKafedra(const AName: string): TKafedra;
    function GetKafedra(Index: Integer): TKafedra; // Index: 1..Count
    procedure AddKafedra(const AName: string);
    function DeleteKafedra(const AName: string): Boolean;

    function GetSum: Integer;
    function GetSrWorktime: Real;

    procedure SaveToFile(const AFileName: string);
    procedure LoadFromFile(const AFileName: string);
  end;

implementation

const
  FileHeader = 'TEACHER-WORKLOAD 1';
  KeyInstitution = 'INSTITUTION';
  KeyKafedra = 'KAFEDRA';
  KeyTeacher = 'TEACHER';
  FieldSep = '|';

function EscapeField(const S: string): string;
var
  I: Integer;
  C: Char;
begin
  Result := '';
  for I := 1 to Length(S) do
  begin
    C := S[I];
    case C of
      '%': Result := Result + '%25';
      '|': Result := Result + '%7C';
      #13: Result := Result + '%0D';
      #10: Result := Result + '%0A';
    else
      Result := Result + C;
    end;
  end;
end;

function UnescapeField(const S: string): string;
var
  I: Integer;
  Code: string;
begin
  Result := '';
  I := 1;
  while I <= Length(S) do
  begin
    if (S[I] = '%') and (I + 2 <= Length(S)) then
    begin
      Code := Copy(S, I + 1, 2);
      if Code = '25' then
      begin
        Result := Result + '%';
        Inc(I, 3);
        Continue;
      end
      else if Code = '7C' then
      begin
        Result := Result + '|';
        Inc(I, 3);
        Continue;
      end
      else if Code = '0D' then
      begin
        Result := Result + #13;
        Inc(I, 3);
        Continue;
      end
      else if Code = '0A' then
      begin
        Result := Result + #10;
        Inc(I, 3);
        Continue;
      end;
    end;
    Result := Result + S[I];
    Inc(I);
  end;
end;

function SplitLine(const Line: string): TStringList;
var
  I, Start: Integer;
begin
  Result := TStringList.Create;
  Start := 1;
  for I := 1 to Length(Line) do
    if Line[I] = FieldSep then
    begin
      Result.Add(Copy(Line, Start, I - Start));
      Start := I + 1;
    end;
  Result.Add(Copy(Line, Start, Length(Line) - Start + 1));
end;

constructor TUchZavedeniye.Create(AName: string);
begin
  AName := Trim(AName);
  if AName = '' then
    raise EInstitutionError.Create('Название учебного заведения не может быть пустым');
  FName := AName;
  FHeader := TKafedra.Create('__header__');
  FHeader.SetNext(FHeader);
  FCount := 0;
end;

destructor TUchZavedeniye.Destroy;
begin
  Clear;
  FHeader.Free;
  inherited Destroy;
end;

procedure TUchZavedeniye.Clear;
var
  P, NextP: TKafedra;
begin
  if FHeader = nil then
    Exit;
  P := FHeader.GetNext;
  while P <> FHeader do
  begin
    NextP := P.GetNext;
    P.Free;
    P := NextP;
  end;
  FHeader.SetNext(FHeader);
  FCount := 0;
end;

function TUchZavedeniye.GetName: string;
begin
  Result := FName;
end;

function TUchZavedeniye.GetCount: Integer;
begin
  Result := FCount;
end;

function TUchZavedeniye.FindKafedra(const AName: string): TKafedra;
var
  P: TKafedra;
begin
  Result := nil;
  P := FHeader.GetNext;
  while (P <> FHeader) and (P.GetKafedraName <> AName) do
    P := P.GetNext;
  if P <> FHeader then
    Result := P;
end;

function TUchZavedeniye.FindPrevious(const AName: string): TKafedra;
var
  P: TKafedra;
begin
  Result := nil;
  P := FHeader;
  while P.GetNext <> FHeader do
  begin
    if P.GetNext.GetKafedraName = AName then
      Exit(P);
    P := P.GetNext;
  end;
end;

function TUchZavedeniye.GetKafedra(Index: Integer): TKafedra;
var
  I: Integer;
  P: TKafedra;
begin
  Result := nil;
  if (Index < 1) or (Index > FCount) then
    Exit;
  P := FHeader.GetNext;
  for I := 1 to Index - 1 do
    P := P.GetNext;
  Result := P;
end;

procedure TUchZavedeniye.AddKafedra(const AName: string);
var
  Name: string;
  P, NewNode: TKafedra;
begin
  Name := Trim(AName);
  if Name = '' then
    raise EInstitutionError.Create('Название кафедры не может быть пустым');
  if FindKafedra(Name) <> nil then
    raise EInstitutionError.Create('Кафедра «' + Name + '» уже существует');

  { Вставка в упорядоченный по названию список }
  P := FHeader;
  while (P.GetNext <> FHeader) and
        (P.GetNext.GetKafedraName < Name) do
    P := P.GetNext;

  NewNode := TKafedra.Create(Name);
  NewNode.SetNext(P.GetNext);
  P.SetNext(NewNode);
  Inc(FCount);
end;

function TUchZavedeniye.DeleteKafedra(const AName: string): Boolean;
var
  Prev, Victim: TKafedra;
begin
  Result := False;
  Prev := FindPrevious(AName);
  if Prev = nil then
    Exit;
  Victim := Prev.GetNext;
  Prev.SetNext(Victim.GetNext);
  Victim.Free;
  Dec(FCount);
  Result := True;
end;

function TUchZavedeniye.GetSum: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 1 to FCount do
    Result := Result + GetKafedra(I).GetSum;
end;

function TUchZavedeniye.GetSrWorktime: Real;
var
  I, TotalTeachers: Integer;
begin
  TotalTeachers := 0;
  for I := 1 to FCount do
    TotalTeachers := TotalTeachers + GetKafedra(I).GetStaffCount;
  if TotalTeachers = 0 then
    Result := 0
  else
    Result := GetSum / TotalTeachers;
end;

procedure TUchZavedeniye.SaveToFile(const AFileName: string);
var
  Stream: TFileStream;
  Data: string;
  I, J: Integer;
  K: TKafedra;
begin
  Data := FileHeader + LineEnding;
  Data := Data + KeyInstitution + FieldSep + EscapeField(FName) + LineEnding;
  for I := 1 to FCount do
  begin
    K := GetKafedra(I);
    Data := Data + KeyKafedra + FieldSep + EscapeField(K.GetKafedraName) + LineEnding;
    for J := 0 to K.StaffCount - 1 do
      Data := Data + KeyTeacher + FieldSep +
        EscapeField(K.GetTeacher(J).GetFam) + FieldSep +
        EscapeField(K.GetTeacher(J).GetPost) + FieldSep +
        IntToStr(K.GetTeacher(J).GetWorktime) + LineEnding;
  end;

  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    if Length(Data) > 0 then
      Stream.WriteBuffer(Data[1], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure TUchZavedeniye.LoadFromFile(const AFileName: string);
var
  Stream: TFileStream;
  Raw: string;
  Lines: TStringList;
  I, Worktime: Integer;
  Line, InstName: string;
  Fields: TStringList;
  Temp: TUchZavedeniye;
  CurrentKafedra: TKafedra;
begin
  Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Raw, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Raw[1], Stream.Size);
  finally
    Stream.Free;
  end;

  Lines := TStringList.Create;
  try
    Lines.Text := Raw;
    if (Lines.Count = 0) or (Trim(Lines[0]) <> FileHeader) then
      raise EInstitutionError.Create('Файл имеет неверный формат');

    InstName := '';
    for I := 1 to Lines.Count - 1 do
    begin
      Line := Lines[I];
      if Trim(Line) = '' then
        Continue;
      Fields := SplitLine(Line);
      try
        if (Fields[0] = KeyInstitution) and (Fields.Count = 2) then
        begin
          InstName := UnescapeField(Fields[1]);
          Break;
        end;
      finally
        Fields.Free;
      end;
    end;
    if Trim(InstName) = '' then
      raise EInstitutionError.Create('В файле не указано учебное заведение');

    Temp := TUchZavedeniye.Create(InstName);
    try
      CurrentKafedra := nil;
      for I := 1 to Lines.Count - 1 do
      begin
        Line := Lines[I];
        if Trim(Line) = '' then
          Continue;
        Fields := SplitLine(Line);
        try
          if Fields[0] = KeyInstitution then
            Continue
          else if (Fields[0] = KeyKafedra) and (Fields.Count = 2) then
          begin
            CurrentKafedra := Temp.FindKafedra(UnescapeField(Fields[1]));
            if CurrentKafedra = nil then
            begin
              Temp.AddKafedra(UnescapeField(Fields[1]));
              CurrentKafedra := Temp.FindKafedra(UnescapeField(Fields[1]));
            end;
          end
          else if (Fields[0] = KeyTeacher) and (Fields.Count = 4) then
          begin
            if CurrentKafedra = nil then
              raise EInstitutionError.Create('Преподаватель указан до кафедры');
            if not TryStrToInt(Fields[3], Worktime) then
              raise EInstitutionError.Create('Некорректная учебная нагрузка в файле');
            CurrentKafedra.AddTeacher(UnescapeField(Fields[1]),
              UnescapeField(Fields[2]), Worktime);
          end
          else
            raise EInstitutionError.Create('Повреждённая строка файла: ' + Line);
        finally
          Fields.Free;
        end;
      end;

      Clear;
      FHeader.Free;
      FName := Temp.FName;
      FHeader := Temp.FHeader;
      FCount := Temp.FCount;
      Temp.FHeader := nil;
      Temp.FCount := 0;
    finally
      Temp.Free;
    end;
  finally
    Lines.Free;
  end;
end;

end.
