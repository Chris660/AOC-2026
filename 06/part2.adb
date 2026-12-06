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

with Ada.Assertions;      use Ada.Assertions;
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

   procedure Remove (Set : in out Connection_Set; Node : Node_ID) is
   begin
      for I in Set.Nodes'First .. Set.Length loop
         if Set.Nodes (I) = Node then
            for J in I .. Set.Length - 1 loop
               Set.Nodes (J) := Set.Nodes (J + 1);
            end loop;
            Set.Length := @ - 1;
            exit;
         end if;
      end loop;
   end Remove;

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

   procedure Remove (Connections : in out Node_Connection_Array; Node : Node_ID) is
   begin
      for I in 1 .. Connections (Node).Length loop
         declare
            Peer : constant Node_ID := Connections (Node).Nodes (I);
         begin
            Remove (Connections (Peer), Node);
         end;
      end loop;
      Connections (Node).Length := 0;
   end Remove;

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

      --  The light with ID 1 goes at coordinates 47,30.
      --  The light with ID 2 goes at coordinates 29,59.
      --  The light with ID 3 goes at coordinates 56,35.
      --
      --  what are the coordinates of the light with ID 2026?
      --
      --  Populate the Grid
      --   - Find any corner
      --   - Pick on for X direction, the other for Y
      --   - Walk down in Y, recording the node IDs - these will be the starting points for each "row"
      --   - Now walk the top edge in each row, filling the grid and removing the connections, creating a new "top"
      --
      declare
         Pos      : Node_ID;
         Next_Row : Node_ID;
         Row      : Grid_Index := Grid_Index'First;

         function Next_Edge (From : Node_ID) return Node_ID is
            Rec        : Connection_Set renames Connections (From);
            Lowest_ID  : Node_ID := Rec.Nodes (1);
            Lowest_Len : Connection_Count := 4;
         begin
            for ID of Rec.Nodes (1 .. Rec.Length) loop
               if ID /= From and then Connections (ID).Length < Lowest_Len then
                  Lowest_ID := ID;
                  Lowest_Len := Connections (ID).Length;
               end if;
            end loop;
            return Lowest_ID;
         end Next_Edge;

      begin
         --  First, identify any corner
         for ID in Connections'Range loop
            if Connections (ID).Length = 2 then
               Pos := ID;
               exit;
            end if;
         end loop;

         --  Pick the next colum in this row, the other connection is the
         --  first edge in the next row.
         Pos := Connections (Pos).Nodes (1);
         Next_Row := Connections (Pos).Nodes (2);

         --  Add the corner
         Grid (Row, 1) := Pos;
         Remove (Connections, Pos);

         -- Walk the row until we meet another corner
         for Col in 2 .. Grid_Index'Last loop
            Grid (Row, Col) := Pos;
            Remove (Connections, Pos);

            -- Advance
            Pos := Next_Edge (Pos);
         end loop;

         Put (Grid'Image);
      end;
   end;
end Part2;
