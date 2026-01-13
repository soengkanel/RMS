/// <summary>
/// Purchase Requisition Line table for pre-encumbrance tracking.
/// </summary>
table 64209 NGT_PurchRequisitionLine
{
    Caption = 'Purchase Requisition Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
            TableRelation = NGT_PurchaseRequisition."No.";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            DataClassification = CustomerContent;
        }
        field(3; Type; Option)
        {
            Caption = 'Type';
            DataClassification = CustomerContent;
            OptionCaption = ' ,G/L Account,Item';
            OptionMembers = " ","G/L Account",Item;

            trigger OnValidate()
            begin
                if Type <> xRec.Type then begin
                    "No." := '';
                    Description := '';
                    "Unit of Measure Code" := '';
                    "Unit Cost" := 0;
                    Quantity := 0;
                    "Line Amount" := 0;
                end;
            end;
        }
        field(4; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
            TableRelation = if (Type = const("G/L Account")) "G/L Account"."No." where("Account Type" = const(Posting), Blocked = const(false))
            else if (Type = const(Item)) Item."No." where(Blocked = const(false));

            trigger OnValidate()
            var
                GLAccount: Record "G/L Account";
                Item: Record Item;
            begin
                case Type of
                    Type::"G/L Account":
                        if GLAccount.Get("No.") then begin
                            Description := GLAccount.Name;
                            "Gen. Prod. Posting Group" := GLAccount."Gen. Prod. Posting Group";
                        end;
                    Type::Item:
                        if Item.Get("No.") then begin
                            Description := Item.Description;
                            "Unit of Measure Code" := Item."Base Unit of Measure";
                            "Unit Cost" := Item."Unit Cost";
                            "Gen. Prod. Posting Group" := Item."Gen. Prod. Posting Group";
                            "Item Category Code" := Item."Item Category Code";
                        end;
                end;

                UpdateBudgetGLAccount();
            end;
        }
        field(5; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(6; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
            DataClassification = CustomerContent;
            TableRelation = if (Type = const(Item)) "Item Unit of Measure".Code where("Item No." = field("No."))
            else "Unit of Measure";
        }
        field(7; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;

            trigger OnValidate()
            begin
                "Line Amount" := Round(Quantity * "Unit Cost", 0.01);
            end;
        }
        field(8; "Unit Cost"; Decimal)
        {
            Caption = 'Unit Cost';
            DataClassification = CustomerContent;
            AutoFormatType = 2;

            trigger OnValidate()
            begin
                "Line Amount" := Round(Quantity * "Unit Cost", 0.01);
            end;
        }
        field(9; "Line Amount"; Decimal)
        {
            Caption = 'Line Amount';
            DataClassification = CustomerContent;
            AutoFormatType = 1;
            Editable = false;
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
        field(20; "Gen. Bus. Posting Group"; Code[20])
        {
            Caption = 'Gen. Bus. Posting Group';
            DataClassification = CustomerContent;
            TableRelation = "Gen. Business Posting Group";
        }
        field(21; "Gen. Prod. Posting Group"; Code[20])
        {
            Caption = 'Gen. Prod. Posting Group';
            DataClassification = CustomerContent;
            TableRelation = "Gen. Product Posting Group";
        }
        field(22; "Item Category Code"; Code[20])
        {
            Caption = 'Item Category Code';
            DataClassification = CustomerContent;
            TableRelation = "Item Category";
        }
        field(30; "Budget Date"; Date)
        {
            Caption = 'Budget Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "Budget Date" = 0D then
                    "Budget Date" := GetDefaultBudgetDate();
            end;
        }
        field(31; "NGT Budget Dimension 1"; Code[20])
        {
            Caption = 'Budget Dimension 1';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code;
        }
        field(32; "NGT Budget Dimension 2"; Code[20])
        {
            Caption = 'Budget Dimension 2';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code;
        }
        field(33; "NGT Budget G/L Account"; Code[20])
        {
            Caption = 'Budget G/L Account';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account";
            Editable = false;
        }
        field(40; "Budget Check Status"; Enum NGT_BudgetCheckStatus)
        {
            Caption = 'Budget Check Status';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(41; "Budget Check Message"; Text[250])
        {
            Caption = 'Budget Check Message';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(42; "Budget Available"; Decimal)
        {
            Caption = 'Budget Available';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Document No.", "Line No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        if "Budget Date" = 0D then
            "Budget Date" := GetDefaultBudgetDate();
    end;

    trigger OnModify()
    begin
        UpdateBudgetGLAccount();
    end;

    local procedure GetDefaultBudgetDate(): Date
    var
        PurchRequisition: Record NGT_PurchaseRequisition;
    begin
        if PurchRequisition.Get("Document No.") then
            if PurchRequisition."Request Date" <> 0D then
                exit(PurchRequisition."Request Date");
        exit(WorkDate());
    end;

    local procedure UpdateBudgetGLAccount()
    var
        GeneralPostingSetup: Record "General Posting Setup";
    begin
        "NGT Budget G/L Account" := '';

        case Type of
            Type::"G/L Account":
                "NGT Budget G/L Account" := "No.";
            Type::Item:
                begin
                    if GeneralPostingSetup.Get("Gen. Bus. Posting Group", "Gen. Prod. Posting Group") then
                        "NGT Budget G/L Account" := GeneralPostingSetup."Purch. Account";
                end;
        end;
    end;

    /// <summary>
    /// Gets the G/L Account for budget validation.
    /// </summary>
    /// <returns>The G/L Account No. to use for budget check.</returns>
    procedure GetBudgetGLAccount(): Code[20]
    begin
        if "NGT Budget G/L Account" <> '' then
            exit("NGT Budget G/L Account");

        UpdateBudgetGLAccount();
        exit("NGT Budget G/L Account");
    end;
}
