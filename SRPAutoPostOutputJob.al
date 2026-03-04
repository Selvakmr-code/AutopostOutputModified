codeunit 80101 "SRP AutoPost Output Job"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    var
        Jnl: Record "Item Journal Line";
        CheckLine: Codeunit "Item Jnl.-Check Line";

        DocNos: List of [Code[20]];
        DocNo: Code[20];

        RunDT: DateTime;
        TotalLines: Integer;
        TotalDocs: Integer;

        PostedDocs: Integer;
        FailedDocs: Integer;

        ErrTxt: Text;

        // TEST MODE
        MaxDocsPerRun: Integer;
        ProcessedDocs: Integer;

        // ✅ NEW: store the single Run Log record Entry No.
        RunLogEntryNo: Integer;
    begin
        RunDT := CurrentDateTime();

        // ✅ Create ONE run-log record for this run (only once)
        RunLogEntryNo := CreateRunLog(RunDT, 'STARTING...');
        Commit();

        MaxDocsPerRun := 9999;

        // 1) Filter OUTPUT / TIMECARD
        Jnl.Reset();
        Jnl.SetRange("Journal Template Name", 'OUTPUT');
        Jnl.SetRange("Journal Batch Name", 'TIMECARD');
        TotalLines := Jnl.Count();

        if TotalLines = 0 then begin
            UpdateRunLog(RunLogEntryNo, 'Found 0 line(s). Nothing to post.');
            Commit();
            exit;
        end;

        // 2) Build unique list of Document Nos (Work Orders)
        Clear(DocNos);
        if Jnl.FindSet(false) then
            repeat
                if (Jnl."Document No." <> '') and (not DocNos.Contains(Jnl."Document No.")) then
                    DocNos.Add(Jnl."Document No.");
            until Jnl.Next() = 0;

        TotalDocs := DocNos.Count();
        PostedDocs := 0;
        FailedDocs := 0;

        UpdateRunLog(RunLogEntryNo,
            CopyStr(StrSubstNo('START. Found %1 line(s) across %2 document(s).', TotalLines, TotalDocs), 1, 250));
        Commit();

        // 3) Process documents atomically (per Document No)
        ProcessedDocs := 0;
        foreach DocNo in DocNos do begin
            ProcessedDocs += 1;
            if ProcessedDocs > MaxDocsPerRun then
                break;

            if IsDocEmpty(DocNo) then
                continue;

            UpdateRunLog(RunLogEntryNo, CopyStr(StrSubstNo('Processing Doc %1...', DocNo), 1, 250));
            Commit();

            // 3A) PRE-CHECK ALL LINES (bins / qty / tracking etc.)
            ClearLastError();
            if not TryCheckDocumentLines(DocNo, CheckLine) then begin
                ErrTxt := GetLastErrorText();
                if ErrTxt = '' then
                    ErrTxt := 'Check failed but no error text returned.';

                LogDocError(RunDT, DocNo, ErrTxt);
                FailedDocs += 1;

                UpdateRunLog(RunLogEntryNo, CopyStr(StrSubstNo('CHECK FAILED Doc %1. No posting done.', DocNo), 1, 250));
                Commit();
                continue;
            end;

            // 3B) POST ATOMICALLY (fresh Codeunit instance each call)
            ClearLastError();
            if PostDocAtomic(DocNo) then begin
                PostedDocs += 1;
                UpdateRunLog(RunLogEntryNo, CopyStr(StrSubstNo('SUCCESS Doc %1 posted (atomic).', DocNo), 1, 250));
                Commit(); // commit only after full doc success
            end else begin
                ErrTxt := GetLastErrorText();
                if ErrTxt = '' then
                    ErrTxt := 'Post failed but no error text returned.';

                LogDocError(RunDT, DocNo, ErrTxt);
                FailedDocs += 1;

                UpdateRunLog(RunLogEntryNo, CopyStr(StrSubstNo('POST FAILED Doc %1. No partial posting should occur.', DocNo), 1, 250));
                Commit();
            end;
        end;

        // ✅ Final line (this is the ONLY row you will see per run)
        UpdateRunLog(RunLogEntryNo,
            CopyStr(StrSubstNo('DONE. Processed=%1 docs. Posted=%2 Failed=%3.',
                ProcessedDocs, PostedDocs, FailedDocs), 1, 250));
        Commit();
    end;

    // ------------------------------------------------------------
    // PRE-CHECK ALL LINES IN A DOC
    // ------------------------------------------------------------
    local procedure TryCheckDocumentLines(DocNo: Code[20]; var CheckLine: Codeunit "Item Jnl.-Check Line") Ok: Boolean
    var
        Lines: Record "Item Journal Line";
    begin
        Ok := true;

        Lines.Reset();
        Lines.SetRange("Journal Template Name", 'OUTPUT');
        Lines.SetRange("Journal Batch Name", 'TIMECARD');
        Lines.SetRange("Document No.", DocNo);

        if not Lines.FindSet(false) then
            exit(true);

        repeat
            ClearLastError();
            if not TryRunCheckOneLine(Lines, CheckLine) then
                exit(false);
        until Lines.Next() = 0;
    end;

    [TryFunction]
    local procedure TryRunCheckOneLine(var Line: Record "Item Journal Line"; var CheckLine: Codeunit "Item Jnl.-Check Line")
    begin
        CheckLine.RunCheck(Line);
    end;

    // ------------------------------------------------------------
    // POST ATOMIC PER DOC
    // - Fresh Codeunit instance each call
    // - Suppress commits to avoid partial posting
    // ------------------------------------------------------------
    local procedure PostDocAtomic(DocNo: Code[20]) Success: Boolean
    var
        ToPost: Record "Item Journal Line";
        PostBatch: Codeunit "Item Jnl.-Post Batch";
    begin
        ToPost.Reset();
        ToPost.SetRange("Journal Template Name", 'OUTPUT');
        ToPost.SetRange("Journal Batch Name", 'TIMECARD');
        ToPost.SetRange("Document No.", DocNo);

        if not ToPost.FindFirst() then
            exit(false);

        PostBatch.SetSuppressCommit(true);

        Success := PostBatch.Run(ToPost);
        exit(Success);
    end;

    // ---------- SIMPLE HELPERS ----------
    local procedure IsDocEmpty(DocNo: Code[20]) Empty: Boolean
    var
        R: Record "Item Journal Line";
    begin
        R.Reset();
        R.SetRange("Journal Template Name", 'OUTPUT');
        R.SetRange("Journal Batch Name", 'TIMECARD');
        R.SetRange("Document No.", DocNo);
        exit(R.IsEmpty());
    end;

    // ---------- ERROR LOGGING (one row per failed Doc) ----------
    local procedure LogDocError(RunDT: DateTime; DocNo: Code[20]; ErrorText: Text)
    var
        ErrorLog: Record "SRP AutoPost Error Log";
        Rep: Record "Item Journal Line";
    begin
        Rep.Reset();
        Rep.SetRange("Journal Template Name", 'OUTPUT');
        Rep.SetRange("Journal Batch Name", 'TIMECARD');
        Rep.SetRange("Document No.", DocNo);

        Rep.SetRange("Entry Type", Rep."Entry Type"::Output);
        if not Rep.FindFirst() then begin
            Rep.SetRange("Entry Type");
            if not Rep.FindFirst() then
                exit;
        end;

        ErrorLog.Init();
        ErrorLog."Run DateTime" := RunDT;
        ErrorLog."Journal Template Name" := Rep."Journal Template Name";
        ErrorLog."Journal Batch Name" := Rep."Journal Batch Name";
        ErrorLog."Line No." := Rep."Line No.";
        ErrorLog."Item No." := Rep."Item No.";
        ErrorLog."Document No." := DocNo;
        ErrorLog."Prod. Order No." := Rep."Order No.";
        ErrorLog."Quantity" := Rep.Quantity;
        ErrorLog."Posting Date" := Rep."Posting Date";
        ErrorLog."Location Code" := Rep."Location Code";
        ErrorLog."Error Message" := CopyStr(ErrorText, 1, 2048);
        ErrorLog.Insert();
    end;

    // ------------------------------------------------------------
    // ✅ NEW: Create ONE run log record per job run
    // ------------------------------------------------------------
    local procedure CreateRunLog(RunDT: DateTime; NoteTxt: Text) EntryNo: Integer
    var
        RunLog: Record "SRP AutoPost Run Log";
    begin
        RunLog.Init();
        RunLog."Run DateTime" := RunDT;
        RunLog."Environment Name" := 'Copy_Production_250529';
        RunLog."Company Name" := CompanyName();
        RunLog."Note" := CopyStr(NoteTxt, 1, 250);
        RunLog.Insert(true);

        exit(RunLog."Entry No.");
    end;

    // ------------------------------------------------------------
    // ✅ NEW: Update the same row (no new lines)
    // ------------------------------------------------------------
    local procedure UpdateRunLog(EntryNo: Integer; NoteTxt: Text)
    var
        RunLog: Record "SRP AutoPost Run Log";
    begin
        if EntryNo = 0 then
            exit;

        if RunLog.Get(EntryNo) then begin
            RunLog."Note" := CopyStr(NoteTxt, 1, 250);
            RunLog.Modify(true);
        end;
    end;
}