pragma Ada_2022;

with Ada.Text_IO;

procedure Day09 is

   package IO renames Ada.Text_IO;
   package Positive_IO is new IO.Integer_IO (Num => Positive);

   function Read_Input return String is
      Input : IO.File_Type;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      declare
         Result : constant String := IO.Get_Line (Input);
      begin
         IO.Close (Input);
         return Result;
      end;
   end Read_Input;

   Lines : constant String := Read_Input;

   function Decompressed_Length_V1 (Line : String) return Natural is
      Position : Positive := Line'First;
      Result   : Natural := 0;
   begin
      while Position <= Line'Last loop
         if Line (Position) = '(' then
            Position := @ + 1;
            declare
               Num_Chars, Repetitions : Positive;
            begin
               Positive_IO.Get
                 (Line (Position .. Line'Last), Num_Chars, Position);
               Position := @ + 2;
               Positive_IO.Get
                 (Line (Position .. Line'Last), Repetitions, Position);
               Position := @ + 2;
               Result := @ + Num_Chars * Repetitions;
               Position := @ + Num_Chars;
            end;
         else
            Result := @ + 1;
            Position := @ + 1;
         end if;
      end loop;
      return Result;
   end Decompressed_Length_V1;

   type Supernatural is range 0 .. 2 ** 64 - 1;

   function Decompressed_Length_V2 (Line : String) return Supernatural is
      Result   : Supernatural := 0;
      Position : Positive := Line'First;
   begin
      while Position <= Line'Last loop
         if Line (Position) = '(' then
            Position := @ + 1;
            declare
               Num_Chars, Repetitions : Positive;
               Temp                   : Supernatural;
            begin
               Positive_IO.Get
                 (Line (Position .. Line'Last), Num_Chars, Position);
               Position := @ + 2;
               Positive_IO.Get
                 (Line (Position .. Line'Last), Repetitions, Position);
               Position := @ + 2;
               Temp :=
                 Decompressed_Length_V2
                   (Line (Position .. Position + Num_Chars - 1));
               Result := @ + Supernatural (Repetitions) * Temp;
               Position := @ + Num_Chars;
            end;
         else
            Result := @ + 1;
            Position := @ + 1;
         end if;
      end loop;
      return Result;
   end Decompressed_Length_V2;

begin
   IO.Put_Line
     ("ADVENT decompressions to"
      & Decompressed_Length_V1 ("ADVENT")'Image
      & " chars");
   IO.Put_Line
     ("A(1x5)BC decompressions to"
      & Decompressed_Length_V1 ("A(1x5)BC")'Image
      & " chars");
   IO.Put_Line
     ("(3x3)XYZ decompressions to"
      & Decompressed_Length_V1 ("(3x3)XYZ")'Image
      & " chars");
   IO.Put_Line
     ("A(2x2)BCD(2x2)EFG decompressions to"
      & Decompressed_Length_V1 ("A(2x2)BCD(2x2)EFG")'Image
      & " chars");
   IO.Put_Line
     ("(6x1)(1x3)A decompressions to"
      & Decompressed_Length_V1 ("(6x1)(1x3)A")'Image
      & " chars");
   IO.Put_Line
     ("X(8x2)(3x3)ABCY decompressions to"
      & Decompressed_Length_V1 ("X(8x2)(3x3)ABCY")'Image
      & " chars");
   IO.Put_Line
     ("File's decompressed length is" & Decompressed_Length_V1 (Lines)'Image);
   IO.Put_Line
     ("(3x3)XYZ decompresses to"
      & Decompressed_Length_V2 ("(3x3)XYZ")'Image
      & " chars");
   IO.Put_Line
     ("X(8x2)(3x3)ABCY decompresses to"
      & Decompressed_Length_V2 ("X(8x2)(3x3)ABCY")'Image
      & " chars");
   IO.Put_Line
     ("(27x12)(20x12)(13x14)(7x10)(1x12)A decompresses to"
      & Decompressed_Length_V2 ("(27x12)(20x12)(13x14)(7x10)(1x12)A")'Image
      & " chars");
   IO.Put_Line
     ("(25x3)(3x3)ABC(2x3)XY(5x2)PQRSTX(18x9)(3x2)TWO(5x7)SEVEN decompresses to"
      & Decompressed_Length_V2
          ("(25x3)(3x3)ABC(2x3)XY(5x2)PQRSTX(18x9)(3x2)TWO(5x7)SEVEN")'Image
      & " chars");
   IO.Put_Line
     ("File's decompressed length is" & Decompressed_Length_V2 (Lines)'Image);
end Day09;
