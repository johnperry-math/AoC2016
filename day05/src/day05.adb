pragma Ada_2022;

with Ada.Text_IO;

with MD5;

procedure Day05 is

   package IO renames Ada.Text_IO;

   Example_ID : constant String := "abc";
   Puzzle_ID  : constant String := "wtnhxymk";

   function Adjoin (ID : String; Index : Natural) return String
   is (declare
         Index_As_String : constant String := Index'Image;
       begin
         ID & Index_As_String (2 .. Index_As_String'Last));

   Password_Length : constant Positive := 8;

   subtype Password is String (1 .. Password_Length);

   function Part_1 (ID : String) return Password is
      Result    : Password := [others => ' '];
      Index     : Natural := 0;
      Num_Found : Natural := 0;
   begin
      while Num_Found < Password_Length loop
         declare
            Hash : constant String :=
              MD5.Hash_Array_To_Text
                (MD5.Hash (MD5.Text_To_Byte_Array (Adjoin (ID, Index))));
         begin
            if Hash (1 .. 5) = "00000" then
               Num_Found := @ + 1;
               Result (Num_Found) := Hash (6);
               IO.Put_Line (Index'Image & ": " & Result);
            end if;
         end;
         Index := @ + 1;
      end loop;
      return Result;
   end Part_1;

   function Part_2 (ID : String) return Password is
      Result    : Password := [others => '.'];
      Index     : Natural := 0;
      Num_Found : Natural := 0;
   begin
      while Num_Found < Password_Length loop
         declare
            Hash : constant String :=
              MD5.Hash_Array_To_Text
                (MD5.Hash (MD5.Text_To_Byte_Array (Adjoin (ID, Index))));
         begin
            if Hash (1 .. 5) = "00000" and then Hash (6) in '0' .. '7' then
               declare
                  Position : constant Positive :=
                    Character'Pos (Hash (6)) - Character'Pos ('0') + 1;
               begin
                  if Result (Position) = '.' then
                     Num_Found := @ + 1;
                     Result (Position) := Hash (7);
                     IO.Put_Line
                       (Index'Image & ": " & Result & " (" & Hash & ")");
                  end if;
               end;
            end if;
         end;
         Index := @ + 1;
      end loop;
      return Result;
   end Part_2;

begin
   --  IO.Put_Line ("Adjoin: " & Adjoin (Example_ID, 3231929));
   --  IO.Put_Line
   --    ("MD5 should give 0000015...: "
   --     & MD5.Hash_Array_To_Text
   --         (MD5.Hash (MD5.Text_To_Byte_Array (Adjoin (Example_ID, 3231929)))));
   --  IO.Put_Line ("The example password is " & Part_1 (Example_ID));
   --  IO.Put_Line ("The puzzle password is " & Part_1 (Puzzle_ID));
   IO.Put_Line
     ("The more sophisticated example password is " & Part_2 (Example_ID));
   IO.Put_Line
     ("The more sophisticated puzzle password is " & Part_2 (Puzzle_ID));
end Day05;
