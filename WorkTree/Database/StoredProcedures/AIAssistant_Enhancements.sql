-- =============================================
-- AI Assistant Enhancements
-- Employee Details, Org Statistics, CTC tracking
-- =============================================

-- 1. Add CTC column to tbl_Employees
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('tbl_Employees') AND name = 'CTC')
BEGIN
    ALTER TABLE tbl_Employees ADD CTC DECIMAL(12,2) NULL DEFAULT 0;
    PRINT 'Added CTC column to tbl_Employees';
END
GO

-- =============================================
-- 2. Get Employee Details with Active Tasks
-- =============================================
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'usp_AI_GetEmployeeDetails')
    DROP PROCEDURE usp_AI_GetEmployeeDetails;
GO

CREATE PROCEDURE usp_AI_GetEmployeeDetails
    @SearchName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    -- Table 0: Employee info (best match first)
    SELECT TOP 1
        e.EmployeeID,
        e.EmployeeName,
        e.Department,
        e.Email,
        e.Status,
        e.TotalPoints,
        e.DateJoined,
        ISNULL(e.CTC, 0) AS CTC,
        r.RoleName
    FROM tbl_Employees e
    LEFT JOIN tbl_UserRole ur ON e.EmployeeID = ur.EmployeeID AND ur.IsActive = 1
    LEFT JOIN tbl_Roles r ON ur.RoleID = r.RoleID
    WHERE e.EmployeeName LIKE '%' + @SearchName + '%'
    ORDER BY
        CASE WHEN e.EmployeeName = @SearchName THEN 0 ELSE 1 END,
        e.EmployeeName;

    -- Table 1: Active tasks for the matched employee
    ;WITH MatchedEmp AS (
        SELECT TOP 1 e.EmployeeID
        FROM tbl_Employees e
        WHERE e.EmployeeName LIKE '%' + @SearchName + '%'
        ORDER BY
            CASE WHEN e.EmployeeName = @SearchName THEN 0 ELSE 1 END,
            e.EmployeeName
    )
    SELECT
        t.TaskID,
        t.TaskTitle,
        t.Status,
        t.DueDate,
        t.Points,
        p.ProjectName
    FROM tbl_Tasks t
    INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
    INNER JOIN MatchedEmp me ON ta.EmployeeID = me.EmployeeID
    LEFT JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
    LEFT JOIN tbl_StatusMaster sm ON t.Status = sm.StatusName
    WHERE (sm.IsClosingStatus = 0 OR sm.IsClosingStatus IS NULL)
    ORDER BY t.DueDate ASC;
END
GO

-- =============================================
-- 3. Get Organization Statistics (Admin only)
-- =============================================
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'usp_AI_GetOrgStatistics')
    DROP PROCEDURE usp_AI_GetOrgStatistics;
GO

CREATE PROCEDURE usp_AI_GetOrgStatistics
AS
BEGIN
    SET NOCOUNT ON;

    -- Table 0: Task summary by status
    SELECT
        COUNT(*) AS TotalTasks,
        SUM(CASE WHEN t.Status = 'Not Started' THEN 1 ELSE 0 END) AS NotStarted,
        SUM(CASE WHEN t.Status = 'In Progress' THEN 1 ELSE 0 END) AS InProgress,
        SUM(CASE WHEN t.Status = 'On Hold' THEN 1 ELSE 0 END) AS OnHold,
        SUM(CASE WHEN sm.IsClosingStatus = 1 THEN 1 ELSE 0 END) AS Completed
    FROM tbl_Tasks t
    LEFT JOIN tbl_StatusMaster sm ON t.Status = sm.StatusName;

    -- Table 1: Project financials (active projects)
    SELECT
        p.ProjectName,
        p.ClientName,
        p.Status,
        ISNULL(p.Budget, 0) AS Budget,
        ISNULL(p.Income, 0) AS Income,
        ISNULL(p.Income, 0) - ISNULL(p.Budget, 0) AS Balance
    FROM tbl_ProjectMaster p
    WHERE p.IsActive = 1
    ORDER BY p.ProjectName;

    -- Table 2: Employee cost summary
    SELECT
        COUNT(*) AS TotalEmployees,
        SUM(CASE WHEN e.Status = 'Active' OR CAST(e.Status AS VARCHAR(10)) = '1' THEN 1 ELSE 0 END) AS ActiveEmployees,
        ISNULL(SUM(CASE WHEN e.Status = 'Active' OR CAST(e.Status AS VARCHAR(10)) = '1' THEN ISNULL(e.CTC, 0) ELSE 0 END), 0) AS TotalActiveCTC
    FROM tbl_Employees e;

    -- Table 3: Financial totals
    SELECT
        ISNULL(SUM(p.Budget), 0) AS TotalBudget,
        ISNULL(SUM(p.Income), 0) AS TotalIncome,
        ISNULL(SUM(p.Income), 0) - ISNULL(SUM(p.Budget), 0) AS TotalBalance
    FROM tbl_ProjectMaster p
    WHERE p.IsActive = 1;
END
GO
