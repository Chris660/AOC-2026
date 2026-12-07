with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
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

   type Symbol_Reference is new Positive;

   type Symbol_Kind is (Unknown, Absolute, Relative, Between);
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

      type Symbol_Table is array (Symbol_Reference range <>) of Symbol_Entry;

      --   1: A is at 10606,13707
      --   2: B is +17,-161 from A
      --   3: C is -91,+60 from D
      --   4: E is at 10379,13888
      --   5: G is +0,-0 from H
      --   6: SHOVEL is between F and C
      --   7: F is at 9960,13817
      --   8: D is between E and B
      Sample_Instructions : constant Symbol_Table := [
         (Absolute, Pos    => (10606, 13707)),
         (Relative, Offset => (17, -161), From => 1),
         (Relative, Offset => (-91, 60), From => 8),
         (Absolute, Pos    => (10379, 13888)),
         (Relative, Offset => (0, 0), From => 9),
         (Between,  Left   => 7, Right => 3),
         (Absolute, Pos    => (9960, 13817)),
         (Between,  Left   => 4, Right => 2),
         (Kind => Unknown) -- H
      ];
      Sample_Start : constant Symbol_Reference := 6; -- SHOVEL

      function Resolve (Symbols : Symbol_Table; Symbol : Symbol_Reference) return Location is
         This : Symbol_Entry renames Symbols (Symbol);
      begin
         case This.Kind is
            when Unknown =>
               raise Program_Error;

            when Absolute =>
               return This.Pos;

            when Relative =>
               return This.Offset + Resolve (Symbols, This.From);

            when Between =>
               return Between (Resolve (Symbols, This.Left),
                               Resolve (Symbols, This.Right));
         end case;
      end Resolve;

begin
   Put_Line (Resolve (Sample_Instructions, Sample_Start)'Image);
end Part1;
