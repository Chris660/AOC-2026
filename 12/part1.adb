with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   Input : File_Type;
begin
   Open (Input, Name => "example1", Mode => In_File);
   Put_Line ("Day 12");
   Close (Input);
end Part1;
