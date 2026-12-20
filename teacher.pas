unit Teacher;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  { Преподаватель кафедры }
  TTeacher = class
  private
    FFam: string;
    FPost: string;
    FWorktime: Integer;
  public
    constructor Create(AFam, APost: string; AWorktime: Integer);
    function GetFam: string;
    procedure SetFam(AValue: string);
    function GetPost: string;
    procedure SetPost(AValue: string);
    function GetWorktime: Integer;
    procedure SetWorktime(AValue: Integer);
    function GetData: string;
  end;

implementation

constructor TTeacher.Create(AFam, APost: string; AWorktime: Integer);
begin
  FFam := AFam;
  FPost := APost;
  FWorktime := AWorktime;
end;

function TTeacher.GetFam: string;
begin
  Result := FFam;
end;

procedure TTeacher.SetFam(AValue: string);
begin
  FFam := AValue;
end;

function TTeacher.GetPost: string;
begin
  Result := FPost;
end;

procedure TTeacher.SetPost(AValue: string);
begin
  FPost := AValue;
end;

function TTeacher.GetWorktime: Integer;
begin
  Result := FWorktime;
end;

procedure TTeacher.SetWorktime(AValue: Integer);
begin
  FWorktime := AValue;
end;

function TTeacher.GetData: string;
begin
  Result := 'Фамилия: ' + FFam + ', должность: ' + FPost +
    ', нагрузка: ' + IntToStr(FWorktime) + ' ч';
end;

end.
