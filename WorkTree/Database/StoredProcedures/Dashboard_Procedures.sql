-- =============================================
-- Dashboard Stored Procedures
-- Prefix: usp_TS_
-- =============================================

-- =============================================
-- 1. usp_TS_GetDashboardSummary
-- Returns 6 result sets for dashboard cards + charts
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_TS_GetDashboardSummary]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_TS_GetDashboardSummary]
GO

CREATE PROCEDURE [dbo].[usp_TS_GetDashboardSummary]
    @EmployeeID INT,
    @Role VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    -- Result Set 1: Stat Cards
    IF @Role = 'Admin'
    BEGIN
        SELECT
            COUNT(*) AS TotalAssignedTasks,
            SUM(CASE WHEN t.Status = 'Not Started' THEN 1 ELSE 0 END) AS PendingTasks,
            SUM(CASE WHEN t.Status = 'In Progress' THEN 1 ELSE 0 END) AS InProgressTasks,
            SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTasks,
            SUM(CASE WHEN t.Status != 'Completed' AND t.DueDate < GETDATE() THEN 1 ELSE 0 END) AS OverdueTasks,
            (SELECT COUNT(*) FROM tbl_ProjectMaster) AS TotalProjects,
            (SELECT COUNT(*) FROM tbl_ProjectMaster WHERE Status = 'Active') AS ActiveProjects
        FROM tbl_Tasks t;
    END
    ELSE
    BEGIN
        SELECT
            COUNT(*) AS TotalAssignedTasks,
            SUM(CASE WHEN t.Status = 'Not Started' THEN 1 ELSE 0 END) AS PendingTasks,
            SUM(CASE WHEN t.Status = 'In Progress' THEN 1 ELSE 0 END) AS InProgressTasks,
            SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTasks,
            SUM(CASE WHEN t.Status != 'Completed' AND t.DueDate < GETDATE() THEN 1 ELSE 0 END) AS OverdueTasks,
            (SELECT COUNT(DISTINCT t2.ProjectName) FROM tbl_Tasks t2
             INNER JOIN tbl_TaskAssignments ta2 ON t2.TaskID = ta2.TaskID
             WHERE ta2.EmployeeID = @EmployeeID) AS TotalProjects,
            (SELECT COUNT(DISTINCT t2.ProjectName) FROM tbl_Tasks t2
             INNER JOIN tbl_TaskAssignments ta2 ON t2.TaskID = ta2.TaskID
             INNER JOIN tbl_ProjectMaster p2 ON t2.ProjectName = CAST(p2.ProjectID AS VARCHAR(50))
             WHERE ta2.EmployeeID = @EmployeeID AND p2.Status = 'Active') AS ActiveProjects
        FROM tbl_Tasks t
        INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
        WHERE ta.EmployeeID = @EmployeeID;
    END

    -- Result Set 2: Task Completion Trend (last 30 days)
    ;WITH DateRange AS (
        SELECT CAST(DATEADD(DAY, -29, GETDATE()) AS DATE) AS DateVal
        UNION ALL
        SELECT DATEADD(DAY, 1, DateVal)
        FROM DateRange
        WHERE DateVal < CAST(GETDATE() AS DATE)
    )
    SELECT
        dr.DateVal AS TrendDate,
        ISNULL(completed.CompletedCount, 0) AS CompletedCount,
        ISNULL(assigned.AssignedCount, 0) AS AssignedCount
    FROM DateRange dr
    LEFT JOIN (
        SELECT CAST(ta.AssignedDate AS DATE) AS AssignDate, COUNT(*) AS AssignedCount
        FROM tbl_TaskAssignments ta
        WHERE (@Role = 'Admin' OR ta.EmployeeID = @EmployeeID)
          AND ta.AssignedDate >= DATEADD(DAY, -29, GETDATE())
        GROUP BY CAST(ta.AssignedDate AS DATE)
    ) assigned ON dr.DateVal = assigned.AssignDate
    LEFT JOIN (
        SELECT CAST(t.DueDate AS DATE) AS CompDate, COUNT(*) AS CompletedCount
        FROM tbl_Tasks t
        INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
        WHERE t.Status = 'Completed'
          AND (@Role = 'Admin' OR ta.EmployeeID = @EmployeeID)
          AND t.DueDate >= DATEADD(DAY, -29, GETDATE())
        GROUP BY CAST(t.DueDate AS DATE)
    ) completed ON dr.DateVal = completed.CompDate
    ORDER BY dr.DateVal
    OPTION (MAXRECURSION 31);

    -- Result Set 3: Task Status Distribution
    IF @Role = 'Admin'
    BEGIN
        SELECT t.Status, COUNT(*) AS TaskCount
        FROM tbl_Tasks t
        GROUP BY t.Status;
    END
    ELSE
    BEGIN
        SELECT t.Status, COUNT(*) AS TaskCount
        FROM tbl_Tasks t
        INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
        WHERE ta.EmployeeID = @EmployeeID
        GROUP BY t.Status;
    END

    -- Result Set 4: Work Hours Last 14 Days
    SELECT
        dws.WorkDate,
        SUM(dws.TotalMinutes) AS TotalMinutes
    FROM tbl_DailyWorkStatus dws
    WHERE dws.EmployeeID = @EmployeeID
      AND dws.WorkDate >= DATEADD(DAY, -13, CAST(GETDATE() AS DATE))
      AND dws.Status = 'Submitted'
    GROUP BY dws.WorkDate
    ORDER BY dws.WorkDate;

    -- Result Set 5: Workload by Employee (Admin only, top 10)
    IF @Role = 'Admin'
    BEGIN
        SELECT TOP 10
            e.EmployeeName,
            SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) AS ActiveTaskCount,
            SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTaskCount
        FROM tbl_Employees e
        INNER JOIN tbl_TaskAssignments ta ON e.EmployeeID = ta.EmployeeID
        INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
        WHERE e.Status = 'Active'
        GROUP BY e.EmployeeName
        ORDER BY ActiveTaskCount DESC;
    END
    ELSE
    BEGIN
        -- Non-admin: return empty set with same schema
        SELECT TOP 0
            '' AS EmployeeName,
            0 AS ActiveTaskCount,
            0 AS CompletedTaskCount;
    END

    -- Result Set 6: Project Progress (top 10 active projects)
    IF @Role = 'Admin'
    BEGIN
        SELECT TOP 10
            p.ProjectName,
            COUNT(t.TaskID) AS TotalTasks,
            SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTasks,
            SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) AS PendingTasks,
            CASE WHEN COUNT(t.TaskID) > 0
                THEN CAST(ROUND(SUM(CASE WHEN t.Status = 'Completed' THEN 1.0 ELSE 0 END) / COUNT(t.TaskID) * 100, 0) AS INT)
                ELSE 0
            END AS ProgressPercent
        FROM tbl_ProjectMaster p
        INNER JOIN tbl_Tasks t ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
        WHERE p.Status = 'Active'
        GROUP BY p.ProjectName
        ORDER BY PendingTasks DESC;
    END
    ELSE
    BEGIN
        SELECT TOP 10
            p.ProjectName,
            COUNT(t.TaskID) AS TotalTasks,
            SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTasks,
            SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) AS PendingTasks,
            CASE WHEN COUNT(t.TaskID) > 0
                THEN CAST(ROUND(SUM(CASE WHEN t.Status = 'Completed' THEN 1.0 ELSE 0 END) / COUNT(t.TaskID) * 100, 0) AS INT)
                ELSE 0
            END AS ProgressPercent
        FROM tbl_ProjectMaster p
        INNER JOIN tbl_Tasks t ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
        INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
        WHERE ta.EmployeeID = @EmployeeID
        GROUP BY p.ProjectName
        ORDER BY PendingTasks DESC;
    END
END
GO

PRINT 'Procedure usp_TS_GetDashboardSummary created.';
GO

-- =============================================
-- 2. usp_TS_GetProjectsWithTaskCounts
-- Returns project cards with task count breakdown
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_TS_GetProjectsWithTaskCounts]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_TS_GetProjectsWithTaskCounts]
GO

CREATE PROCEDURE [dbo].[usp_TS_GetProjectsWithTaskCounts]
    @EmployeeID INT,
    @Role VARCHAR(50),
    @PageNumber INT = 1,
    @PageSize INT = 6
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

    -- Project cards with task counts
    IF @Role = 'Admin'
    BEGIN
        SELECT
            p.ProjectID,
            p.ProjectName,
            p.ClientName,
            COUNT(t.TaskID) AS TotalTasks,
            SUM(CASE WHEN t.Status = 'Not Started' THEN 1 ELSE 0 END) AS PendingTasks,
            SUM(CASE WHEN t.Status = 'In Progress' THEN 1 ELSE 0 END) AS InProgressTasks,
            SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTasks,
            SUM(CASE WHEN t.Status != 'Completed' AND t.DueDate < GETDATE() THEN 1 ELSE 0 END) AS OverdueTasks,
            MAX(t.DueDate) AS LatestDueDate
        FROM tbl_ProjectMaster p
        INNER JOIN tbl_Tasks t ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
        WHERE p.Status = 'Active'
        GROUP BY p.ProjectID, p.ProjectName, p.ClientName
        HAVING SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) > 0
        ORDER BY SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Total count
        SELECT COUNT(*) AS TotalCount
        FROM (
            SELECT p.ProjectID
            FROM tbl_ProjectMaster p
            INNER JOIN tbl_Tasks t ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
            WHERE p.Status = 'Active'
            GROUP BY p.ProjectID
            HAVING SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) > 0
        ) sub;
    END
    ELSE
    BEGIN
        SELECT
            p.ProjectID,
            p.ProjectName,
            p.ClientName,
            COUNT(t.TaskID) AS TotalTasks,
            SUM(CASE WHEN t.Status = 'Not Started' THEN 1 ELSE 0 END) AS PendingTasks,
            SUM(CASE WHEN t.Status = 'In Progress' THEN 1 ELSE 0 END) AS InProgressTasks,
            SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTasks,
            SUM(CASE WHEN t.Status != 'Completed' AND t.DueDate < GETDATE() THEN 1 ELSE 0 END) AS OverdueTasks,
            MAX(t.DueDate) AS LatestDueDate
        FROM tbl_ProjectMaster p
        INNER JOIN tbl_Tasks t ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
        INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
        WHERE ta.EmployeeID = @EmployeeID
        GROUP BY p.ProjectID, p.ProjectName, p.ClientName
        HAVING SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) > 0
        ORDER BY SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) DESC
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Total count
        SELECT COUNT(*) AS TotalCount
        FROM (
            SELECT p.ProjectID
            FROM tbl_ProjectMaster p
            INNER JOIN tbl_Tasks t ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
            INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
            WHERE ta.EmployeeID = @EmployeeID
            GROUP BY p.ProjectID
            HAVING SUM(CASE WHEN t.Status != 'Completed' THEN 1 ELSE 0 END) > 0
        ) sub;
    END
END
GO

PRINT 'Procedure usp_TS_GetProjectsWithTaskCounts created.';
GO

-- =============================================
-- 3. usp_TS_GetTasksByProjectPaged
-- Returns paginated tasks for a specific project (drill-down)
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_TS_GetTasksByProjectPaged]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_TS_GetTasksByProjectPaged]
GO

CREATE PROCEDURE [dbo].[usp_TS_GetTasksByProjectPaged]
    @ProjectID INT,
    @EmployeeID INT,
    @Role VARCHAR(50),
    @PageNumber INT = 1,
    @PageSize INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @ProjectIDStr VARCHAR(50) = CAST(@ProjectID AS VARCHAR(50));

    -- Paginated tasks
    SELECT
        t.TaskID,
        t.TaskTitle,
        t.Description,
        ISNULL(t.Points, 0) AS Points,
        t.DueDate,
        t.Status,
        e.EmployeeName AS AssignedEmployeeName,
        ta.AssignedDate
    FROM tbl_Tasks t
    INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
    INNER JOIN tbl_Employees e ON ta.EmployeeID = e.EmployeeID
    WHERE t.ProjectName = @ProjectIDStr
      AND (@Role = 'Admin' OR ta.EmployeeID = @EmployeeID)
    ORDER BY
        CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END,
        t.DueDate ASC,
        t.TaskID DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Total count
    SELECT COUNT(*) AS TotalCount
    FROM tbl_Tasks t
    INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
    WHERE t.ProjectName = @ProjectIDStr
      AND (@Role = 'Admin' OR ta.EmployeeID = @EmployeeID);
END
GO

PRINT 'Procedure usp_TS_GetTasksByProjectPaged created.';
GO
