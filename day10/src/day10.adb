pragma Ada_2022;

with Ada.Containers.Vectors;
with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure Day10 is

   package IO renames Ada.Text_IO;

   type Bin_Number is new Natural;
   type Bot_Number is new Natural;
   type Chip_Number is new Natural;

   package Bin_IO is new IO.Integer_IO (Num => Bin_Number);
   package Bot_IO is new IO.Integer_IO (Num => Bot_Number);
   package Chip_IO is new IO.Integer_IO (Num => Chip_Number);

   type Donation_Kind is (To_Bin, To_Bot, Uninitialized);
   type Donation (Kind : Donation_Kind := Uninitialized) is record
      case Kind is
         when To_Bin =>
            Bin : Bin_Number;

         when To_Bot =>
            Bot : Bot_Number;

         when Uninitialized =>
            null;
      end case;
   end record;

   type Instruction is record
      Donor  : Bot_Number;
      Lo, Hi : Donation;
   end record;

   package Instruction_Lists is new
     Ada.Containers.Vectors
       (Index_Type   => Positive,
        Element_Type => Instruction);
   subtype Instruction_List is Instruction_Lists.Vector;

   type Optional_Chip (Has_Value : Boolean := False) is record
      case Has_Value is
         when True =>
            Value : Chip_Number;

         when False =>
            null;
      end case;
   end record;

   No_Chip : constant Optional_Chip := (Has_Value => False);

   package Bin_Lists is new
     Ada.Containers.Vectors
       (Index_Type   => Bin_Number,
        Element_Type => Optional_Chip);
   subtype Bin_List is Bin_Lists.Vector;

   type Bot is record
      Low, High : Optional_Chip;
   end record;

   package Bot_Lists is new
     Ada.Containers.Vectors (Index_Type => Bot_Number, Element_Type => Bot);
   subtype Bot_List is Bot_Lists.Vector;

   Too_Many_Chips : exception;

   procedure Bin_Receive
     (Bins : in out Bin_List; Recipient_Index : Bin_Number; Chip : Chip_Number)
   is
      Recipient : constant Bin_Lists.Reference_Type :=
        Bins.Reference (Recipient_Index);
   begin
      if Recipient.Has_Value then
         raise Too_Many_Chips with "Bin" & Recipient_Index'Image;
      end if;
      Bins.Replace_Element (Recipient_Index, (True, Chip));
   end Bin_Receive;

   procedure Bot_Receive
     (Bots : in out Bot_List; Recipient_Index : Bot_Number; Chip : Chip_Number)
   is
      Recipient : constant Bot_Lists.Reference_Type :=
        Bots.Reference (Recipient_Index);
   begin
      if not Recipient.Low.Has_Value then
         Recipient.Low := (True, Chip);
      elsif not Recipient.High.Has_Value then
         Recipient.High := (True, Chip);
      else
         raise Too_Many_Chips with Recipient_Index'Image & Chip'Image;
      end if;
      if Recipient.Low.Has_Value
        and then Recipient.High.Has_Value
        and then Recipient.Low.Value > Recipient.High.Value
      then
         declare
            True_High : constant Optional_Chip := Recipient.Low;
         begin
            Recipient.Low := Recipient.High;
            Recipient.High := True_High;
         end;
      end if;
   end Bot_Receive;

   Invalid_Transfer : exception;

   procedure Transfer
     (Direction : Instruction; Bins : in out Bin_List; Bots : in out Bot_List)
   is
   begin
      if not Bots (Direction.Donor).High.Has_Value then
         return;
      end if;
      declare
         Lo_Chip      : constant Chip_Number :=
           Bots (Direction.Donor).Low.Value;
         Hi_Chip      : constant Chip_Number :=
           Bots (Direction.Donor).High.Value;
         Lo_Recipient : constant Donation := Direction.Lo;
         Hi_Recipient : constant Donation := Direction.Hi;
      begin
         Bots (Direction.Donor).Low := No_Chip;
         Bots (Direction.Donor).High := No_Chip;
         case Lo_Recipient.Kind is
            when To_Bin        =>
               Bin_Receive (Bins, Lo_Recipient.Bin, Lo_Chip);

            when To_Bot        =>
               Bot_Receive (Bots, Lo_Recipient.Bot, Lo_Chip);

            when Uninitialized =>
               raise Invalid_Transfer with Direction'Image;
         end case;
         case Hi_Recipient.Kind is
            when To_Bin        =>
               Bin_Receive (Bins, Hi_Recipient.Bin, Hi_Chip);

            when To_Bot        =>
               Bot_Receive (Bots, Hi_Recipient.Bot, Hi_Chip);

            when Uninitialized =>
               raise Invalid_Transfer with Direction'Image;
         end case;
      end;
   end Transfer;

   Bins         : Bin_List;
   Bots         : Bot_List;
   Instructions : Instruction_List;

   procedure Read_Input_And_Setup is
      Input   : IO.File_Type;
      Max_Bin : Bin_Number := 0;
      Max_Bot : Bot_Number := 0;
   begin
      --  we'll do this in two passes: once to determine the number of bots,
      --  then another time to perform the actual setup
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         declare
            Line     : constant String := IO.Get_Line (Input);
            Position : Natural := Line'First;
            This_Bot : Bot_Number;
         begin
            while Position <= Line'Last loop
               Position :=
                 Ada.Strings.Fixed.Index (Line (Position .. Line'Last), "bot");
               if Position = 0 then
                  exit;
               end if;
               Position := @ + 4;
               Bot_IO.Get (Line (Position .. Line'Last), This_Bot, Position);
               Max_Bot := Bot_Number'Max (Max_Bot, This_Bot);
            end loop;
         end;
      end loop;
      IO.Close (Input);
      --  initialzie bots
      Bots := [for Ith in Bot_Number (0) .. Max_Bot => Bot'(No_Chip, No_Chip)];
      --  scan for setup and instructions;
      --  also count number of bins
      IO.Open (Input, IO.In_File, "input.txt");
      while not IO.End_Of_File (Input) loop
         declare
            Line : constant String := IO.Get_Line (Input);
         begin
            if Line (1) = 'v' then
               --  value .. goes to Bot_Num ...
               declare
                  Value    : Chip_Number;
                  Bot_Num  : Bot_Number;
                  Position : Positive := 7;
               begin
                  Chip_IO.Get (Line (Position .. Line'Last), Value, Position);
                  Position := @ + 14;
                  Bot_IO.Get (Line (Position .. Line'Last), Bot_Num, Position);
                  Bot_Receive (Bots, Bot_Num, Value);
               end;
            else
               declare
                  Donor, Bot_Recipient     : Bot_Number;
                  Bin_Recipient            : Bin_Number;
                  Lo_Donation, Hi_Donation : Donation;
                  Position                 : Positive := 5;
               begin
                  Bot_IO.Get (Line (Position .. Line'Last), Donor, Position);
                  Position := @ + 15;
                  if Line (Position) = 'b' then
                     Position := @ + 4;
                     Bot_IO.Get
                       (Line (Position .. Line'Last), Bot_Recipient, Position);
                     Lo_Donation := (To_Bot, Bot_Recipient);
                  else
                     Position := @ + 7;
                     Bin_IO.Get
                       (Line (Position .. Line'Last), Bin_Recipient, Position);
                     Lo_Donation := (To_Bin, Bin_Recipient);
                     Max_Bin := Bin_Number'Max (Max_Bin, Bin_Recipient);
                  end if;
                  Position := @ + 14;
                  if Line (Position) = 'b' then
                     Position := @ + 4;
                     Bot_IO.Get
                       (Line (Position .. Line'Last), Bot_Recipient, Position);
                     Hi_Donation := (To_Bot, Bot_Recipient);
                  else
                     Position := @ + 7;
                     Bin_IO.Get
                       (Line (Position .. Line'Last), Bin_Recipient, Position);
                     Hi_Donation := (To_Bin, Bin_Recipient);
                     Max_Bin := Bin_Number'Max (Max_Bin, Bin_Recipient);
                  end if;
                  Instructions.Append
                    (Instruction'(Donor, Lo_Donation, Hi_Donation));
               end;
            end if;
         end;
      end loop;
      IO.Close (Input);
      Bins := [for Ith in Bin_Number (0) .. Max_Bin => No_Chip];
   end Read_Input_And_Setup;

   Not_Found : exception;

   function Part_1
     (Bins_Original : Bin_List;
      Bots_Original : Bot_List;
      Instructions  : Instruction_List) return Bot_Number
   is
      Bins : Bin_List := Bins_Original;
      Bots : Bot_List := Bots_Original;
   begin
      loop
         for Instruction of Instructions loop
            Transfer (Instruction, Bins, Bots);
            for Ith in Bots.First_Index .. Bots.Last_Index loop
               declare
                  Candidate : Bot := Bots (Ith);
               begin
                  if Candidate.Low.Has_Value
                    and then Candidate.High.Has_Value
                    and then Candidate.Low.Value = 17
                    and then Candidate.High.Value = 61
                  then
                     return Ith;
                  end if;
               end;
            end loop;
         end loop;
      end loop;
   end Part_1;

   function Part_2
     (Bins         : in out Bin_List;
      Bots         : in out Bot_List;
      Instructions : Instruction_List) return Chip_Number is
   begin
      while (not Bins (0).Has_Value)
        or else (not Bins (1).Has_Value)
        or else (not Bins (2).Has_Value)
      loop
         for Instruction of Instructions loop
            Transfer (Instruction, Bins, Bots);
         end loop;
      end loop;
      return Bins (0).Value * Bins (1).Value * Bins (2).Value;
   end Part_2;

begin
   Read_Input_And_Setup;
   IO.Put_Line
     ("Bot"
      & Part_1 (Bins, Bots, Instructions)'Image
      & " is responsible for comparing chips 17 and 61");
   IO.Put_Line
     ("Product of bins 0, 1, 2 is" & Part_2 (Bins, Bots, Instructions)'Image);
end Day10;
