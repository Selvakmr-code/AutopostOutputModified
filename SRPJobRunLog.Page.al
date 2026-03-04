page 80103 "SRP AutoPost Run Log"
{
    PageType = List;
    SourceTable = "SRP AutoPost Run Log";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field("Run DateTime"; Rec."Run DateTime") { ApplicationArea = All; }
                field("Environment Name"; Rec."Environment Name") { ApplicationArea = All; }
                field("Company Name"; Rec."Company Name") { ApplicationArea = All; }
                field("Note"; Rec."Note") { ApplicationArea = All; }
            }
        }
    }
}