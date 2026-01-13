/// <summary>
/// Purchase Requisition Header table for pre-encumbrance tracking.
/// Allows users to create requisitions before Purchase Orders.
/// </summary>
table 64208 NGT_PurchaseRequisition
{
    Caption = 'Purchase Requisition';
    DataClassification = CustomerContent;
    LookupPageId = NGT_PurchaseRequisitions;
    DrillDownPageId = NGT_PurchaseRequisitions;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                NoSeries: Codeunit "No. Series";
            begin
                if "No." <> xRec."No." then begin
                    TestStatusOpen();
                    NoSeries.TestManual(GetNoSeriesCode());
                    "No. Series" := '';
                end;
            end;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(3; "Requester ID"; Code[50])
        {
            Caption = 'Requester ID';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = User."User Name";
        }
        field(4; "Request Date"; Date)
        {
            Caption = 'Request Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "Request Date" <> 0D then
                    UpdateLinesDates();
            end;
        }
        field(5; "Required Date"; Date)
        {
            Caption = 'Required Date';
            DataClassification = CustomerContent;
        }
        field(6; Status; Option)
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
            OptionCaption = 'Open,Pending Approval,Approved,Rejected,Converted';
            OptionMembers = Open,"Pending Approval",Approved,Rejected,Converted;
            Editable = false;
        }
        field(7; "Vendor No."; Code[20])
        {
            Caption = 'Vendor No.';
            DataClassification = CustomerContent;
            TableRelation = Vendor;

            trigger OnValidate()
            var
                Vendor: Record Vendor;
            begin
                if "Vendor No." <> '' then begin
                    Vendor.Get("Vendor No.");
                    "Vendor Name" := Vendor.Name;
                end else
                    "Vendor Name" := '';
            end;
        }
        field(8; "Vendor Name"; Text[100])
        {
            Caption = 'Vendor Name';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(9; "Location Code"; Code[10])
        {
            Caption = 'Location Code';
            DataClassification = CustomerContent;
            TableRelation = Location;
        }
        field(10; "Shortcut Dimension 1 Code"; Code[20])
        {
            Caption = 'Shortcut Dimension 1 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,2,1';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(11; "Shortcut Dimension 2 Code"; Code[20])
        {
            Caption = 'Shortcut Dimension 2 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,2,2';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
        field(20; "Total Amount"; Decimal)
        {
            Caption = 'Total Amount';
            FieldClass = FlowField;
            CalcFormula = sum(NGT_PurchRequisitionLine."Line Amount" where("Document No." = field("No.")));
            Editable = false;
        }
        field(21; "Budget Check Status"; Enum NGT_BudgetCheckStatus)
        {
            Caption = 'Budget Check Status';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(22; "Budget Check Message"; Text[250])
        {
            Caption = 'Budget Check Message';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(30; "Purchase Order No."; Code[20])
        {
            Caption = 'Purchase Order No.';
            DataClassification = CustomerContent;
            TableRelation = "Purchase Header"."No." where("Document Type" = const(Order));
            Editable = false;
        }
        field(40; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
            Editable = false;
        }
        field(50; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(51; "Created Date"; Date)
        {
            Caption = 'Created Date';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(52; "Approved By"; Code[50])
        {
            Caption = 'Approved By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(53; "Approved Date"; Date)
        {
            Caption = 'Approved Date';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(Status; Status) { }
        key(Requester; "Requester ID") { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Description, "Requester ID", Status) { }
    }

    trigger OnInsert()
    var
        NoSeries: Codeunit "No. Series";
    begin
        if "No." = '' then begin
            "No." := NoSeries.GetNextNo(GetNoSeriesCode(), WorkDate(), true);
            "No. Series" := GetNoSeriesCode();
        end;

        "Created By" := CopyStr(UserId, 1, MaxStrLen("Created By"));
        "Created Date" := Today;
        "Requester ID" := CopyStr(UserId, 1, MaxStrLen("Requester ID"));

        if "Request Date" = 0D then
            "Request Date" := WorkDate();
    end;

    trigger OnModify()
    begin
        TestStatusOpen();
    end;

    trigger OnDelete()
    var
        RequisitionLine: Record NGT_PurchRequisitionLine;
    begin
        TestStatusOpen();

        RequisitionLine.SetRange("Document No.", "No.");
        RequisitionLine.DeleteAll(true);
    end;

    var
        StatusMustBeOpenErr: Label 'Status must be Open to modify this requisition.';
        NoSeriesCode: Label 'NGT-REQ';

    local procedure TestStatusOpen()
    begin
        if Status <> Status::Open then
            Error(StatusMustBeOpenErr);
    end;

    local procedure GetNoSeriesCode(): Code[20]
    begin
        exit(NoSeriesCode);
    end;

    /// <summary>
    /// Assists with editing the No. field using number series.
    /// </summary>
    /// <param name="OldRec">The old record for comparison.</param>
    /// <returns>True if the number was changed; otherwise, false.</returns>
    procedure AssistEdit(OldRec: Record NGT_PurchaseRequisition): Boolean
    var
        NoSeries: Codeunit "No. Series";
    begin
        if NoSeries.LookupRelatedNoSeries(GetNoSeriesCode(), OldRec."No. Series", "No. Series") then begin
            "No." := NoSeries.GetNextNo("No. Series", WorkDate(), true);
            exit(true);
        end;
        exit(false);
    end;

    local procedure UpdateLinesDates()
    var
        RequisitionLine: Record NGT_PurchRequisitionLine;
    begin
        RequisitionLine.SetRange("Document No.", "No.");
        RequisitionLine.ModifyAll("Budget Date", "Request Date", false);
    end;

    /// <summary>
    /// Releases the requisition for approval.
    /// </summary>
    procedure Release()
    begin
        TestStatusOpen();
        Status := Status::"Pending Approval";
        Modify(true);
    end;

    /// <summary>
    /// Reopens a released requisition.
    /// </summary>
    procedure Reopen()
    begin
        if not (Status in [Status::"Pending Approval", Status::Rejected]) then
            Error('Only pending approval or rejected requisitions can be reopened.');
        Status := Status::Open;
        Modify(true);
    end;

    /// <summary>
    /// Approves the requisition.
    /// </summary>
    procedure Approve()
    begin
        if Status <> Status::"Pending Approval" then
            Error('Only pending approval requisitions can be approved.');

        Status := Status::Approved;
        "Approved By" := CopyStr(UserId, 1, MaxStrLen("Approved By"));
        "Approved Date" := Today;
        Modify(true);

        CreatePreEncumbranceEntries();
    end;

    /// <summary>
    /// Rejects the requisition.
    /// </summary>
    procedure Reject()
    begin
        if Status <> Status::"Pending Approval" then
            Error('Only pending approval requisitions can be rejected.');

        Status := Status::Rejected;
        Modify(true);
    end;

    local procedure CreatePreEncumbranceEntries()
    var
        RequisitionLine: Record NGT_PurchRequisitionLine;
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        BudgetAccountMapper: Codeunit NGT_BudgetAccountMapper;
        EntryNo: Integer;
        GLAccountNo: Code[20];
    begin
        BudgetCommitmentEntry.LockTable();
        if BudgetCommitmentEntry.FindLast() then
            EntryNo := BudgetCommitmentEntry."Entry No."
        else
            EntryNo := 0;

        RequisitionLine.SetRange("Document No.", "No.");
        RequisitionLine.SetFilter("Line Amount", '<>0');
        if RequisitionLine.FindSet() then
            repeat
                GLAccountNo := RequisitionLine.GetBudgetGLAccount();
                if GLAccountNo <> '' then begin
                    EntryNo += 1;
                    BudgetCommitmentEntry.Init();
                    BudgetCommitmentEntry."Entry No." := EntryNo;
                    BudgetCommitmentEntry."Entry Type" := BudgetCommitmentEntry."Entry Type"::PreEncumbrance;
                    BudgetCommitmentEntry."G/L Account No." := GLAccountNo;
                    BudgetCommitmentEntry."Posting Date" := RequisitionLine."Budget Date";
                    BudgetCommitmentEntry.Amount := RequisitionLine."Line Amount";
                    BudgetCommitmentEntry."Source Type" := BudgetCommitmentEntry."Source Type"::"Purchase Requisition";
                    BudgetCommitmentEntry."Source No." := "No.";
                    BudgetCommitmentEntry."Source Line No." := RequisitionLine."Line No.";
                    BudgetCommitmentEntry."Global Dimension 1 Code" := RequisitionLine."Shortcut Dimension 1 Code";
                    BudgetCommitmentEntry."Global Dimension 2 Code" := RequisitionLine."Shortcut Dimension 2 Code";
                    BudgetCommitmentEntry.Description := CopyStr(RequisitionLine.Description, 1, MaxStrLen(BudgetCommitmentEntry.Description));
                    BudgetCommitmentEntry.Insert(true);
                end;
            until RequisitionLine.Next() = 0;
    end;
}
