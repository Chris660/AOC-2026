with Ada.Containers.Ordered_Sets;
with Ada.Text_IO;       use Ada.Text_IO;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;

procedure Part1 is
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


   type Microwave_Record is
      record
         Buttons       : Button_Array;
         Display_Value : Natural := 0;
      end record;

   procedure Reset (M : in out Microwave_Record) is
   begin
      M.Display_Value := 0;
   end Reset;

   procedure Press_Button (M : in out Microwave_Record; B : Button_Index) is
      Button : Button_Record renames M.Buttons (B);
   begin
      case Button.Op is
         when Append =>
            M.Display_Value := @ * 10 + Button.Value;

         when Multiply =>
            M.Display_Value := @ * Button.Factor;

         when Divide =>
            M.Display_Value := @ / Button.Divisor;

         when Translate =>
            declare
               Display_String : String := M.Display_Value'Image;
            begin
               for C of Display_String loop
                  if C = Button.From then
                     C := Button.To;
                  end if;
               end loop;
               M.Display_Value := Natural'Value (Display_String);
            end;

         when Octal =>
            declare
               Factor      : Natural := 1;
               Remaining   : Natural := M.Display_Value;
               Octal_Digit : Natural;
               Octal_Value : Natural := 0;
            begin
               while Remaining > 0 loop
                  Octal_Digit := Remaining mod 8;
                  Remaining   := Remaining / 8;
                  Octal_Value := @ + Octal_Digit * Factor;
                  Factor := @ * 10;
               end loop;
               M.Display_Value := Octal_Value;
            end;

         when Backspace =>
            M.Display_Value := @ / 10;
      end case;
   end Press_Button;

   Input_File : File_Type;

begin
   Open (Input_File, Mode => In_File, Name => "input");
   declare
      use Ada.Containers;
      package Naturals_Set is new Ordered_Sets (Element_Type => Natural);
      Seen : Naturals_Set.Set := Naturals_Set.Empty_Set;

      Total : Natural := 0;

      Oven : Microwave_Record := (
         Buttons => Parse_Buttons (Get_Line (Input_File)), others => <>);

      type Button_Sequence is array (Positive range <>) of Button_Index;

      procedure Add_All_Combinations (N : Natural; Presses : Button_Sequence) is
         Position   : Naturals_Set.Cursor;
         New_Result : Boolean;
      begin
         if N = 0 then
            Reset (Oven);

            for Button of Presses loop
               Press_Button (Oven, Button);
            end loop;

            Seen.Insert (Oven.Display_Value, Position, Inserted => New_Result);
            if New_Result then
               Total := @ + Oven.Display_Value;
            end if;
         else
            for Button in Button_Index loop
               Add_All_Combinations (N - 1, Presses & Button);
            end loop;
         end if;
      end Add_All_Combinations;

   begin
      Close (Input_File);

      Add_All_Combinations (1, []);
      Add_All_Combinations (2, []);
      Add_All_Combinations (3, []);

      Put_Line ("Total: " & Total'Image);
   end;
end Part1;
