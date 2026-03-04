page 80107 "SRP AutoPost Error Log API"
{
    PageType = API;
    SourceTable = "SRP AutoPost Error Log";
    ApplicationArea = All;

    APIPublisher = 'srp';
    APIGroup = 'autopost';
    APIVersion = 'v1.0';

    EntityName = 'srpAutoPostErrorLog';
    EntitySetName = 'srpAutoPostErrorLogs';

    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(systemId; Rec.SystemId) { }

                field(entryNo; Rec."Entry No.") { }
                field(runDateTime; Rec."Run DateTime") { }
                field(journalTemplateName; Rec."Journal Template Name") { }
                field(journalBatchName; Rec."Journal Batch Name") { }
                field(lineNo; Rec."Line No.") { }
                field(itemNo; Rec."Item No.") { }
                field(documentNo; Rec."Document No.") { }
                field(prodOrderNo; Rec."Prod. Order No.") { }
                field(quantity; Rec."Quantity") { }
                field(postingDate; Rec."Posting Date") { }
                field(locationCode; Rec."Location Code") { }
                field(errorMessage; Rec."Error Message") { }
            }
        }
    }
}