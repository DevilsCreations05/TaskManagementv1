-- =============================================
-- Daily Work Status Feature - Stored Procedures
-- =============================================

-- =============================================
-- Procedure: usp_GetDailyWorkStatus
-- Retrieves work status for a specific employee and date
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetDailyWorkStatus]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetDailyWorkStatus]
GO

CREATE PROCEDURE [dbo].[usp_GetDailyWorkStatus]
    @EmployeeID INT,
    @WorkDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Return header
    SELECT
        ws.WorkStatusID,
        ws.EmployeeID,
        ws.WorkDate,
        CONVERT(VARCHAR(5), ws.FromTime, 108) AS FromTime,
        CONVERT(VARCHAR(5), ws.ToTime, 108) AS ToTime,
        ws.TotalMinutes,
        ws.Status,
        ws.Remarks,
        ws.CreatedDate,
        ws.ModifiedDate
    FROM tbl_DailyWorkStatus ws
    WHERE ws.EmployeeID = @EmployeeID AND ws.WorkDate = @WorkDate;

    -- Return details
    SELECT
        d.WorkStatusDetailID,
        d.WorkStatusID,
        d.TaskAssignmentID,
        d.TaskID,
        d.ProjectID,
        d.WorkDescription,
        d.TimeSpentMinutes,
        CONVERT(VARCHAR(5), d.FromTime, 108) AS FromTime,
        CONVERT(VARCHAR(5), d.ToTime, 108) AS ToTime,
        d.IsAutoFilled,
        d.IsPendingTask,
        d.SortOrder,
        ISNULL(t.TaskTitle, '') AS TaskTitle,
        ISNULL(p.ProjectName, '') AS ProjectName
    FROM tbl_WorkStatusDetails d
    INNER JOIN tbl_DailyWorkStatus ws ON d.WorkStatusID = ws.WorkStatusID
    LEFT JOIN tbl_Tasks t ON d.TaskID = t.TaskID
    LEFT JOIN tbl_ProjectMaster p ON d.ProjectID = p.ProjectID
    WHERE ws.EmployeeID = @EmployeeID AND ws.WorkDate = @WorkDate
    ORDER BY d.SortOrder, d.FromTime;
END
GO

PRINT 'Procedure usp_GetDailyWorkStatus created.';
GO

-- =============================================
-- Procedure: usp_GetAssignedTasksForAutoFill
-- Gets assigned tasks for auto-filling the daily work status
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetAssignedTasksForAutoFill]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetAssignedTasksForAutoFill]
GO

CREATE PROCEDURE [dbo].[usp_GetAssignedTasksForAutoFill]
    @EmployeeID INT,
    @WorkDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ta.TaskAssignmentID,
        t.TaskID,
        p.ProjectID,
        t.TaskTitle,
        t.Description,
        ISNULL(t.Points, 1) AS Points,
        t.DueDate,
        t.Status,
        p.ProjectName,
        -- Calculate priority score based on points and due date proximity
        (ISNULL(t.Points, 1) * 10) +
        CASE
            WHEN DATEDIFF(day, @WorkDate, t.DueDate) <= 0 THEN 100 -- Overdue or due today
            WHEN DATEDIFF(day, @WorkDate, t.DueDate) <= 2 THEN 50  -- Due in 2 days
            WHEN DATEDIFF(day, @WorkDate, t.DueDate) <= 7 THEN 20  -- Due this week
            ELSE 0
        END AS PriorityScore
    FROM tbl_TaskAssignments ta
    INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
    INNER JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
    WHERE ta.EmployeeID = @EmployeeID
      AND t.Status IN ('Not Started', 'In Progress')
      AND p.IsActive = 1
    ORDER BY PriorityScore DESC, t.DueDate ASC;
END
GO

PRINT 'Procedure usp_GetAssignedTasksForAutoFill created.';
GO

-- =============================================
-- Procedure: usp_GetPendingTasksSuggestions
-- Gets pending tasks from past days as suggestions
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetPendingTasksSuggestions]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetPendingTasksSuggestions]
GO

CREATE PROCEDURE [dbo].[usp_GetPendingTasksSuggestions]
    @EmployeeID INT,
    @WorkDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Get tasks that are overdue (past due date)
    SELECT
        ta.TaskAssignmentID,
        t.TaskID,
        p.ProjectID,
        t.TaskTitle,
        t.Description,
        ISNULL(t.Points, 1) AS Points,
        t.DueDate,
        t.Status,
        p.ProjectName,
        ta.AssignedDate,
        DATEDIFF(day, t.DueDate, @WorkDate) AS DaysOverdue
    FROM tbl_TaskAssignments ta
    INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
    INNER JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
    WHERE ta.EmployeeID = @EmployeeID
      AND t.Status IN ('Not Started', 'In Progress')
      AND t.DueDate < @WorkDate -- Overdue tasks only
      AND p.IsActive = 1
    ORDER BY t.DueDate ASC, t.Points DESC;
END
GO

PRINT 'Procedure usp_GetPendingTasksSuggestions created.';
GO

-- =============================================
-- Procedure: usp_SaveDailyWorkStatus
-- Saves/updates the daily work status
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_SaveDailyWorkStatus]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_SaveDailyWorkStatus]
GO

CREATE PROCEDURE [dbo].[usp_SaveDailyWorkStatus]
    @EmployeeID INT,
    @WorkDate DATE,
    @FromTime VARCHAR(10),  -- Accept as VARCHAR to avoid conversion issues
    @ToTime VARCHAR(10),    -- Accept as VARCHAR to avoid conversion issues
    @TotalMinutes INT,
    @Status VARCHAR(20),
    @Remarks NVARCHAR(500),
    @CreatedBy INT,
    @Details NVARCHAR(MAX) -- JSON array of details
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    BEGIN TRY
        DECLARE @WorkStatusID INT;
        DECLARE @FromTimeValue TIME = TRY_CAST(@FromTime AS TIME);
        DECLARE @ToTimeValue TIME = TRY_CAST(@ToTime AS TIME);

        -- Check if record exists
        SELECT @WorkStatusID = WorkStatusID
        FROM tbl_DailyWorkStatus
        WHERE EmployeeID = @EmployeeID AND WorkDate = @WorkDate;

        IF @WorkStatusID IS NULL
        BEGIN
            -- Insert new record
            INSERT INTO tbl_DailyWorkStatus
                (EmployeeID, WorkDate, FromTime, ToTime, TotalMinutes, Status, Remarks, CreatedBy)
            VALUES
                (@EmployeeID, @WorkDate, @FromTimeValue, @ToTimeValue, @TotalMinutes, @Status, @Remarks, @CreatedBy);

            SET @WorkStatusID = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            -- Update existing record
            UPDATE tbl_DailyWorkStatus
            SET FromTime = @FromTimeValue,
                ToTime = @ToTimeValue,
                TotalMinutes = @TotalMinutes,
                Status = @Status,
                Remarks = @Remarks,
                ModifiedDate = GETDATE(),
                ModifiedBy = @CreatedBy
            WHERE WorkStatusID = @WorkStatusID;

            -- Delete existing details
            DELETE FROM tbl_WorkStatusDetails WHERE WorkStatusID = @WorkStatusID;
        END

        -- Insert details from JSON
        INSERT INTO tbl_WorkStatusDetails
            (WorkStatusID, TaskAssignmentID, TaskID, ProjectID, WorkDescription,
             TimeSpentMinutes, FromTime, ToTime, IsAutoFilled, IsPendingTask, SortOrder)
        SELECT
            @WorkStatusID,
            NULLIF(CAST(JSON_VALUE(value, '$.TaskAssignmentID') AS INT), 0),
            NULLIF(CAST(JSON_VALUE(value, '$.TaskID') AS INT), 0),
            NULLIF(CAST(JSON_VALUE(value, '$.ProjectID') AS INT), 0),
            JSON_VALUE(value, '$.WorkDescription'),
            CAST(JSON_VALUE(value, '$.TimeSpentMinutes') AS INT),
            TRY_CAST(JSON_VALUE(value, '$.FromTime') AS TIME),
            TRY_CAST(JSON_VALUE(value, '$.ToTime') AS TIME),
            ISNULL(CAST(JSON_VALUE(value, '$.IsAutoFilled') AS BIT), 0),
            ISNULL(CAST(JSON_VALUE(value, '$.IsPendingTask') AS BIT), 0),
            ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
        FROM OPENJSON(@Details);

        COMMIT TRANSACTION;
        SELECT @WorkStatusID AS WorkStatusID, 'Success' AS Result;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        SELECT 0 AS WorkStatusID, ERROR_MESSAGE() AS Result;
    END CATCH
END
GO

PRINT 'Procedure usp_SaveDailyWorkStatus created.';
GO

-- =============================================
-- Procedure: usp_GetUserWorkStatusReport
-- Gets work status report for a user
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetUserWorkStatusReport]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetUserWorkStatusReport]
GO

CREATE PROCEDURE [dbo].[usp_GetUserWorkStatusReport]
    @EmployeeID INT,
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @PageIndex INT = 0,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    -- Default to last 30 days if dates not provided
    IF @StartDate IS NULL SET @StartDate = DATEADD(day, -30, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();

    -- Total count
    SELECT COUNT(*) AS TotalRecords
    FROM tbl_DailyWorkStatus
    WHERE EmployeeID = @EmployeeID
      AND WorkDate BETWEEN @StartDate AND @EndDate;

    -- Paged data
    SELECT
        ws.WorkStatusID,
        ws.EmployeeID,
        ws.WorkDate,
        CONVERT(VARCHAR(5), ws.FromTime, 108) AS FromTime,
        CONVERT(VARCHAR(5), ws.ToTime, 108) AS ToTime,
        ws.TotalMinutes,
        ws.Status,
        ws.Remarks,
        (SELECT COUNT(*) FROM tbl_WorkStatusDetails WHERE WorkStatusID = ws.WorkStatusID) AS TaskCount,
        e.EmployeeName
    FROM tbl_DailyWorkStatus ws
    INNER JOIN tbl_Employees e ON ws.EmployeeID = e.EmployeeID
    WHERE ws.EmployeeID = @EmployeeID
      AND ws.WorkDate BETWEEN @StartDate AND @EndDate
    ORDER BY ws.WorkDate DESC
    OFFSET (@PageIndex * @PageSize) ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

PRINT 'Procedure usp_GetUserWorkStatusReport created.';
GO

-- =============================================
-- Procedure: usp_GetAdminWorkStatusReport
-- Gets work status report for all users (admin view)
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetAdminWorkStatusReport]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetAdminWorkStatusReport]
GO

CREATE PROCEDURE [dbo].[usp_GetAdminWorkStatusReport]
    @EmployeeID INT = NULL, -- NULL for all employees
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @Status VARCHAR(20) = NULL,
    @PageIndex INT = 0,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NULL SET @StartDate = DATEADD(day, -30, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();

    -- Total count
    SELECT COUNT(*) AS TotalRecords
    FROM tbl_DailyWorkStatus ws
    WHERE (@EmployeeID IS NULL OR ws.EmployeeID = @EmployeeID)
      AND ws.WorkDate BETWEEN @StartDate AND @EndDate
      AND (@Status IS NULL OR @Status = '' OR ws.Status = @Status);

    -- Paged data
    SELECT
        ws.WorkStatusID,
        ws.EmployeeID,
        ws.WorkDate,
        CONVERT(VARCHAR(5), ws.FromTime, 108) AS FromTime,
        CONVERT(VARCHAR(5), ws.ToTime, 108) AS ToTime,
        ws.TotalMinutes,
        ws.Status,
        ws.Remarks,
        (SELECT COUNT(*) FROM tbl_WorkStatusDetails WHERE WorkStatusID = ws.WorkStatusID) AS TaskCount,
        e.EmployeeName,
        e.Department
    FROM tbl_DailyWorkStatus ws
    INNER JOIN tbl_Employees e ON ws.EmployeeID = e.EmployeeID
    WHERE (@EmployeeID IS NULL OR ws.EmployeeID = @EmployeeID)
      AND ws.WorkDate BETWEEN @StartDate AND @EndDate
      AND (@Status IS NULL OR @Status = '' OR ws.Status = @Status)
    ORDER BY ws.WorkDate DESC, e.EmployeeName
    OFFSET (@PageIndex * @PageSize) ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

PRINT 'Procedure usp_GetAdminWorkStatusReport created.';
GO

-- =============================================
-- Procedure: usp_GetUserWorkSettings
-- Gets user's work settings
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetUserWorkSettings]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetUserWorkSettings]
GO

CREATE PROCEDURE [dbo].[usp_GetUserWorkSettings]
    @EmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Return settings or defaults
    IF EXISTS (SELECT 1 FROM tbl_UserWorkSettings WHERE EmployeeID = @EmployeeID)
    BEGIN
        SELECT
            s.SettingID,
            s.EmployeeID,
            CONVERT(VARCHAR(5), s.DefaultFromTime, 108) AS DefaultFromTime,
            CONVERT(VARCHAR(5), s.DefaultToTime, 108) AS DefaultToTime,
            s.DefaultWorkingMinutes,
            s.BreakMinutes
        FROM tbl_UserWorkSettings s
        WHERE s.EmployeeID = @EmployeeID;
    END
    ELSE
    BEGIN
        -- Return defaults from admin settings
        SELECT
            0 AS SettingID,
            @EmployeeID AS EmployeeID,
            ISNULL((SELECT SettingValue FROM tbl_AdminWorkStatusSettings WHERE SettingKey = 'DefaultFromTime'), '09:00') AS DefaultFromTime,
            ISNULL((SELECT SettingValue FROM tbl_AdminWorkStatusSettings WHERE SettingKey = 'DefaultToTime'), '18:00') AS DefaultToTime,
            480 AS DefaultWorkingMinutes,
            60 AS BreakMinutes;
    END
END
GO

PRINT 'Procedure usp_GetUserWorkSettings created.';
GO

-- =============================================
-- Procedure: usp_SaveUserWorkSettings
-- Saves user's work settings
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_SaveUserWorkSettings]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_SaveUserWorkSettings]
GO

CREATE PROCEDURE [dbo].[usp_SaveUserWorkSettings]
    @EmployeeID INT,
    @DefaultFromTime VARCHAR(10),  -- Accept as VARCHAR to avoid conversion issues
    @DefaultToTime VARCHAR(10),    -- Accept as VARCHAR to avoid conversion issues
    @DefaultWorkingMinutes INT,
    @BreakMinutes INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FromTimeValue TIME = TRY_CAST(@DefaultFromTime AS TIME);
    DECLARE @ToTimeValue TIME = TRY_CAST(@DefaultToTime AS TIME);

    IF EXISTS (SELECT 1 FROM tbl_UserWorkSettings WHERE EmployeeID = @EmployeeID)
    BEGIN
        UPDATE tbl_UserWorkSettings
        SET DefaultFromTime = @FromTimeValue,
            DefaultToTime = @ToTimeValue,
            DefaultWorkingMinutes = @DefaultWorkingMinutes,
            BreakMinutes = @BreakMinutes,
            ModifiedDate = GETDATE()
        WHERE EmployeeID = @EmployeeID;
    END
    ELSE
    BEGIN
        INSERT INTO tbl_UserWorkSettings (EmployeeID, DefaultFromTime, DefaultToTime, DefaultWorkingMinutes, BreakMinutes)
        VALUES (@EmployeeID, @FromTimeValue, @ToTimeValue, @DefaultWorkingMinutes, @BreakMinutes);
    END

    SELECT 'Success' AS Result;
END
GO

PRINT 'Procedure usp_SaveUserWorkSettings created.';
GO

-- =============================================
-- Procedure: usp_GetAdminWorkStatusSettings
-- Gets admin settings
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetAdminWorkStatusSettings]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetAdminWorkStatusSettings]
GO

CREATE PROCEDURE [dbo].[usp_GetAdminWorkStatusSettings]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT SettingKey, SettingValue, DataType, Description
    FROM tbl_AdminWorkStatusSettings
    WHERE IsActive = 1;
END
GO

PRINT 'Procedure usp_GetAdminWorkStatusSettings created.';
GO

-- =============================================
-- Procedure: usp_CheckEditPermission
-- Checks if a work status entry can be edited
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_CheckEditPermission]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_CheckEditPermission]
GO

CREATE PROCEDURE [dbo].[usp_CheckEditPermission]
    @EmployeeID INT,
    @WorkDate DATE,
    @UserRole VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @EditableDays INT;
    DECLARE @CurrentStatus VARCHAR(20);

    SELECT @EditableDays = CAST(SettingValue AS INT)
    FROM tbl_AdminWorkStatusSettings
    WHERE SettingKey = 'EditablePastDays';

    IF @EditableDays IS NULL SET @EditableDays = 2;

    -- Check current status of the entry
    SELECT @CurrentStatus = Status
    FROM tbl_DailyWorkStatus
    WHERE EmployeeID = @EmployeeID AND WorkDate = @WorkDate;

    -- Admin can always edit
    IF @UserRole = 'Admin'
    BEGIN
        SELECT 1 AS CanEdit, 'Admin override' AS Reason;
        RETURN;
    END

    -- Check if already submitted (user cannot edit submitted entries)
    IF @CurrentStatus = 'Submitted'
    BEGIN
        SELECT 0 AS CanEdit, 'Entry has been submitted and cannot be edited' AS Reason;
        RETURN;
    END

    -- Check if within editable window
    DECLARE @DaysAgo INT = DATEDIFF(day, @WorkDate, GETDATE());

    IF @DaysAgo < 0
    BEGIN
        SELECT 0 AS CanEdit, 'Cannot enter work status for future dates' AS Reason;
    END
    ELSE IF @DaysAgo <= @EditableDays
    BEGIN
        SELECT 1 AS CanEdit, 'Within editable window' AS Reason;
    END
    ELSE
    BEGIN
        SELECT 0 AS CanEdit, CONCAT('Entry is ', @DaysAgo, ' days old. Only last ', @EditableDays, ' days are editable.') AS Reason;
    END
END
GO

PRINT 'Procedure usp_CheckEditPermission created.';
GO

-- =============================================
-- Procedure: usp_GetActiveProjectsForWorkStatus
-- Gets active projects for dropdown
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetActiveProjectsForWorkStatus]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetActiveProjectsForWorkStatus]
GO

CREATE PROCEDURE [dbo].[usp_GetActiveProjectsForWorkStatus]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ProjectID, ProjectName
    FROM tbl_ProjectMaster
    WHERE IsActive = 1
    ORDER BY ProjectName;
END
GO

PRINT 'Procedure usp_GetActiveProjectsForWorkStatus created.';
GO

-- =============================================
-- Procedure: usp_GetTasksByProject
-- Gets tasks for a specific project
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetTasksByProject]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetTasksByProject]
GO

CREATE PROCEDURE [dbo].[usp_GetTasksByProject]
    @ProjectID INT,
    @EmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DISTINCT t.TaskID, t.TaskTitle
    FROM tbl_Tasks t
    INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
    WHERE t.ProjectName = CAST(@ProjectID AS VARCHAR(50))
      AND ta.EmployeeID = @EmployeeID
      AND t.Status IN ('Not Started', 'In Progress')
    ORDER BY t.TaskTitle;
END
GO

PRINT 'Procedure usp_GetTasksByProject created.';
GO

-- =============================================
-- Procedure: usp_GetAllEmployeesForFilter
-- Gets all employees for admin filter dropdown
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetAllEmployeesForFilter]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetAllEmployeesForFilter]
GO

CREATE PROCEDURE [dbo].[usp_GetAllEmployeesForFilter]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT EmployeeID, EmployeeName, Department
    FROM tbl_Employees
    WHERE Status = 'Active'
    ORDER BY EmployeeName;
END
GO

PRINT 'Procedure usp_GetAllEmployeesForFilter created.';
GO

-- =============================================
-- Procedure: usp_GetUserWorkStatusReport
-- Gets work status report for a specific user
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetUserWorkStatusReport]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetUserWorkStatusReport]
GO

CREATE PROCEDURE [dbo].[usp_GetUserWorkStatusReport]
    @EmployeeID INT,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Status VARCHAR(20) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    -- Set defaults for date range (last 30 days)
    IF @FromDate IS NULL SET @FromDate = DATEADD(day, -30, GETDATE());
    IF @ToDate IS NULL SET @ToDate = GETDATE();

    -- Get total count
    SELECT COUNT(*) AS TotalCount
    FROM tbl_DailyWorkStatus ws
    WHERE ws.EmployeeID = @EmployeeID
      AND ws.WorkDate BETWEEN @FromDate AND @ToDate
      AND (@Status IS NULL OR ws.Status = @Status);

    -- Get paginated records
    SELECT
        ws.WorkStatusID,
        ws.WorkDate,
        CONVERT(VARCHAR(5), ws.FromTime, 108) AS FromTime,
        CONVERT(VARCHAR(5), ws.ToTime, 108) AS ToTime,
        ws.TotalMinutes,
        ws.Status,
        ws.Remarks,
        (SELECT COUNT(*) FROM tbl_WorkStatusDetails WHERE WorkStatusID = ws.WorkStatusID) AS TaskCount,
        (SELECT ISNULL(SUM(TimeSpentMinutes), 0) FROM tbl_WorkStatusDetails WHERE WorkStatusID = ws.WorkStatusID) AS TotalAllocatedMinutes
    FROM tbl_DailyWorkStatus ws
    WHERE ws.EmployeeID = @EmployeeID
      AND ws.WorkDate BETWEEN @FromDate AND @ToDate
      AND (@Status IS NULL OR ws.Status = @Status)
    ORDER BY ws.WorkDate DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Get summary stats
    SELECT
        COUNT(*) AS TotalDays,
        ISNULL(SUM(ws.TotalMinutes), 0) AS TotalMinutes,
        ISNULL(AVG(ws.TotalMinutes), 0) AS AvgMinutesPerDay,
        COUNT(CASE WHEN ws.Status = 'Submitted' THEN 1 END) AS SubmittedCount,
        COUNT(CASE WHEN ws.Status = 'Draft' THEN 1 END) AS DraftCount
    FROM tbl_DailyWorkStatus ws
    WHERE ws.EmployeeID = @EmployeeID
      AND ws.WorkDate BETWEEN @FromDate AND @ToDate;
END
GO

PRINT 'Procedure usp_GetUserWorkStatusReport created.';
GO

-- =============================================
-- Procedure: usp_GetAdminWorkStatusReport
-- Gets work status report for all users (Admin view)
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetAdminWorkStatusReport]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetAdminWorkStatusReport]
GO

CREATE PROCEDURE [dbo].[usp_GetAdminWorkStatusReport]
    @EmployeeID INT = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Status VARCHAR(20) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    -- Set defaults for date range (last 30 days)
    IF @FromDate IS NULL SET @FromDate = DATEADD(day, -30, GETDATE());
    IF @ToDate IS NULL SET @ToDate = GETDATE();

    -- Get total count
    SELECT COUNT(*) AS TotalCount
    FROM tbl_DailyWorkStatus ws
    INNER JOIN tbl_Employees e ON ws.EmployeeID = e.EmployeeID
    WHERE ws.WorkDate BETWEEN @FromDate AND @ToDate
      AND (@EmployeeID IS NULL OR ws.EmployeeID = @EmployeeID)
      AND (@Status IS NULL OR ws.Status = @Status);

    -- Get paginated records
    SELECT
        ws.WorkStatusID,
        ws.EmployeeID,
        e.EmployeeName,
        e.Department,
        ws.WorkDate,
        CONVERT(VARCHAR(5), ws.FromTime, 108) AS FromTime,
        CONVERT(VARCHAR(5), ws.ToTime, 108) AS ToTime,
        ws.TotalMinutes,
        ws.Status,
        ws.Remarks,
        (SELECT COUNT(*) FROM tbl_WorkStatusDetails WHERE WorkStatusID = ws.WorkStatusID) AS TaskCount,
        (SELECT ISNULL(SUM(TimeSpentMinutes), 0) FROM tbl_WorkStatusDetails WHERE WorkStatusID = ws.WorkStatusID) AS TotalAllocatedMinutes
    FROM tbl_DailyWorkStatus ws
    INNER JOIN tbl_Employees e ON ws.EmployeeID = e.EmployeeID
    WHERE ws.WorkDate BETWEEN @FromDate AND @ToDate
      AND (@EmployeeID IS NULL OR ws.EmployeeID = @EmployeeID)
      AND (@Status IS NULL OR ws.Status = @Status)
    ORDER BY ws.WorkDate DESC, e.EmployeeName
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Get summary stats
    SELECT
        COUNT(DISTINCT ws.EmployeeID) AS TotalEmployees,
        COUNT(*) AS TotalEntries,
        ISNULL(SUM(ws.TotalMinutes), 0) AS TotalMinutes,
        ISNULL(AVG(ws.TotalMinutes), 0) AS AvgMinutesPerEntry,
        COUNT(CASE WHEN ws.Status = 'Submitted' THEN 1 END) AS SubmittedCount,
        COUNT(CASE WHEN ws.Status = 'Draft' THEN 1 END) AS DraftCount
    FROM tbl_DailyWorkStatus ws
    WHERE ws.WorkDate BETWEEN @FromDate AND @ToDate
      AND (@EmployeeID IS NULL OR ws.EmployeeID = @EmployeeID);
END
GO

PRINT 'Procedure usp_GetAdminWorkStatusReport created.';
GO

PRINT 'All Daily Work Status stored procedures have been created.';
GO
