-- =============================================
-- Procedure: usp_GetAssignedTasksPaged
-- Gets assigned tasks with pagination and filters
-- Returns: Tasks data + Total count
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_GetAssignedTasksPaged]') AND type in (N'P'))
    DROP PROCEDURE [dbo].[usp_GetAssignedTasksPaged]
GO

CREATE PROCEDURE [dbo].[usp_GetAssignedTasksPaged]
    @EmployeeID INT,
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @ProjectID VARCHAR(50) = NULL,
    @Status VARCHAR(50) = NULL,
    @Date VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Calculate offset
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

    -- Return paginated tasks
    SELECT
        ta.TaskAssignmentID,
        t.TaskID,
        p.ProjectName,
        t.TaskTitle,
        t.Description,
        ISNULL(t.Points, 0) AS Points,
        ta.EmployeeID,
        t.DueDate,
        t.Status,
        ta.AssignedDate
    FROM tbl_TaskAssignments ta
    INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
    INNER JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
    WHERE ta.EmployeeID = @EmployeeID
      AND (@ProjectID IS NULL OR @ProjectID = '' OR t.ProjectName = @ProjectID)
      AND (@Status IS NULL OR @Status = '' OR t.Status = @Status)
      AND (@Date IS NULL OR @Date = '' OR CAST(t.DueDate AS DATE) = TRY_CAST(@Date AS DATE))
    ORDER BY
        CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END,
        t.DueDate ASC,
        t.TaskID DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Return total count
    SELECT COUNT(*) AS TotalCount
    FROM tbl_TaskAssignments ta
    INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
    INNER JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
    WHERE ta.EmployeeID = @EmployeeID
      AND (@ProjectID IS NULL OR @ProjectID = '' OR t.ProjectName = @ProjectID)
      AND (@Status IS NULL OR @Status = '' OR t.Status = @Status)
      AND (@Date IS NULL OR @Date = '' OR CAST(t.DueDate AS DATE) = TRY_CAST(@Date AS DATE));
END
GO

PRINT 'Procedure usp_GetAssignedTasksPaged created.';
GO
