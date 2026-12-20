unit uMainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Grids, Teacher, Kafedra, Institution;

type
  { TMainForm }

  TMainForm = class(TForm)
    btnCreate: TButton;
    btnAddKafedra: TButton;
    btnDeleteKafedra: TButton;
    btnAddTeacher: TButton;
    btnShowKafedra: TButton;
    btnDeleteTeacher: TButton;
    btnSave: TButton;
    btnLoad: TButton;
    edInstitution: TEdit;
    edKafedra: TEdit;
    edFam: TEdit;
    edPost: TEdit;
    edWorktime: TEdit;
    edShowKafedra: TEdit;
    gridKafedras: TStringGrid;
    gridTeachers: TStringGrid;
    lblHeaderTitle: TLabel;
    lblInstitution: TLabel;
    lblKafedraPrompt: TLabel;
    lblTeacherPrompt: TLabel;
    lblFam: TLabel;
    lblPost: TLabel;
    lblWorktime: TLabel;
    lblQueueNote: TLabel;
    lblShowPrompt: TLabel;
    lblSumTitle: TLabel;
    lblSum: TLabel;
    lblAvgTitle: TLabel;
    lblAvg: TLabel;
    pnlHeader: TPanel;
    pnlLeft: TPanel;
    pnlRight: TPanel;
    procedure btnCreateClick(Sender: TObject);
    procedure btnAddKafedraClick(Sender: TObject);
    procedure btnDeleteKafedraClick(Sender: TObject);
    procedure btnAddTeacherClick(Sender: TObject);
    procedure btnShowKafedraClick(Sender: TObject);
    procedure btnDeleteTeacherClick(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnLoadClick(Sender: TObject);
  private
    FInstitution: TUchZavedeniye;
    function EnsureInstitution: Boolean;
    procedure RefreshKafedras;
    procedure RefreshTeachers(const AName: string);
    procedure RefreshSummary;
  public
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

destructor TMainForm.Destroy;
begin
  FInstitution.Free;
  inherited Destroy;
end;

function TMainForm.EnsureInstitution: Boolean;
begin
  Result := FInstitution <> nil;
  if not Result then
    ShowMessage('Сначала создайте учебное заведение');
end;

procedure TMainForm.RefreshSummary;
begin
  if FInstitution = nil then
  begin
    lblAvg.Caption := '';
    lblSum.Caption := '';
  end
  else
    lblAvg.Caption := FormatFloat('0.00', FInstitution.GetSrWorktime);
end;

procedure TMainForm.RefreshKafedras;
var
  I: Integer;
  K: TKafedra;
begin
  gridKafedras.RowCount := 1;
  if FInstitution = nil then
  begin
    RefreshSummary;
    Exit;
  end;
  gridKafedras.RowCount := FInstitution.GetCount + 1;
  for I := 1 to FInstitution.GetCount do
  begin
    K := FInstitution.GetKafedra(I);
    gridKafedras.Cells[0, I] := IntToStr(I);
    gridKafedras.Cells[1, I] := K.GetKafedraName;
  end;
  RefreshSummary;
end;

procedure TMainForm.RefreshTeachers(const AName: string);
var
  I: Integer;
  K: TKafedra;
  T: TTeacher;
begin
  gridTeachers.RowCount := 1;
  lblSum.Caption := '';
  if FInstitution = nil then
    Exit;
  K := FInstitution.FindKafedra(Trim(AName));
  if K = nil then
    Exit;
  gridTeachers.RowCount := K.StaffCount + 1;
  for I := 0 to K.StaffCount - 1 do
  begin
    T := K.GetTeacher(I);
    gridTeachers.Cells[0, I + 1] := IntToStr(I + 1);
    gridTeachers.Cells[1, I + 1] := T.GetFam;
    gridTeachers.Cells[2, I + 1] := T.GetPost;
    gridTeachers.Cells[3, I + 1] := IntToStr(T.GetWorktime);
  end;
  lblSum.Caption := IntToStr(K.GetSum);
end;

procedure TMainForm.btnCreateClick(Sender: TObject);
var
  Name: string;
begin
  Name := Trim(edInstitution.Text);
  if Name = '' then
  begin
    ShowMessage('Введите название учебного заведения');
    Exit;
  end;
  if (FInstitution <> nil) and
     (MessageDlg('Создать новое учебное заведение? Текущие данные будут потеряны.',
       mtConfirmation, [mbYes, mbNo], 0) <> mrYes) then
    Exit;
  try
    FreeAndNil(FInstitution);
    FInstitution := TUchZavedeniye.Create(Name);
  except
    on E: Exception do
    begin
      ShowMessage(E.Message);
      Exit;
    end;
  end;
  lblInstitution.Caption := Name;
  edShowKafedra.Text := '';
  RefreshKafedras;
  RefreshTeachers('');
end;

procedure TMainForm.btnAddKafedraClick(Sender: TObject);
begin
  if not EnsureInstitution then
    Exit;
  try
    FInstitution.AddKafedra(edKafedra.Text);
  except
    on E: Exception do
    begin
      ShowMessage(E.Message);
      Exit;
    end;
  end;
  edKafedra.Text := '';
  RefreshKafedras;
end;

procedure TMainForm.btnDeleteKafedraClick(Sender: TObject);
var
  Name: string;
begin
  if not EnsureInstitution then
    Exit;
  Name := Trim(edKafedra.Text);
  if Name = '' then
  begin
    ShowMessage('Введите название кафедры');
    Exit;
  end;
  if not FInstitution.DeleteKafedra(Name) then
  begin
    ShowMessage('Кафедра не найдена');
    Exit;
  end;
  if Trim(edShowKafedra.Text) = Name then
    edShowKafedra.Text := '';
  RefreshKafedras;
  RefreshTeachers(edShowKafedra.Text);
end;

procedure TMainForm.btnAddTeacherClick(Sender: TObject);
var
  Name, Fam, Post: string;
  K: TKafedra;
  Worktime: Integer;
begin
  if not EnsureInstitution then
    Exit;
  Name := Trim(edKafedra.Text);
  K := FInstitution.FindKafedra(Name);
  if K = nil then
  begin
    ShowMessage('Кафедра не найдена');
    Exit;
  end;
  Fam := Trim(edFam.Text);
  Post := Trim(edPost.Text);
  if (Fam = '') or (Post = '') then
  begin
    ShowMessage('Заполните фамилию и должность преподавателя');
    Exit;
  end;
  if not TryStrToInt(Trim(edWorktime.Text), Worktime) then
  begin
    ShowMessage('Учебная нагрузка должна быть целым числом');
    Exit;
  end;
  try
    K.AddTeacher(Fam, Post, Worktime);
  except
    on E: Exception do
    begin
      ShowMessage(E.Message);
      Exit;
    end;
  end;
  edFam.Text := '';
  edPost.Text := '';
  edWorktime.Text := '';
  RefreshKafedras;
  RefreshTeachers(edShowKafedra.Text);
end;

procedure TMainForm.btnShowKafedraClick(Sender: TObject);
var
  Name: string;
begin
  if not EnsureInstitution then
    Exit;
  Name := Trim(edShowKafedra.Text);
  if FInstitution.FindKafedra(Name) = nil then
  begin
    ShowMessage('Кафедра не найдена');
    RefreshTeachers('');
    Exit;
  end;
  RefreshTeachers(Name);
end;

procedure TMainForm.btnDeleteTeacherClick(Sender: TObject);
var
  Name: string;
  K: TKafedra;
  Removed: TTeacher;
begin
  if not EnsureInstitution then
    Exit;
  Name := Trim(edShowKafedra.Text);
  K := FInstitution.FindKafedra(Name);
  if K = nil then
  begin
    ShowMessage('Кафедра не найдена');
    Exit;
  end;
  Removed := K.DelTeacher;
  if Removed = nil then
  begin
    ShowMessage('В кафедре нет преподавателей');
    Exit;
  end;
  Removed.Free;
  RefreshTeachers(Name);
  RefreshSummary;
end;

procedure TMainForm.btnSaveClick(Sender: TObject);
var
  Dlg: TSaveDialog;
begin
  if not EnsureInstitution then
    Exit;
  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := 'Сохранить данные';
    Dlg.Filter := 'Файл данных (*.dat)|*.dat|Все файлы (*.*)|*.*';
    Dlg.DefaultExt := 'dat';
    Dlg.FileName := 'workload.dat';
    Dlg.Options := Dlg.Options + [ofOverwritePrompt];
    if not Dlg.Execute then
      Exit;
    try
      FInstitution.SaveToFile(Dlg.FileName);
      ShowMessage('Данные сохранены');
    except
      on E: Exception do
        ShowMessage('Ошибка сохранения: ' + E.Message);
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TMainForm.btnLoadClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := 'Загрузить данные';
    Dlg.Filter := 'Файл данных (*.dat)|*.dat|Все файлы (*.*)|*.*';
    Dlg.Options := Dlg.Options + [ofFileMustExist];
    if not Dlg.Execute then
      Exit;
    try
      if FInstitution = nil then
        FInstitution := TUchZavedeniye.Create('Без названия');
      FInstitution.LoadFromFile(Dlg.FileName);
      lblInstitution.Caption := FInstitution.GetName;
    except
      on E: Exception do
      begin
        ShowMessage('Ошибка загрузки: ' + E.Message);
        Exit;
      end;
    end;
    RefreshKafedras;
    RefreshTeachers(edShowKafedra.Text);
  finally
    Dlg.Free;
  end;
end;

end.
