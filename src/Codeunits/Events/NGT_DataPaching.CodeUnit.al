// codeunit 55533 "NGT_DataPaching"
// {
//     Permissions =
//         TableData "Purch. Inv. Header" = rimd;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Config. Package Management", 'OnModifyRecordDataFieldsOnBeforeRecRefModify', '', false, false)]
//     local procedure OnModifyRecordDataFieldsOnBeforeRecRefModify(var RecRef: RecordRef; ConfigPackageTable: Record "Config. Package Table"; var RecordsModifiedCount: Integer; var IsHandled: Boolean; ConfigPackageRecord: Record "Config. Package Record")
//     var
//         DynamicRecord: RecordRef;
//         ConfigPackageField: Record "Config. Package Field";
//         SourceFieldRef: FieldRef;
//         TargetFieldRef: FieldRef;
//         PrimaryKeyValue: Variant;
//         FieldNo: Integer;
//     begin
//         if RecRef.Number = ConfigPackageTable."Table ID" then begin
//             IsHandled := true;
//             DynamicRecord.Open(ConfigPackageTable."Table ID", false);

//             // Get the primary key (assuming "No." is always the primary key)
//             FieldNo := GetFieldNoByName(RecRef, 'No.');
//             if FieldNo <> 0 then begin
//                 SourceFieldRef := RecRef.Field(FieldNo);
//                 PrimaryKeyValue := SourceFieldRef.Value;
//             end;

//             // Retrieve the target record
//             if DynamicRecord.Get(RecRef.RecordId) then begin
//                 // Loop through all fields defined in the Config Package for this table
//                 ConfigPackageField.SetRange("Package Code", ConfigPackageTable."Package Code");
//                 ConfigPackageField.SetRange("Table ID", ConfigPackageTable."Table ID");
//                 if ConfigPackageField.FindSet() then
//                     repeat
//                         FieldNo := ConfigPackageField."Field ID";
//                         if RecRef.FieldExist(FieldNo) then begin
//                             SourceFieldRef := RecRef.Field(FieldNo);
//                             TargetFieldRef := DynamicRecord.Field(FieldNo);
//                             TargetFieldRef.Value := SourceFieldRef.Value;
//                         end;
//                     until ConfigPackageField.Next() = 0;

//                 DynamicRecord.Modify();
//                 //Message('Record updated for %1: %2', RecRef.Name, PrimaryKeyValue);
//             end;
//         end;
//     end;

//     /// <summary>
//     /// Gets the field number in RecRef by field name.
//     /// </summary>
//     /// <param name="RecRef">The record reference.</param>
//     /// <param name="FieldName">The field name.</param>
//     /// <returns>The field number or 0 if not found.</returns>
//     local procedure GetFieldNoByName(RecRef: RecordRef; FieldName: Text): Integer
//     var
//         i: Integer;
//         FieldRef: FieldRef;
//     begin
//         for i := 1 to RecRef.FieldCount do begin
//             FieldRef := RecRef.FieldIndex(i);
//             if FieldRef.Name = FieldName then
//                 exit(FieldRef.Number); // Return field number if found
//         end;
//         exit(0); // Return 0 if field not found
//     end;
// }