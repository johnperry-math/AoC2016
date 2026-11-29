pragma Ada_2022;

with Ada.Containers.Indefinite_Vectors;
with Ada.Containers.Ordered_Maps;
with Ada.Containers.Vectors;
with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure Day04 is

   package IO renames Ada.Text_IO;
   package Positive_IO is new IO.Integer_IO (Num => Positive);

   package Char_To_Positive_Maps is new
     Ada.Containers.Ordered_Maps
       (Key_Type     => Character,
        Element_Type => Positive);
   subtype Char_To_Positive_Map is Char_To_Positive_Maps.Map;

   package Room_Code_Lists is new
     Ada.Containers.Indefinite_Vectors
       (Index_Type   => Positive,
        Element_Type => String);
   subtype Room_Code_List is Room_Code_Lists.Vector;

   type Room_Name is record
      Room_Codes : Room_Code_List;
      Sector     : Positive;
      Checksum   : String (1 .. 5);
   end record;

   package Room_Name_Lists is new
     Ada.Containers.Vectors
       (Index_Type   => Positive,
        Element_Type => Room_Name);
   subtype Room_Name_List is Room_Name_Lists.Vector;

   function Read_Input return Room_Name_List is
      Result : Room_Name_List;
      Input  : IO.File_Type;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         declare
            Line     : constant String := IO.Get_Line (Input);
            Position : Positive := Line'First;
            Name     : Room_Name;
         begin
            while Line (Position) not in '0' .. '9' loop
               declare
                  Dash_Position : constant Positive :=
                    Ada.Strings.Fixed.Index
                      (Line (Position .. Line'Last), "-");
                  Code          : constant String :=
                    Line (Position .. Dash_Position - 1);
               begin
                  Name.Room_Codes.Append (Code);
                  Position := Dash_Position + 1;
               end;
            end loop;
            Positive_IO.Get
              (Line (Position .. Line'Last), Name.Sector, Position);
            Name.Checksum := Line (Position + 2 .. Position + 6);
            Result.Append (Name);
         end;
      end loop;
      IO.Close (Input);
      return Result;
   end Read_Input;

   Rooms : constant Room_Name_List := Read_Input;

   type Score is record
      Char       : Character;
      Occurrence : Natural;
   end record;

   type Scores is array (1 .. 5) of Score;

   procedure Decrypt (Room : Room_Name) is
      Shift : Natural := Room.Sector mod 26;
      First : Boolean := True;
   begin
      for Code of Room.Room_Codes loop
         declare
            Decrypted : String := Code;
         begin
            for Ith in Decrypted'Range loop
               Decrypted (Ith) :=
                 Character'Val
                   ((Character'Pos (@) - Character'Pos ('a') + Shift)
                    mod 26
                    + Character'Pos ('a'));
            end loop;
            if First
              and then
                (Decrypted = "international"
                 or else Decrypted = "unstable"
                 or else Decrypted = "classified"
                 or else Decrypted = "biohazardous"
                 or else Decrypted = "fuzzy"
                 or else Decrypted = "top"
                 or else Decrypted = "cryogenic"
                 or else Decrypted = "military"
                 or else Decrypted = "projectile"
                 or else Decrypted = "weaponized"
                 or else Decrypted = "consumer"
                 or else Decrypted = "rampaging"
                 or else Decrypted = "radioactive"
                 or else Decrypted = "corrosive"
                 or else Decrypted = "colorful"
                 or else Decrypted = "magnetic")
              --  these names were discovered by examining the room names;
              --  since there were hundreds of valid names,
              --  i needed more information on how to prune them
            then
               return;
            end if;
            if First then
               IO.Put ("Part 2:" & Room.Sector'Image & " (");
               First := False;
            else
               IO.Put (' ');
            end if;
            IO.Put (Decrypted);
         end;
      end loop;
      IO.Put_Line (")");
   end Decrypt;

   function Parts_1_And_2 return Natural is
      Result : Natural := 0;
   begin
      for Room of Rooms loop
         declare
            Map      : Char_To_Positive_Map;
            Top_Five : Scores :=
              [(' ', 0), (' ', 0), (' ', 0), (' ', 0), (' ', 0)];
         begin
            for Code of Room.Room_Codes loop
               for Char of Code loop
                  if Map.Contains (Char) then
                     Map.Replace (Char, Map (Char) + 1);
                  else
                     Map.Insert (Char, 1);
                  end if;
               end loop;
            end loop;
            for Cursor in Map.Iterate loop
               declare
                  Char       : constant Character :=
                    Char_To_Positive_Maps.Key (Cursor);
                  Occurrence : constant Positive :=
                    Char_To_Positive_Maps.Element (Cursor);
               begin
                  for Ith in 1 .. 5 loop
                     if Occurrence > Top_Five (Ith).Occurrence then
                        for Jth in reverse Ith + 1 .. 5 loop
                           Top_Five (Jth) := Top_Five (Jth - 1);
                        end loop;
                        Top_Five (Ith) := (Char, Occurrence);
                        exit;
                     end if;
                  end loop;
               end;
            end loop;
            declare
               True_Checksum : constant String (1 .. 5) :=
                 [for Ith in 1 .. 5 => Top_Five (Ith).Char];
            begin
               if True_Checksum = Room.Checksum then
                  Result := @ + Room.Sector;
                  Decrypt (Room);
               end if;
            end;
         end;
      end loop;
      return Result;
   end Parts_1_And_2;

begin
   IO.Put_Line ("Part 1: The sum of sectors is" & Parts_1_And_2'Image);
   IO.Put ("Decryption example: ");
   Decrypt
     (Room_Name'
        (Room_Codes => ["qzmt", "zixmtkozy", "ivhz"],
         Sector     => 343,
         Checksum   => "blech"));
end Day04;
