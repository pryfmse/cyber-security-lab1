unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Math;

type

  { TForm1 }

  TForm1 = class(TForm)
    Label3: TLabel;
    Label4: TLabel;
    Memo1: TMemo;
    Memo2: TMemo;
    Edit1: TEdit;
    Edit2: TEdit;
    Button1: TButton;
    Button2: TButton;
    ComboBox1: TComboBox;
    Label2: TLabel;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private

  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

// --- Вспомогательные функции ---

function PadText(const S: WideString; Size: Integer): WideString;
var
  i: Integer;
begin
  Result := S;
  while Length(Result) mod Size <> 0 do
    Result := Result + ' ';
end;

// --- 1. Одинарная вертикальная перестановка ---

function EncryptVertical(const S: WideString; Rows, Cols: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  k := 1;
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
    begin
      T[i][j] := Padded[k];
      Inc(k);
    end;
  Result := '';
  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
      Result := Result + T[i][j];
end;

function DecryptVertical(const S: WideString; Rows, Cols: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  k := 1;
  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
    begin
      T[i][j] := Padded[k];
      Inc(k);
    end;
  Result := '';
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
      Result := Result + T[i][j];
  Result := TrimRight(Result);
end;

// --- 2. Одинарная по ключу-числу ---

function EncryptNumberKey(const S: WideString; const Key: WideString): WideString;
var
  T: array of array of WideString;
  Cols, Rows, i, j, k, tempKey: Integer;
  SortedKey: array of Integer;
  Temp: array of Integer;
  Padded: WideString;
  NewT: array of array of WideString;
  OriginalOrder: array of Integer;
begin
  Cols := Length(Key);
  Rows := Ceil(Length(S) / Cols);
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  k := 1;
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
    begin
      T[i][j] := Padded[k];
      Inc(k);
    end;

  SetLength(SortedKey, Cols);
  SetLength(Temp, Cols);
  SetLength(OriginalOrder, Cols);
  for i := 0 to Cols - 1 do
  begin
    Temp[i] := StrToInt(Key[i + 1]);
    SortedKey[i] := StrToInt(Key[i + 1]);
    OriginalOrder[i] := i;
  end;

  // Сортировка по возрастанию ключа
  for i := 0 to Cols - 2 do
    for j := i + 1 to Cols - 1 do
      if SortedKey[i] > SortedKey[j] then
      begin
        tempKey := SortedKey[i];
        SortedKey[i] := SortedKey[j];
        SortedKey[j] := tempKey;
        tempKey := OriginalOrder[i];
        OriginalOrder[i] := OriginalOrder[j];
        OriginalOrder[j] := tempKey;
      end;

  SetLength(NewT, Rows);
  for i := 0 to Rows - 1 do
    SetLength(NewT[i], Cols);

  // Переставляем столбцы в порядке OriginalOrder
  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
      NewT[i][j] := T[i][OriginalOrder[j]];

  Result := '';
  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
      Result := Result + NewT[i][j];
end;

function DecryptNumberKey(const S: WideString; const Key: WideString): WideString;
var
  T: array of array of WideString;
  Cols, Rows, i, j, k, tempKey: Integer;
  SortedKey: array of Integer;
  Temp: array of Integer;
  Padded: WideString;
  NewT: array of array of WideString;
  OriginalOrder: array of Integer;
begin
  Cols := Length(Key);
  Rows := Ceil(Length(S) / Cols);
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  k := 1;
  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
    begin
      T[i][j] := Padded[k];
      Inc(k);
    end;

  SetLength(SortedKey, Cols);
  SetLength(Temp, Cols);
  SetLength(OriginalOrder, Cols);
  for i := 0 to Cols - 1 do
  begin
    Temp[i] := StrToInt(Key[i + 1]);
    SortedKey[i] := StrToInt(Key[i + 1]);
    OriginalOrder[i] := i;
  end;

  // Сортировка по возрастанию ключа
  for i := 0 to Cols - 2 do
    for j := i + 1 to Cols - 1 do
      if SortedKey[i] > SortedKey[j] then
      begin
        tempKey := SortedKey[i];
        SortedKey[i] := SortedKey[j];
        SortedKey[j] := tempKey;
        tempKey := OriginalOrder[i];
        OriginalOrder[i] := OriginalOrder[j];
        OriginalOrder[j] := tempKey;
      end;

  SetLength(NewT, Rows);
  for i := 0 to Rows - 1 do
    SetLength(NewT[i], Cols);

  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
      NewT[i][OriginalOrder[j]] := T[i][j];

  Result := '';
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
      Result := Result + NewT[i][j];
  Result := TrimRight(Result);
end;

// --- 3. Одинарная по ключу-слову ---

function WordToNumberKey(const Word: WideString): WideString;
var
  Alphabet: array of WideString;
  i, j, k, n: Integer;
  t: WideString;
  Temp: array of Integer;
  SortedIndex: array of Integer;
begin
  n := Length(Word);
  SetLength(Alphabet, n);
  SetLength(Temp, n);
  SetLength(SortedIndex, n);
  for i := 0 to n - 1 do
  begin
    Alphabet[i] := Word[i + 1];
    Temp[i] := i + 1;
  end;

  // Сортировка по алфавиту (по символам)
  for i := 0 to n - 2 do
    for j := i + 1 to n - 1 do
      if Alphabet[i] > Alphabet[j] then
      begin
        k := Temp[i];
        Temp[i] := Temp[j];
        Temp[j] := k;
        t := Alphabet[i];
        Alphabet[i] := Alphabet[j];
        Alphabet[j] := t;
      end;

  for i := 0 to n - 1 do
    SortedIndex[Temp[i] - 1] := i + 1;

  Result := '';
  for i := 0 to n - 1 do
    Result := Result + IntToStr(SortedIndex[i]);
end;

function EncryptWordKey(const S: WideString; const Word: WideString): WideString;
var
  Key: WideString;
begin
  Key := WordToNumberKey(Word);
  Result := EncryptNumberKey(S, Key);
end;

function DecryptWordKey(const S: WideString; const Word: WideString): WideString;
var
  Key: WideString;
begin
  Key := WordToNumberKey(Word);
  Result := DecryptNumberKey(S, Key);
end;

// --- 4. Меандровая перестановка ---

function EncryptMeander(const S: WideString; Rows, Cols: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Dir: Integer;
  X, Y: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  k := 1;
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
    begin
      T[i][j] := Padded[k];
      Inc(k);
    end;

  Result := '';
  X := Rows - 1;
  Y := Cols - 1;
  Dir := 0; // 0 = вверх, 1 = влево, 2 = вниз, 3 = вправо
  for k := 1 to Rows * Cols do
  begin
    Result := Result + T[X][Y];
    case Dir of
      0: Dec(X);
      1: Dec(Y);
      2: Inc(X);
      3: Inc(Y);
    end;
    if (X < 0) or (X >= Rows) or (Y < 0) or (Y >= Cols) or (T[X][Y] = '') then
    begin
      case Dir of
        0: begin Inc(X); Dir := 1; Dec(Y); end;
        1: begin Inc(Y); Dir := 2; Inc(X); end;
        2: begin Dec(X); Dir := 3; Inc(Y); end;
        3: begin Dec(Y); Dir := 0; Dec(X); end;
      end;
    end;
  end;
end;

function DecryptMeander(const S: WideString; Rows, Cols: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Dir: Integer;
  X, Y: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  X := Rows - 1;
  Y := Cols - 1;
  Dir := 0;
  for k := 1 to Rows * Cols do
  begin
    T[X][Y] := Padded[k];
    case Dir of
      0: Dec(X);
      1: Dec(Y);
      2: Inc(X);
      3: Inc(Y);
    end;
    if (X < 0) or (X >= Rows) or (Y < 0) or (Y >= Cols) or (T[X][Y] <> '') then
    begin
      case Dir of
        0: begin Inc(X); Dir := 1; Dec(Y); end;
        1: begin Inc(Y); Dir := 2; Inc(X); end;
        2: begin Dec(X); Dir := 3; Inc(Y); end;
        3: begin Dec(Y); Dir := 0; Dec(X); end;
      end;
    end;
  end;

  Result := '';
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
      Result := Result + T[i][j];
  Result := TrimRight(Result);
end;

// --- 5. Спиральная перестановка ---

function EncryptSpiral(const S: WideString; Rows, Cols: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Dir: Integer;
  X, Y: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  k := 1;
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
    begin
      T[i][j] := Padded[k];
      Inc(k);
    end;

  Result := '';
  X := 0;
  Y := 0;
  Dir := 0; // 0 = вправо, 1 = вниз, 2 = влево, 3 = вверх
  for k := 1 to Rows * Cols do
  begin
    Result := Result + T[X][Y];
    case Dir of
      0: Inc(Y);
      1: Inc(X);
      2: Dec(Y);
      3: Dec(X);
    end;
    if (X < 0) or (X >= Rows) or (Y < 0) or (Y >= Cols) or (T[X][Y] = '') then
    begin
      case Dir of
        0: begin Dec(Y); Inc(X); Dir := 1; end;
        1: begin Dec(X); Dec(Y); Dir := 2; end;
        2: begin Inc(Y); Dec(X); Dir := 3; end;
        3: begin Inc(X); Inc(Y); Dir := 0; end;
      end;
    end;
  end;
end;

function DecryptSpiral(const S: WideString; Rows, Cols: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Dir: Integer;
  X, Y: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  X := 0;
  Y := 0;
  Dir := 0;
  for k := 1 to Rows * Cols do
  begin
    T[X][Y] := Padded[k];
    case Dir of
      0: Inc(Y);
      1: Inc(X);
      2: Dec(Y);
      3: Dec(X);
    end;
    if (X < 0) or (X >= Rows) or (Y < 0) or (Y >= Cols) or (T[X][Y] <> '') then
    begin
      case Dir of
        0: begin Dec(Y); Inc(X); Dir := 1; end;
        1: begin Dec(X); Dec(Y); Dir := 2; end;
        2: begin Inc(Y); Dec(X); Dir := 3; end;
        3: begin Inc(X); Inc(Y); Dir := 0; end;
      end;
    end;
  end;

  Result := '';
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
      Result := Result + T[i][j];
  Result := TrimRight(Result);
end;

// --- 6. Двойная перестановка ---

function EncryptDoublePermutation(const S: WideString; const Key1, Key2: WideString): WideString;
var
  T: array of array of WideString;
  Cols, Rows, i, j, k, n, tempKey: Integer;
  SortedKey1, SortedKey2: array of Integer;
  Temp1, Temp2: array of Integer;
  NewT: array of array of WideString;
  Padded: WideString;
  OriginalOrder1, OriginalOrder2: array of Integer;
begin
  Cols := Length(Key1);
  Rows := Ceil(Length(S) / Cols);
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  k := 1;
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
    begin
      T[i][j] := Padded[k];
      Inc(k);
    end;

  // --- Перестановка столбцов ---
  SetLength(SortedKey1, Cols);
  SetLength(Temp1, Cols);
  SetLength(OriginalOrder1, Cols);
  for i := 0 to Cols - 1 do
  begin
    Temp1[i] := StrToInt(Key1[i + 1]);
    SortedKey1[i] := StrToInt(Key1[i + 1]);
    OriginalOrder1[i] := i;
  end;

  for i := 0 to Cols - 2 do
    for j := i + 1 to Cols - 1 do
      if SortedKey1[i] > SortedKey1[j] then
      begin
        tempKey := SortedKey1[i];
        SortedKey1[i] := SortedKey1[j];
        SortedKey1[j] := tempKey;
        tempKey := OriginalOrder1[i];
        OriginalOrder1[i] := OriginalOrder1[j];
        OriginalOrder1[j] := tempKey;
      end;

  SetLength(NewT, Rows);
  for i := 0 to Rows - 1 do
    SetLength(NewT[i], Cols);

  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
      NewT[i][j] := T[i][OriginalOrder1[j]];

  // --- Перестановка строк ---
  SetLength(SortedKey2, Rows);
  SetLength(Temp2, Rows);
  SetLength(OriginalOrder2, Rows);
  for i := 0 to Rows - 1 do
  begin
    Temp2[i] := StrToInt(Key2[i + 1]);
    SortedKey2[i] := StrToInt(Key2[i + 1]);
    OriginalOrder2[i] := i;
  end;

  for i := 0 to Rows - 2 do
    for j := i + 1 to Rows - 1 do
      if SortedKey2[i] > SortedKey2[j] then
      begin
        tempKey := SortedKey2[i];
        SortedKey2[i] := SortedKey2[j];
        SortedKey2[j] := tempKey;
        tempKey := OriginalOrder2[i];
        OriginalOrder2[i] := OriginalOrder2[j];
        OriginalOrder2[j] := tempKey;
      end;

  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  for n := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
      T[n][j] := NewT[OriginalOrder2[n]][j];

  Result := '';
  for j := 0 to Cols - 1 do
    for i := 0 to Rows - 1 do
      Result := Result + T[i][j];
end;

function DecryptDoublePermutation(const S: WideString; const Key1, Key2: WideString): WideString;
begin
  Result := 'Дешифровка двойной перестановки требует обратного ключа.';
end;

// --- 7. Ходом коня ---

function EncryptKnight(const S: WideString; Rows, Cols: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  x, y, nx, ny: Integer;
  Found: Boolean;
  dx: array[0..7] of Integer = (-2, -1, 1, 2, 2, 1, -1, -2);
  dy: array[0..7] of Integer = (1, 2, 2, 1, -1, -2, -2, -1);
  Visited: array of array of Boolean;
  MoveCount: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Rows * Cols);
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Cols);

  SetLength(Visited, Rows);
  for i := 0 to Rows - 1 do
    SetLength(Visited[i], Cols);

  x := 0; y := 0; // Начальная позиция (можно менять)
  k := 1;
  MoveCount := 0;

  while MoveCount < Rows * Cols do
  begin
    T[x][y] := Padded[k];
    Inc(k);
    Visited[x][y] := True;
    Inc(MoveCount);

    // Простой выбор следующего хода
    Found := False;
    for i := 0 to 7 do
    begin
      nx := x + dx[i];
      ny := y + dy[i];
      if (nx >= 0) and (nx < Rows) and (ny >= 0) and (ny < Cols) and not Visited[nx][ny] then
      begin
        x := nx;
        y := ny;
        Found := True;
        Break;
      end;
    end;
    if not Found then Break;
  end;

  Result := '';
  for i := 0 to Rows - 1 do
    for j := 0 to Cols - 1 do
      Result := Result + T[i][j];
end;

function DecryptKnight(const S: WideString; Rows, Cols: Integer): WideString;
begin
  Result := 'Дешифровка ходом коня требует восстановления маршрута.';
end;

// --- 8. Косая перестановка ---

function EncryptDiagonal(const S: WideString; Size: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Idx: array of array of Integer;
  Padded: WideString;
  sum, X, Y: Integer;
begin
  Padded := PadText(S, Size * Size);
  SetLength(T, Size);
  for i := 0 to Size - 1 do
    SetLength(T[i], Size);

  SetLength(Idx, Size);
  for i := 0 to Size - 1 do
    SetLength(Idx[i], Size);

  // Нумерация ячеек по диагоналям
  k := 1;
  for sum := 0 to 2 * Size - 2 do
  begin
    if sum < Size then
    begin
      X := sum;
      Y := 0;
    end
    else
    begin
      X := Size - 1;
      Y := sum - (Size - 1);
    end;

    while (X >= 0) and (Y < Size) do
    begin
      Idx[Y][X] := k;
      Inc(k);
      Dec(X);
      Inc(Y);
    end;
  end;

  // Вписываем буквы в ячейки в порядке возрастания индексов
  k := 1;
  for i := 1 to Size * Size do
    for y := 0 to Size - 1 do
      for x := 0 to Size - 1 do
        if Idx[y][x] = i then
        begin
          T[y][x] := Padded[k];
          Inc(k);
        end;

  // Выписываем по строкам
  Result := '';
  for i := 0 to Size - 1 do
    for j := 0 to Size - 1 do
      Result := Result + T[i][j];
end;

function DecryptDiagonal(const S: WideString; Size: Integer): WideString;
begin
  Result := 'Дешифровка косой перестановки требует восстановления порядка.';
end;

// --- 9. Авторская перестановка (по змейке по строкам) ---

function EncryptZigzag(const S: WideString; Rows: Integer): WideString;
var
  T: array of array of WideString;
  i, j, k: Integer;
  Dir: Integer;
  Y: Integer;
  Padded: WideString;
begin
  Padded := PadText(S, Length(S));
  SetLength(T, Rows);
  for i := 0 to Rows - 1 do
    SetLength(T[i], Length(Padded));

  Dir := 1;
  Y := 0;
  k := 1;
  for j := 1 to Length(Padded) do
  begin
    T[Y][j - 1] := Padded[j];
    Y := Y + Dir;
    if (Y = Rows - 1) or (Y = 0) then
      Dir := -Dir;
  end;

  Result := '';
  for i := 0 to Rows - 1 do
    for j := 0 to Length(Padded) - 1 do
      if T[i][j] <> '' then
        Result := Result + T[i][j];
end;

function DecryptZigzag(const S: WideString; Rows: Integer): WideString;
begin
  Result := 'Дешифровка зигзагом требует восстановления позиций.';
end;

// --- Обработчики кнопок ---

procedure TForm1.Button1Click(Sender: TObject);
var
  InputText, OutputText: WideString;
  Rows, Cols: Integer;
  Key1, Key2: WideString;
begin
  InputText := WideString(Memo1.Text);

  if ComboBox1.ItemIndex = -1 then
  begin
    ShowMessage('Выберите шифр!');
    Exit;
  end;

  case ComboBox1.ItemIndex of
    0: // Вертикальная
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := EncryptVertical(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    1: // По числовому ключу
    begin
      Key1 := WideString(Edit1.Text);
      OutputText := EncryptNumberKey(InputText, Key1);
    end;
    2: // По слову-ключу
    begin
      Key1 := WideString(Edit1.Text);
      OutputText := EncryptWordKey(InputText, Key1);
    end;
    3: // Меандровая
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := EncryptMeander(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    4: // Спиральная
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := EncryptSpiral(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    5: // Двойная перестановка
    begin
      Key1 := WideString(Edit1.Text);
      Key2 := WideString(Edit2.Text);
      OutputText := EncryptDoublePermutation(InputText, Key1, Key2);
    end;
    6: // Ходом коня
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := EncryptKnight(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    7: // Косая перестановка
    begin
      try
        Rows := StrToInt(Edit1.Text);
        OutputText := EncryptDiagonal(InputText, Rows);
      except
        ShowMessage('Введите число в поле для Size');
        Exit;
      end;
    end;
    8: // Авторская (зигзаг)
    begin
      try
        Rows := StrToInt(Edit1.Text);
        OutputText := EncryptZigzag(InputText, Rows);
      except
        ShowMessage('Введите число в поле для Rows');
        Exit;
      end;
    end;
  else
    ShowMessage('Выбран неизвестный шифр');
    Exit;
  end;

  Memo2.Text := String(OutputText);
end;

procedure TForm1.Button2Click(Sender: TObject);
var
  InputText, OutputText: WideString;
  Rows, Cols: Integer;
  Key1, Key2: WideString;
begin
  InputText := WideString(Memo2.Text);

  if ComboBox1.ItemIndex = -1 then
  begin
    ShowMessage('Выберите шифр!');
    Exit;
  end;

  case ComboBox1.ItemIndex of
    0: // Вертикальная
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := DecryptVertical(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    1: // По числовому ключу
    begin
      Key1 := WideString(Edit1.Text);
      OutputText := DecryptNumberKey(InputText, Key1);
    end;
    2: // По слову-ключу
    begin
      Key1 := WideString(Edit1.Text);
      OutputText := DecryptWordKey(InputText, Key1);
    end;
    3: // Меандровая
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := DecryptMeander(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    4: // Спиральная
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := DecryptSpiral(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    5: // Двойная перестановка
    begin
      Key1 := WideString(Edit1.Text);
      Key2 := WideString(Edit2.Text);
      OutputText := DecryptDoublePermutation(InputText, Key1, Key2);
    end;
    6: // Ходом коня
    begin
      try
        Rows := StrToInt(Edit1.Text);
        Cols := StrToInt(Edit2.Text);
        OutputText := DecryptKnight(InputText, Rows, Cols);
      except
        ShowMessage('Введите числа в поля для Rows и Cols');
        Exit;
      end;
    end;
    7: // Косая перестановка
    begin
      try
        Rows := StrToInt(Edit1.Text);
        OutputText := DecryptDiagonal(InputText, Rows);
      except
        ShowMessage('Введите число в поле для Size');
        Exit;
      end;
    end;
    8: // Авторская
    begin
      try
        Rows := StrToInt(Edit1.Text);
        OutputText := DecryptZigzag(InputText, Rows);
      except
        ShowMessage('Введите число в поле для Rows');
        Exit;
      end;
    end;
  else
    ShowMessage('Выбран неизвестный шифр');
    Exit;
  end;

  Memo1.Text := String(OutputText);
end;

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  ComboBox1.Items.Clear; // Очищаем, если в lfm что-то есть
  ComboBox1.Items.Add('Вертикальная');
  ComboBox1.Items.Add('По числовому ключу');
  ComboBox1.Items.Add('По слову-ключу');
  ComboBox1.Items.Add('Меандровая');
  ComboBox1.Items.Add('Спиральная');
  ComboBox1.Items.Add('Двойная перестановка');
  ComboBox1.Items.Add('Ходом коня');
  ComboBox1.Items.Add('Косая перестановка');
  ComboBox1.Items.Add('Авторская (зигзаг)');
end;

end.
