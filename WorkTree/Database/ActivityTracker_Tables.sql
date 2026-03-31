-- =============================================
-- ActivityTracker Tables
-- =============================================

-- tbl_ActivityLog: stores raw activity events from tracker EXE
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[tbl_ActivityLog]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[tbl_ActivityLog] (
        [ActivityLogID] BIGINT IDENTITY(1,1) PRIMARY KEY,
        [EmployeeID] INT NOT NULL,
        [AppName] NVARCHAR(255) NOT NULL,          -- e.g. "devenv", "chrome", "Code"
        [WindowTitle] NVARCHAR(1000) NOT NULL,       -- full window title
        [ProjectName] NVARCHAR(255) NULL,            -- extracted project/folder name if applicable
        [StartTime] DATETIME NOT NULL,
        [EndTime] DATETIME NOT NULL,
        [DurationSeconds] INT NOT NULL,
        [MachineName] NVARCHAR(100) NULL,
        [IsSynced] BIT DEFAULT 1,                    -- always 1 when received by server
        [CreatedDate] DATETIME DEFAULT GETDATE(),
        CONSTRAINT [FK_ActivityLog_Employee] FOREIGN KEY ([EmployeeID])
            REFERENCES [dbo].[tbl_Employees]([EmployeeID])
    );

    CREATE INDEX [IX_ActivityLog_EmployeeID] ON [dbo].[tbl_ActivityLog]([EmployeeID]);
    CREATE INDEX [IX_ActivityLog_StartTime] ON [dbo].[tbl_ActivityLog]([StartTime]);
    CREATE INDEX [IX_ActivityLog_Employee_Date] ON [dbo].[tbl_ActivityLog]([EmployeeID], [StartTime]);
END
GO

-- tbl_ActivityExclusions: per-user exclusion rules managed from WebForms UI
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[tbl_ActivityExclusions]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[tbl_ActivityExclusions] (
        [ExclusionID] INT IDENTITY(1,1) PRIMARY KEY,
        [EmployeeID] INT NOT NULL,
        [ExclusionType] VARCHAR(50) NOT NULL,        -- 'Folder', 'ChromeProfile', 'AppName', 'WindowTitle'
        [ExclusionValue] NVARCHAR(500) NOT NULL,     -- the value to match/exclude
        [IsActive] BIT DEFAULT 1,
        [CreatedDate] DATETIME DEFAULT GETDATE(),
        [ModifiedDate] DATETIME DEFAULT GETDATE(),
        CONSTRAINT [FK_ActivityExclusions_Employee] FOREIGN KEY ([EmployeeID])
            REFERENCES [dbo].[tbl_Employees]([EmployeeID])
    );

    CREATE INDEX [IX_ActivityExclusions_EmployeeID] ON [dbo].[tbl_ActivityExclusions]([EmployeeID]);
END
GO
