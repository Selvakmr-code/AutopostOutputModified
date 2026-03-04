table 80104 "SRP AutoPost Error Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = SystemMetadata;
            AutoIncrement = true;
        }

        field(2; "Run DateTime"; DateTime) { DataClassification = SystemMetadata; }
        field(3; "Journal Template Name"; Code[10]) { DataClassification = SystemMetadata; }
        field(4; "Journal Batch Name"; Code[10]) { DataClassification = SystemMetadata; }
        field(5; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(6; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(7; "Document No."; Code[20]) { DataClassification = SystemMetadata; }
        field(8; "Prod. Order No."; Code[20]) { DataClassification = SystemMetadata; }
        field(9; "Quantity"; Decimal) { DataClassification = SystemMetadata; }
        field(10; "Posting Date"; Date) { DataClassification = SystemMetadata; }
        field(11; "Location Code"; Code[10]) { DataClassification = SystemMetadata; }

        field(12; "Error Message"; Text[2048])
        {
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}