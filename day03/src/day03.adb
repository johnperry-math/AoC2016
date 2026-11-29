pragma Ada_2022;

with Ada.Containers;
with Ada.Containers.Vectors;
with Ada.Text_IO;

procedure Day03 is

   package IO renames Ada.Text_IO;
   package Positive_IO is new IO.Integer_IO (Num => Positive);

   type Trigon is array (1 .. 3) of Positive;

   function Are_Valid_Triangle_Sides (T : Trigon) return Boolean
   is (T (1) + T (2) > T (3)
       and then T (1) + T (3) > T (2)
       and then T (2) + T (3) > T (1));

   package Trigon_Lists is new
     Ada.Containers.Vectors (Index_Type => Positive, Element_Type => Trigon);
   subtype Trigon_List is Trigon_Lists.Vector;

   function Read_Input return Trigon_List is
      Input  : IO.File_Type;
      Result : Trigon_List;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         declare
            Line     : constant String := IO.Get_Line (Input);
            Position : Positive := Line'First;
            T        : Trigon;
         begin
            for Ith in T'Range loop
               Positive_IO.Get
                 (Line (Position .. Line'Last), T (Ith), Position);
               Position := @ + 1;
            end loop;
            Result.Append (T);
         end;
      end loop;
      IO.Close (Input);
      return Result;
   end Read_Input;

   Designs : constant Trigon_List := Read_Input;

   Count_Of_Legit_Triangles_1, Count_Of_Legit_Triangles_2 : Natural := 0;

   function Rearrange_Input (Designs : Trigon_List) return Trigon_List is
      Result : Trigon_List;
      Design : Positive := Designs.First_Index;
      T      : Trigon;
   begin
      while Design < Designs.Last_Index loop
         for Col_Offset in 1 .. 3 loop
            for Row_Offset in 1 .. 3 loop
               T (Row_Offset) :=
                 Designs (Design + Row_Offset - 1) (Col_Offset);
            end loop;
            Result.Append (T);
         end loop;
         Design := @ + 3;
      end loop;
      return Result;
   end Rearrange_Input;

   Designs_2 : constant Trigon_List := Rearrange_Input (Designs);

begin
   for T of Designs loop
      if Are_Valid_Triangle_Sides (T) then
         Count_Of_Legit_Triangles_1 := @ + 1;
      end if;
   end loop;
   IO.Put_Line
     ("Part 1: there are" & Count_Of_Legit_Triangles_1'Image & " triangles");

   for T of Designs_2 loop
      if Are_Valid_Triangle_Sides (T) then
         Count_Of_Legit_Triangles_2 := @ + 1;
      end if;
   end loop;
   IO.Put_Line
     ("Part 2: there are" & Count_Of_Legit_Triangles_2'Image & " triangles");
   --  609 too low
end Day03;
