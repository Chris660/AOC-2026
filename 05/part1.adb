with Ada.Text_IO;       use Ada.Text_IO;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;

procedure Part1 is
   Parse_Error : exception;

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
               From : Natural;
               To   : Natural;

            when others =>
               null;
         end case;
      end record;

   Button_Count : constant := 9;

   type Button_Array is array (Positive range <>) of Button_Record;

   function Parse_Button (Label : String) return Button_Record is
   begin
      case Label (Label'First) is
         when '0' .. '9' =>
            --  Could be start of Append or Translate
            --  If the Label contains "->", it's a translate
            declare
               Arrow_Pos : constant Natural := Index (Label, "->", Label'First);
            begin
               if Arrow_Pos > 0 then
                  return (Translate, From => Natural'Value (Label (Label'First .. Arrow_Pos - 1)),
                                     To   => Natural'Value (Label (Arrow_Pos + 2 .. Label'Last)));
               else
                  return (Append, Natural'Value (Label));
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
      Buttons      : Button_Array (1 .. Button_Count);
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

   Input_File : File_Type;

begin
   Open (Input_File, Mode => In_File, Name => "input");
   declare
      Buttons : constant Button_Array := Parse_Buttons (Get_Line (Input_File));
   begin
      Put_Line (Buttons'Image);
   end;
end Part1;
