codeunit 50101 "Patch FOC ValueEntry Cost"
{
    Permissions =
        TableData "Value Entry" = rimd;

    procedure RunPatch()
    var
        ValueEntry: Record "Value Entry";
        FromDate: Date;
        ToDate: Date;
        FixedCount: Integer;
    begin
        FromDate := DMY2Date(01, 3, 2025); // March 1, 2025
        ToDate := DMY2Date(9, 4, 2025);  // April 9, 2025

        ValueEntry.Reset();
        ValueEntry.SetFilter("Source Posting Group", '%1|%2', 'FOC', 'FOC IMPORT');
        ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
        ValueEntry.SetRange("Posting Date", FromDate, ToDate);
        ValueEntry.SetFilter("Document Type", '%1|%2', ValueEntry."Document Type"::"Sales Shipment", ValueEntry."Document Type"::"Sales Return Receipt");


        if ValueEntry.FindSet() then begin
            repeat
                ValueEntry."Cost Posted to G/L" := 0;

                ValueEntry.Modify(true);
                FixedCount += 1;
            until ValueEntry.Next() = 0;

            Message('%1 Value Entry record(s) fixed.', FixedCount);
        end else
            Message('No affected Value Entries found in the given filter.');
    end;
}
