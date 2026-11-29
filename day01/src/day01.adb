pragma Ada_2022;

with Ada.Containers;
with Ada.Containers.Ordered_Maps;
with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure Day01 is

   package IO renames Ada.Text_IO;

   type Turn is (Left, Right);

   type Angle is (North, South, East, West);

   subtype Multiplier is Integer range -1 .. 1;

   type Multiplier_2D is record
      Dx, Dy : Multiplier;
   end record;

   Multipliers : constant array (Angle) of Multiplier_2D :=
     [North => (0, 1), South => (0, -1), East => (1, 0), West => (-1, 0)];

   Change_Of_Direction : constant array (Angle, Turn) of Angle :=
     [North => [Left => West, Right => East],
      South => [Left => East, Right => West],
      East  => [Left => North, Right => South],
      West  => [Left => South, Right => North]];

   type Position is record
      X, Y : Integer;
   end record;

   type Position_And_Heading is record
      Pos     : Position;
      Heading : Angle;
   end record;

   type Instruction is record
      Direction : Turn;
      Distance  : Positive;
   end record;

   function Result_Of_Moving
     (From : Position_And_Heading; According_To : Instruction)
      return Position_And_Heading
   is (declare
         New_Angle : constant Angle :=
           Change_Of_Direction (From.Heading, According_To.Direction);
       begin
         ((X =>
             From.Pos.X + According_To.Distance * Multipliers (New_Angle).Dx,
           Y =>
             From.Pos.Y + According_To.Distance * Multipliers (New_Angle).Dy),
          Heading => New_Angle));

   function Manhattan_Distance (Location : Position_And_Heading) return Natural
   is (abs (Location.Pos.X) + abs (Location.Pos.Y));

   type Instructions is array (Positive range <>) of Instruction;

   Example_1 : constant Instructions := [(Right, 2), (Left, 3)];
   Example_2 : constant Instructions := [(Right, 2), (Right, 2), (Right, 2)];
   Example_3 : constant Instructions :=
     [(Right, 5), (Left, 5), (Right, 5), (Right, 3)];
   Example_4 : constant Instructions :=
     [(Right, 8), (Right, 4), (Right, 4), (Right, 8)];

   function Final_Destination (List : Instructions) return Position_And_Heading
   is
      Result : Position_And_Heading :=
        (Pos => (X => 0, Y => 0), Heading => North);
   begin
      for Instruction of List loop
         Result :=
           Result_Of_Moving (From => Result, According_To => Instruction);
      end loop;
      return Result;
   end Final_Destination;

   Invalid_Turn : exception;

   function Read_Input return Instructions is
      Input : IO.File_Type;
   begin
      IO.Open (Input, IO.In_File, "input.txt");
      declare
         Line            : constant String := IO.Get_Line (Input);
         Position        : Positive := Line'First;
         Next_Position   : Positive;
         New_Instruction : Instruction;
         Result          :
           Instructions (1 .. Ada.Strings.Fixed.Count (Line, ",") + 1);
         Step            : Positive := 1;
      begin
         while Position <= Line'Last loop
            case Line (Position) is
               when 'L'    =>
                  New_Instruction.Direction := Left;

               when 'R'    =>
                  New_Instruction.Direction := Right;

               when others =>
                  raise Invalid_Turn with Position'Image;
            end case;

            Next_Position := Position;
            while Next_Position + 1 <= Line'Last
              and then Line (Next_Position + 1) in '0' .. '9'
            loop
               Next_Position := @ + 1;
            end loop;
            New_Instruction.Distance :=
              Positive'Value (Line (Position + 1 .. Next_Position));
            Result (Step) := New_Instruction;
            Position := Next_Position + 3;
            Step := @ + 1;
         end loop;
         return Result;
      end;
   end Read_Input;

   Directions_To_HQ : constant Instructions := Read_Input;

   function Lex (Left, Right : Position) return Boolean
   is (Left.X < Right.X or else (Left.X = Right.X and then Left.Y < Right.Y));

   function Result_Of_Stepping
     (From : Position_And_Heading; New_Angle : Angle)
      return Position_And_Heading
   is (((X => From.Pos.X + Multipliers (New_Angle).Dx,
         Y => From.Pos.Y + Multipliers (New_Angle).Dy),
        Heading => From.Heading));

   Did_Not_Visit_Anywhere_Twice : exception;

   function First_Location_Visited_Twice
     (List : Instructions) return Position_And_Heading
   is
      Result            : Position_And_Heading :=
        (Pos => (X => 0, Y => 0), Heading => North);
      package Locations_To_Positive_Maps is new
        Ada.Containers.Ordered_Maps
          (Key_Type     => Position,
           Element_Type => Positive,
           "<"          => Lex);
      Locations_Visited : Locations_To_Positive_Maps.Map := [Result.Pos => 1];
   begin
      for Step of List loop
         declare
            New_Direction : constant Angle :=
              Change_Of_Direction (Result.Heading, Step.Direction);
         begin
            for Ith in 1 .. Step.Distance loop
               Result := Result_Of_Stepping (Result, New_Direction);
               --  IO.Put_Line (Step'Image);
               --  IO.Put_Line (Result.Pos'Image);
               if Locations_Visited.Contains (Result.Pos) then
                  Locations_Visited.Replace
                    (Result.Pos, Locations_Visited (Result.Pos) + 1);
               else
                  Locations_Visited.Insert (Result.Pos, 1);
               end if;
               --  IO.Put_Line
               --    ("Visited" & Natural'Image (Locations_Visited (Result.Pos)));
               --  IO.Put_Line ("-----");
               if Locations_Visited (Result.Pos) = 2 then
                  return Result;
               end if;
            end loop;
            Result.Heading := New_Direction;
         end;
      end loop;
      raise Did_Not_Visit_Anywhere_Twice;
   end First_Location_Visited_Twice;

begin

   IO.Put_Line
     ("Example 1:" & Manhattan_Distance (Final_Destination (Example_1))'Image);
   IO.Put_Line
     ("Example 2:" & Manhattan_Distance (Final_Destination (Example_2))'Image);
   IO.Put_Line
     ("Example 3:" & Manhattan_Distance (Final_Destination (Example_3))'Image);

   IO.Put_Line
     ("Part 1:"
      & Manhattan_Distance (Final_Destination (Directions_To_HQ))'Image);

   IO.Put_Line
     ("Example 4:"
      & Manhattan_Distance (First_Location_Visited_Twice (Example_4))'Image);

   IO.Put_Line
     ("Part 2:"
      & Manhattan_Distance
          (First_Location_Visited_Twice (Directions_To_HQ))'Image);

end Day01;
