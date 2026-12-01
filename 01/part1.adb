with Ada.Integer_Text_IO;
with Ada.Text_IO;

procedure Part1 is
    use Ada.Text_IO;
    use Ada.Integer_Text_IO;

    subtype Container_ID is Natural range 0 .. 999;

    Counts  : array (Container_ID) of Natural := [others => 0];
    Top_IDs : array (1 .. 3)    of Container_ID := [0, 0, 0];

    Input_File : File_Type;
    Input_ID   : Natural;

begin
    -- Each input line contains a single ID.
    -- Increment the associated count in Counts.
    Open (Input_File, Mode => In_File, Name => "input");
    while not End_Of_File (Input_File) loop
        Get (Input_File, Input_ID);
        Counts (Input_ID) := @ + 1;
    end loop;
    Close (Input_File);

    -- Determine the top 3 counts.  Top_IDs (1) is the most frequently
    -- occuring (highest count), Top_IDs (3) the least.
    for ID in Container_ID loop
        declare
            ID_Count : constant Natural := Counts (ID);
        begin
            if ID_Count > Counts (Top_IDs (1)) then
                Top_IDs (2 .. 3) := Top_IDs (1 .. 2);
                Top_IDs (1) := ID;
            elsif ID_Count > Counts (Top_IDs (2)) then
                Top_IDs (3) := Top_IDs (2);
                Top_IDs (2) := ID;
            elsif ID_Count > Counts (Top_IDs (3)) then
                Top_IDs (3) := ID;
            end if;
        end;
    end loop;

    Put ("Top IDs:");
    Put_Line (Top_IDs'Image);

    Put ("Result:");
    Put (Natural'Image ([ for X of Top_IDs => X ]'Reduce ("*", 1)));
end Part1;
