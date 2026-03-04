page 80105 "SRP AutoPost Error Log"
{
    PageType = List;
    SourceTable = "SRP AutoPost Error Log";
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
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; }
                field("Prod. Order No."; Rec."Prod. Order No.") { ApplicationArea = All; }
                field("Quantity"; Rec."Quantity") { ApplicationArea = All; }
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field("Location Code"; Rec."Location Code") { ApplicationArea = All; }
                field("Error Message"; Rec."Error Message") { ApplicationArea = All; }
            }
        }
    }
}
