with Ada.Text_IO; use Ada.Text_IO;

procedure Part2 is
   Part_2_Offset : constant := 100000000000000;

   -- OK, we only need access to the last Step characters.
   function Password (Seed            : String;
                      Password_Start  : Positive;
                      Password_Length : Positive) return String is
      Password_End : constant Positive := Password_Start + Password_Length;
   begin
      return "";
   end Password;

begin
   declare
      procedure Process_File (Name : String) is
         function Parse_String (Field : String; Line : String) return String is
            (Line (Field'Length + 3 .. Line'Last));

         function Parse_Pos (Field : String; Line : String) return Positive is
            (Positive'Value (Line (Field'Length + 3 .. Line'Last)));
         
         Input_File : File_Type;
      begin
         Open (Input_File, Name => Name, Mode => In_File);
         declare
            Seed   : constant String   := Parse_String ("Seed", Get_Line (Input_File));
            Start  : constant Positive := Parse_Pos ("Password start",  Get_Line (Input_File));
            Length : constant Positive := Parse_Pos ("Password length", Get_Line (Input_File));
         begin
            Put (Name & ": ");
            Put_Line (Password (Seed, Start, Length));
         end;
         Close (Input_File);
      end Process_File;

   begin
      Process_File ("example");
      -- Process_File ("input");
   end;
end Part2;
