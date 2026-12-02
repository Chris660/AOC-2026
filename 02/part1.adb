with Ada.Text_IO;
use Ada.Text_IO;

procedure Part1 is
    type Waypoint_Index is mod 6;

    subtype Waypoint is Character
        with Static_Predicate => Waypoint in
            'r' | 'o' | 'y' | 'g' | 'b' | 'v';

    Waypoints : constant array (Waypoint_Index) of Waypoint := "roygbv";

    subtype Program_String is String
        with Dynamic_Predicate =>
            (for all Char of Program_String => Char in Waypoint);

    function Steps_To (Target : Waypoint; Position : Waypoint_Index) return Natural is
        Steps : Natural := 1;
    begin
        loop
            if Waypoints (Position + Waypoint_Index'Mod (Steps)) = Target then
                return Steps;
            end if;
            Steps := @ + 1;
        end loop;
    end Steps_To;

    Input_File : File_Type;
    
begin
    Open (Input_File, Mode => In_File, Name => "input");
    declare
        Program  : Program_String := Get_Line (Input_File);
        Position : Waypoint_Index := 0;
        Distance : Natural        := 0;
        Steps    : Natural;
    begin
        for Next_Waypoint of Program loop
            Steps := Steps_To (Next_Waypoint, Position);
            Position := @ + Waypoint_Index'Mod (Steps);
            Distance := @ + Steps;
        end loop;

        Put ("Total distance:");
        Put_Line (Distance'Image);
    end;
    Close (Input_File);
end Part1;
