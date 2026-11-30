pragma Ada_2022;

with Ada.Containers;
with Ada.Containers.Ordered_Maps;
with Ada.Containers.Vectors;
with Ada.Text_IO;

procedure Day06 is

   package IO renames Ada.Text_IO;

   subtype Word_String is String (1 .. 8);

   package Word_Lists is new
     Ada.Containers.Vectors
       (Index_Type   => Positive,
        Element_Type => Word_String);
   subtype Word_List is Word_Lists.Vector;

   Example : constant Word_List :=
     ["eedadn  ",
      "drvtee  ",
      "eandsr  ",
      "raavrd  ",
      "atevrs  ",
      "tsrnev  ",
      "sdttsa  ",
      "rasrtv  ",
      "nssdts  ",
      "ntnada  ",
      "svetve  ",
      "tesnvt  ",
      "vntsnd  ",
      "vrdear  ",
      "dvrsen  ",
      "enarar  "];

   function Read_Input return Word_List is
      Result : Word_List;
      Input  : IO.File_Type;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         declare
            Word : constant Word_String := IO.Get_Line (Input);
         begin
            Result.Append (Word);
         end;
      end loop;
      IO.Close (Input);
      return Result;
   end Read_Input;

   Messages : constant Word_List := Read_Input;

   type Correction_Type is (Most_Frequent, Least_Frequent);

   function Error_Correct
     (Messages : Word_List; Selection : Correction_Type) return Word_String
   is
      Result : Word_String := [others => '.'];
      package Char_To_Positive_Maps is new
        Ada.Containers.Ordered_Maps
          (Key_Type     => Character,
           Element_Type => Positive);
      subtype Char_To_Positive_Map is Char_To_Positive_Maps.Map;
   begin
      for Ith in Word_String'Range loop
         declare
            Letter_Frequency : Char_To_Positive_Map;
            Choice           : Character;
            Frequency        : Natural :=
              (if Selection = Most_Frequent then 0 else Natural'Last);
         begin
            for Word of Messages loop
               if Letter_Frequency.Contains (Word (Ith)) then
                  Letter_Frequency.Replace
                    (Word (Ith), Letter_Frequency (Word (Ith)) + 1);
               else
                  Letter_Frequency.Insert (Word (Ith), 1);
               end if;
            end loop;
            for Cursor in Letter_Frequency.Iterate loop
               case Selection is
                  when Most_Frequent  =>
                     if Char_To_Positive_Maps.Element (Cursor) > Frequency then
                        Choice := Char_To_Positive_Maps.Key (Cursor);
                        Frequency := Char_To_Positive_Maps.Element (Cursor);
                     end if;

                  when Least_Frequent =>
                     if Char_To_Positive_Maps.Element (Cursor) < Frequency then
                        Choice := Char_To_Positive_Maps.Key (Cursor);
                        Frequency := Char_To_Positive_Maps.Element (Cursor);
                     end if;
               end case;
            end loop;
            Result (Ith) := Choice;
         end;
      end loop;
      return Result;
   end Error_Correct;

begin
   IO.Put_Line
     ("Error-corrected example is " & Error_Correct (Example, Most_Frequent));
   IO.Put_Line
     ("Error-corrected message is " & Error_Correct (Messages, Most_Frequent));
   IO.Put_Line
     ("Truly error-corrected message is "
      & Error_Correct (Example, Least_Frequent));
   IO.Put_Line
     ("Truly error-corrected message is "
      & Error_Correct (Messages, Least_Frequent));
end Day06;
