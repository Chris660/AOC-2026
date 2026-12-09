with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Elementary_Functions;

procedure Part2 is
   Part_2_Offset : constant := 100_000_000_000_000;

   type Integer_64 is range 0 .. 2 ** 64 - 1;

   --  How many steps to produce a sequence of Password_Length?
   --  Using sum of integers?:
   --    S = N(F + L)/2
   --  Where:
   --    S is the sequence sum (our number of charactes added)
   --    N is the number of integers (step count)
   --    F and L are the values of the first and last integers
   --    in the sequence: 1 and N for us
   --
   --  So, for a given Target position T, with a starting Seed length L:
   --    T <= 0.5N + 0.5N^2 + L
   --
   --  Is it possible to *directly* calculate the index into the original
   --  seed array given the final index?
   --
   --  For now:
   --    1. Calculate the number of Steps required to cover the password
   --       Start .. Length.
   --    2. For each character, work backwards determining the source
   --       index of the character at the previous step.
   --    3. Stop when the source index is within the starting seed (step 0?)
   --       and read out the character.
   function Steps_Required (Target, Start : Integer_64) return Integer_64 is
      use Ada.Numerics.Elementary_Functions;
   begin
      --  To solve: f(Step) = 0.5 * Step^2 + 0.5 * Step + Start - Target
      declare
         A, B  : constant Float := 0.5;
         C     : constant Float := Float (Start) - Float (Target);
         Steps : constant Float := (-B + Sqrt (B * B - 4.0 * A * C)) / (2.0 * A);
      begin
         return Integer_64 (Float'Ceiling (Steps));
      end;
   end Steps_Required;

   function Prev_Index (Index    : Integer_64;
                        Seed_Len : Integer_64) return Integer_64 is
      Step     : constant Integer_64 := Steps_Required (Index, Seed_Len);
      Step_Len : constant Integer_64 := (Step * (1 + Step) / 2) + Seed_Len;
   begin
      return Step + (Step_Len - Index);
   end Prev_Index;

   function Seed_Index (Start_Index : Integer_64;
                        Seed_Len    : Integer_64) return Integer_64 is
      Index : Integer_64 := Start_Index;
   begin
      while Index > Seed_Len loop
         Index := Prev_Index (Index, Seed_Len);
      end loop;
      return Index;
   end Seed_Index;

   procedure Process_File (Name         : String;
                           Start_Offset : Integer_64 := 0) is
      function Parse_String (Field : String; Line : String) return String is
         (Line (Field'Length + 3 .. Line'Last));

      function Parse_Pos (Field : String; Line : String) return Integer_64 is
         (Integer_64'Value (Line (Field'Length + 3 .. Line'Last)));

      Input_File : File_Type;
   begin
      Open (Input_File, Name => Name, Mode => In_File);
      declare
         Pass_Seed  : constant String     := Parse_String ("Seed", Get_Line (Input_File));
         Pass_Start : constant Integer_64 := Parse_Pos ("Password start",  Get_Line (Input_File)) + Start_Offset;
         Pass_Len   : constant Integer_64 := Parse_Pos ("Password length", Get_Line (Input_File));
         Seed_Len   : constant Integer_64 := Pass_Seed'Length;
      begin
         declare
            Password : String (1 .. Positive (Pass_Len));
            Index    : Positive;
         begin
            for I in Password'Range loop
               Index := Positive (Seed_Index (Pass_Start + Integer_64 (I) - 1, Seed_Len));
               Password (I) := Pass_Seed (Pass_Seed'First + Index - 1);
            end loop;
            Put_Line (Name & " password: " & Password);
         end;
      end;

      Close (Input_File);
   end Process_File;

begin
   --  Part 1
   Process_File ("example");
   Process_File ("input");

   --  Part 2
   Process_File ("input", Part_2_Offset);
end Part2;
