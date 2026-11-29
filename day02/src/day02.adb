pragma Ada_2022;

with Ada.Containers;
with Ada.Containers.Indefinite_Vectors;
with Ada.Text_IO;

procedure Day02 is

   package IO renames Ada.Text_IO;

   type Button_Motion is (Up, Down, Left, Right);

   type Instructions is array (Positive range <>) of Button_Motion;

   subtype Location_Range_1 is Integer range -1 .. 1;

   Buttons_1 : array (Location_Range_1, Location_Range_1) of Character :=
     [-1 => ['1', '2', '3'], 0 => ['4', '5', '6'], 1 => ['7', '8', '9']];

   type Position_1 is record
      X, Y : Location_Range_1;
   end record;

   function Checked_Move_Part_1
     (Location : Position_1; List : Instructions) return Position_1
   is
      Result : Position_1 := Location;
   begin
      for Instruction of List loop
         declare
            Dx, Dy : Integer := 0;
         begin
            case Instruction is
               when Up    =>
                  Dy := @ - 1;

               when Down  =>
                  Dy := @ + 1;

               when Left  =>
                  Dx := @ - 1;

               when Right =>
                  Dx := @ + 1;

            end case;
            if Result.X + Dx in Location_Range_1
              and then Result.Y + Dy in Location_Range_1
            then
               Result := (Result.X + Dx, Result.Y + Dy);

            end if;
         end;
      end loop;
      return Result;
   end Checked_Move_Part_1;

   subtype Location_Range_2 is Integer range -2 .. 2;

   Buttons_2 : array (Location_Range_2, Location_Range_2) of Character :=
     [-2 => ['.', '.', '1', '.', '.'],
      -1 => ['.', '2', '3', '4', '.'],
      0  => ['5', '6', '7', '8', '9'],
      1  => ['.', 'A', 'B', 'C', '.'],
      2  => ['.', '.', 'D', '.', '.']];

   type Position_2 is record
      X, Y : Location_Range_2;
   end record;

   function Checked_Move_Part_2
     (Location : Position_2; List : Instructions) return Position_2
   is
      Result : Position_2 := Location;
   begin
      for Instruction of List loop
         declare
            Dx, Dy : Integer := 0;
         begin
            case Instruction is
               when Up    =>
                  Dy := @ - 1;

               when Down  =>
                  Dy := @ + 1;

               when Left  =>
                  Dx := @ - 1;

               when Right =>
                  Dx := @ + 1;

            end case;
            if abs (Result.X + Dx) + abs (Result.Y + Dy) <= 2 then
               Result := (Result.X + Dx, Result.Y + Dy);

            end if;
         end;
      end loop;
      return Result;
   end Checked_Move_Part_2;

   package Instruction_Lists is new
     Ada.Containers.Indefinite_Vectors
       (Index_Type   => Positive,
        Element_Type => Instructions);
   subtype Instruction_List is Instruction_Lists.Vector;

   Invalid_Direction : exception;

   function Read_Input return Instruction_List is
      Result : Instruction_List;
      Input  : IO.File_Type;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         declare
            Line        : constant String := IO.Get_Line (Input);
            Instruction : Instructions (1 .. Line'Length);
         begin
            for Ith in Line'Range loop
               Instruction (Ith) :=
                 (case Line (Ith) is
                    when 'L'    => Left,
                    when 'R'    => Right,
                    when 'U'    => Up,
                    when 'D'    => Down,
                    when others => raise Invalid_Direction);
            end loop;
            Result.Append (Instruction);
         end;
      end loop;
      IO.Close (Input);
      return Result;
   end Read_Input;

   Puzzle : Instruction_List := Read_Input;

begin
   declare
      Location : Position_1 := (X => 0, Y => 0);
      Example  : constant Instruction_List :=
        [[Up, Left, Left],
         [Right, Right, Down, Down, Down],
         [Left, Up, Right, Down, Left],
         [Up, Up, Up, Up, Down]];
   begin
      IO.Put ("Example: ");
      for Instruction of Example loop
         Location := Checked_Move_Part_1 (Location, Instruction);
         IO.Put (Buttons_1 (Location.Y, Location.X));
      end loop;
      IO.New_Line;
   end;
   declare
      Location : Position_1 := (X => 0, Y => 0);
   begin
      IO.Put ("Part 1: ");
      for Instruction of Puzzle loop
         Location := Checked_Move_Part_1 (Location, Instruction);
         IO.Put (Buttons_1 (Location.Y, Location.X));
      end loop;
      IO.New_Line;
   end;
   declare
      Location : Position_2 := (X => 0, Y => 0);
   begin
      IO.Put ("Part 2: ");
      for Instruction of Puzzle loop
         Location := Checked_Move_Part_2 (Location, Instruction);
         IO.Put (Buttons_2 (Location.Y, Location.X));
      end loop;
      IO.New_Line;
   end;
end Day02;
