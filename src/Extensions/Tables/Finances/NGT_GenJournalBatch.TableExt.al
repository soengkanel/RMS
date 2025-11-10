tableextension 50154 "NGT_GenJournalBatch" extends "Gen. Journal Batch"
{
    fields
    {
        field(50150; NGC_Amount; Decimal)
        {
            Caption = 'Amount';
            CalcFormula = Sum("Gen. Journal Line".Amount WHERE("Journal Template Name" = field("Journal Template Name"), "Journal Batch Name" = field(Name), Amount = filter(> 0)));
            Editable = false;
            FieldClass = FlowField;
        }
        field(50151; NGC_AmountLCY; Decimal)
        {
            Caption = 'Amount (LCY)';
            CalcFormula = Sum("Gen. Journal Line"."Amount (LCY)" WHERE("Journal Template Name" = field("Journal Template Name"), "Journal Batch Name" = field(Name), "Amount (LCY)" = filter(> 0)));
            Editable = false;
            FieldClass = FlowField;
        }
    }
}
