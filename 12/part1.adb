with Ada.Containers.Hashed_Maps;
with Ada.Containers.Vectors;
with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   Input_Error : exception;

   Max_Rooms : constant := 62; -- 0-9, A-Z, a-z

   type Room_ID         is range 1 .. Max_Rooms;
   type Room_Dimension  is range 1 .. 24;
   type Room_Steps      is range 0 .. 255;
   type Direction       is (Left, Right, Up, Down);

   type Room_Connections is array (Direction, Direction) of Room_Steps;

   type Map_Tile is (Wall, Floor);
   type Mundane_Room_Map is array (Room_Dimension range <>,
                                   Room_Dimension range <>) of Map_Tile;

   type Mundane_Room is
      record
         --  Only really need 6 combinations, but store all 16
         --  so we don't have to care about ordering.
         Connection : Room_Connections := [others => [others => 0]];
      end record;

   type Mundane_Room_Array is array (Room_ID) of Mundane_Room;

   type Recursive_Room     is array (Room_Dimension range <>,
                                     Room_Dimension range <>) of Room_ID;
   type Recursive_Room_Array is array (Room_ID) of access Recursive_Room;

   type File_Info is
      record
         Room_Count : Natural := 0;
         Room_Size  : Natural := 0; -- square rooms of Size x Size
      end record;


   type Puzzle_State (Room_Size : Room_Dimension) is
      record
         Mundane   : Mundane_Room_Array;
         Recursive : Recursive_Room_Array;
      end record;


   function To_Room (C : Character) return Room_ID is
      (case C is
         when '0' .. '9' =>  1 + (Character'Pos (C) - Character'Pos ('0')),
         when 'A' .. 'Z' => 11 + (Character'Pos (C) - Character'Pos ('A')),
         when 'a' .. 'z' => 37 + (Character'Pos (C) - Character'Pos ('a')),
         when others     =>
            raise Input_Error with "Invalid room ID " & C);

   function To_Tile (C : Character) return Map_Tile is
      (case C is
         when '#' => Wall,
         when '.' => Floor,
         when others     =>
            raise Input_Error with "Invalid room tile " & C);


   function Get_File_Info (File_Name : String) return File_Info is
      Input : File_Type;
   begin
      Open (Input, Name => File_Name, Mode => In_File);
      return Info : File_Info do
         while not End_Of_File (Input) loop
            declare
               Line : constant String := Get_Line (Input);
            begin
               if Line'Length > 0 then
                  if Line (1 .. 4) = "Room" then
                     Info.Room_Count := @ + 1;
                  else
                     Info.Room_Size := Line'Length;
                  end if;
               end if;
            end;
         end loop;

         Close (Input);
      end return;
   end Get_File_Info;


   type Room_Position is
      record
         Y : Room_Dimension;
         X : Room_Dimension;
      end record;


   function Exit_Position (Room_Size : Room_Dimension; D : Direction) return Room_Position is
      Exit_Index : constant Room_Dimension := (1 + Room_Size) / 2;
   begin
      return (case D is
         when Left  => (Exit_Index, 1),
         when Right => (Exit_Index, Room_Size),
         when Up    => (1, Exit_Index),
         when Down  => (Room_Size, Exit_Index));
   end Exit_Position;

   type Exits_Array is array (Direction) of Room_Position;

   use Ada.Containers;

   function Hash (P : Room_Position) return Hash_Type is
   begin
      return Hash_Type'Mod (Natural (P.Y) * Natural (Room_Dimension'Last) + Natural (P.X));
   end Hash;

   package Room_Position_Vectors is new Vectors
      (Index_Type   => Positive,
       Element_Type => Room_Position);

   package Room_Position_Cache is new Hashed_Maps
      (Key_Type        => Room_Position,
       Element_Type    => Room_Position,
       Hash            => Hash,
       Equivalent_Keys => "=");

   function Steps_Between (Map  : Mundane_Room_Map;
                           A, B : Room_Position    ) return Room_Steps is
      Frontier   : Room_Position_Vectors.Vector;
      From_Cache : Room_Position_Cache.Map;
      Pos        : Room_Position := A;

      procedure Expand_Search (Pos, Next : Room_Position) is
         Next_Tile : constant Map_Tile := Map (Next.Y, Next.X);
      begin
         if Next_Tile = Floor and then not From_Cache.Contains (Next)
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
         exit when Pos = B;

         --  Search in all orthogonal directions left, right, up, down
         if Pos.X > Map'First (1) then
            Expand_Search (Pos, (Pos with delta X => Pos.X - 1)); -- left
         end if;
         if Pos.X < Map'Last (2) then
            Expand_Search (Pos, (Pos with delta X => Pos.X + 1)); -- right
         end if;
         if Pos.Y > Map'First (1) then
            Expand_Search (Pos, (Pos with delta Y => Pos.Y - 1)); -- up
         end if;
         if Pos.Y < Map'Last (1) then
            Expand_Search (Pos, (Pos with delta Y => Pos.Y + 1)); -- down
         end if;
      end loop;

      --  If we didn't reach point B, return 0 steps.
      if Pos /= B then
         return 0;
      end if;

      --  Walk back sthough the cache, counting our steps
      declare
         Steps : Room_Steps := 0;
      begin
         while Pos /= A loop
            Pos   := From_Cache.Element (Pos);
            Steps := @ + 1;
         end loop;
         return Steps;
      end;
   end Steps_Between;

   procedure Determine_Steps (Room  : in out Mundane_Room;
                              Map   : Mundane_Room_Map;
                              Exits : Exits_Array) is
      procedure Connect (A, B : Direction) is
      begin
         Room.Connection (A, B) := Steps_Between (Map, Exits (A), Exits (B));
         Room.Connection (B, A) := Room.Connection (A, B);
      end Connect;
   begin
      Connect (Left,  Up);
      Connect (Up,    Right);
      Connect (Right, Down);
      Connect (Down,  Left);
      Connect (Left,  Right);
      Connect (Up,    Down);
   end Determine_Steps;


   procedure Load_File (Name : String; Info : File_Info ; State : in out Puzzle_State) is
      Size  : constant Room_Dimension := Room_Dimension (Info.Room_Size);
      Exits : constant Exits_Array := [Left  => Exit_Position (Size, Left),
                                       Right => Exit_Position (Size, Right),
                                       Up    => Exit_Position (Size, Up),
                                       Down  => Exit_Position (Size, Down)];
      Map   : Mundane_Room_Map (1 .. Size, 1 .. Size) := [others => [others => Wall]];
      Input : File_Type;
      ID    : Room_ID;
   begin
      Open (Input, Name => Name, Mode => In_File);

      while not End_Of_File (Input) loop
         --  Read room ID
         declare
            Line : constant String := Get_Line (Input);
         begin
            ID := To_Room (Line (7));
            Skip_Line (Input);
         end;

         --  Read recursive map
         State.Recursive (ID) := new Recursive_Room (1 .. Size, 1 .. Size);
         for Row in 1 .. Size loop
            declare
               Line : constant String := Get_Line (Input);
            begin
               for Col in 1 .. Size loop
                  State.Recursive (ID) (Row, Col) := To_Room (Line (Positive (Col)));
               end loop;
            end;
         end loop;

         Skip_Line (Input);

         --  Read mundane tiles into the center of Map, leaving a perimiter wall
         for Row in 1 .. Size loop
            declare
               Line  : constant String := Get_Line (Input);
            begin
               for Col in 1 .. Size loop
                  Map (Row, Col) := To_Tile (Line (Positive (Col)));
               end loop;
            end;
         end loop;
         
         --  Determine the number of steps between each entry / exit combination.
         Determine_Steps (State.Mundane (ID), Map, Exits);

         if not End_Of_File (Input) then
            Skip_Line (Input);
            Skip_Line (Input);
         end if;
      end loop;

      Close (Input);
   end Load_File;

   Input_File : constant String := "example1";
   Root       : constant Room_ID := To_Room ('T');
   Info       : constant File_Info := Get_File_Info (Input_File);
   State      : Puzzle_State (Room_Size => Room_Dimension (Info.Room_Size));

begin
   begin
      Load_File (Input_File, Info, State);

      --  NOTES:
      --   - Recursive expansions will have multiple exits
      --   - Need to connect all aligned neighboring doors with weighted graph edges
      --   - Connect all left hand exits to 0 cost start node, and all right hand
      --     exits to a 0 cost end node, then calculate shortest path between start/end?

      Put_Line ("Day 12");
      Put_Line (Info'Image);
      Put_Line (State'Image);
   end;
end Part1;
