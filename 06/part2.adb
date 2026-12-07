--  Notes:
--  - Corner nodes will have 2 connections
--  - Edges 3
--  - Inside 4
--  - Discard all those to peel the outer skin, and repeat until 1 node is left
--
--  Input Node IDs are not contiguous:
--   - ...
--   - 1680
--   - 1679
--   - 2026

with Ada.Text_IO;         use Ada.Text_IO;
with Ada.Integer_Text_IO; use Ada.Integer_Text_IO;

procedure Part2 is
   type Node_ID is new Positive range 1 .. 2048 with Size => 16;
   type Node_List is array (Positive range <>) of Node_ID;

   type    Connection_Count is new Natural      range 0 .. 4 with Size => 8;
   subtype Connection_Index is Connection_Count range 1 .. 4;
   type    Connection_Array is array (Connection_Index) of Node_ID;

   type Connection_Set is
      record
         Length : Connection_Count := 0;
         Nodes  : Connection_Array;
      end record;

   function Contains (Set : Connection_Set; Node : Node_ID) return Boolean is
      (for some X in 1 .. Set.Length => Set.Nodes (X) = Node);

   procedure Add (Set : in out Connection_Set; Node : Node_ID) is
   begin
      if not Contains (Set, Node) then
         Set.Length := @ + 1;
         Set.Nodes (Set.Length) := Node;
      end if;
   end Add;

   type Node_Connection_Array is array (Node_ID) of Connection_Set;

   procedure Connect (Connections : in out Node_Connection_Array;
                      Node        : Node_ID;
                      To_Nodes    : Node_List) is
   begin
      --  Connect all Nodes in both directions
      for I of To_Nodes loop
         Add (Connections (Node), I);
         Add (Connections (I), Node);
      end loop;
   end Connect;

   Parse_Error : exception;

   function Parse_Input_Record (Input : String) return Node_List is
      Num   : Positive;
      Pos   : Positive;
      Count : Natural := 0;
      Nodes : Node_List (1 .. 5);
   begin
      --  The node ID
      Get (Input, Item => Num, Last => Pos);
      if Input (Pos + 1) /= '-' then
         raise Parse_Error with Input;
      end if;
      Count := @ + 1;
      Nodes (Count) := Node_ID (Num);

      --  The connections
      while Pos + 2 <= Input'Last loop
         Get (Input (Pos + 2 .. Input'Last), Item => Num, Last => Pos);
         Count := @ + 1;
         Nodes (Count) := Node_ID (Num);
      end loop;

      return Nodes (1 .. Count);
   end Parse_Input_Record;

   subtype Grid_Index is Positive range 1 .. 41;
   type Light_Grid is array (Grid_Index, Grid_Index) of Node_ID;

begin
   declare
      Input_File  : File_Type;
      Connections : Node_Connection_Array;
      Grid        : Light_Grid;
   begin
      --  Parse input and populate tables of Connections and Counts
      Open (Input_File, Name => "input", Mode => In_File);
      while not End_Of_File (Input_File) loop
         declare
            Line  : constant String := Get_Line (Input_File);
            Nodes : constant Node_List := Parse_Input_Record (Line);
         begin
            Connect (Connections, Nodes (1), Nodes (2 .. Nodes'Last));
         end;
      end loop;
      Close (Input_File);

      declare
         --  Find the next "edge" node (fewer than 4 connections)
         function Next_Edge (From, Excludes : Node_ID) return Node_ID is
            This : Connection_Set renames Connections (From);
         begin
            for ID of This.Nodes (1 .. This.Length) loop
               if ID /= Excludes and then Connections (ID).Length < 4 then
                  return ID;
               end if;
            end loop;
            raise Program_Error;
         end Next_Edge;


         --  Find the node at Row, Col based on the connectivity the row above.
         function Find_Node_At (Row, Col : Grid_Index) return Node_ID is
            Above   : Connection_Set renames Connections (Grid (Row - 1, Col));
            Left    : Connection_Set renames Connections (Grid (Row, Col - 1));
            Exclude : constant Node_ID := Grid (Row - 1, Col - 1);
         begin
            for ID of Left.Nodes (1 .. Left.Length) loop
               if ID /= Exclude then
                  if Contains (Above, ID) then
                     return ID;
                  end if;
               end if;
            end loop;
            raise Program_Error;
         end Find_Node_At;

         Pos      : Node_ID;
         Last_Pos : Node_ID;
         Next_Pos : Node_ID;

      --  Part 1 - populate the Grid
      begin
         --  First, identify any corner
         for ID in Connections'Range loop
            if Connections (ID).Length = 2 then
               Pos := ID;
               exit;
            end if;
         end loop;

         --  Fill the outside edges of the grid by following connected edge and
         --  corner nodes.  Starting orientation doesn't matter at this point as
         --  we'll be rotating & flipping the grid to find the correct light
         --  coordinates later.
         Grid (1, 1) := Pos;
         Last_Pos := Pos;

         --  Top row - left to right
         for Col in Grid_Index'First + 1 .. Grid_Index'Last loop
            Next_Pos := Next_Edge (Pos, Last_Pos);
            Last_Pos := Pos;
            Pos := Next_Pos;
            Grid (1, Col) := Next_Pos;
         end loop;

         --  Right column - top to bottom
         for Row in Grid_Index'First + 1 .. Grid_Index'Last loop
            Next_Pos := Next_Edge (Pos, Last_Pos);
            Last_Pos := Pos;
            Pos := Next_Pos;
            Grid (Row, Grid_Index'Last) := Next_Pos;
         end loop;

         --  Bottom row - right to left
         for Col in reverse Grid_Index'First .. Grid_Index'Last - 1 loop
            Next_Pos := Next_Edge (Pos, Last_Pos);
            Last_Pos := Pos;
            Pos := Next_Pos;
            Grid (Grid_Index'Last, Col) := Next_Pos;
         end loop;

         --  Left column - bottom to top
         for Row in reverse Grid_Index'First + 1 .. Grid_Index'Last - 1 loop
            Next_Pos := Next_Edge (Pos, Last_Pos);
            Last_Pos := Pos;
            Pos := Next_Pos;
            Grid (Row, Grid_Index'First) := Next_Pos;
         end loop;

         --  Now fill the middle of the grid, row by row, left to right.
         --  Exclude already filled connections to the left and above
         --  (i.e. at col - 1 and row - 1).
         for Col in Grid_Index'First + 1 .. Grid_Index'Last - 1 loop
            for Row in Grid_Index'First + 1 .. Grid_Index'Last - 1 loop
               Grid (Row, Col) := Find_Node_At (Row, Col);
            end loop;
         end loop;

         --  Part 1 - with the new method
         Put ("Center node:");
         Put_Line (Grid (1 + Grid_Index'Last / 2, 1 + Grid_Index'Last / 2)'Image);
      end;

      --  Part 2 - transform the grid so that the light offsets are correct
      --  The light with ID 1 goes at coordinates 47,30.
      --  The light with ID 2 goes at coordinates 29,59.
      --  The light with ID 3 goes at coordinates 56,35.
      --
      --  what are the coordinates of the light with ID 2026?
      --
      --  So, I know that a decent solution will probably involve building
      --  a coordinate transformation matrix, and testing the results of
      --  a series of flips / rotations.
      declare
         type Coord is
            record
               Row : Integer;
               Col : Integer;
            end record;

         type Offset is new Coord;

         function "-" (A, B : Coord) return Offset is
            (A.Row - B.Row, A.Col - B.Col);

         function "+" (A : Coord; B : Offset) return Coord is
            (A.Row + B.Row, A.Col + B.Col);

         function "-" (A, B : Offset) return Offset is
            (A.Row - B.Row, A.Col - B.Col);

         function "+" (A, B : Offset) return Offset is
            (A.Row + B.Row, A.Col + B.Col);

         --  From puzzle page
         Ref_L1 : constant Coord := (47, 30);
         Ref_L2 : constant Coord := (29, 59);
         Ref_L3 : constant Coord := (56, 35);

         subtype Reference_Node_ID is Node_ID range 1 .. 3;
         type Position_Array is array (Reference_Node_ID) of Coord;
         type Offset_Array   is array (Reference_Node_ID) of Offset;

         Reference_Coords : constant Position_Array := [Ref_L1, Ref_L2, Ref_L3];

         function Distances (Locations : Position_Array) return Offset_Array is
            ([for I in Reference_Node_ID => Locations (I) - Locations (Offset_Array'First)]);

         Reference_Offsets : constant Offset_Array := Distances (Reference_Coords);

         function Find (Node : Node_ID) return Coord is
         begin
            for Row in Grid_Index loop
               for Col in Grid_Index loop
                  if Grid (Row, Col) = Node then
                     return (Row, Col);
                  end if;
               end loop;
            end loop;
            raise Program_Error;
         end Find;

         function Flip_Horizontal (Pos : Offset) return Offset is
            (Row => Pos.Row, Col => -Pos.Col);

         function Flip_Horizontal (Offsets : Offset_Array) return Offset_Array is
            ([for X of Offsets => Flip_Horizontal (X)]);

         Node_2026_Pos    : constant Coord  := Find (2026);
         Node_2026_Offset : constant Offset := Node_2026_Pos - Ref_L1;

      begin
         declare
            Postions  : constant Position_Array := [for ID in Reference_Node_ID => Find (ID)];
            Offsets   : constant Offset_Array   := Distances (Postions);
            H_Flipped : constant Offset_Array   := Flip_Horizontal (Offsets);

            Node_2026_New_Offset : constant Offset := Flip_Horizontal (Node_2026_Offset);
            Node_2026_New_Pos    : constant Coord  := Ref_L1 + Node_2026_New_Offset;
            
         begin
            Put_Line ("Target position:   " & Node_2026_Pos'Image);
            Put_Line ("Target offset:     " & Node_2026_Offset'Image);
            Put_Line ("Target new offset: " & Node_2026_New_Offset'Image);
            Put_Line ("Target new pos:    " & Node_2026_New_Pos'Image);

            -- TODO: finish me
         end;
      end;
   end;
end Part2;
