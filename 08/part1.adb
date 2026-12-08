with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   function Expand (Input : String; Start, Length : Positive) return String is
      function Reversed (Input : String) return String is
      begin
         return Result : String (Input'First .. Input'Last) do
            for I in Input'Range loop
               Result (I) := Input (Input'First + Input'Last - I);
            end loop;
         end return;
      end Reversed;

      function Expand (Input : String; Min_Length : Positive; Step : Positive) return String is
      begin
         if Input'Length >= Min_Length then
            return Input;
         end if;

         declare
            Start : constant Positive := Input'First + Step - 1;
            Extra : constant String   := Reversed (Input (Start .. Start + Step - 1));
         begin
            return Expand (Input & Extra, Min_Length, Step + 1);
         end;
      end Expand;
   begin
      return Expand (Input, Start + Length - 1, 1);
   end Expand;

   function Password (Input : String; Start, Length : Positive) return String is
      Expansion : constant String := Expand (Input, Start, Length);
      Pos       : constant Positive := Input'First + Start - 1;
   begin
      return Expansion (Pos .. Pos + Length - 1);
   end Password;

   function Parse_String (Field : String; Line : String) return String is
      (Line (Field'Length + 3 .. Line'Last));

   function Parse_Pos (Field : String; Line : String) return Positive is
      (Positive'Value (Line (Field'Length + 3 .. Line'Last)));

begin
   declare
      procedure Process_File (Name : String) is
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
      Process_File ("input");
   end;
end Part1;
