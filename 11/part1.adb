with Ada.Characters.Handling;
with Ada.Text_IO; use Ada.Text_IO;

procedure Part1 is
   type Value_Type is range -2 ** 63 .. 2 **63 - 1;
   type Condition_Type is (None, Less_Than, Greater_Than);
   type Operation_Type is (Add, Subtract);
   type Expression_Type (Condition : Condition_Type := None) is
      record
         Operation : Operation_Type;
         Operand   : Value_Type;
         case Condition is
            when Less_Than | Greater_Than =>
               Comparand : Value_Type;

            when None =>
               null;
         end case;
      end record;

   package Value_IO is new Integer_IO (Num => Value_Type);

   type Computer_State is
      record
         Acc : Value_Type := 0;
      end record;

   procedure Evaluate (Computer   : in out Computer_State;
                       Expression :        Expression_Type) is
   begin
      case Expression.Condition is
         when Greater_Than =>
            if Computer.Acc <= Expression.Comparand then
               return;
            end if;

         when Less_Than =>
            if Computer.Acc >= Expression.Comparand then
               return;
            end if;

         when None =>
            null;
      end case;

      case Expression.Operation is
         when Add =>
            Computer.Acc := @ + Expression.Operand;

         when Subtract =>
            Computer.Acc := Expression.Operand - @;
      end case;
   end Evaluate;

   Parse_Error : exception;

   function Peek (Input : File_Type) return Character is
      C   : Character;
      EOL : Boolean;
   begin
      Look_Ahead (Input, C, EOL);
      return C;
   end Peek;

   procedure Skip_Whitespace (Input : in out File_Type) is
      use Ada.Characters.Handling;
      C : Character;
   begin
      while not End_Of_File (Input) loop
         exit when not Is_Space (Peek (Input));
         Get (Input, C);
      end loop;
   end Skip_Whitespace;

   procedure Accept_Literal (Input : in out File_Type; Seq : String) is
      C   : Character;
   begin
      for I in Seq'Range loop
         Get (Input, C);
         if Seq (I) /= C then
            raise Parse_Error with "Expected: " & Seq;
         end if;
      end loop;
   end Accept_Literal;

   procedure Accept_Operation (Input     : in out File_Type;
                               Operation : out Operation_Type;
                               Operand   : out Value_Type) is
      use Value_IO;
   begin
      Skip_Whitespace (Input);
      if Peek (Input) = 'a' then
         Accept_Literal (Input, "acc + ");
         Get (Input, Operand);
         Operation := Add;
      else
         Get (Input, Operand);
         Accept_Literal (Input, " - acc");
         Operation := Subtract;
      end if;
   end Accept_Operation;

   procedure Accept_Condition (Input     : in out File_Type;
                               Condition : out Condition_Type;
                               Comparand : out Value_Type) is
      use Value_IO;
   begin
      Skip_Whitespace (Input);
      if End_Of_Line (Input) or else End_Of_File (Input) then
         Condition := None;
         Comparand := 0;
      else
         Accept_Literal (Input, "if acc ");
         case Peek (Input) is
            when '<' =>
               Condition := Less_Than;
               Accept_Literal (Input, "< ");
               Get (Input, Comparand);

            when '>' =>
               Condition := Greater_Than;
               Accept_Literal (Input, "> ");
               Get (Input, Comparand);

            when others =>
               raise Parse_Error with "expected conditional";
         end case;
      end if;
   end Accept_Condition;

   function Parse_Expression (Input : in out File_Type) return Expression_Type is
      Condition : Condition_Type := None;
      Operation : Operation_Type;
      Operand   : Value_Type;
      Comparand : Value_Type;
   begin
      Skip_Whitespace  (Input);
      Accept_Literal   (Input, "acc = ");
      Accept_Operation (Input, Operation, Operand);
      Accept_Condition (Input, Condition, Comparand);

      return (case Condition is
         when None         => (None, Operation, Operand),
         when Less_Than    => (Less_Than, Operation, Operand, Comparand),
         when Greater_Than => (Greater_Than, Operation, Operand, Comparand));
   end Parse_Expression;

   Input    : File_Type;
   Computer : Computer_State := (Acc => 2026);
begin
   Open (Input, Name => "input", Mode => In_File);
   while not End_Of_File (Input) loop
      declare
         Exp : constant Expression_Type := Parse_Expression (Input);
      begin
         Evaluate (Computer, Exp);
         Put_Line (Computer.Acc'Image);
      end;
   end loop;
   Close (Input);
end Part1;
