with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   type Tile is (Wall, Floor, Robot, Crystal);

   subtype Map_Size is Natural range 0 .. 100;
   subtype Map_Index is Map_Size range 1 .. 100;
   type Map_Array is array (Map_Index, Map_Index) of Tile;
   type Map_Region is
      record
         Width  : Map_Size  := 0;
         Height : Map_Size  := 0;
         Data   : Map_Array := [others => [others => Wall]];
      end record;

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

   Input_File : File_Type;
   Map        : Map_Region;

begin
   Open (Input_File, Name => "input", Mode => In_File);
   loop
      Map := Load_Map_Region (Input_File);
      exit when Is_Empty (Map);
      Put_Line ("Loaded map: " & Map.Width'Image & "x" & Map.Height'Image);
   end loop;
   Close (Input_File);
end Part1;
