with Ada.Containers.Hashed_Maps;
with Ada.Containers.Vectors;
with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   type Tile is (Wall, Floor, Robot, Crystal);

   type Step_Count is range 0 .. 2**64 - 1;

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

   function Robot_Locations (Map : Map_Region) return Location_List is
      Robots : Location_List (1 .. 16);
      Count  : Natural := 0;
   begin
      for Y in 1 .. Map.Height loop
         for X in 1 .. Map.Width loop
            if Map.Data (Y, X) = Robot then
               Count := @ + 1;
               Robots (Count) := (X => X, Y => Y);
            end if;
         end loop;
      end loop;
      return Robots (1 .. Count);
   end Robot_Locations;

   package Search is
      function Steps_To_Crystal (Map : Map_Region; Start : Location) return Step_Count;
   end Search;

   package body Search is
      use Ada.Containers;

      function Hash (L : Location) return Hash_Type is
      begin
         return Hash_Type'Mod (L.Y * 1000 + L.X);
      end Hash;

      package Location_Vectors is new Vectors
         (Index_Type   => Positive,
          Element_Type => Location);

      package Location_Cache is new Hashed_Maps
         (Key_Type        => Location,
          Element_Type    => Location,
          Hash            => Hash,
          Equivalent_Keys => "=");

      function Steps_To_Crystal (Map   : Map_Region;
                                 Start : Location) return Step_Count is
         Frontier   : Location_Vectors.Vector;
         From_Cache : Location_Cache.Map;
         Pos        : Location := Start;

         procedure Expand_Search (Pos, Next : Location) is
            Next_Tile : constant Tile := Map.Data (Next.Y, Next.X);
         begin
            if (Next_Tile = Floor or else Next_Tile = Crystal)
               and then not From_Cache.Contains (Next)
            then
               Frontier.Append (Next);
               From_Cache.Insert (Next, Pos);
            end if;
         end Expand_Search;

      begin
         Frontier.Append (Pos);

         while not Frontier.Is_Empty loop
            Pos := Frontier.First_Element;
            Frontier.Delete_First;

            --  Terminate our search when we encounter the crystal
            exit when Map.Data (Pos.Y, Pos.X) = Crystal;

            --  Search in all orthogonal directions left, right, up, down
            Expand_Search (Pos, (Pos with delta X => Pos.X - 1)); -- left
            Expand_Search (Pos, (Pos with delta X => Pos.X + 1)); -- right
            Expand_Search (Pos, (Pos with delta Y => Pos.Y - 1)); -- up
            Expand_Search (Pos, (Pos with delta Y => Pos.Y + 1)); -- down
         end loop;

         --  Walk back sthough the cache, counting our steps
         declare
            Steps : Step_Count := 0;
         begin
            while Pos /= Start loop
               Pos   := From_Cache.Element (Pos);
               Steps := @ + 1;
            end loop;
            return Steps;
         end;
      end Steps_To_Crystal;
   end Search;

   Input_File    : File_Type;
   Map           : Map_Region;
   Part1_Product : Step_Count := 1;

begin
   Open (Input_File, Name => "input", Mode => In_File);
   loop
      Map := Load_Map_Region (Input_File);
      exit when Is_Empty (Map);
      Put_Line ("Loaded map: " & Map.Width'Image & " x " & Map.Height'Image);
      declare
         Robots : constant Location_List := Robot_Locations (Map);
         Steps  : Step_Count := 0;
      begin
         for Robot of Robots loop
            Steps := @ + Search.Steps_To_Crystal (Map, Robot);
         end loop;
         Put_Line ("Steps: " & Steps'Image);
         Part1_Product := @ * Steps;
      end;
   end loop;
   Close (Input_File);

   Put_Line ("Part 1: " & Part1_Product'Image);
end Part1;
