-- =============================================
-- ActivityTracker Stored Procedures
-- =============================================

-- Insert activity log
CREATE OR ALTER PROCEDURE [dbo].[usp_InsertActivityLog]
    @EmployeeID INT,
    @AppName NVARCHAR(255),
    @WindowTitle NVARCHAR(1000),
    @ProjectName NVARCHAR(255),
    @StartTime DATETIME,
    @EndTime DATETIME,
    @DurationSeconds INT,
    @MachineName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO tbl_ActivityLog (EmployeeID, AppName, WindowTitle, ProjectName, StartTime, EndTime, DurationSeconds, MachineName)
    VALUES (@EmployeeID, @AppName, @WindowTitle, @ProjectName, @StartTime, @EndTime, @DurationSeconds, @MachineName);

    SELECT SCOPE_IDENTITY() AS ActivityLogID;
END
GO

-- Get employee ID by email (for tracker to resolve email -> EmployeeID)
CREATE OR ALTER PROCEDURE [dbo].[usp_GetEmployeeByEmail]
    @Email NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT EmployeeID, EmployeeName, Email FROM tbl_Employees WHERE Email = @Email;
END
GO

-- Get exclusions for an employee
CREATE OR ALTER PROCEDURE [dbo].[usp_GetActivityExclusions]
    @EmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ExclusionID, ExclusionType, ExclusionValue
    FROM tbl_ActivityExclusions
    WHERE EmployeeID = @EmployeeID AND IsActive = 1;
END
GO

-- Add exclusion
CREATE OR ALTER PROCEDURE [dbo].[usp_AddActivityExclusion]
    @EmployeeID INT,
    @ExclusionType VARCHAR(50),
    @ExclusionValue NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM tbl_ActivityExclusions WHERE EmployeeID = @EmployeeID AND ExclusionType = @ExclusionType AND ExclusionValue = @ExclusionValue)
    BEGIN
        INSERT INTO tbl_ActivityExclusions (EmployeeID, ExclusionType, ExclusionValue)
        VALUES (@EmployeeID, @ExclusionType, @ExclusionValue);
    END
    SELECT SCOPE_IDENTITY() AS ExclusionID;
END
GO

-- Remove exclusion
CREATE OR ALTER PROCEDURE [dbo].[usp_RemoveActivityExclusion]
    @ExclusionID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tbl_ActivityExclusions SET IsActive = 0, ModifiedDate = GETDATE() WHERE ExclusionID = @ExclusionID;
END
GO
