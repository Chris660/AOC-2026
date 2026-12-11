with Ada.Containers.Indefinite_Hashed_Sets;
with Ada.Containers.Vectors;
with Ada.Text_IO; use Ada.Text_IO;

procedure Part2 is
   type Tile is (Wall, Floor, Robot, Crystal);
   subtype Target_Tile is Tile range Robot .. Crystal;

   type Direction is (Up, Down, Left, Right);

   type Step_Count is range 0 .. 2**64 - 1;
   Invalid_Steps : constant := Step_Count'Last;

   subtype Map_Size is Natural range 0 .. 100;
   subtype Map_Index is Map_Size range 1 .. 100;
   type Map_Array is array (Map_Index, Map_Index) of Tile;
   type Map_Region is
      record
         Width  : Map_Size  := 0;
         Height : Map_Size  := 0;
         Data   : Map_Array := [others => [others => Wall]];
      end record;

   type Location is
      record
         X : Map_Index;
         Y : Map_Index;
      end record;
   type Location_List is array (Positive range <>) of Location;

   function Is_Empty (Map : Map_Region) return Boolean is
      (Map.Width = 0 and then Map.Height = 0);

   Invalid_Input : exception;

   function To_Tile (Input : Character) return Tile is
      (case Input is
         when '#' => Wall,
         when '.' => Floor,
         when '@' => Robot,
         when 'S' => Crystal,
         when others => raise Invalid_Input);

   function Load_Map_Region (File : File_Type) return Map_Region is
   begin
      return Map : Map_Region do
         Map.Width  := 0;
         Map.Height := 0;

         while not End_Of_File (File) loop
            declare
               Line : constant String := Get_Line (File);
            begin
               --  A blank line terminates the region
               exit when Line'Length = 0;

               if Map.Width = 0 then
                  Map.Width := Line'Length;
               elsif Map.Width /= Line'Length then
                  raise Invalid_Input with "Inconsistent map width";
               end if;

               Map.Height := @ + 1;

               for X in 1 .. Map.Width loop
                  Map.Data (Map.Height, X) := To_Tile (Line (Line'First + X - 1));
               end loop;
            end;
         end loop;
      end return;
   end Load_Map_Region;

   function Object_Locations (Map : Map_Region;
                              Target : Target_Tile) return Location_List is
      Robots : Location_List (1 .. 16);
      Count  : Natural := 0;
   begin
      for Y in 1 .. Map.Height loop
         for X in 1 .. Map.Width loop
            if Map.Data (Y, X) = Target then
               Count := @ + 1;
               Robots (Count) := (X => X, Y => Y);
            end if;
         end loop;
      end loop;
      return Robots (1 .. Count);
   end Object_Locations;

   type Step_Map is array (Map_Index range <>, Map_Index range <>) of Step_Count;

   package Search is
      function Empty_Step_Map (Map : Map_Region) return Step_Map;
      procedure Map_Steps_From (Map   : Map_Region;
                               From  : Location;
                               Steps : in out Step_Map);
      procedure Step_All_To_Target (Steps_To_Target : Step_Map;
                                    Start           : Location_List);
   end Search;

   package body Search is
      use Ada.Containers;

      function Hash (L : Location) return Hash_Type is
      begin
         return Hash_Type'Mod (1024 * L.Y + L.X);
      end Hash;

      function Hash (L : Location_List) return Hash_Type is
         Sum : Natural := 0;
      begin
         for P of L loop
            Sum := @ + Natural (Hash (P));
         end loop;
         return Hash_Type'Mod (Sum);
      end Hash;

      package Location_Vectors is new Vectors
         (Index_Type   => Positive,
          Element_Type => Location);

      package Position_Cache is new Indefinite_Hashed_Sets
         (Element_Type        => Location_List,
          Hash                => Hash,
          Equivalent_Elements => "=");

      function Empty_Step_Map (Map : Map_Region) return Step_Map is
      begin
         return Steps : Step_Map (1 .. Map.Height, 1 .. Map.Width) do
            Steps := [others => [others => Invalid_Steps]];
         end return;
      end Empty_Step_Map;

      function Move (Pos : Location; Dir : Direction) return Location is
         (case Dir is
            when Up    => (Pos with delta Y => Pos.Y - 1),
            when Down  => (Pos with delta Y => Pos.Y + 1),
            when Left  => (Pos with delta X => Pos.X - 1),
            when Right => (Pos with delta X => Pos.X + 1));

      procedure Map_Steps_From (Map   : Map_Region;
                                From  : Location;
                                Steps : in out Step_Map) is
         Frontier : Location_Vectors.Vector;
         Pos      : Location := From;

         procedure Expand_Search (From, Next : Location) is
            Next_Tile  : constant Tile := Map.Data (Next.Y, Next.X);
            From_Steps : Step_Count renames Steps (From.Y, From.X);
            Next_Steps : Step_Count renames Steps (Next.Y, Next.X);
         begin
            if Next_Tile /= Wall and then Next_Steps = Invalid_Steps then 
               Frontier.Append (Next);
               Next_Steps := From_Steps + 1;
            end if;
         end Expand_Search;

      begin
         Frontier.Append (Pos);
         Steps (Pos.Y, Pos.X) := 0;

         while not Frontier.Is_Empty loop
            Pos := Frontier.First_Element;
            Frontier.Delete_First;

            --  Search in all orthogonal directions left, right, up, down
            Expand_Search (Pos, Move (Pos, Left));
            Expand_Search (Pos, Move (Pos, Right));
            Expand_Search (Pos, Move (Pos, Up));
            Expand_Search (Pos, Move (Pos, Down));
         end loop;
      end Map_Steps_From;

      procedure Step_All_To_Target (Steps_To_Target : Step_Map;
                                    Start           : Location_List)
      is
         Robots    : Location_List := Start;
         Visited   : Position_Cache.Set;
         Costs     : array (Direction) of Step_Count;
         Steps     : Step_Count := 0;
      begin
         --  Mark the starting location as visited.
         Visited.Insert (Robots);

         loop
            --  Consider the cost (total remaining steps) if each robot
            --  were commanded to step in each cardinal direction.
            for Command in Direction loop
               Costs (Command) := 0;
               declare
                  Null_Move : Boolean := True;
               begin
                  for R of Robots loop
                     declare
                        Next_Pos   : Location := Move (R, Command);
                        Next_Steps : Step_Count := Steps_To_Target (Next_Pos.Y, Next_Pos.X);
                     begin
                        --  If the robot is blocked in the selected direction - stay put
                        --  and add the step count for the current location.
                        if Next_Steps = Invalid_Steps then
                           Next_Pos   := R;
                           Next_Steps := Steps_To_Target (R.Y, R.X);
                        else
                           Null_Move  := False;
                        end if;

                        Costs (Command) := @ + Next_Steps;
                     end;
                  end loop;

                  --  XXX: is this needed?
                  if Null_Move then
                     Costs (Command) := Invalid_Steps;
                  end if;
               end;
            end loop;

            -- Determine the directions having the lowest total cost
            Put_Line (Costs'Image);
            declare
               Next_Command : Direction := Up;
            begin
               for D in Direction loop
                  if Costs (D) < Costs (Next_Command) then
                     Next_Command := D;
                  end if;
               end loop;

               --  Step all robots in the chosen direction
               for R of Robots loop
                  declare
                     New_Pos : constant Location := Move (R, Next_Command);
                  begin
                     if Steps_To_Target (New_Pos.Y, New_Pos.X) /= Invalid_Steps then
                        R := New_Pos;
                     end if;
                  end;
               end loop;

               Put_Line ("Moved " & Next_Command'Image & ": " & Robots'Image);

               --  TODO: check if this is a previously visited set of locations
               exit when Visited.Contains (Robots);
               Visited.Insert (Robots);
            end;

            Steps := @ + 1;

            exit when (for all R of Robots => Steps_To_Target (R.Y, R.X) = 0);
         end loop;
      end Step_All_To_Target;

   end Search;

   procedure Pause is
      S : String := Get_Line;
      pragma Unreferenced (S);
   begin
      null;
   end Pause;

   Input_File    : File_Type;
   Map           : Map_Region;
   Part2_Product : Step_Count := 1;

begin
   Open (Input_File, Name => "example", Mode => In_File);
   loop
      Map := Load_Map_Region (Input_File);
      exit when Is_Empty (Map);
      Put_Line ("Loaded map: " & Map.Width'Image & " x " & Map.Height'Image);
      declare
         Robots   : constant Location_List := Object_Locations (Map, Robot);
         Crystals : constant Location_List := Object_Locations (Map, Crystal);
         Steps    : Step_Map := Search.Empty_Step_Map (Map);
      begin
         --  Put_Line ("Robots: " & Robots'Image);
         --  Put_Line ("Crystals: " & Crystals'Image);

         --  Part 2 - I think I'm going to need to record unique sets
         --  of robot positions, to avoid loops of moves.
         for Crystal of Crystals loop
            Search.Map_Steps_From (Map, Crystal, Steps);
         end loop;

         Put_Line (Steps'Image);

         --  Step all robots towards their respective targets.
         Search.Step_All_To_Target (Steps, Robots);

         Pause;
      end;
   end loop;
   Close (Input_File);

   Put_Line ("Part 1: " & Part2_Product'Image);
end Part2;
