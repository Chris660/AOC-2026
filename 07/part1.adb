with Ada.Containers.Indefinite_Hashed_Maps;
use Ada.Containers;
with Ada.Strings.Hash;
with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   Max_Symbols : constant := 1024;

   type Location is
      record
         X : Integer;
         Y : Integer;
      end record;

   type Location_Offset is new Location;

   function "-" (A, B : Location) return Location_Offset is
      (A.X - B.X, A.Y - B.Y);

   function "+" (A : Location; B : Location_Offset) return Location is
      (A.X + B.X, A.Y + B.Y);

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
         --  XXX: can't change the discriminant of an allocated acces type!
         --  https://stackoverflow.com/a/35192917
         record
            Symbol : Symbol_Entry;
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
         Symbol : Symbol_Entry renames Handle.Symbol;
      begin
         case Symbol.Kind is
            when Unknown =>
               raise Program_Error;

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

begin
   declare
      Entry_Point : constant String := "SHOVEL";
      Table       : Symbol_Table;

   begin
      --   1: A is at 10606,13707
      --   2: B is +17,-161 from A
      --   3: C is -91,+60 from D
      --   4: E is at 10379,13888
      --   5: G is +0,-0 from H
      --   6: SHOVEL is between F and C
      --   7: F is at 9960,13817
      --   8: D is between E and B
      Symbol (Table, "A").Symbol := (Absolute, Pos    => (10606, 13707));
      Symbol (Table, "B").Symbol := (Relative, Offset => (17, -161), From => Symbol (Table, "A"));
      Symbol (Table, "C").Symbol := (Relative, Offset => (-91, 60), From => Symbol (Table, "D"));
      Symbol (Table, "E").Symbol := (Absolute, Pos    => (10379, 13888));
      Symbol (Table, "G").Symbol := (Relative, Offset => (0, 0), From => Symbol (Table, "H"));
      Symbol (Table, "SHOVEL").Symbol := (Between,
                                       Left  => Symbol (Table, "F"),
                                       Right => Symbol (Table, "C"));
      Symbol (Table, "F").Symbol := (Absolute, Pos    => (9960, 13817));
      Symbol (Table, "D").Symbol := (Between,
                                  Left  => Symbol (Table, "E"),
                                  Right => Symbol (Table, "B"));

      Put_Line (Evaluate (Table, "SHOVEL")'Image);
   end;

end Part1;
