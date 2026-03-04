page 80106 "SRP AutoPost Run Log API"
{
    PageType = API;
    SourceTable = "SRP AutoPost Run Log";
    ApplicationArea = All;

    // Choose your own namespace OR align to an existing one you see in Power Automate
    APIPublisher = 'srp';
    APIGroup = 'autopost';
    APIVersion = 'v1.0';

    EntityName = 'srpAutoPostRunLog';
    EntitySetName = 'srpAutoPostRunLogs';

    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                // REQUIRED if SystemId is in ODataKeyFields
                field(systemId; Rec.SystemId) { }

                field(entryNo; Rec."Entry No.") { }
                field(runDateTime; Rec."Run DateTime") { }
                field(environmentName; Rec."Environment Name") { }
                field(companyName; Rec."Company Name") { }
                field(note; Rec."Note") { }
            }
        }
    }
}