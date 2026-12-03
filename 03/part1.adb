with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   --  XXX: should determine from input
   Map_Size : constant := 141;

   subtype Map_Index is Positive range 1 .. Map_Size;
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
begin
   for Offset in Map_Index range 1 .. Map_Size - 1 loop
      for Row in 1 .. Map_Size - Offset loop
         for Col in 1 .. Map_Size - Offset loop
            if Puzzle (Row) (Col) = '#'          and then
               Puzzle (Row) (Col + Offset) = '#' and then
               Puzzle (Row + Offset) (Col) = '#' and then
               Puzzle (Row + Offset) (Col + Offset) = '#'
            then
               Square_Count := @ + 1;
            end if;
         end loop;
      end loop;
   end loop;

   Put_Line ("Squares found:" & Square_Count'Image);
end Part1;
