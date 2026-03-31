CREATE PROCEDURE sp_GetAdminDashboardStats
AS
BEGIN
    -- Active Tasks Statistics
    SELECT 
        COUNT(*) as TotalActiveTasks,
        SUM(CASE WHEN Status = 'Not Started' THEN 1 ELSE 0 END) as NotStartedTasks,
        SUM(CASE WHEN Status = 'In Progress' THEN 1 ELSE 0 END) as InProgressTasks,
        SUM(CASE WHEN Status = 'On Hold' THEN 1 ELSE 0 END) as OnHoldTasks
    FROM tbl_Tasks 
    WHERE Status != 'Completed';

    -- Employee Statistics
    SELECT 
        COUNT(*) as TotalEmployees,
        SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END) as ActiveEmployees,
        SUM(CASE WHEN Status = 'Inactive' THEN 1 ELSE 0 END) as InactiveEmployees,
        AVG(TotalPoints) as AveragePoints
    FROM tbl_Employees e
    LEFT JOIN tbl_EmployeePoints ep ON e.EmployeeID = ep.EmployeeID;

    -- Project Statistics
    SELECT 
        COUNT(*) as TotalProjects,
        SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END) as ActiveProjects,
        SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) as CompletedProjects,
        SUM(CASE WHEN Status = 'On Hold' THEN 1 ELSE 0 END) as OnHoldProjects,
        SUM(Budget) as TotalBudget,
        SUM(Income) as TotalIncome
    FROM tbl_ProjectMaster;

    -- Current Working Projects (Projects with active tasks)
    SELECT DISTINCT 
        p.ProjectID,
        p.ProjectName,
        p.ClientName,
        p.Status,
        p.StartDate,
        p.EndDate,
        COUNT(t.TaskID) as ActiveTaskCount
    FROM tbl_ProjectMaster p
    INNER JOIN tbl_Tasks t ON p.ProjectName = t.ProjectID
    WHERE t.Status != 'Completed'
    GROUP BY p.ProjectID, p.ProjectName, p.ClientName, p.Status, p.StartDate, p.EndDate;

    -- Top Performing Employees
    SELECT TOP 5
        e.EmployeeID,
        e.EmployeeName,
        e.Department,
        ep.TotalPoints,
        COUNT(ta.TaskID) as CompletedTasks
    FROM tbl_Employees e
    LEFT JOIN tbl_EmployeePoints ep ON e.EmployeeID = ep.EmployeeID
    LEFT JOIN tbl_TaskAssignments ta ON e.EmployeeID = ta.EmployeeID
    LEFT JOIN tbl_Tasks t ON ta.TaskID = t.TaskID AND t.Status = 'Completed'
    WHERE e.Status = 'Active'
    GROUP BY e.EmployeeID, e.EmployeeName, e.Department, ep.TotalPoints
    ORDER BY ep.TotalPoints DESC;

    -- Recent Tasks
    SELECT TOP 5
        t.TaskID,
        t.TaskTitle,
        t.Status,
        t.DueDate,
        e.EmployeeName as AssignedTo,
        p.ProjectName
    FROM tbl_Tasks t
    LEFT JOIN tbl_Employees e ON t.AssignedTo = e.EmployeeID
    LEFT JOIN tbl_ProjectMaster p ON t.ProjectID = p.ProjectName
    ORDER BY t.DueDate DESC;

    -- Department-wise Task Distribution
    SELECT 
        e.Department,
        COUNT(t.TaskID) as TotalTasks,
        SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) as CompletedTasks,
        SUM(CASE WHEN t.Status = 'In Progress' THEN 1 ELSE 0 END) as InProgressTasks
    FROM tbl_Employees e
    LEFT JOIN tbl_TaskAssignments ta ON e.EmployeeID = ta.EmployeeID
    LEFT JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
    GROUP BY e.Department;
END 