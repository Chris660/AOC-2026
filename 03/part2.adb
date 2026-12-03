with Ada.Text_IO; use Ada.Text_IO;

procedure Part2 is
   --  XXX: should determine from input
   Map_Size : constant := 141;

   subtype Map_Index is Natural range 1 .. Map_Size;
   type Map is array (Map_Index) of String (Map_Index);

   function Read_Map return Map is
      Input_File : File_Type;
      Result     : Map;
   begin
      Open (Input_File, Mode => In_File, Name => "input");
      for Row in Map'Range loop
         Result (Row) (1 .. Map_Size) := Get_Line (Input_File);
      end loop;
      Close (Input_File);
      return Result;
   end Read_Map;

   Puzzle       : constant Map := Read_Map;
   Square_Count : Natural := 0;

   --  Corner coordinates
   X1, X2, Y1, Y2 : Map_Index;

begin
   for Offset in Map_Index range 1 .. Map_Size - 1 loop
      for Row in 1 .. Map_Size - Offset loop
         Y1 := Row;
         Y2 := Y1 + Offset;

         for Col in 1 .. Map_Size - Offset loop
            X1 := Col;
            X2 := X1 + Offset;

            --  There are Offset - 1 (side length - 2) possible "rotations"
            --  Start with a rotation of 0 points.
            for Rotation in Natural range 0 .. Offset - 1 loop
               if Puzzle (Y1) (X1 + Rotation) = '#' and then -- top left
                  Puzzle (Y1 + Rotation) (X2) = '#' and then -- top right
                  Puzzle (Y2 - Rotation) (X1) = '#' and then -- bottom left
                  Puzzle (Y2) (X2 - Rotation) = '#'          -- bottom right
               then
                  Square_Count := @ + 1;
               end if;
            end loop;
         end loop;
      end loop;
   end loop;

   Put_Line ("Squares found:" & Square_Count'Image);
end Part2;
