with Ada.Text_IO;       use Ada.Text_IO;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;

procedure Part2 is
   Parse_Error : exception;

   subtype Digit is Character range '0' .. '9';
   type Button_Operation is (Append, Multiply, Divide, Translate, Octal, Backspace);
   type Button_Record (Op : Button_Operation := Backspace) is
      record
         case Op is
            when Append =>
               Value : Natural;

            when Multiply =>
               Factor : Natural;

            when Divide =>
               Divisor : Natural;

            when Translate =>
               From : Digit;
               To   : Digit;

            when others =>
               null;
         end case;
      end record;

   subtype Button_Index is Positive range 1 .. 9;
   type Button_Array is array (Button_Index) of Button_Record;


   function Parse_Button (Label : String) return Button_Record is
   begin
      case Label (Label'First) is
         when '0' .. '9' =>
            --  Could be start of Append or Translate
            --  If the Label contains "->", it's a translate
            declare
               Arrow_Pos : constant Natural := Index (Label, "->", Label'First);
            begin
               --  A position of 0 means substring not found, assume Append
               if Arrow_Pos = 0 then
                  return (Append, Natural'Value (Label));
               else
                  return (Translate, From => Label (Label'First),
                                     To   => Label (Arrow_Pos + 2));
               end if;
            end;

         when '*' =>
            return (Multiply, Natural'Value (Label (Label'First + 1 .. Label'Last)));

         when '/' =>
            return (Divide, Natural'Value (Label (Label'First + 1 .. Label'Last)));

         when 'o' =>
            if Label = "oct" then
               return (Op => Octal);
            end if;

         when 'b' =>
            if Label = "bksp" then
               return (Op => Backspace);
            end if;

         when others =>
            null;
      end case;

      --  If Label was valid, should have returned by now.
      raise Parse_Error with Label;
   end Parse_Button;


   function Parse_Buttons (Input : String) return Button_Array is
      Buttons      : Button_Array;
      Button_Count : Natural := 0;
      Button_Start : Positive := Input'First;
      Button_End   : Positive;
   begin
      while Button_Start < Input'Last loop
         while Input (Button_Start) /= '[' loop
            Button_Start := @ + 1;
         end loop;

         Button_End   := Button_Start;

         while Input (Button_End) /= ']' loop
            Button_End := @ + 1;
         end loop;

         Buttons (Button_Count + 1) :=
            Parse_Button (Input (Button_Start + 1 .. Button_End - 1));

         Button_Start := Button_End + 1;
         Button_Count := @ + 1;
      end loop;

      return Buttons (1 .. Button_Count);
   end Parse_Buttons;


   subtype Display_Value is Natural range 0 .. 9999; -- part 2 display limit
   type Display_Result_Set is array (Display_Value) of Boolean with Pack;


   function Press_Button (Value  : Display_Value;
                          Button : Button_Record) return Display_Value
   is
      New_Value : Natural := Value;
   begin
      case Button.Op is
         when Append =>
            New_Value := @ * 10 + Button.Value;

         when Multiply =>
            New_Value := @ * Button.Factor;

         when Divide =>
            New_Value := @ / Button.Divisor;

         when Translate =>
            declare
               Display_String : String := New_Value'Image;
            begin
               for C of Display_String loop
                  if C = Button.From then
                     C := Button.To;
                  end if;
               end loop;
               New_Value := Natural'Value (Display_String);
            end;

         when Octal =>
            declare
               Factor      : Natural := 1;
               Remaining   : Natural := New_Value;
               Octal_Digit : Natural;
               Octal_Value : Natural := 0;
            begin
               while Remaining > 0 loop
                  Octal_Digit := Remaining mod 8;
                  Remaining   := Remaining / 8;
                  Octal_Value := @ + Octal_Digit * Factor;
                  Factor := @ * 10;
               end loop;
               New_Value := Octal_Value;
            end;

         when Backspace =>
            New_Value := @ / 10;
      end case;

      --  Part 2: results over 4 digits (max 9999) are ignored.
      return (if New_Value <= 9999 then New_Value else Value);
   end Press_Button;


   function Parse_Input_File (Name : String) return Button_Array is
      Input_File : File_Type;
   begin
      Open (Input_File, Mode => In_File, Name => Name);
      declare
         Buttons : constant Button_Array := Parse_Buttons (Get_Line (Input_File));
      begin
         Close (Input_File);
         return Buttons;
      end;
   end Parse_Input_File;


   procedure Explore_All_Combinations (Value        : Display_Value;
                                       Result_Seen  : in out Display_Result_Set;
                                       Buttons      : Button_Array;
                                       Presses_Left : Natural) is
      New_Value : Display_Value;
   begin
      if not Result_Seen (Value) then
         Result_Seen (Value) := True;

         --  Recursively process remaning presses.
         if Presses_Left > 0 then
            for Button of Buttons loop
               New_Value := Press_Button (Value, Button);
               Explore_All_Combinations (New_Value,
                                         Result_Seen,
                                         Buttons,
                                         Presses_Left - 1);
            end loop;
         end if;
      end if;
   end Explore_All_Combinations;


   function Sum_Results (Result_Set : Display_Result_Set) return Natural is
      ([for X in Display_Value => (if Result_Set (X) then X else 0)]'Reduce ("+", 0));

begin
   declare
      Seen    : Display_Result_Set := [others => False];
      Buttons : constant Button_Array := Parse_Input_File ("input");
   begin
      Explore_All_Combinations (0, Seen, Buttons, 9999999);
      Put_Line ("Total:" & Sum_Results (Seen)'Image);
   end;
end Part2;
