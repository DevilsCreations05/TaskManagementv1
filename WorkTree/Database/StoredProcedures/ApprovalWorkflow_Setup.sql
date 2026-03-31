-- ============================================================
-- Approval Workflow & Status Master Setup
-- Tables: tbl_StatusMaster, tbl_TaskApprovals
-- SPs: usp_SM_*, usp_TA_InsertApprovals, usp_TA_GetTaskApprovals, usp_TA_GetAllowedStatuses
-- ============================================================

-- 1. tbl_StatusMaster
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_StatusMaster')
BEGIN
    CREATE TABLE tbl_StatusMaster (
        StatusID INT IDENTITY(1,1) PRIMARY KEY,
        StatusName NVARCHAR(100) NOT NULL,
        IsClosingStatus BIT DEFAULT 0,
        SortOrder INT DEFAULT 0,
        IsActive BIT DEFAULT 1,
        CreatedDate DATETIME DEFAULT GETDATE(),
        CONSTRAINT UQ_StatusName UNIQUE (StatusName)
    );

    -- Seed data
    INSERT INTO tbl_StatusMaster (StatusName, IsClosingStatus, SortOrder) VALUES
        ('Not Started', 0, 10),
        ('In Progress', 0, 20),
        ('On Hold', 0, 30),
        ('QA Review', 0, 40),
        ('Completed', 1, 50);

    PRINT 'tbl_StatusMaster created and seeded.';
END
ELSE
    PRINT 'tbl_StatusMaster already exists.';
GO

-- 2. tbl_TaskApprovals
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_TaskApprovals')
BEGIN
    CREATE TABLE tbl_TaskApprovals (
        TaskApprovalID INT IDENTITY(1,1) PRIMARY KEY,
        TaskID INT NOT NULL,
        ApprovalLevel INT NOT NULL,
        RoleID INT NULL,
        ApproverEmployeeID INT NOT NULL,
        IsActive BIT DEFAULT 1,
        CreatedDate DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_TaskApproval_Task FOREIGN KEY (TaskID) REFERENCES tbl_Tasks(TaskID),
        CONSTRAINT FK_TaskApproval_Employee FOREIGN KEY (ApproverEmployeeID) REFERENCES tbl_Employees(EmployeeID)
    );

    PRINT 'tbl_TaskApprovals created.';
END
ELSE
    PRINT 'tbl_TaskApprovals already exists.';
GO

-- ============================================================
-- 3. SP: usp_SM_GetStatuses
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_SM_GetStatuses' AND type = 'P')
    DROP PROCEDURE usp_SM_GetStatuses;
GO

CREATE PROCEDURE usp_SM_GetStatuses
    @ShowAll BIT = 0  -- 1 = admin (include inactive), 0 = active only
AS
BEGIN
    SET NOCOUNT ON;
    IF @ShowAll = 1
        SELECT StatusID, StatusName, IsClosingStatus, SortOrder, IsActive
        FROM tbl_StatusMaster
        ORDER BY SortOrder;
    ELSE
        SELECT StatusID, StatusName, IsClosingStatus, SortOrder, IsActive
        FROM tbl_StatusMaster
        WHERE IsActive = 1
        ORDER BY SortOrder;
END
GO

-- ============================================================
-- 4. SP: usp_SM_UpsertStatus
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_SM_UpsertStatus' AND type = 'P')
    DROP PROCEDURE usp_SM_UpsertStatus;
GO

CREATE PROCEDURE usp_SM_UpsertStatus
    @StatusID INT = NULL,
    @StatusName NVARCHAR(100),
    @IsClosingStatus BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    -- Check for duplicate name (excluding current record)
    IF EXISTS (
        SELECT 1 FROM tbl_StatusMaster
        WHERE StatusName = @StatusName AND (@StatusID IS NULL OR StatusID != @StatusID)
    )
    BEGIN
        SELECT 0 AS Success, 'A status with this name already exists.' AS Message;
        RETURN;
    END

    IF @StatusID IS NULL
    BEGIN
        -- Insert: set SortOrder to max + 10
        DECLARE @MaxSort INT;
        SELECT @MaxSort = ISNULL(MAX(SortOrder), 0) FROM tbl_StatusMaster;

        INSERT INTO tbl_StatusMaster (StatusName, IsClosingStatus, SortOrder)
        VALUES (@StatusName, @IsClosingStatus, @MaxSort + 10);

        SELECT 1 AS Success, 'Status added successfully.' AS Message;
    END
    ELSE
    BEGIN
        UPDATE tbl_StatusMaster
        SET StatusName = @StatusName, IsClosingStatus = @IsClosingStatus
        WHERE StatusID = @StatusID;

        SELECT 1 AS Success, 'Status updated successfully.' AS Message;
    END
END
GO

-- ============================================================
-- 5. SP: usp_SM_ReorderStatuses
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_SM_ReorderStatuses' AND type = 'P')
    DROP PROCEDURE usp_SM_ReorderStatuses;
GO

CREATE PROCEDURE usp_SM_ReorderStatuses
    @StatusIDs NVARCHAR(MAX)  -- comma-separated StatusIDs in desired order
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Order INT = 10;
    DECLARE @ID NVARCHAR(10);
    DECLARE @Pos INT;

    WHILE LEN(@StatusIDs) > 0
    BEGIN
        SET @Pos = CHARINDEX(',', @StatusIDs);
        IF @Pos = 0
        BEGIN
            SET @ID = @StatusIDs;
            SET @StatusIDs = '';
        END
        ELSE
        BEGIN
            SET @ID = LEFT(@StatusIDs, @Pos - 1);
            SET @StatusIDs = SUBSTRING(@StatusIDs, @Pos + 1, LEN(@StatusIDs));
        END

        UPDATE tbl_StatusMaster SET SortOrder = @Order WHERE StatusID = CAST(LTRIM(RTRIM(@ID)) AS INT);
        SET @Order = @Order + 10;
    END

    SELECT 1 AS Success, 'Order updated.' AS Message;
END
GO

-- ============================================================
-- 6. SP: usp_TA_InsertApprovals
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

        INSERT INTO tbl_TaskApprovals (TaskID, ApprovalLevel, RoleID, ApproverEmployeeID)
        VALUES (@TaskID, @Level, @RoleID, @EmpID);
    END
END
GO

-- ============================================================
-- 7. SP: usp_TA_GetTaskApprovals
-- ============================================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_TA_GetTaskApprovals' AND type = 'P')
    DROP PROCEDURE usp_TA_GetTaskApprovals;
GO

CREATE PROCEDURE usp_TA_GetTaskApprovals
    @TaskID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ta.TaskApprovalID, ta.ApprovalLevel, ta.RoleID,
           r.RoleName, ta.ApproverEmployeeID, e.EmployeeName AS ApproverName
    FROM tbl_TaskApprovals ta
    INNER JOIN tbl_Employees e ON ta.ApproverEmployeeID = e.EmployeeID
    LEFT JOIN tbl_Roles r ON ta.RoleID = r.RoleID
    WHERE ta.TaskID = @TaskID AND ta.IsActive = 1
    ORDER BY ta.ApprovalLevel;
END
GO

-- ============================================================
-- 8. SP: usp_TA_GetAllowedStatuses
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
    DECLARE @IsApprover BIT = 0;

    -- Check if task has any approval rows
    IF EXISTS (SELECT 1 FROM tbl_TaskApprovals WHERE TaskID = @TaskID AND IsActive = 1)
        SET @HasApprovals = 1;

    -- Check if current employee is an approver for this task
    IF EXISTS (SELECT 1 FROM tbl_TaskApprovals
               WHERE TaskID = @TaskID AND ApproverEmployeeID = @EmployeeID AND IsActive = 1)
        SET @IsApprover = 1;

    -- Admin, no approvals defined, or user is approver → all active statuses
    IF @Role = 'Admin' OR @HasApprovals = 0 OR @IsApprover = 1
    BEGIN
        SELECT StatusID, StatusName, IsClosingStatus, SortOrder
        FROM tbl_StatusMaster
        WHERE IsActive = 1
        ORDER BY SortOrder;
    END
    ELSE
    BEGIN
        -- Assignee with approvers defined → non-closing statuses only
        SELECT StatusID, StatusName, IsClosingStatus, SortOrder
        FROM tbl_StatusMaster
        WHERE IsActive = 1 AND IsClosingStatus = 0
        ORDER BY SortOrder;
    END
END
GO

-- ============================================================
-- 9. Update usp_UpdateTaskStatus to validate against StatusMaster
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

    UPDATE tbl_Tasks SET Status = @Status WHERE TaskID = @TaskID;
END
GO

PRINT 'All Approval Workflow SPs created successfully.';
