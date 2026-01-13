/// <summary>
/// Extends Purchase Line table with budget control fields.
/// Adds Budget Date, Dimension selection, and validation status fields.
/// </summary>
tableextension 64400 NGT_PurchaseLineExt extends "Purchase Line"
{
    fields
    {
        field(64000; "NGT Budget Check Status"; Enum NGT_BudgetCheckStatus)
        {
            Caption = 'Budget Check Status';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(64001; "NGT Budget Message"; Text[250])
        {
            Caption = 'Budget Message';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(64002; "NGT Budget Available"; Decimal)
        {
            Caption = 'Budget Available';
            DataClassification = CustomerContent;
            Editable = false;
            BlankZero = true;
        }
        field(64003; "NGT Budget G/L Account"; Code[20])
        {
            Caption = 'Mapped G/L Account';
            DataClassification = CustomerContent;
            Editable = false;
            TableRelation = "G/L Account"."No.";
        }
        field(64004; "NGT Budget Date"; Date)
        {
            Caption = 'Budget Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "NGT Budget Date" <> 0D then
                    ResetBudgetStatus();
            end;
        }
        field(64005; "NGT Budget Dimension 1"; Code[20])
        {
            Caption = 'Budget Dimension 1';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = filter(1 .. 8));

            trigger OnLookup()
            begin
                LookupBudgetDimension(1);
            end;

            trigger OnValidate()
            begin
                ValidateBudgetDimension(1, "NGT Budget Dimension 1");
                ResetBudgetStatus();
            end;
        }
        field(64006; "NGT Budget Dimension 2"; Code[20])
        {
            Caption = 'Budget Dimension 2';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = filter(1 .. 8));

            trigger OnLookup()
            begin
                LookupBudgetDimension(2);
            end;

            trigger OnValidate()
            begin
                ValidateBudgetDimension(2, "NGT Budget Dimension 2");
                ResetBudgetStatus();
            end;
        }
        field(64007; "NGT Budget Allocated"; Decimal)
        {
            Caption = 'Budget Allocated';
            DataClassification = CustomerContent;
            Editable = false;
            BlankZero = true;
        }
        field(64008; "NGT Budget Encumbrance"; Decimal)
        {
            Caption = 'Budget Encumbrance';
            DataClassification = CustomerContent;
            Editable = false;
            BlankZero = true;
        }
        field(64009; "NGT Budget Consumed"; Decimal)
        {
            Caption = 'Budget Consumed';
            DataClassification = CustomerContent;
            Editable = false;
            BlankZero = true;
        }
        field(64010; "NGT Budget Period"; Text[50])
        {
            Caption = 'Budget Check Period';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    var
        BudgetDimension1Lbl: Label 'Budget Dimension 1';
        BudgetDimension2Lbl: Label 'Budget Dimension 2';

    local procedure ResetBudgetStatus()
    begin
        "NGT Budget Check Status" := "NGT Budget Check Status"::Pending;
        "NGT Budget Message" := '';
    end;

    local procedure LookupBudgetDimension(DimIndex: Integer)
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        DimensionValue: Record "Dimension Value";
        DimCode: Code[20];
    begin
        BudgetControlSetup.GetSetup();
        DimCode := BudgetControlSetup.GetBudgetDimension(DimIndex);

        if DimCode = '' then
            exit;

        DimensionValue.SetRange("Dimension Code", DimCode);
        if Page.RunModal(Page::"Dimension Value List", DimensionValue) = Action::LookupOK then begin
            case DimIndex of
                1:
                    Validate("NGT Budget Dimension 1", DimensionValue.Code);
                2:
                    Validate("NGT Budget Dimension 2", DimensionValue.Code);
            end;
        end;
    end;

    local procedure ValidateBudgetDimension(DimIndex: Integer; DimValueCode: Code[20])
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        DimensionValue: Record "Dimension Value";
        DimCode: Code[20];
        InvalidDimValueErr: Label '%1 value %2 does not exist for dimension %3.', Comment = '%1=Field Caption, %2=Value, %3=Dimension';
    begin
        if DimValueCode = '' then
            exit;

        BudgetControlSetup.GetSetup();
        DimCode := BudgetControlSetup.GetBudgetDimension(DimIndex);

        if DimCode = '' then
            exit;

        if not DimensionValue.Get(DimCode, DimValueCode) then
            Error(InvalidDimValueErr, GetDimFieldCaption(DimIndex), DimValueCode, DimCode);
    end;

    local procedure GetDimFieldCaption(DimIndex: Integer): Text
    begin
        case DimIndex of
            1:
                exit(BudgetDimension1Lbl);
            2:
                exit(BudgetDimension2Lbl);
        end;
    end;

    /// <summary>
    /// Gets the effective budget date for this line.
    /// Returns NGT Budget Date if set, otherwise returns the header posting date.
    /// </summary>
    procedure GetEffectiveBudgetDate(): Date
    var
        PurchaseHeader: Record "Purchase Header";
    begin
        if "NGT Budget Date" <> 0D then
            exit("NGT Budget Date");

        if PurchaseHeader.Get("Document Type", "Document No.") then begin
            if PurchaseHeader."Posting Date" <> 0D then
                exit(PurchaseHeader."Posting Date");
        end;

        exit(WorkDate());
    end;

    /// <summary>
    /// Updates budget statistics fields from a budget snapshot.
    /// </summary>
    procedure UpdateBudgetStatistics(BudgetSnapshot: Record NGT_BudgetSnapshot)
    begin
        "NGT Budget Allocated" := BudgetSnapshot."Allocated Amount" + BudgetSnapshot."Carry Forward Amount";
        "NGT Budget Encumbrance" := BudgetSnapshot."Pre-Encumbrance Amount" + BudgetSnapshot."Encumbrance Amount";
        "NGT Budget Consumed" := BudgetSnapshot."Consumed Amount";
        "NGT Budget Available" := BudgetSnapshot."Available Amount";
        "NGT Budget G/L Account" := BudgetSnapshot."G/L Account No.";

        if (BudgetSnapshot."Period Start" <> 0D) and (BudgetSnapshot."Period End" <> 0D) then
            "NGT Budget Period" := StrSubstNo('%1 - %2', BudgetSnapshot."Period Start", BudgetSnapshot."Period End")
        else
            "NGT Budget Period" := '';
    end;
}
