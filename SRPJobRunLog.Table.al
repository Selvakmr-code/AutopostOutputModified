table 80102 "SRP AutoPost Run Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = SystemMetadata;
            AutoIncrement = true;
        }

        field(2; "Run DateTime"; DateTime)
        {
            DataClassification = SystemMetadata;
        }

        field(3; "Environment Name"; Text[50])
        {
            DataClassification = SystemMetadata;
        }

        field(4; "Company Name"; Text[50])
        {
            DataClassification = SystemMetadata;
        }

        field(5; "Note"; Text[250])
        {
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}