-- ============================================================
-- Approval Chain Migration — Sequential Approvals
-- Adds: ApprovalStatus/ApprovedDate/Comments columns,
--        "Sent for Approval" status,
--        3 new SPs, 3 updated SPs
-- ============================================================

-- 1a. ALTER TABLE tbl_TaskApprovals — add tracking columns
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('tbl_TaskApprovals') AND name = 'ApprovalStatus')
BEGIN
    ALTER TABLE tbl_TaskApprovals ADD ApprovalStatus VARCHAR(20) NOT NULL DEFAULT 'Pending';
    PRINT 'Added ApprovalStatus column.';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('tbl_TaskApprovals') AND name = 'ApprovedDate')
BEGIN
    ALTER TABLE tbl_TaskApprovals ADD ApprovedDate DATETIME NULL;
    PRINT 'Added ApprovedDate column.';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('tbl_TaskApprovals') AND name = 'Comments')
BEGIN
    ALTER TABLE tbl_TaskApprovals ADD Comments NVARCHAR(500) NULL;
    PRINT 'Added Comments column.';
END
GO

-- 1b. INSERT "Sent for Approval" into tbl_StatusMaster
IF NOT EXISTS (SELECT 1 FROM tbl_StatusMaster WHERE StatusName = 'Sent for Approval')
BEGIN
    INSERT INTO tbl_StatusMaster (StatusName, IsClosingStatus, SortOrder, IsActive)
    VALUES ('Sent for Approval', 0, 45, 1);
    PRINT 'Inserted "Sent for Approval" status.';
END
GO

-- ============================================================
-- 1c. NEW SP: usp_TA_SubmitForApproval
-- Assignee submits task for approval chain
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_TA_SubmitForApproval' AND type = 'P')
    DROP PROCEDURE usp_TA_SubmitForApproval;
GO

CREATE PROCEDURE usp_TA_SubmitForApproval
    @TaskID INT,
    @EmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate task has approvals
    IF NOT EXISTS (SELECT 1 FROM tbl_TaskApprovals WHERE TaskID = @TaskID AND IsActive = 1)
    BEGIN
        SELECT 0 AS Success, 'This task has no approval chain configured.' AS Message,
               NULL AS ApproverName, NULL AS CurrentLevel;
        RETURN;
    END

    -- Validate submitter is the assignee
    IF NOT EXISTS (
        SELECT 1 FROM tbl_Tasks t
        INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
        WHERE t.TaskID = @TaskID AND ta.EmployeeID = @EmployeeID
    )
    BEGIN
        SELECT 0 AS Success, 'Only the assigned employee can submit for approval.' AS Message,
               NULL AS ApproverName, NULL AS CurrentLevel;
        RETURN;
    END

    -- Reset all approval levels to Pending
    UPDATE tbl_TaskApprovals
    SET ApprovalStatus = 'Pending', ApprovedDate = NULL, Comments = NULL
    WHERE TaskID = @TaskID AND IsActive = 1;

    -- Update task status to "Sent for Approval"
    UPDATE tbl_Tasks SET Status = 'Sent for Approval' WHERE TaskID = @TaskID;

    -- Return Level 1 approver info
    SELECT 1 AS Success, 'Task submitted for approval.' AS Message,
           e.EmployeeName AS ApproverName, 1 AS CurrentLevel
    FROM tbl_TaskApprovals tap
    INNER JOIN tbl_Employees e ON tap.ApproverEmployeeID = e.EmployeeID
    WHERE tap.TaskID = @TaskID AND tap.IsActive = 1 AND tap.ApprovalLevel = 1;
END
GO

-- ============================================================
-- 1d. NEW SP: usp_TA_ProcessApproval
-- Core approval engine: Approve or Reject
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_TA_ProcessApproval' AND type = 'P')
    DROP PROCEDURE usp_TA_ProcessApproval;
GO

CREATE PROCEDURE usp_TA_ProcessApproval
    @TaskID INT,
    @EmployeeID INT,
    @Action VARCHAR(10),  -- 'Approve' or 'Reject'
    @Comments NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Get the current pending level (lowest level still pending)
    DECLARE @CurrentLevel INT;
    SELECT @CurrentLevel = MIN(ApprovalLevel)
    FROM tbl_TaskApprovals
    WHERE TaskID = @TaskID AND IsActive = 1 AND ApprovalStatus = 'Pending';

    IF @CurrentLevel IS NULL
    BEGIN
        SELECT 0 AS Success, 'No pending approval levels found.' AS Message,
               NULL AS NewStatus, NULL AS NextApproverName;
        RETURN;
    END

    -- Validate this employee is the approver at the current level
    IF NOT EXISTS (
        SELECT 1 FROM tbl_TaskApprovals
        WHERE TaskID = @TaskID AND ApprovalLevel = @CurrentLevel
              AND ApproverEmployeeID = @EmployeeID AND IsActive = 1
    )
    BEGIN
        SELECT 0 AS Success, 'You are not the approver for the current level.' AS Message,
               NULL AS NewStatus, NULL AS NextApproverName;
        RETURN;
    END

    -- Validate task is in "Sent for Approval" status
    IF NOT EXISTS (SELECT 1 FROM tbl_Tasks WHERE TaskID = @TaskID AND Status = 'Sent for Approval')
    BEGIN
        SELECT 0 AS Success, 'Task is not in "Sent for Approval" status.' AS Message,
               NULL AS NewStatus, NULL AS NextApproverName;
        RETURN;
    END

    IF @Action = 'Approve'
    BEGIN
        -- Mark current level as Approved
        UPDATE tbl_TaskApprovals
        SET ApprovalStatus = 'Approved', ApprovedDate = GETDATE(), Comments = @Comments
        WHERE TaskID = @TaskID AND ApprovalLevel = @CurrentLevel AND IsActive = 1;

        -- Check if there are more levels
        DECLARE @NextLevel INT;
        SELECT @NextLevel = MIN(ApprovalLevel)
        FROM tbl_TaskApprovals
        WHERE TaskID = @TaskID AND IsActive = 1 AND ApprovalStatus = 'Pending';

        IF @NextLevel IS NULL
        BEGIN
            -- Final level approved → auto-set Completed
            UPDATE tbl_Tasks SET Status = 'Completed' WHERE TaskID = @TaskID;

            SELECT 1 AS Success, 'Final approval granted. Task marked as Completed.' AS Message,
                   'Completed' AS NewStatus, NULL AS NextApproverName;
        END
        ELSE
        BEGIN
            -- More levels remain → stays "Sent for Approval"
            DECLARE @NextApprover NVARCHAR(200);
            SELECT @NextApprover = e.EmployeeName
            FROM tbl_TaskApprovals tap
            INNER JOIN tbl_Employees e ON tap.ApproverEmployeeID = e.EmployeeID
            WHERE tap.TaskID = @TaskID AND tap.ApprovalLevel = @NextLevel AND tap.IsActive = 1;

            SELECT 1 AS Success,
                   'Level ' + CAST(@CurrentLevel AS VARCHAR) + ' approved. Awaiting Level ' + CAST(@NextLevel AS VARCHAR) + ' approval.' AS Message,
                   'Sent for Approval' AS NewStatus, @NextApprover AS NextApproverName;
        END
    END
    ELSE IF @Action = 'Reject'
    BEGIN
        -- Mark current level as Rejected
        UPDATE tbl_TaskApprovals
        SET ApprovalStatus = 'Rejected', ApprovedDate = GETDATE(), Comments = @Comments
        WHERE TaskID = @TaskID AND ApprovalLevel = @CurrentLevel AND IsActive = 1;

        -- Reset task to "In Progress"
        UPDATE tbl_Tasks SET Status = 'In Progress' WHERE TaskID = @TaskID;

        SELECT 1 AS Success,
               'Approval rejected at Level ' + CAST(@CurrentLevel AS VARCHAR) + '. Task set back to In Progress.' AS Message,
               'In Progress' AS NewStatus, NULL AS NextApproverName;
    END
    ELSE
    BEGIN
        SELECT 0 AS Success, 'Invalid action. Use Approve or Reject.' AS Message,
               NULL AS NewStatus, NULL AS NextApproverName;
    END
END
GO

-- ============================================================
-- 1e. NEW SP: usp_TA_GetApprovalProgress
-- Returns all approval levels with status for a task
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_TA_GetApprovalProgress' AND type = 'P')
    DROP PROCEDURE usp_TA_GetApprovalProgress;
GO

CREATE PROCEDURE usp_TA_GetApprovalProgress
    @TaskID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT tap.ApprovalLevel,
           tap.ApproverEmployeeID,
           e.EmployeeName AS ApproverName,
           tap.ApprovalStatus,
           tap.ApprovedDate,
           tap.Comments
    FROM tbl_TaskApprovals tap
    INNER JOIN tbl_Employees e ON tap.ApproverEmployeeID = e.EmployeeID
    WHERE tap.TaskID = @TaskID AND tap.IsActive = 1
    ORDER BY tap.ApprovalLevel;
END
GO

-- ============================================================
-- 1f. UPDATE SP: usp_TA_GetAllowedStatuses
-- Now handles "Sent for Approval" status logic
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_TA_GetAllowedStatuses' AND type = 'P')
    DROP PROCEDURE usp_TA_GetAllowedStatuses;
GO

CREATE PROCEDURE usp_TA_GetAllowedStatuses
    @TaskID INT,
    @EmployeeID INT,
    @Role NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @HasApprovals BIT = 0;
    DECLARE @CurrentStatus NVARCHAR(100);

    -- Check if task has any approval rows
    IF EXISTS (SELECT 1 FROM tbl_TaskApprovals WHERE TaskID = @TaskID AND IsActive = 1)
        SET @HasApprovals = 1;

    -- Get current task status
    SELECT @CurrentStatus = Status FROM tbl_Tasks WHERE TaskID = @TaskID;

    -- Admin: all statuses always
    IF @Role = 'Admin'
    BEGIN
        SELECT StatusID, StatusName, IsClosingStatus, SortOrder
        FROM tbl_StatusMaster
        WHERE IsActive = 1
        ORDER BY SortOrder;
        RETURN;
    END

    -- No approvals: all statuses minus "Sent for Approval"
    IF @HasApprovals = 0
    BEGIN
        SELECT StatusID, StatusName, IsClosingStatus, SortOrder
        FROM tbl_StatusMaster
        WHERE IsActive = 1 AND StatusName != 'Sent for Approval'
        ORDER BY SortOrder;
        RETURN;
    END

    -- Has approvals + task is "Sent for Approval": dropdown locked (return only current status)
    IF @CurrentStatus = 'Sent for Approval'
    BEGIN
        SELECT StatusID, StatusName, IsClosingStatus, SortOrder
        FROM tbl_StatusMaster
        WHERE IsActive = 1 AND StatusName = 'Sent for Approval'
        ORDER BY SortOrder;
        RETURN;
    END

    -- Has approvals + not yet sent: non-closing statuses (includes "Sent for Approval", excludes "Completed")
    SELECT StatusID, StatusName, IsClosingStatus, SortOrder
    FROM tbl_StatusMaster
    WHERE IsActive = 1 AND IsClosingStatus = 0
    ORDER BY SortOrder;
END
GO

-- ============================================================
-- 1g. UPDATE SP: usp_UpdateTaskStatus
-- Blocks "Completed" for approval tasks, blocks "Sent for Approval" via direct update
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_UpdateTaskStatus' AND type = 'P')
    DROP PROCEDURE usp_UpdateTaskStatus;
GO

CREATE PROCEDURE usp_UpdateTaskStatus
    @TaskID INT,
    @Status NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate status exists and is active
    IF NOT EXISTS (SELECT 1 FROM tbl_StatusMaster WHERE StatusName = @Status AND IsActive = 1)
    BEGIN
        RAISERROR('Invalid status value.', 16, 1);
        RETURN;
    END

    -- Block "Sent for Approval" via direct status update (must use usp_TA_SubmitForApproval)
    IF @Status = 'Sent for Approval'
    BEGIN
        RAISERROR('Use the Submit for Approval action instead.', 16, 1);
        RETURN;
    END

    -- Note: "Completed" blocking for approval tasks is handled in C# (allows admin/approvers through)

    UPDATE tbl_Tasks SET Status = @Status WHERE TaskID = @TaskID;
END
GO

-- ============================================================
-- 1h. UPDATE SP: usp_TA_InsertApprovals
-- Explicitly set ApprovalStatus = 'Pending' in INSERT
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_TA_InsertApprovals' AND type = 'P')
    DROP PROCEDURE usp_TA_InsertApprovals;
GO

CREATE PROCEDURE usp_TA_InsertApprovals
    @TaskID INT,
    @Approvals NVARCHAR(MAX)  -- format: "Level:RoleID:EmployeeID,Level:RoleID:EmployeeID,..."
AS
BEGIN
    SET NOCOUNT ON;

    -- Clear existing approvals for this task
    DELETE FROM tbl_TaskApprovals WHERE TaskID = @TaskID;

    IF @Approvals IS NULL OR LEN(LTRIM(RTRIM(@Approvals))) = 0
        RETURN;

    DECLARE @Entry NVARCHAR(100);
    DECLARE @Pos INT;
    DECLARE @Level INT, @RoleID INT, @EmpID INT;
    DECLARE @Part1Pos INT, @Part2Pos INT;

    WHILE LEN(@Approvals) > 0
    BEGIN
        SET @Pos = CHARINDEX(',', @Approvals);
        IF @Pos = 0
        BEGIN
            SET @Entry = @Approvals;
            SET @Approvals = '';
        END
        ELSE
        BEGIN
            SET @Entry = LEFT(@Approvals, @Pos - 1);
            SET @Approvals = SUBSTRING(@Approvals, @Pos + 1, LEN(@Approvals));
        END

        -- Parse "Level:RoleID:EmployeeID"
        SET @Part1Pos = CHARINDEX(':', @Entry);
        SET @Level = CAST(LEFT(@Entry, @Part1Pos - 1) AS INT);
        SET @Entry = SUBSTRING(@Entry, @Part1Pos + 1, LEN(@Entry));

        SET @Part2Pos = CHARINDEX(':', @Entry);
        SET @RoleID = CASE WHEN LEFT(@Entry, @Part2Pos - 1) = '' THEN NULL
                           ELSE CAST(LEFT(@Entry, @Part2Pos - 1) AS INT) END;
        SET @EmpID = CAST(SUBSTRING(@Entry, @Part2Pos + 1, LEN(@Entry)) AS INT);

        INSERT INTO tbl_TaskApprovals (TaskID, ApprovalLevel, RoleID, ApproverEmployeeID, ApprovalStatus)
        VALUES (@TaskID, @Level, @RoleID, @EmpID, 'Pending');
    END
END
GO

PRINT 'Approval Chain Migration completed successfully.';
