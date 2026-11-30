pragma Ada_2022;

with Ada.Containers;
with Ada.Containers.Vectors;
with Ada.Text_IO;

procedure Day08 is

   package IO renames Ada.Text_IO;
   package Natural_IO is new IO.Integer_IO (Num => Natural);

   Doing_Example : constant Boolean := False;

   type Pixel_Color is (On, Off);

   subtype Row_Range is Positive range 1 .. (if Doing_Example then 3 else 6);
   subtype Col_Range is Positive range 1 .. (if Doing_Example then 7 else 50);

   type Screen is array (Row_Range, Col_Range) of Pixel_Color
   with Default_Component_Value => Off;

   procedure Apply_Rect
     (Pixels : in out Screen; Rows : Row_Range; Cols : Col_Range) is
   begin
      for Row in 1 .. Rows loop
         for Col in 1 .. Cols loop
            Pixels (Row, Col) := On;
         end loop;
      end loop;
   end Apply_Rect;

   procedure Apply_Rotate_Row
     (Pixels : in out Screen; Row : Row_Range; Shift : Positive)
   is
      First_Rotated_Off : constant Col_Range := Col_Range'Last - Shift + 1;
      Temp              : array (1 .. Shift) of Pixel_Color :=
        [for Ith in 1 .. Shift => Pixels (Row, First_Rotated_Off + Ith - 1)];
   begin
      for Col in reverse Shift + 1 .. Col_Range'Last loop
         Pixels (Row, Col) := Pixels (Row, Col - Shift);
      end loop;
      for Col in 1 .. Shift loop
         Pixels (Row, Col) := Temp (Col);
      end loop;
   end Apply_Rotate_Row;

   procedure Apply_Rotate_Col
     (Pixels : in out Screen; Col : Col_Range; Shift : Positive)
   is
      First_Rotated_Off : constant Row_Range := Row_Range'Last - Shift + 1;
      Temp              : array (1 .. Shift) of Pixel_Color :=
        [for Ith in 1 .. Shift => Pixels (First_Rotated_Off + Ith - 1, Col)];
   begin
      for Row in reverse Shift + 1 .. Row_Range'Last loop
         Pixels (Row, Col) := Pixels (Row - Shift, Col);
      end loop;
      for Row in 1 .. Shift loop
         Pixels (Row, Col) := Temp (Row);
      end loop;
   end Apply_Rotate_Col;

   type Instruction_Choice is (Rect, Rotate_Row, Rotate_Col);

   type Instruction (Kind : Instruction_Choice := Rect) is record
      case Kind is
         when Rect =>
            Rows : Row_Range;
            Cols : Col_Range;

         when Rotate_Row =>
            Row        : Row_Range;
            Dist_Right : Positive;

         when Rotate_Col =>
            Col       : Col_Range;
            Dist_Down : Positive;
      end case;
   end record;

   package Instruction_Lists is new
     Ada.Containers.Vectors
       (Index_Type   => Positive,
        Element_Type => Instruction);
   subtype Instruction_List is Instruction_Lists.Vector;

   Invalid_Command, Invalid_Qualifier : exception;

   function Read_Input return Instruction_List is
      Input  : IO.File_Type;
      Result : Instruction_List;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         declare
            Line     : constant String := IO.Get_Line (Input);
            Position : Positive;
            Row      : Natural;
            Col      : Natural;
            Number   : Positive;
         begin
            if Line (1 .. 4) = "rect" then
               Natural_IO.Get (Line (6 .. Line'Last), Col, Position);
               Natural_IO.Get
                 (Line (Position + 2 .. Line'Last), Row, Position);
               Result.Append (Instruction'(Rect, Row, Col));
            elsif Line (1 .. 6) = "rotate" then
               if Line (8 .. 13) = "row y=" then
                  Natural_IO.Get (Line (14 .. Line'Last), Row, Position);
                  Natural_IO.Get
                    (Line (Position + 5 .. Line'Last), Number, Position);
                  Result.Append (Instruction'(Rotate_Row, Row + 1, Number));
               elsif Line (8 .. 16) = "column x=" then
                  Natural_IO.Get (Line (17 .. Line'Last), Col, Position);
                  Natural_IO.Get
                    (Line (Position + 5 .. Line'Last), Number, Position);
                  Result.Append (Instruction'(Rotate_Col, Col + 1, Number));
               else
                  raise Invalid_Qualifier with """" & Line & """";
               end if;
            else
               raise Invalid_Command with """" & Line & """";
            end if;
         end;
      end loop;
      IO.Close (Input);
      return Result;
   end Read_Input;

   procedure Show_Screen (Pixels : Screen) is
   begin
      for Row in Row_Range loop
         for Col in Col_Range loop
            IO.Put (if Pixels (Row, Col) = On then 'X' else ' ');
         end loop;
         IO.New_Line;
      end loop;
   end Show_Screen;

   Instructions : Instruction_List;
   Example      : constant Instruction_List :=
     [Instruction'(Rect, 2, 3),
      Instruction'(Rotate_Col, 2, 1),
      Instruction'(Rotate_Row, 1, 4),
      Instruction'(Rotate_Col, 2, 1)];

   Display : Screen;

begin
   if Doing_Example then
      Instructions := Example;
   else
      Instructions := Read_Input;
   end if;
   for Instruction of Instructions loop
      case Instruction.Kind is
         when Rect       =>
            Apply_Rect (Display, Instruction.Rows, Instruction.Cols);

         when Rotate_Row =>
            Apply_Rotate_Row
              (Display, Instruction.Row, Instruction.Dist_Right);

         when Rotate_Col =>
            Apply_Rotate_Col (Display, Instruction.Col, Instruction.Dist_Down);
      end case;
   end loop;
   declare
      Pixels_Lit_After_Part_1 : Natural := 0;
   begin
      for Row in Row_Range loop
         for Col in Col_Range loop
            if Display (Row, Col) = On then
               Pixels_Lit_After_Part_1 := @ + 1;
            end if;
         end loop;
      end loop;
      IO.Put_Line
        ("There are"
         & Pixels_Lit_After_Part_1'Image
         & " pixels lit after part 1");
   end;
   --  165 too high
   Show_Screen (Display);
end Day08;
