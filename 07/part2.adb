with Ada.Containers.Indefinite_Hashed_Maps;
use Ada.Containers;
with Ada.Integer_Text_IO; use Ada.Integer_Text_IO;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Ada.Strings.Hash;
with Ada.Text_IO; use Ada.Text_IO;

procedure Part2 is
   type Location is
      record
         X : Integer;
         Y : Integer;
      end record;

   type Location_Offset is new Location;

   function "+" (A : Location_Offset; B : Location) return Location is
      (A.X + B.X, A.Y + B.Y);

   function Between (A, B : Location) return Location is
      ((A.X + B.X) / 2, (A.Y + B.Y) / 2);

   type Symbol_Kind is (Unknown, Absolute, Relative, Between);
   type Symbol_Holder;
   type Symbol_Reference is not null access Symbol_Holder;
   type Symbol_Entry (Kind : Symbol_Kind := Unknown) is
      record
         case Kind is
            when Unknown =>
               null;

            when Absolute =>
               Pos : Location;

            when Relative =>
               Offset : Location_Offset;
               From   : Symbol_Reference;

            when Between =>
               Left  : Symbol_Reference;
               Right : Symbol_Reference;
         end case;
      end record;

      type Symbol_Holder is
         --  XXX: wrapper struct to permit changing the Symbol_Entry discriminant
         --  by access: https://stackoverflow.com/a/35192917
         record
            Data : Symbol_Entry;
         end record;

      package Symbol_Maps is new Ada.Containers.Indefinite_Hashed_Maps
         (Key_Type        => String,
          Element_Type    => Symbol_Reference,
          Hash            => Ada.Strings.Hash,
          Equivalent_Keys => "=");

      subtype Symbol_Table is Symbol_Maps.Map;

      function Symbol (Table : in out Symbol_Table;
                       Name : String) return Symbol_Reference is
         use Symbol_Maps;
         Position : Cursor := Table.Find (Name);
         Inserted : Boolean;
      begin
         if Position = No_Element then
            Table.Insert (Name, new Symbol_Holder, Position, Inserted);
         end if;
         return Element (Position);
      end Symbol;

      Evaluation_Error : exception;

      function Evaluate (Handle : Symbol_Reference) return Location is
         Symbol : Symbol_Entry renames Handle.Data;
      begin
         case Symbol.Kind is
            when Unknown =>
               raise Evaluation_Error;

            when Absolute =>
               return Symbol.Pos;

            when Relative =>
               return Symbol.Offset + Evaluate (Symbol.From);

            when Between =>
               return Between (Evaluate (Symbol.Left),
                               Evaluate (Symbol.Right));
         end case;
      end Evaluate;

      function Evaluate (Table  : Symbol_Table;
                         Name   : String) return Location is
      begin
         return Evaluate (Table.Element (Name));
      end Evaluate;

      procedure Parse_Integer_Pair (Input : String;
                                    X, Y  : out Integer) is
         Comma : constant Natural := Index (Input, ",", Input'First);
         Last  : Positive;
      begin
         Get (Input, X, Last);
         Get (Input (Comma + 1 .. Input'Last), Y, Last);
      end Parse_Integer_Pair;

      procedure Parse_Absolute (Table : in out Symbol_Table;
                                Name  : String;
                                Input : String) is
         --  "at 10606,13707"
         Loc : Location;
      begin
         Parse_Integer_Pair (Input (Input'First + 3 .. Input'Last), Loc.X, Loc.Y);
         Symbol (Table, Name).Data := (Absolute, Pos => Loc);
      end Parse_Absolute;

      procedure Parse_Relative (Table : in out Symbol_Table;
                                Name  : String;
                                Input : String) is
         --  "+17,-161 from A"
         Sep  : constant Positive := Index (Input, " from ", Input'First);
         From : constant String := Input (Sep + 6 .. Input'Last);
         Off : Location_Offset;
      begin
         Parse_Integer_Pair (Input (Input'First .. Sep - 1), Off.X, Off.Y);
         Symbol (Table, Name).Data := (Relative, Offset => Off,
                                       From => Symbol (Table, From));
      end Parse_Relative;

      procedure Parse_Between  (Table : in out Symbol_Table;
                                Name  : String;
                                Input : String) is
         --  "between A and B"
         Sep : constant Natural := Index (Input, " and ", Input'First);
         A   : constant Symbol_Reference := Symbol (Table, Input (Input'First + 8 .. Sep - 1));
         B   : constant Symbol_Reference := Symbol (Table, Input (Sep + 5 .. Input'Last));
      begin
         Symbol (Table, Name).Data := (Between, Left => A, Right => B);
      end Parse_Between;

      procedure Parse_Instruction (Table : in out Symbol_Table; Line : String) is
      begin
         declare
            --  All instructions start: "NAME is " - locate the "is"
            Sep  : constant Natural := Index (Line, " is ", Line'First);
            Name : String renames Line (Line'First .. Sep - 1);
            Rest : String renames Line (Sep + 4    .. Line'Last);
         begin
            --  The next character in Rest determines the type of operation.
            case Rest (Rest'First) is
               when 'a'       => Parse_Absolute (Table, Name, Rest);
               when '+' | '-' => Parse_Relative (Table, Name, Rest);
               when 'b'       => Parse_Between  (Table, Name, Rest);
               when others => raise Program_Error;
            end case;
         end;
      end Parse_Instruction;
begin
   declare
      Table       : Symbol_Table;
      Input_File  : File_Type;
   begin
      Open (Input_File, Name => "input", Mode => In_File);
      while not End_Of_File (Input_File) loop
         Parse_Instruction (Table, Get_Line (Input_File));
      end loop;
      Close (Input_File);

      --  Part 2:
      --
      --  The key "X" exists:
      --    X is between RWGT and DTMV
      --  However "RWGT" is undefined.
      --
      --  Try plotting all known points, and look for an X in the output?

      for C in Table.Iterate loop
         declare
            use Symbol_Maps;
            Name : constant String := Key (C);
            Pos  : Location;
         begin
            Pos := Evaluate (Table, Name);
            Put_Line (Pos.X'Image & ", " & Pos.Y'Image);
         exception
            when Evaluation_Error =>
               null;
         end;
      end loop;

      --  Nope - nothing there.  I think this requires a maths-y / analytic solution?
   end;

end Part2;
