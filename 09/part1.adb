with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   type Component is (Unknown, Obstruction, Vertical, Horizonal,
                      Below_Right, Below_Left, Above_Right, Above_Left);
   type Component_Cost is new Natural;

   Invalid_Input : exception;

   function To_Component (C : Character) return Component is 
      (case C is
         when '#' => Obstruction,
         when '.' => Unknown,
         when '|' => Vertical,
         when '-' => Horizonal,
         when 'F' => Below_Right,
         when '7' => Below_Left,
         when 'L' => Above_Right,
         when 'J' => Above_Left,
         when others =>
            raise Invalid_Input);

   Cost : constant array (Component) of Component_Cost := [
      Unknown     => 0,
      Obstruction => 0,
      Vertical    => 2,
      Horizonal   => 3,
      Below_Right => 5,
      Below_Left  => 7,
      Above_Right => 11,
      Above_Left  => 13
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
   begin
      Open (Input_File, Name => Name, Mode => In_File);
      Get_Dimensions (Input_File, Dim_X, Dim_Y);

      return PCB : Grid (0 .. Dim_Y - 1, 0 .. Dim_X - 1) := [others => [others => Unknown]] do
         Close (Input_File);
      end return;
   end;

begin
   Put_Line (Read_File ("example2")'Image);
end Part1;
