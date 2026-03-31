-- =====================================================
-- Task Assignment Control - Stored Procedures
-- Page: TaskAssignmentControl.aspx
-- =====================================================

-- 1. Get projects visible to user (Admin sees all, others see projects they assigned tasks for)
IF OBJECT_ID('usp_TAC_GetProjectsForUser', 'P') IS NOT NULL
    DROP PROCEDURE usp_TAC_GetProjectsForUser;
GO

CREATE PROCEDURE [dbo].[usp_TAC_GetProjectsForUser]
    @EmployeeID INT,
    @Role VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF @Role = 'Admin'
    BEGIN
        SELECT DISTINCT p.ProjectID, p.ProjectName
        FROM tbl_ProjectMaster p
        WHERE p.IsActive = 1
        ORDER BY p.ProjectName;
    END
    ELSE
    BEGIN
        SELECT DISTINCT p.ProjectID, p.ProjectName
        FROM tbl_ProjectMaster p
        INNER JOIN tbl_Tasks t ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
        INNER JOIN tbl_TaskAssignments ta ON ta.TaskID = t.TaskID
        WHERE p.IsActive = 1
          AND ta.AssignedBy = CAST(@EmployeeID AS VARCHAR(50))
        ORDER BY p.ProjectName;
    END
END
GO

-- 2. Get tasks by project with assignee info and work status flag
IF OBJECT_ID('usp_TAC_GetTasksByProject', 'P') IS NOT NULL
    DROP PROCEDURE usp_TAC_GetTasksByProject;
GO

CREATE PROCEDURE [dbo].[usp_TAC_GetTasksByProject]
    @ProjectID INT,
    @EmployeeID INT,
    @Role VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        t.TaskID,
        t.TaskTitle,
        t.Description,
        t.Points,
        t.DueDate,
        t.Status AS TaskStatus,
        ta.AssignedBy,
        ta.TaskAssignmentID,
        ta.EmployeeID AS AssignedEmployeeID,
        e.EmployeeName AS AssignedEmployeeName,
        ta.AssignedDate,
        CASE WHEN EXISTS (
            SELECT 1 FROM tbl_WorkStatusDetails wsd
            WHERE wsd.TaskAssignmentID = ta.TaskAssignmentID
        ) THEN 1 ELSE 0 END AS HasWorkStatus
    FROM tbl_Tasks t
    INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
    INNER JOIN tbl_Employees e ON ta.EmployeeID = e.EmployeeID
    WHERE t.ProjectName = CAST(@ProjectID AS VARCHAR(50))
      AND (@Role = 'Admin' OR ta.AssignedBy = CAST(@EmployeeID AS VARCHAR(50)))
    ORDER BY t.DueDate ASC, t.TaskID DESC;
END
GO

-- 3. Get available employees for swap (excludes current assignee)
IF OBJECT_ID('usp_TAC_GetAvailableEmployees', 'P') IS NOT NULL
    DROP PROCEDURE usp_TAC_GetAvailableEmployees;
GO

CREATE PROCEDURE [dbo].[usp_TAC_GetAvailableEmployees]
    @ExcludeEmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        e.EmployeeID,
        e.EmployeeName,
        e.Department,
        (SELECT COUNT(*) FROM tbl_TaskAssignments ta2
         INNER JOIN tbl_Tasks t2 ON ta2.TaskID = t2.TaskID
         WHERE ta2.EmployeeID = e.EmployeeID
           AND t2.Status NOT IN ('Completed')) AS ActiveTaskCount
    FROM tbl_Employees e
    WHERE e.EmployeeID <> @ExcludeEmployeeID
      AND e.Status = '1'
    ORDER BY e.EmployeeName;
END
GO

-- 4. Swap task assignment with validation (authorization + work status check)
IF OBJECT_ID('usp_TAC_SwapTaskAssignment', 'P') IS NOT NULL
    DROP PROCEDURE usp_TAC_SwapTaskAssignment;
GO

CREATE PROCEDURE [dbo].[usp_TAC_SwapTaskAssignment]
    @TaskAssignmentID INT,
    @NewEmployeeID INT,
    @RequestedBy INT,
    @Role VARCHAR(50),
    @Result INT OUTPUT,
    @Message VARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TaskID INT, @AssignedBy VARCHAR(50), @OldEmployeeID INT;

    SELECT @TaskID = ta.TaskID, @AssignedBy = ta.AssignedBy, @OldEmployeeID = ta.EmployeeID
    FROM tbl_TaskAssignments ta
    WHERE ta.TaskAssignmentID = @TaskAssignmentID;

    IF @TaskID IS NULL
    BEGIN
        SET @Result = 3;
        SET @Message = 'Task assignment not found.';
        RETURN;
    END

    -- Authorization: Admin or the person who originally assigned the task
    IF @Role <> 'Admin' AND (ISNULL(@AssignedBy, '') <> CAST(@RequestedBy AS VARCHAR(50)))
    BEGIN
        SET @Result = 2;
        SET @Message = 'You are not authorized to swap this assignment.';
        RETURN;
    END

    -- Check for WorkStatusDetails references
    IF EXISTS (SELECT 1 FROM tbl_WorkStatusDetails WHERE TaskAssignmentID = @TaskAssignmentID)
    BEGIN
        SET @Result = 1;
        SET @Message = 'This assignment has work status entries logged against it. Swapping may affect existing records.';
        RETURN;
    END

    -- Perform the swap
    UPDATE tbl_TaskAssignments
    SET EmployeeID = @NewEmployeeID,
        AssignedDate = GETDATE()
    WHERE TaskAssignmentID = @TaskAssignmentID;

    SET @Result = 0;
    SET @Message = 'Assignment swapped successfully.';
END
GO

-- 5. Force swap (bypasses work status check, used after user confirms warning)
IF OBJECT_ID('usp_TAC_ForceSwapTaskAssignment', 'P') IS NOT NULL
    DROP PROCEDURE usp_TAC_ForceSwapTaskAssignment;
GO

CREATE PROCEDURE [dbo].[usp_TAC_ForceSwapTaskAssignment]
    @TaskAssignmentID INT,
    @NewEmployeeID INT,
    @RequestedBy INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE tbl_TaskAssignments
    SET EmployeeID = @NewEmployeeID,
        AssignedDate = GETDATE()
    WHERE TaskAssignmentID = @TaskAssignmentID;
END
GO

-- 6. Get active tasks for an employee (for mapping UI)
IF OBJECT_ID('usp_TAC_GetEmployeeActiveTasks', 'P') IS NOT NULL
    DROP PROCEDURE usp_TAC_GetEmployeeActiveTasks;
GO

CREATE PROCEDURE [dbo].[usp_TAC_GetEmployeeActiveTasks]
    @EmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        t.TaskID,
        t.TaskTitle,
        p.ProjectName,
        t.Points,
        t.DueDate,
        t.Status,
        ta.TaskAssignmentID,
        ta.AssignedDate,
        ta.AssignedBy,
        CASE WHEN EXISTS (
            SELECT 1 FROM tbl_WorkStatusDetails wsd
            WHERE wsd.TaskAssignmentID = ta.TaskAssignmentID
        ) THEN 1 ELSE 0 END AS HasWorkStatus
    FROM tbl_TaskAssignments ta
    INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
    INNER JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
    WHERE ta.EmployeeID = @EmployeeID
      AND t.Status NOT IN ('Completed')
    ORDER BY t.DueDate ASC;
END
GO
