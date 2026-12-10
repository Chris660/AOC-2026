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

   function Obstruction_Count (Board : Grid) return Natural is
      Count : Natural := 0;
   begin
      --  Loop the inner cells, skipping the sentinal border.
      for Y in 1 .. Board'Last (1) - 1 loop
         for X in 1 .. Board'Last (2) - 1 loop
            if Board (Y, X) = Obstruction then
               Count := @ + 1;
            end if;
         end loop;
      end loop;

      return Count;
   end Obstruction_Count;

   function Fill_Ambiguous_Traces (Board : in out Grid) return Boolean is
      --  Picking the top left corner as a starting point, head right ...
      --   - Follow the wire until we find an Unknown cell, keeping a count of
      --     cells visited.
      --   - Determine possible Components for the Unknown cell.
      --   - Try each in turn, recusively following the wire for each choice.
      --   - The recursion terminates once we visit Grid_Size cells, if this
      --     we've arrived back at our starting point - we have a solution.
      --
      --  NOTE: this won't work if the starting point is an Obstruction.
      --  Could also detect small closed loops more efficiently.
      type Direction is (Left, Right, Down, Up);

      Wire_Count : constant Natural := Natural (Board'Length (1) - 2)
                                     * Natural (Board'Length (2) - 2)
                                     - Obstruction_Count (Board);

      procedure Move (Board  : Grid;
                      Y, X   : in out Grid_Index;
                      Moving : in out Direction) is
      begin
         case Board (Y, X) is
            when Below_Right =>
               if Moving = Up then
                  Moving := Right;
               elsif Moving = Left then
                  Moving := Down;
               end if;

            when Below_Left =>
               if Moving = Up then
                  Moving := Left;
               elsif Moving = Right then
                  Moving := Down;
               end if;

            when Above_Right =>
               if Moving = Down then
                  Moving := Right;
               elsif Moving = Left then
                  Moving := Up;
               end if;

            when Above_Left =>
               if Moving = Down then
                  Moving := Left;
               elsif Moving = Right then
                  Moving := Up;
               end if;

            when Unknown | Obstruction =>
               raise Program_Error;

            when others =>
               null; -- no change in direction
         end case;

         case Moving is
            when Left  => X := @ - 1;
            when Right => X := @ + 1;
            when Up    => Y := @ - 1;
            when Down  => Y := @ + 1;
         end case;
      end Move;

      function Walk (Board     : in out Grid;
                     Y, X      : Grid_Index;
                     Moving    : Direction;
                     Remaining : Natural) return Boolean
      is
         Allowed    : Component_Mask;
         Next_Y     : Grid_Index := Y;
         Next_X     : Grid_Index := X;
         Next_Steps : Natural    := Remaining;
         Next_Move  : Direction  := Moving;
      begin
         --  Locate the next Unknown Symbol
         while Board (Next_Y, Next_X) /= Unknown loop
            if Next_Steps = 0 then
               Put_Line ("Out of steps at " & Next_Y'Image & ',' & Next_X'Image);
               return Next_X = 1 and then Next_Y = 1;
            end if;

            Move (Board, Next_Y, Next_X, Next_Move);
            Next_Steps := @ - 1;

            if Next_Y = 1 and then Next_X = 1 then
               -- Put_Line ("Back at start with " & Next_Steps'Image & " steps remaining");
               return Next_Steps = 0;
            end if;
         end loop;

         --  We now have an Unknown cell at Next_Y, Next_X
         --  Try each possible allowed component, recursively filling connected Unknown cells.
         Allowed := Allowed_Below (Board (Next_Y - 1, Next_X))  -- Above
                and Allowed_Above (Board (Next_Y + 1, Next_X))  -- Below
                and Allowed_Right (Board (Next_Y, Next_X - 1))  -- Left
                and Allowed_Left  (Board (Next_Y, Next_X + 1)); -- Right

         for C in Allowed'Range when Allowed (C) loop
            --  Try Component C in this location
            Board (Next_Y, Next_X) := C;

            if Walk (Board, Next_Y, Next_X, Moving => Next_Move, Remaining => Next_Steps) then
               return True;
            end if;
         end loop;

         --  All options exhausted, reset this component to Unknown and backtrack
         Board (Next_Y, Next_X) := Unknown;

         return False;
      end Walk;

   begin
      if Board (1, 1) = Below_Right then
         return Walk (Board, Y => 1, X => 1, Moving => Right, Remaining => Wire_Count);
      else
         raise Invalid_Input;
      end if;
   end Fill_Ambiguous_Traces;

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
