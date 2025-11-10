codeunit 50152 CalculateTaxStamp
{
    Permissions = TableData "Sales Invoice Header" = rm,
    TableData "Sales Invoice Line" = rm;
    trigger OnRun()
    var
        SalesReceiveSetup: Record "Sales & Receivables Setup";
        SalesInvHeader: Record "Sales Invoice Header";
        SalesInvLine: Record "Sales Invoice Line";
        Item: Record Item;
        TaxAmount, TotalTaxAmount, Taxstamp : Decimal;
    begin
        SalesInvHeader.Reset();
        SalesInvHeader.SetFilter("Posted Tax Document No.", '');
        SalesInvHeader.SetFilter("Posting Date", '>01/01/2023');
        SalesInvHeader.SetFilter("Posted Tax Document No.", '<1');
        if SalesInvHeader.FindSet() then
            repeat
                TaxAmount := 0;
                TotalTaxAmount := 0;
                SalesInvLine.Reset();
                SalesInvLine.SetRange("Document No.", SalesInvHeader."No.");
                SalesInvLine.SetRange(Type, SalesInvLine.Type::Item);
                if SalesInvLine.FindSet() then
                    repeat
                        Item.Reset();
                        Item.SetRange("No.", SalesInvLine."No.");
                        Item.SetFilter("PLT Product Posting Group", 'CIGARETTE-IMP');
                        if Item.FindFirst() then begin
                            Taxstamp := 0;
                            SalesReceiveSetup.Get();
                            case SalesInvLine."Unit of Measure Code" of
                                'CASE':
                                    Taxstamp := SalesReceiveSetup."Tax stamp Per CASE";
                                'CNT':
                                    Taxstamp := SalesReceiveSetup."Tax stamp Per CNT";
                                'PK':
                                    Taxstamp := SalesReceiveSetup."Tax stamp Per PK";
                                'TH':
                                    Taxstamp := SalesReceiveSetup."Tax stamp Per TH";
                            end;
                            TaxAmount := Taxstamp * SalesInvLine.Quantity;
                            SalesInvLine."Tax Amount" := TaxAmount;
                            SalesInvLine.Modify();
                            TotalTaxAmount += TaxAmount;
                        end;
                    until SalesInvLine.Next() = 0;
                if TaxAmount <> 0 then
                    GenerateGnlJnlLine(SalesInvLine, TotalTaxAmount);
                SalesInvHeader."Posted Tax Document No." := PostingDocNo;
                SalesInvHeader.Modify();
            until SalesInvHeader.Next() = 0;
    end;

    local procedure GenerateGnlJnlLine(SalesInvLine: Record "Sales Invoice Line"; TaxAmount: Decimal)
    var
        SalesReceiveSetup: Record "Sales & Receivables Setup";
        GenJnlLine: Record "Gen. Journal Line";
        GenJnlBatch: Record "Gen. Journal Batch";
        LineNo: Integer;
        NoSeries: Codeunit "No. Series";
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        DimensionManagement: Codeunit DimensionManagement;
    begin
        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", 'GENERAL');
        GenJnlLine.SetRange("Journal Batch Name", 'DEFAULT');
        GenJnlLine.SetAscending("Line No.", true);
        if GenJnlLine.Findlast() then
            LineNo := GenJnlLine."Line No." + 10000
        else
            LineNo := 10000;

        GenJnlBatch.Reset();
        GenJnlBatch.SetFilter("Journal Template Name", 'GENERAL');
        GenJnlBatch.SetFilter("Name", 'DEFAULT');
        if GenJnlBatch.FindFirst() then
            PostingDocNo := NoSeries.GetNextNo(GenJnlBatch."No. Series", Today);

        SalesReceiveSetup.Get();
        GenJnlLine.Init();
        GenJnlLine."Line No." := LineNo;
        GenJnlLine.Validate("Posting Date", Today);
        GenJnlLine."Document No." := PostingDocNo;
        GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
        GenJnlLine.Validate("Account No.", SalesReceiveSetup."Tax Stamp Debit");
        GenJnlLine.Description := 'Tax Stamp of ' + SalesInvLine."Document No.";
        GenJnlLine.Validate(Amount, TaxAmount);
        GenJnlLine."Journal Template Name" := 'GENERAL';
        GenJnlLine."Journal Batch Name" := 'DEFAULT';
        GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"G/L Account";
        GenJnlLine."Bal. Account No." := SalesReceiveSetup."Tax Stamp Credit";
        TempDimSetEntry.Init();
        TempDimSetEntry.Validate("Dimension Code", 'PROFIT CENTRE');
        TempDimSetEntry.Validate("Dimension Value Code", '1900');
        TempDimSetEntry.Insert();
        GenJnlLine."Dimension Set ID" := DimensionManagement.GetDimensionSetID(TempDimSetEntry);
        // GenJnlLine.Insert(true);

        PostGenJnlLine.RunWithCheck(GenJnlLine);
    end;

    var
        PostingDocNo: Code[20];
        PostGenJnlLine: Codeunit 12;
        d: Codeunit "Sales Inv. Header - Edit";
}