CREATE PROCEDURE [dbo].[usp_GetActiveProjects]
    @EmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        ProjectID,
        ProjectName,
        ClientName,
        ProjectDescription,
        StartDate,
        EndDate,
        Income,
        Budget,
        Status,
        Remarks,
        IsActive,
        CreatedDate,
        ModifiedDate
    FROM 
        tbl_ProjectMaster
    WHERE 
        IsActive = 1
    ORDER BY 
        ProjectName;
END 