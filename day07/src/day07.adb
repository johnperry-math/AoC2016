pragma Ada_2022;

with Ada.Containers.Indefinite_Vectors;
with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure Day07 is

   package IO renames Ada.Text_IO;

   subtype String_4 is String (1 .. 4);

   function Is_ABBA (Substring : String_4) return Boolean
   is (Substring (1) /= Substring (2)
       and then Substring (1) = Substring (4)
       and then Substring (2) = Substring (3));

   function ABBA_In_Brackets (IP : String) return Boolean is
      Bracket_Position : Natural;
      Ith              : Positive := IP'First;
   begin
      while Ith <= IP'Last - 6 loop
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (Ith .. IP'Last), "[");
         if Bracket_Position = 0 then
            exit;
         end if;
         Ith := Bracket_Position + 1;
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (Ith .. IP'Last), "]");
         for Jth in Ith .. Bracket_Position - 4 loop
            if Is_ABBA (IP (Jth .. Jth + 3)) then
               return True;
            end if;
         end loop;
         Ith := Bracket_Position + 1;
      end loop;
      return False;
   end ABBA_In_Brackets;

   function ABBA_Outside_Brackets (IP : String) return Boolean is
      Bracket_Position : Natural;
      Ith              : Positive := IP'First;
      End_Position     : Positive;
   begin
      while Ith <= IP'Last loop
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (Ith .. IP'Last), "[");
         End_Position :=
           (if Bracket_Position = 0 then IP'Last else Bracket_Position - 1);
         for Jth in Ith .. End_Position - 3 loop
            if Is_ABBA (IP (Jth .. Jth + 3)) then
               return True;
            end if;
         end loop;
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (End_Position + 1 .. IP'Last), "]");
         Ith :=
           (if Bracket_Position = 0
            then IP'Last + 1
            else Bracket_Position + 1);
      end loop;
      return False;
   end ABBA_Outside_Brackets;

   function Supports_ABBA (IP : String) return Boolean
   is (not ABBA_In_Brackets (IP) and then ABBA_Outside_Brackets (IP));

   package IP_Lists is new
     Ada.Containers.Indefinite_Vectors
       (Index_Type   => Positive,
        Element_Type => String);
   subtype IP_List is IP_Lists.Vector;

   Example_1 : constant IP_List :=
     ["abba[mnop]qrst",
      "abcd[bddb]xyyx",
      "aaaa[qwer]tyui",
      "ioxxoj[asdfgh]zxcvbn"];

   Example_2 : constant IP_List :=
     ["aba[bab]xyz", "xyx[xyx]xyx", "aaa[kek]eke", "zazbz[bzb]cdb"];

   function Read_Input return IP_List is
      Result : IP_List;
      Input  : IO.File_Type;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         Result.Append (IO.Get_Line (Input));
      end loop;
      IO.Close (Input);
      return Result;
   end Read_Input;

   TLS_Entries : constant IP_List := Read_Input;

   function Count_IPs_Supporting_TLS (Entries : IP_List) return Natural is
      Result : Natural := 0;
   begin
      for TLS of Entries loop
         if Supports_ABBA (TLS) then
            Result := @ + 1;
         end if;
      end loop;
      return Result;
   end Count_IPs_Supporting_TLS;

   subtype String_3 is String (1 .. 3);

   type Optional_ABA (Is_Valid : Boolean := False) is record
      case Is_Valid is
         when True =>
            Value    : String_3;
            Position : Positive;

         when False =>
            null;
      end case;
   end record;

   function ABA_Outside_Brackets (IP : String) return Optional_ABA is
      Bracket_Position : Natural;
      Ith              : Positive := IP'First;
      End_Position     : Positive;
      Result           : Optional_ABA;
   begin
      Outer : while Ith <= IP'Last loop
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (Ith .. IP'Last), "[");
         End_Position :=
           (if Bracket_Position = 0 then IP'Last else Bracket_Position - 1);
         --  IO.Put_Line ("[ at" & End_Position'Image);
         for Jth in Ith .. End_Position - 2 loop
            --  IO.Put (IP (Jth .. Jth + 2));
            if IP (Jth) /= IP (Jth + 1) and then IP (Jth) = IP (Jth + 2) then
               --  IO.Put_Line (" yes");
               Result := (True, IP (Jth .. Jth + 2), Jth);
               --  IO.Put_Line (Result'Image);
               exit Outer;
            end if;
            --  IO.Put_Line (" no");
         end loop;
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (End_Position + 1 .. IP'Last), "]");
         Ith :=
           (if Bracket_Position = 0
            then IP'Last + 1
            else Bracket_Position + 1);
         --  IO.Put_Line ("Ith " & Ith'Image & Positive'Image (IP'Last));
      end loop Outer;
      --  IO.Put_Line ("Return");
      return Result;
   end ABA_Outside_Brackets;

   function BAB_In_Brackets (IP : String; ABA : String_3) return Boolean is
      Bracket_Position : Natural;
      Ith              : Positive := IP'First;
      BAB              : constant String_3 := [ABA (2), ABA (1), ABA (2)];
   begin
      while Ith <= IP'Last - 5 loop
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (Ith .. IP'Last), "[");
         if Bracket_Position = 0 then
            exit;
         end if;
         Ith := Bracket_Position + 1;
         Bracket_Position :=
           Ada.Strings.Fixed.Index (IP (Ith .. IP'Last), "]");
         for Jth in Ith .. Bracket_Position - 3 loop
            if IP (Jth .. Jth + 2) = BAB then
               --  IO.Put_Line ("   found BAB " & BAB & " at" & Jth'Image);
               return True;
            end if;
         end loop;
         Ith := Bracket_Position + 1;
      end loop;
      return False;
   end BAB_In_Brackets;

   function Count_IPs_Supporting_SSL (Entries : IP_List) return Natural is
      Result : Natural := 0;
   begin
      for IP of Entries loop
         declare
            Ith : Positive := IP'First;
         begin
            Inner : while Ith < IP'Last - 2 loop
               --  IO.Put_Line ("Index" & Ith'Image);
               declare
                  Maybe_ABA : constant Optional_ABA :=
                    ABA_Outside_Brackets (IP (Ith .. IP'Last));
               begin
                  if Maybe_ABA.Is_Valid then
                     if BAB_In_Brackets (IP, Maybe_ABA.Value) then
                        --  IO.Put_Line
                        --    ("Found ABA "
                        --     & Maybe_ABA.Value
                        --     & " at"
                        --     & Maybe_ABA.Position'Image
                        --     & " for "
                        --     & IP);
                        --  IO.Put_Line (IP);
                        Result := @ + 1;
                        exit Inner;
                     end if;
                     Ith := Maybe_ABA.Position;
                  end if;
                  if IP (Ith) = '[' then
                     Ith :=
                       Ada.Strings.Fixed.Index (IP (Ith + 1 .. IP'Last), "]");
                     Ith := (if Ith = 0 then IP'Last else Ith + 1);
                  else
                     Ith := @ + 1;
                  end if;
               end;
            end loop Inner;
         end;
      end loop;
      return Result;
   end Count_IPs_Supporting_SSL;

begin
   IO.Put_Line
     ("Examples supporting ABBA:"
      & Count_IPs_Supporting_TLS (Example_1)'Image);
   IO.Put_Line
     ("IPs supporting ABBA:" & Count_IPs_Supporting_TLS (TLS_Entries)'Image);
   IO.Put_Line
     ("Examples supporting ABA:" & Count_IPs_Supporting_SSL (Example_2)'Image);
   IO.Put_Line
     ("IPs supporting ABA:" & Count_IPs_Supporting_SSL (TLS_Entries)'Image);
   --  299 too high
end Day07;
