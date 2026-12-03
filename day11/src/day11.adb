pragma Ada_2022;

with Ada.Containers.Hashed_Sets;
with Ada.Containers.Synchronized_Queue_Interfaces;
with Ada.Containers.Unbounded_Synchronized_Queues;
with Ada.Text_IO;

procedure Day11 is

   package IO renames Ada.Text_IO;

   type Element is
     (Dilithium,
      Elerium,
      Plutonium,
      Promethium,
      Ruthenium,
      Strontium,
      Thulium);

   type Floor_Range is new Positive range 1 .. 4;

   type Object is (Chip, Generator);

   type Floor_Contents is array (Element, Object) of Boolean
   with Default_Component_Value => False;

   type Floor_State is array (Floor_Range) of Floor_Contents;

   Element_String : constant array (Element) of String (1 .. 5) :=
     [Dilithium  => "Dilit",
      Elerium    => "Eleri",
      Plutonium  => "Pluto",
      Promethium => "Prome",
      Ruthenium  => "Ruthe",
      Strontium  => "Stron",
      Thulium    => "Thuli"];
   Object_String  : constant array (Object) of String (1 .. 4) :=
     [Chip => "Chip", Generator => "Genr"];

   procedure Print_State (State : Floor_State; Elevator : Floor_Range) is
   begin
      for Floor in reverse Floor_Range loop
         IO.Put (if Elevator = Floor then "E " else "  ");
         IO.Put (Floor'Image & " ");
         for Kind in Element loop
            for Thing in Object loop
               if State (Floor) (Kind, Thing) then
                  IO.Put (Element_String (Kind) & Object_String (Thing) & " ");
               end if;
            end loop;
         end loop;
         IO.New_Line;
      end loop;
      IO.New_Line;
   end Print_State;

   Example : constant Floor_State :=
     [1 =>
        [Plutonium => [Chip => True, Generator => False],
         Ruthenium => [Chip => True, Generator => False],
         others    => [Chip => False, Generator => False]],
      2 =>
        [Plutonium => [Chip => False, Generator => True],
         others    => [Chip => False, Generator => False]],
      3 =>
        [Ruthenium => [Chip => False, Generator => True],
         others    => [Chip => False, Generator => False]],
      4 => [others => [Chip => False, Generator => False]]];

   Puzzle_Part_1 : constant Floor_State :=
     [1 =>
        [Plutonium => [Generator => True, Chip => False],
         Strontium => [Generator => True, Chip => False],
         Thulium   => [Generator => True, Chip => True],
         others    => [Generator => False, Chip => False]],
      2 =>
        [Plutonium => [Generator => False, Chip => True],
         Strontium => [Generator => False, Chip => True],
         others    => [Generator => False, Chip => False]],
      3 =>
        [Promethium => [Generator => True, Chip => True],
         Ruthenium  => [Generator => True, Chip => True],
         others     => [Generator => False, Chip => False]],
      4 => [others => [Generator => False, Chip => False]]];

   Puzzle_Part_2 : constant Floor_State :=
     [1 =>
        [Dilithium => [Generator => True, Chip => True],
         Elerium   => [Generator => True, Chip => True],
         Plutonium => [Generator => True, Chip => False],
         Strontium => [Generator => True, Chip => False],
         Thulium   => [Generator => True, Chip => True],
         others    => [Generator => False, Chip => False]],
      2 =>
        [Plutonium => [Generator => False, Chip => True],
         Strontium => [Generator => False, Chip => True],
         others    => [Generator => False, Chip => False]],
      3 =>
        [Promethium => [Generator => True, Chip => True],
         Ruthenium  => [Generator => True, Chip => True],
         others     => [Generator => False, Chip => False]],
      4 => [others => [Generator => False, Chip => False]]];

   type Transferable (Has_Value : Boolean := False) is record
      case Has_Value is
         when True =>
            Thing : Object;
            Kind  : Element;

         when False =>
            null;
      end case;
   end record;

   type State is record
      Floors   : Floor_State;
      Steps    : Natural;
      Elevator : Floor_Range;
   end record;

   function Can_Transfer (Next : State) return Boolean is
   begin
      for Floor in Floor_Range loop
         for Kind in Element loop
            if Next.Floors (Floor) (Kind, Chip)
              and then (not Next.Floors (Floor) (Kind, Generator))
              and then
                (for some Other_Kind in Element =>
                   Next.Floors (Floor) (Other_Kind, Generator))
            then
               return False;
            end if;
         end loop;
      end loop;
      return True;
   end Can_Transfer;

   function Create_Transfer
     (Current             : State;
      Source, Destination : Floor_Range;
      Kind                : Element;
      Thing               : Object) return State
   is
      Result : State := Current;
   begin
      Result.Floors (Source) (Kind, Thing) := False;
      Result.Floors (Destination) (Kind, Thing) := True;
      Result.Elevator := Destination;
      Result.Steps := @ + 1;

      return Result;
   end Create_Transfer;

   function Create_Transfer
     (Current             : State;
      Source, Destination : Floor_Range;
      Kind, Other_Kind    : Element;
      Thing, Other_Thing  : Object) return State
   is
      Result : State := Current;
   begin
      Result.Floors (Source) (Kind, Thing) := False;
      Result.Floors (Destination) (Kind, Thing) := True;
      Result.Floors (Source) (Other_Kind, Other_Thing) := False;
      Result.Floors (Destination) (Other_Kind, Other_Thing) := True;
      Result.Steps := @ + 1;
      Result.Elevator := Destination;
      return Result;
   end Create_Transfer;

   package State_Queue_Interfaces is new
     Ada.Containers.Synchronized_Queue_Interfaces (Element_Type => State);
   package State_Queues is new
     Ada.Containers.Unbounded_Synchronized_Queues
       (Queue_Interfaces => State_Queue_Interfaces);
   subtype State_Queue is State_Queues.Queue;

   function State_Hash (Current : State) return Ada.Containers.Hash_Type is
      Result : Ada.Containers.Hash_Type :=
        Ada.Containers.Hash_Type (Natural (Current.Elevator) * 40);
   begin
      for Floor in Floor_Range loop
         for Kind in Element loop
            for Thing in Object loop
               if Current.Floors (Floor) (Kind, Thing) then
                  Result :=
                    Ada.Containers.Hash_Type
                      (Natural (Result) + Natural (Floor) * 10
                       + Element'Pos (Kind) * 2
                       + Object'Pos (Thing));
               end if;
            end loop;
         end loop;
      end loop;
      return Result;
   end State_Hash;

   procedure Show_Change (Current, Next : State) is
   begin
      IO.Put_Line (Current.Steps'Image);
      IO.Put_Line ("From");
      Print_State (Current.Floors, Current.Elevator);
      IO.Put_Line ("To");
      Print_State (Next.Floors, Next.Elevator);
      IO.Put_Line ("----");
   end Show_Change;
   pragma Unreferenced (Show_Change);

   function Equivalent_States (Left, Right : State) return Boolean is
   begin
      --  elevator must be in same place
      if Left.Elevator /= Right.Elevator then
         return False;
      end if;
      --  any element's chip and generator in one state
      --  are occupied by some element's chip and generator in the other state
      --  -- if it's always the same element, then they're actually equal
      for Kind in Element loop
         for Thing in Object loop
            declare
               Chip_Loc, Genr_Loc : Floor_Range;
               Chip_Found         : Boolean := False;
            begin
               for Floor in Floor_Range loop
                  if Left.Floors (Floor) (Kind, Chip) then
                     Chip_Loc := Floor;
                     Chip_Found := True;
                  end if;
                  if Left.Floors (Floor) (Kind, Generator) then
                     Genr_Loc := Floor;
                  end if;
               end loop;
               if Chip_Found then
                  if not (for some Other_Kind in Element =>
                            Right.Floors (Chip_Loc) (Other_Kind, Chip)
                            and then
                              Right.Floors (Genr_Loc) (Other_Kind, Generator))
                  then
                     return False;
                  end if;
               end if;
            end;
         end loop;
      end loop;
      return True;
   end Equivalent_States;

   package State_Sets is new
     Ada.Containers.Hashed_Sets
       (Element_Type        => State,
        Hash                => State_Hash,
        Equivalent_Elements => Equivalent_States);
   subtype State_Set is State_Sets.Set;

   procedure Add_Possible_Second_Transfers_To_Queue
     (Queue               : in out State_Queue;
      Visited             : in out State_Set;
      Current             : State;
      First               : Transferable;
      Source, Destination : Floor_Range)
   is
      Next : State;
   begin
      for Other_Kind in Element loop
         for Other_Thing in
           Object
           when (First.Kind /= Other_Kind or else First.Thing /= Other_Thing)
           and then Current.Floors (Source) (Other_Kind, Other_Thing)
         loop
            Next :=
              Create_Transfer
                (Current,
                 Source,
                 Destination,
                 First.Kind,
                 Other_Kind,
                 First.Thing,
                 Other_Thing);
            if Can_Transfer (Next) and then (not Visited.Contains (Next)) then
               Queue.Enqueue (Next);
               Visited.Include (Next);
            end if;
         end loop;
      end loop;
   end Add_Possible_Second_Transfers_To_Queue;

   procedure Add_Possible_Transfers_To_Queue
     (Queue        : in out State_Queue;
      Visited      : in out State_Set;
      Current      : State;
      No_More_Than : Natural)
   is
      First : Transferable;
      Next  : State;
      Floor : constant Floor_Range := Current.Elevator;
   begin
      for Kind in Element loop
         for Thing in Object loop
            if Current.Floors (Floor) (Kind, Thing)
              and then Current.Steps < No_More_Than - 1
            then
               First := (True, Thing, Kind);
               if Floor > 1 then
                  Next :=
                    Create_Transfer (Current, Floor, Floor - 1, Kind, Thing);
                  if Can_Transfer (Next) and then (not Visited.Contains (Next))
                  then
                     Queue.Enqueue (Next);
                     Visited.Include (Next);
                  end if;
                  --  Show_Change (Current, Next);
                  Add_Possible_Second_Transfers_To_Queue
                    (Queue, Visited, Current, First, Floor, Floor - 1);
               end if;
               if Floor < 4 then
                  Next :=
                    Create_Transfer (Current, Floor, Floor + 1, Kind, Thing);
                  if Can_Transfer (Next) and then (not Visited.Contains (Next))
                  then
                     Queue.Enqueue (Next);
                     Visited.Include (Next);
                  end if;
                  --  Show_Change (Current, Next);
                  Add_Possible_Second_Transfers_To_Queue
                    (Queue, Visited, Current, First, Floor, Floor + 1);
               end if;
            end if;
         end loop;
      end loop;
   end Add_Possible_Transfers_To_Queue;

   function Minimum_Moves (Initial : State) return Natural is
      Queue   : State_Queue;
      Visited : State_Set;
      Result  : Natural := Natural'Last;
   begin
      Queue.Enqueue (Initial);
      while Natural (Queue.Current_Use) > 0 loop
         declare
            Current : State;
         begin
            Queue.Dequeue (Current);
            if Current.Steps > Result then
               exit;
            end if;
            Visited.Include (Current);
            if (for all Floor in Floor_Range (1) .. 3 =>
                  (for all Thing in Object =>
                     (for all Kind in Element =>
                        not Current.Floors (Floor) (Kind, Thing))))
            then
               Result := Natural'Min (Result, Current.Steps);
            else
               Add_Possible_Transfers_To_Queue
                 (Queue, Visited, Current, Result);
            end if;
         end;
      end loop;
      return Result;
   end Minimum_Moves;

   Equivalence_1 : constant State :=
     State'
       ([1 =>
           [Plutonium => [Chip => True, Generator => False],
            Ruthenium => [Chip => True, Generator => False],
            others    => [Chip => False, Generator => False]],
         2 =>
           [Plutonium => [Chip => False, Generator => True],
            others    => [Chip => False, Generator => False]],
         3 =>
           [Ruthenium => [Chip => False, Generator => True],
            others    => [Chip => False, Generator => False]],
         4 => [others => [Chip => False, Generator => False]]],
        2,
        4);
   Equivalence_2 : constant State :=
     State'
       ([1 =>
           [Plutonium => [Chip => True, Generator => False],
            Ruthenium => [Chip => True, Generator => False],
            others    => [Chip => False, Generator => False]],
         2 =>
           [Plutonium => [Chip => False, Generator => True],
            others    => [Chip => False, Generator => False]],
         3 =>
           [Ruthenium => [Chip => False, Generator => True],
            others    => [Chip => False, Generator => False]],
         4 => [others => [Chip => False, Generator => False]]],
        2,
        4);
   Equivalence_3 : constant State :=
     State'
       ([1 =>
           [Ruthenium => [Chip => True, Generator => False],
            Plutonium => [Chip => True, Generator => False],
            others    => [Chip => False, Generator => False]],
         2 =>
           [Ruthenium => [Chip => False, Generator => True],
            others    => [Chip => False, Generator => False]],
         3 =>
           [Plutonium => [Chip => False, Generator => True],
            others    => [Chip => False, Generator => False]],
         4 => [others => [Chip => False, Generator => False]]],
        2,
        4);

begin
   IO.Put_Line
     ("Check of first equivalence: "
      & Boolean'Image (Equivalent_States (Equivalence_1, Equivalence_2)));
   IO.Put_Line
     ("Check of second equivalence: "
      & Boolean'Image (Equivalent_States (Equivalence_1, Equivalence_3)));
   IO.Put_Line
     ("Steps to solve example: "
      & Minimum_Moves
          (State'(Floors => Example, Steps => 0, Elevator => 1))'Image);
   IO.Put_Line
     ("Steps to solve part 1: "
      & Minimum_Moves
          (State'(Floors => Puzzle_Part_1, Steps => 0, Elevator => 1))'Image);
   IO.Put_Line
     ("Steps to solve part 2: "
      & Minimum_Moves
          (State'(Floors => Puzzle_Part_2, Steps => 0, Elevator => 1))'Image);
end Day11;
