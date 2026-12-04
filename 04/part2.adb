with Ada.Directories;
with Ada.Text_IO; use Ada.Text_IO;

procedure Part2 is
   Wildcard : constant Character := '?';

   subtype Barcode_Character is Character with
      Static_Predicate => Barcode_Character in 'r' | 'o' | 'y' | 'g' | 'b' | 'v';

   subtype Barcode_String is String with
      Dynamic_Predicate =>
         (for all Char of Barcode_String => Char in Barcode_Character | Wildcard);

   --  Approach - given example barcode: o??v???y
   --
   --  Test candidate instruction strings formed from barcode slices of increasing
   --  length : 1 .. N - 1.
   --
   --  e.g. length 1:
   --    o??v???y = o
   --    ooo*     <- match failure for length 1
   --
   --  length 2:
   --    o??v???y = o?
   --    o?o?     <- matches if ? = v
   --    ovovovo* <- match failure
   --
   --  length 3:
   --    o??v???y = o??
   --    o??*     <- match failure
   --
   --  length 4:
   --    o??v???y = o??v
   --    o??vo??*     <- match failure
   --
   --  length 5:
   --    o??v???y = o??v?
   --    o??v?o??     <- matches !
   --
   --  When valid barcode character (not ?) is compared against a ? in the
   --  instruction string, the match is accepted, but the ? instruction is
   --  "fixed" to match only that barcode character.
   function Matches (Barcode       : Barcode_String;
                     Prefix_Length : Positive) return Boolean
   is
      --  A mutable slice of the Barcode is our starting pattern
      Pattern       : Barcode_String := Barcode (Barcode'First .. Barcode'First + Prefix_Length - 1);
      Pattern_Index : Positive := Pattern'First;
   begin
      for I in Barcode'Range loop
         if Barcode (I) /= Pattern (Pattern_Index) then
            if Pattern (Pattern_Index) = Wildcard then
               --  Fix the pattern to only match Barcode (I) at Pattern_Index in future.
               --  NOTE: Barcode (I) may be '?'
               Pattern (Pattern_Index) := Barcode (I);
            elsif Barcode (I) = Wildcard then
               null;
            else
               return False; -- Mismatch
            end if;
         end if;

         Pattern_Index := (if Pattern_Index = Pattern'Last
                           then Pattern'First else Pattern_Index + 1);
      end loop;

      return True;
   end Matches;

   File_Size : constant Natural := Natural (Ada.Directories.Size ("input"));
   Barcode   : Barcode_String (1 .. File_Size);
begin

   declare
      Input_File : File_Type;
      Pos        : Positive := 1;
      C          : Character;
   begin
      Open (Input_File, Mode => In_File, Name => "input");

      while not End_Of_File (Input_File) loop
         Get (Input_File, C);
         if C /= ASCII.LF then
            Barcode (Pos) := C;
            Pos := @ + 1;
         end if;
      end loop;

      Close (Input_File);

      for Length in 1 .. Pos - 1 loop
         if Matches (Barcode (1 .. Pos - 1), Length) then
            Put_Line ("Total length:" & Length'Image);
            exit;
         end if;
      end loop;
   end;

end Part2;
