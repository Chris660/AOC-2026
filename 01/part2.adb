with Ada.Containers.Generic_Array_Sort;
with Ada.Integer_Text_IO;
with Ada.Text_IO;

procedure Part2 is
    use Ada.Text_IO;
    use Ada.Integer_Text_IO;

    type Container_ID is new Natural range 0 .. 999;

    type ID_Record is record
        ID    : Container_ID;
        Count : Natural := 0;
    end record;

    type ID_Record_Array is array (Positive range <>) of ID_Record;

    -- Accumulate per ID counts
    Counts : array (Container_ID) of Natural := [others => 0];

    -- Array of container IDs with non-zero counts
    Num_Records : Natural := 0;

    Input_File : File_Type;
    Input_ID   : Container_ID;

begin
    -- Each input line contains a single ID.
    -- Increment the associated count in Counts.
    Open (Input_File, Mode => In_File, Name => "input");
    while not End_Of_File (Input_File) loop
        Get (Input_File, Natural (Input_ID));

        if Counts (Input_ID) = 0 then
            -- Count every unique ID encountered
            Num_Records := @ + 1;
        end if;

        Counts (Input_ID) := @ + 1;
    end loop;
    Close (Input_File);

    -- Build then sort an array of records with non-zero counts.
    declare
        Records : ID_Record_Array (1 .. Num_Records);
        Next    : Integer := Records'First;

        -- Order ID_Records by Count only
        function "<" (A, B : in ID_Record) return Boolean is
            (A.Count < B.Count);

        procedure Sort_Records is new Ada.Containers.Generic_Array_Sort
            (Index_Type => Positive, Element_Type => ID_Record, Array_Type => ID_Record_Array);

        -- Calculate product of ID_Record IDs in Slice
        function ID_Product (Slice : in ID_Record_Array) return Natural is
            ([for X of Slice => Natural (X.ID)]'Reduce ("*", 1));

    begin
        for ID in Counts'Range loop
            if Counts (ID) > 0 then
                Records (Next) := (ID, Counts (ID));
                Next := @ + 1;
            end if;
        end loop;

        Sort_Records (Records);

        Put ("Top product:");
        Put_Line (ID_Product (Records (Records'Last - 2 .. Records'Last))'Image);

        Put ("Bottom product:");
        Put_Line (ID_Product (Records (Records'First .. Records'First + 2))'Image);
    end;

end Part2;
