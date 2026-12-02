with Ada.Text_IO;
use Ada.Text_IO;

-- Plan:
-- Array of Natural indexed by Waypoint_Index to hold counts of available program tokens.
-- At each step:
--   Check count for Waypoint at current position
--     if non-zero, add that char
--     else check at waypoint pos -1
procedure Part2 is

    type Waypoint_Index is mod 6;

    subtype Waypoint is Character
        with Static_Predicate => Waypoint in 'r' | 'o' | 'y' | 'g' | 'b' | 'v';

    subtype Program_String is String
        with Dynamic_Predicate => (for all Char of Program_String => Char in Waypoint);

    type Token_Count_Array is array (Waypoint_Index) of Natural;

    function Index_Of (W : Waypoint) return Waypoint_Index is
        (case W is
            when 'r' => 0,
            when 'o' => 1,
            when 'y' => 2,
            when 'g' => 3,
            when 'b' => 4,
            when 'v' => 5);


    function Steps_To (Target : Waypoint; From : Waypoint_Index) return Natural is
        Target_Index : Waypoint_Index := Index_Of (Target);
    begin
        if Target_Index = From then
            return 6;
        else
            return Natural (Target_Index - From);
        end if;
    end Steps_To;


    function Count_Tokens (Program : Program_String) return Token_Count_Array is
        Result : Token_Count_Array := [others => 0];
    begin
        for W of Program loop
            Result (Index_Of (W)) := @ + 1;
        end loop;
        return Result;
    end Count_Tokens;


    function Distance_Travelled (Program : Program_String) return Natural is
        Position : Waypoint_Index := 0;
        Distance : Natural        := 0;
        Steps    : Natural;
    begin
        for Next_Waypoint of Program loop
            Steps := Steps_To (Next_Waypoint, Position);
            Position := @ + Waypoint_Index'Mod (Steps);
            Distance := @ + Steps;
        end loop;

        return Distance;
    end Distance_Travelled;


    procedure Maximise_Distance (Program : in out Program_String) is
        Available_Tokens : Token_Count_Array := Count_Tokens (Program);
        Num_Available    : Natural;
        Program_Index    : Positive := Program'First;
        Token_Index      : Waypoint_Index;
        Waypoints        : constant array (Waypoint_Index) of Waypoint := "roygbv";
    begin
        -- The robot always starts at position 'r'
        Token_Index := Index_Of ('r');

        -- The maximum possible distance (6) would be a move to the same token.
        -- Then the token at Position - 1, Position - 2, ...
        for Offset in Waypoint_Index loop
            Num_Available := Available_Tokens (Token_Index);
            Program (Program_Index .. Program_Index + Num_Available - 1) := [others => Waypoints (Token_Index)];
            Program_Index := @ + Num_Available;
            Token_Index   := @ - 1;
        end loop;
    end Maximise_Distance;


    Input_File : File_Type;
    
begin
    Open (Input_File, Mode => In_File, Name => "input");
    declare
        Program : Program_String := Get_Line (Input_File);
    begin
        Put ("Original distance: ");
        Put_Line (Distance_Travelled (Program)'Image);

        Maximise_Distance (Program);

        Put ("Maximised distance:");
        Put_Line (Distance_Travelled (Program)'Image);
    end;
    Close (Input_File);
end Part2;
