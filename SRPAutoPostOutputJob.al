codeunit 80100 "SRP AutoPost Output Job SIMPLE"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        ProcessBatch('OUTPUT', 'TIMECARD');
    end;

    local procedure ProcessBatch(JournalTemplateName: Code[10]; JournalBatchName: Code[10])
    var
        ItemJournalLine: Record "Item Journal Line";
        LogJournalLine: Record "Item Journal Line";
        LineNos: List of [Integer];
        LineNo: Integer;
        CheckedCount: Integer;
        PostedCount: Integer;
        FailedCount: Integer;
        ErrorMessage: Text;
    begin
        ItemJournalLine.Reset();
        ItemJournalLine.SetRange("Journal Template Name", JournalTemplateName);
        ItemJournalLine.SetRange("Journal Batch Name", JournalBatchName);

        if ItemJournalLine.FindSet() then
            repeat
                LineNos.Add(ItemJournalLine."Line No.");
            until ItemJournalLine.Next() = 0
        else begin
            InsertRunLog(
                StrSubstNo(
                    'No lines found in %1 / %2.',
                    JournalTemplateName,
                    JournalBatchName));
            exit;
        end;

        foreach LineNo in LineNos do begin
            // Re-get each line because a successfully posted line may no longer exist in the journal
            if ItemJournalLine.Get(JournalTemplateName, JournalBatchName, LineNo) then begin
                CheckedCount += 1;

                // Keep original values for logging in case posting removes the journal line
                LogJournalLine := ItemJournalLine;

                ClearLastError();

                if TryCheckAndPostLine(JournalTemplateName, JournalBatchName, LineNo) then
                    PostedCount += 1
                else begin
                    FailedCount += 1;

                    ErrorMessage := GetSafeLastErrorText();

                    InsertErrorLog(LogJournalLine, ErrorMessage);
                    InsertRunLog(
                        StrSubstNo(
                            'CHECK/POST FAILED Doc %1. %2',
                            GetDocRef(LogJournalLine),
                            ErrorMessage));
                end;
            end;
        end;

        InsertRunLog(
            StrSubstNo(
                'Completed. Checked %1 line(s), posted %2, failed %3. Batch %4 / %5.',
                CheckedCount,
                PostedCount,
                FailedCount,
                JournalTemplateName,
                JournalBatchName));
    end;

    [TryFunction]
    local procedure TryCheckAndPostLine(JournalTemplateName: Code[10]; JournalBatchName: Code[10]; LineNo: Integer)
    var
        ItemJournalLine: Record "Item Journal Line";
        ItemJnlCheckLine: Codeunit "Item Jnl.-Check Line";
        ItemJnlPostLine: Codeunit "Item Jnl.-Post Line";
    begin
        ItemJournalLine.Get(JournalTemplateName, JournalBatchName, LineNo);

        // This raises the real validation error if the line is bad
        ItemJnlCheckLine.RunCheck(ItemJournalLine);

        // This posts one line and returns false if it did not post
        if not ItemJnlPostLine.RunWithCheck(ItemJournalLine) then
            Error('Posting failed without a detailed error message.');
    end;

    local procedure InsertErrorLog(ItemJournalLine: Record "Item Journal Line"; ErrorMessage: Text)
    var
        ErrorLog: Record "SRP AutoPost Error Log";
    begin
        ErrorLog.Init();
        ErrorLog."Run DateTime" := CurrentDateTime();
        ErrorLog."Journal Template Name" := ItemJournalLine."Journal Template Name";
        ErrorLog."Journal Batch Name" := ItemJournalLine."Journal Batch Name";
        ErrorLog."Line No." := ItemJournalLine."Line No.";
        ErrorLog."Item No." := ItemJournalLine."Item No.";
        ErrorLog."Document No." := ItemJournalLine."Document No.";
        ErrorLog."Prod. Order No." := ItemJournalLine."Order No.";
        ErrorLog."Quantity" := ItemJournalLine.Quantity;
        ErrorLog."Posting Date" := ItemJournalLine."Posting Date";
        ErrorLog."Location Code" := ItemJournalLine."Location Code";
        ErrorLog."Error Message" := CopyStr(ErrorMessage, 1, MaxStrLen(ErrorLog."Error Message"));
        ErrorLog.Insert();
    end;

    local procedure InsertRunLog(NoteText: Text)
    var
        RunLog: Record "SRP AutoPost Run Log";
        EnvironmentInformation: Codeunit "Environment Information";
    begin
        RunLog.Init();
        RunLog."Run DateTime" := CurrentDateTime();
        RunLog."Environment Name" :=
            CopyStr(EnvironmentInformation.GetEnvironmentName(), 1, MaxStrLen(RunLog."Environment Name"));
        RunLog."Company Name" :=
            CopyStr(CompanyName(), 1, MaxStrLen(RunLog."Company Name"));
        RunLog."Note" :=
            CopyStr(NoteText, 1, MaxStrLen(RunLog."Note"));
        RunLog.Insert();
    end;

    local procedure GetDocRef(ItemJournalLine: Record "Item Journal Line"): Code[20]
    begin
        if ItemJournalLine."Document No." <> '' then
            exit(ItemJournalLine."Document No.");

        exit(ItemJournalLine."Order No.");
    end;

    local procedure GetSafeLastErrorText(): Text
    var
        ErrorMessage: Text;
    begin
        ErrorMessage := GetLastErrorText();
        if ErrorMessage = '' then
            ErrorMessage := 'Unknown processing error.';
        exit(ErrorMessage);
    end;
}