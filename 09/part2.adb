with Ada.Text_IO; use Ada.Text_IO;

procedure Part2 is
   type Component is (Unknown, Obstruction, Vertical, Horizontal,
                      Below_Right, Below_Left, Above_Right, Above_Left);
   type Component_Time is range 0 .. 2**64 - 1;

   Invalid_Input : exception;

   function To_Component (C : Character) return Component is
      (case C is
         when '#' => Obstruction,
         when '.' => Unknown,
         when '|' => Vertical,
         when '-' => Horizontal,
         when 'F' => Below_Right,
         when '7' => Below_Left,
         when 'L' => Above_Right,
         when 'J' => Above_Left,
         when others =>
            raise Invalid_Input);

   To_Character : constant array (Component) of Character := [
      Unknown     => '.',
      Obstruction => '#',
      Vertical    => '|',
      Horizontal  => '-',
      Below_Right => 'F',
      Below_Left  => '7',
      Above_Right => 'L',
      Above_Left  => 'J'
   ];

   Times : constant array (Component) of Component_Time := [
      Unknown     => 0,
      Obstruction => 0,
      Vertical    => 2,
      Horizontal  => 3,
      Below_Right => 5,
      Below_Left  => 7,
      Above_Right => 11,
      Above_Left  => 13
   ];

   type Component_Mask is array (Component) of Boolean with Pack;

   Allowed_Above : constant array (Component) of Component_Mask := [
      Unknown     => [others  => True],

      Obstruction => [ Horizontal  => True,
                       Above_Right => True,
                       Above_Left  => True,
                       others      => False ],

      Vertical    => [ Vertical    => True,
                       Below_Right => True,
                       Below_Left  => True,
                       others      => False ],

      Horizontal  => [ Horizontal  => True,
                       Above_Right => True,
                       Above_Left  => True,
                       others      => False ],

      Below_Right => [ Horizontal  => True,
                       Above_Right => True,
                       Above_Left  => True,
                       others      => False ],

      Below_Left  => [ Horizontal  => True,
                       Above_Right => True,
                       Above_Left  => True,
                       others      => False ],

      Above_Right => [ Vertical    => True,
                       Below_Right => True,
                       Below_Left  => True,
                       others      => False ],

      Above_Left  => [ Vertical    => True,
                       Below_Right => True,
                       Below_Left  => True,
                       others      => False ]
   ];

   Allowed_Below : constant array (Component) of Component_Mask := [
      Unknown     => [others  => True],

      Obstruction => [ Horizontal  => True,
                       Below_Right => True,
                       Below_Left  => True,
                       others      => False ],

      Vertical    => [ Vertical    => True,
                       Above_Right => True,
                       Above_Left  => True,
                       others      => False ],

      Horizontal  => [ Horizontal  => True,
                       Below_Right => True,
                       Below_Left  => True,
                       others      => False ],

      Below_Right => [ Vertical    => True,
                       Above_Right => True,
                       Above_Left  => True,
                       others      => False ],

      Below_Left  => [ Vertical    => True,
                       Above_Right => True,
                       Above_Left  => True,
                       others      => False ],

      Above_Right => [ Horizontal  => True,
                       Below_Right => True,
                       Below_Left  => True,
                       others      => False ],

      Above_Left  => [ Horizontal  => True,
                       Below_Right => True,
                       Below_Left  => True,
                       others      => False ]
   ];

   Allowed_Left : constant array (Component) of Component_Mask := [
      Unknown     => [others  => True],

      Obstruction => [ Vertical    => True,
                       Below_Left  => True,
                       Above_Left  => True,
                       others      => False ],

      Vertical    => [ Vertical    => True,
                       Below_Left  => True,
                       Above_Left  => True,
                       others      => False ],

      Horizontal  => [ Horizontal  => True,
                       Below_Right => True,
                       Above_Right => True,
                       others      => False ],

      Below_Right => [ Vertical    => True,
                       Below_Left  => True,
                       Above_Left  => True,
                       others      => False ],

      Below_Left  => [ Horizontal  => True,
                       Below_Right => True,
                       Above_Right => True,
                       others      => False ],

      Above_Right => [ Vertical    => True,
                       Below_Left  => True,
                       Above_Left  => True,
                       others      => False ],

      Above_Left  => [ Horizontal  => True,
                       Below_Right => True,
                       Above_Right => True,
                       others      => False ]
   ];

   Allowed_Right : constant array (Component) of Component_Mask := [
      Unknown     => [others  => True],

      Obstruction => [ Vertical    => True,
                       Below_Right => True,
                       Above_Right => True,
                       others      => False ],

      Vertical    => [ Vertical    => True,
                       Below_Right => True,
                       Above_Right => True,
                       others      => False ],

      Horizontal  => [ Horizontal  => True,
                       Below_Left  => True,
                       Above_Left  => True,
                       others      => False ],

      Below_Right => [ Horizontal  => True,
                       Below_Left  => True,
                       Above_Left  => True,
                       others      => False ],

      Below_Left  => [ Vertical    => True,
                       Below_Right => True,
                       Above_Right => True,
                       others      => False ],

      Above_Right => [ Horizontal  => True,
                       Below_Left  => True,
                       Above_Left  => True,
                       others      => False ],

      Above_Left  => [ Vertical    => True,
                       Below_Right => True,
                       Above_Right => True,
                       others      => False ]
   ];

   Max_Grid_Size : constant := 160;
   subtype Grid_Index is Natural range 0 .. Max_Grid_Size;
   type Grid is array (Grid_Index range <>, Grid_Index range <>) of Component;

   procedure Get_Dimensions (File  : in out File_Type;
                             Dim_X : out Grid_Index;
                             Dim_Y : out Grid_Index) is
   begin
      Dim_Y := 1;
      Dim_X := Get_Line (File)'Length;

      while not End_Of_File (File) loop
         Skip_Line (File);
         Dim_Y := @ + 1;
      end loop;

      Reset (File);
   end Get_Dimensions;

   function Read_File (Name : String) return Grid is
      Input_File   : File_Type;
      Dim_X, Dim_Y : Grid_Index;
      C            : Character;
   begin
      Open (Input_File, Name => Name, Mode => In_File);
      Get_Dimensions (Input_File, Dim_X, Dim_Y);

      --  Simplify the next stages by adding a border of sentinal Obstructions
      return Board : Grid (0 .. Dim_Y + 1, 0 .. Dim_X + 1) do
         for X in 0 .. Dim_X + 1 loop
            Board (0, X)         := Obstruction;
            Board (Dim_Y + 1, X) := Obstruction;
         end loop;
         for Y in 1 .. Dim_Y loop
            Board (Y, 0)         := Obstruction;

            for X in 1 .. Dim_X loop
               Get (Input_File, C);
               Board (Y, X) := To_Component (C);
            end loop;

            Board (Y, Dim_X + 1) := Obstruction;
         end loop;
         Close (Input_File);
      end return;
   end Read_File;

   function Time (Board : Grid) return Component_Time is
   begin
      return Total : Component_Time := 0 do
         --  Loop the inner cells, skipping the sentinal border.
         for Y in 1 .. Board'Last (1) - 1 loop
            for X in 1 .. Board'Last (2) - 1 loop
               Total := @ + Times (Board (Y, X)) *
                  Component_Time (1 + Y - 1 + 1000 * (X - 1));
            end loop;
         end loop;
      end return;
   end Time;

   function Deduce_Traces (Board : in out Grid) return Boolean is
      Allowed  : Component_Mask;
      Changed  : Boolean := False;
   begin
      --  Loop the inner cells, skipping the sentinal border.
      for Y in 1 .. Board'Last (1) - 1 loop
         for X in 1 .. Board'Last (2) - 1 loop
            if Board (Y, X) = Unknown then
               Allowed := Allowed_Below (Board (Y - 1, X))  -- Above
                      and Allowed_Above (Board (Y + 1, X))  -- Below
                      and Allowed_Right (Board (Y, X - 1))  -- Left
                      and Allowed_Left  (Board (Y, X + 1)); -- Right

               --  If only one possible Component remains in the Allowed mask,
               --  place it here.
               declare
                  Selected : Component;
                  Count    : Natural := 0;
               begin
                  for Comp in Allowed'Range loop
                     if Allowed (Comp) then
                        Selected := Comp;
                        Count := @ + 1;
                        exit when Count > 1;
                     end if;
                  end loop;

                  if Count = 1 then
                     Board (Y, X) := Selected;
                     Changed := True;
                  end if;
               end;
            end if;
         end loop;
      end loop;

      return Changed;
   end Deduce_Traces;

   function Fill_Ambiguous_Traces (Board : in out Grid;
                                   Y, X  : Grid_Index) return Boolean is
      Allowed      : Component_Mask;
      Left_Filled  : constant Boolean := Board (Y, X - 1) /= Unknown;
      Right_Filled : constant Boolean := Board (Y, X + 1) /= Unknown;
      Above_Filled : constant Boolean := Board (Y - 1, X) /= Unknown;
      Below_Filled : constant Boolean := Board (Y + 1, X) /= Unknown;
   begin
      --  Try each possible allowed component, recursively filling connected Unknown cells.
      Allowed := Allowed_Below (Board (Y - 1, X))  -- Above
             and Allowed_Above (Board (Y + 1, X))  -- Below
             and Allowed_Right (Board (Y, X - 1))  -- Left
             and Allowed_Left  (Board (Y, X + 1)); -- Right

      for C in Allowed'Range when Allowed (C) loop
         --  Try Component C in this location
         --  Put_Line ("Trying " & C'Image & " at " & Y'Image & "," & X'Image);
         Board (Y, X) := C;
         if (Left_Filled  or else Fill_Ambiguous_Traces (Board, Y, X - 1)) and then
            (Right_Filled or else Fill_Ambiguous_Traces (Board, Y, X + 1)) and then
            (Above_Filled or else Fill_Ambiguous_Traces (Board, Y - 1, X)) and then
            (Below_Filled or else Fill_Ambiguous_Traces (Board, Y + 1, X))
         then
            return True;
         end if;
      end loop;

      --  All options exhausted, reset this component to Unknown and backtrack
      Board (Y, X) := Unknown;

      return False;
   end Fill_Ambiguous_Traces;

   function Fill_Ambiguous_Traces (Board : in out Grid) return Boolean is
   begin
      --  Loop all inner cells (top to bottom, left to right), excluding the sentinal border.
      for Y in 1 .. Board'Last (1) - 1 loop
         for X in 1 .. Board'Last (2) - 1 loop
            if Board (Y, X) = Unknown then
               --  An to fill this region (there will be several connected Unknowns).
               if not Fill_Ambiguous_Traces (Board, Y, X) then
                  Put_Line ("Failed to fill region @" & Y'Image & "," & X'Image);
                  return False;
               end if;
            end if;
         end loop;
      end loop;

      return True;
   end Fill_Ambiguous_Traces;

   procedure Put (Board : Grid) is
   begin
      --  Loop the inner cells, skipping the sentinal border.
      for Y in 1 .. Board'Last (1) - 1 loop
         for X in 1 .. Board'Last (2) - 1 loop
            Put (To_Character (Board (Y, X)));
         end loop;
         New_Line;
      end loop;
   end Put;

begin
   declare
      Board : Grid := Read_File ("example3");
   begin
      while Deduce_Traces (Board) loop
         null;
      end loop;
      Put (Board);
      Put_Line ("Part 1 time: " & Time (Board)'Image);

      if Fill_Ambiguous_Traces (Board) then
         Put (Board);
         Put_Line ("Part 2 time: " & Time (Board)'Image);
      end if;
   end;
end Part2;
