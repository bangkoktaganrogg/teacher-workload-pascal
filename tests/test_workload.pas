program test_workload;

{ Консольные тесты классов Teacher, Kafedra, Institution.
  Сборка и запуск: см. README.md, раздел «Тесты». }

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, Teacher, Kafedra, Institution;

var
  Passed: Integer = 0;
  Failed: Integer = 0;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if ACondition then
    Inc(Passed)
  else
  begin
    Inc(Failed);
    Writeln('  FAIL: ', AMessage);
  end;
end;

procedure RunTests;
var
  U, Loaded: TUchZavedeniye;
  K, K2: TKafedra;
  T, Removed: TTeacher;
  FileName: string;

  procedure ExpectInstitutionError(const AMessage: string; const Action: string);
  begin
    Check(False, AMessage + ' (' + Action + ': ожидалось исключение)');
  end;

begin
  Writeln('TTeacher');
  T := TTeacher.Create('Иванов', 'доцент', 100);
  try
    Check(T.GetFam = 'Иванов', 'фамилия');
    Check(T.GetPost = 'доцент', 'должность');
    Check(T.GetWorktime = 100, 'нагрузка');
    T.SetFam('Петров');
    T.SetPost('профессор');
    T.SetWorktime(150);
    Check(T.GetFam = 'Петров', 'смена фамилии');
    Check(T.GetPost = 'профессор', 'смена должности');
    Check(T.GetWorktime = 150, 'смена нагрузки');
  finally
    T.Free;
  end;

  Writeln('TKafedra');
  K := TKafedra.Create('Информатика');
  try
    Check(K.GetKafedraName = 'Информатика', 'название кафедры');
    Check(K.StaffCount = 0, 'пустая кафедра');
    Check(K.DelTeacher = nil, 'удаление из пустой очереди возвращает nil');
    Check(K.GetSum = 0, 'сумма пустой кафедры');
    Check(K.GetSrWorktime = 0, 'средняя пустой кафедры');

    K.AddTeacher('Иванов', 'доцент', 100);
    K.AddTeacher('Петров', 'профессор', 150);
    K.AddTeacher('Сидоров', 'старший преподаватель', 50);
    Check(K.StaffCount = 3, 'добавлено 3 преподавателя');
    Check(K.GetSum = 300, 'суммарная нагрузка 300');
    Check(K.GetSrWorktime = 100, 'средняя нагрузка 100');
    Check(K.GetTeacher(0).GetFam = 'Иванов', 'первый в очереди — Иванов');
    Check(K.GetTeacher(-1) = nil, 'индекс -1');
    Check(K.GetTeacher(3) = nil, 'индекс за границей');
    Check(K.FindTeacher('Петров') <> nil, 'поиск существующего преподавателя');
    Check(K.FindTeacher('Сидорова') = nil, 'поиск отсутствующего преподавателя');

    try
      K.AddTeacher('Петров', 'доцент', 10);
      Check(False, 'дубликат фамилии должен вызывать исключение');
    except
      on E: EKafedraError do
        Check(True, 'дубликат фамилии');
    end;
    try
      K.AddTeacher('Сидорова', 'доцент', -5);
      Check(False, 'отрицательная нагрузка должна вызывать исключение');
    except
      on E: EKafedraError do
        Check(True, 'отрицательная нагрузка');
    end;
    try
      K.AddTeacher('  ', 'доцент', 10);
      Check(False, 'пустая фамилия должна вызывать исключение');
    except
      on E: EKafedraError do
        Check(True, 'пустая фамилия');
    end;

    Removed := K.DelTeacher;
    Check((Removed <> nil) and (Removed.GetFam = 'Иванов'),
      'очередь: первым удаляется Иванов');
    Removed.Free;
    Check(K.StaffCount = 2, 'после удаления осталось 2');
    Check(K.GetTeacher(0).GetFam = 'Петров', 'сдвиг после удаления');
    Check(K.GetSum = 200, 'сумма после удаления');
    Removed := K.DelTeacher;
    Removed.Free;
    Removed := K.DelTeacher;
    Removed.Free;
    Check(K.StaffCount = 0, 'очередь опустошена');
    Check(K.DelTeacher = nil, 'удаление из опустевшей очереди');

    try
      TKafedra.Create('  ');
      Check(False, 'пустое название кафедры должно вызывать исключение');
    except
      on E: EKafedraError do
        Check(True, 'пустое название кафедры');
    end;
  finally
    K.Free;
  end;

  Writeln('TUchZavedeniye: список кафедр');
  try
    TUchZavedeniye.Create('');
    Check(False, 'пустое название заведения должно вызывать исключение');
  except
    on E: EInstitutionError do
      Check(True, 'пустое название заведения');
  end;

  U := TUchZavedeniye.Create('ТИСБИ');
  try
    Check(U.GetName = 'ТИСБИ', 'название заведения');
    Check(U.GetCount = 0, 'пустой список кафедр');
    Check(U.GetKafedra(1) = nil, 'GetKafedra на пустом списке');
    Check(U.FindKafedra('Информатика') = nil, 'поиск на пустом списке завершается');

    U.AddKafedra('Физика');
    U.AddKafedra('Информатика');
    U.AddKafedra('Математика');
    Check(U.GetCount = 3, 'добавлено 3 кафедры');
    Check(U.GetKafedra(1).GetKafedraName = 'Информатика', 'сортировка: 1-я — Информатика');
    Check(U.GetKafedra(2).GetKafedraName = 'Математика', 'сортировка: 2-я — Математика');
    Check(U.GetKafedra(3).GetKafedraName = 'Физика', 'сортировка: 3-я — Физика');
    Check(U.GetKafedra(0) = nil, 'GetKafedra(0) = nil');
    Check(U.GetKafedra(4) = nil, 'GetKafedra(4) = nil');

    try
      U.AddKafedra('Физика');
      Check(False, 'дубликат кафедры должен вызывать исключение');
    except
      on E: EInstitutionError do
        Check(True, 'дубликат кафедры');
    end;
    try
      U.AddKafedra('  ');
      Check(False, 'пустое название кафедры в списке');
    except
      on E: EInstitutionError do
        Check(True, 'пустое название кафедры в списке');
    end;

    K := U.FindKafedra('Физика');
    Check(K <> nil, 'поиск существующей кафедры');
    Check(U.FindKafedra('Химия') = nil, 'поиск отсутствующей кафедры');

    K.AddTeacher('Иванов', 'доцент', 100);
    K.AddTeacher('Петров', 'профессор', 150);
    K2 := U.FindKafedra('Информатика');
    K2.AddTeacher('Сидоров', 'ассистент', 50);
    Check(U.GetSum = 300, 'сумма по заведению 300');
    Check(U.GetSrWorktime = 100, 'средняя по заведению 100');

    Check(U.DeleteKafedra('Математика'), 'удаление средней кафедры');
    Check(U.GetCount = 2, 'после удаления осталось 2 кафедры');
    Check(U.GetKafedra(1).GetKafedraName = 'Информатика', 'порядок после удаления (1)');
    Check(U.GetKafedra(2).GetKafedraName = 'Физика', 'порядок после удаления (2)');
    Check(not U.DeleteKafedra('Математика'), 'повторное удаление возвращает False');
    Check(not U.DeleteKafedra('Химия'), 'удаление несуществующей возвращает False');
    Check(U.GetCount = 2, 'счётчик не изменился при неудачном удалении');
    Check(U.GetSum = 300, 'сумма не изменилась после удаления пустой кафедры');

    Check(U.DeleteKafedra('Физика'), 'удаление первой кафедры');
    Check(U.GetCount = 1, 'осталась 1 кафедра');
    Check(U.GetKafedra(1).GetKafedraName = 'Информатика', 'осталась Информатика');
    Check(U.GetSum = 50, 'сумма пересчитана');
    Check(U.GetSrWorktime = 50, 'средняя пересчитана');

    U.AddKafedra('Физика');
    K := U.FindKafedra('Физика');
    K.AddTeacher('Иванов', 'доцент', 100);
    K.AddTeacher('Петров', 'профессор', 150);
    K2 := U.FindKafedra('Информатика');
    K2.AddTeacher('Козлов', 'старший преподаватель', 80);
    Check(U.GetSum = 380, 'сумма перед сохранением 380');
  finally
    U.Free;
  end;

  Writeln('Сохранение и загрузка');
  FileName := IncludeTrailingPathDelimiter(GetTempDir) + 'teacher_workload_test.dat';
  U := TUchZavedeniye.Create('ТИСБИ | филиал 100%');
  try
    U.AddKafedra('Физика');
    U.AddKafedra('Кафедра | специальная');
    K := U.FindKafedra('Физика');
    K.AddTeacher('Иванов', 'доцент', 100);
    K.AddTeacher('Петров', 'профессор', 150);
    K := U.FindKafedra('Кафедра | специальная');
    K.AddTeacher('Сидоров', 'ассистент', 50);
    U.SaveToFile(FileName);

    Loaded := TUchZavedeniye.Create('Заглушка');
    try
      Loaded.LoadFromFile(FileName);
      Check(Loaded.GetName = 'ТИСБИ | филиал 100%', 'название заведения после загрузки');
      Check(Loaded.GetCount = 2, 'число кафедр после загрузки');
      Check(Loaded.GetKafedra(1).GetKafedraName = 'Кафедра | специальная',
        'спецсимволы в названии кафедры');
      Check(Loaded.GetKafedra(2).GetKafedraName = 'Физика', 'порядок кафедр после загрузки');
      K := Loaded.FindKafedra('Физика');
      Check(K.StaffCount = 2, 'преподавателей в Физике');
      Check(K.GetTeacher(0).GetFam = 'Иванов', 'порядок очереди после загрузки (1)');
      Check(K.GetTeacher(1).GetFam = 'Петров', 'порядок очереди после загрузки (2)');
      Check(K.GetSum = 250, 'сумма Физики после загрузки');
      Check(Loaded.GetSum = 300, 'сумма заведения после загрузки');
      Check(Loaded.GetSrWorktime = 100, 'средняя заведения после загрузки');

      { Повторная загрузка заменяет данные, а не добавляет их }
      Loaded.LoadFromFile(FileName);
      Check(Loaded.GetCount = 2, 'данные не дублируются при повторной загрузке');
      Check(Loaded.GetSum = 300, 'сумма после повторной загрузки');
    finally
      Loaded.Free;
    end;

    { Повреждённый файл не должен портить загруженный объект }
    with TStringList.Create do
    try
      Text := 'TEACHER-WORKLOAD 1' + LineEnding + 'INSTITUTION|Другой' +
        LineEnding + 'KAFEDRA|Математика' + LineEnding +
        'TEACHER|Ошибка|доцент|нечисло' + LineEnding;
      SaveToFile(FileName);
    finally
      Free;
    end;
    Loaded := TUchZavedeniye.Create('Проверка');
    try
      Loaded.AddKafedra('Исходная');
      try
        Loaded.LoadFromFile(FileName);
        Check(False, 'повреждённый файл должен вызывать исключение');
      except
        on E: EInstitutionError do
          Check(True, 'повреждённый файл');
      end;
      Check(Loaded.GetName = 'Проверка', 'имя не изменилось при ошибке загрузки');
      Check(Loaded.GetCount = 1, 'список не изменился при ошибке загрузки');
      Check(Loaded.GetKafedra(1).GetKafedraName = 'Исходная',
        'кафедра не изменилась при ошибке загрузки');
    finally
      Loaded.Free;
    end;
  finally
    U.Free;
    if FileExists(FileName) then
      DeleteFile(FileName);
  end;
end;

begin
  RunTests;
  Writeln;
  Writeln('Пройдено: ', Passed, ', провалено: ', Failed);
  if Failed > 0 then
    Halt(1);
end.
