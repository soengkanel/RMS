codeunit 50151 NGT_SingleInstance
{
    SingleInstance = true;

    var
        OrderAmount: Decimal;
    //#region KR039
    procedure SetOrderAmount(var NewOrderAmount: Decimal)
    begin
        OrderAmount := NewOrderAmount;
    end;

    procedure GetOrderAmount(): Decimal
    begin
        Exit(OrderAmount);
    end;
    //#endregion KR039
}
