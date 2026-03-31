-- =============================================
-- Daily Work Status Feature - Database Tables
-- =============================================

-- =============================================
-- Table: tbl_DailyWorkStatus (Header)
-- Stores daily work status header records
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[tbl_DailyWorkStatus]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[tbl_DailyWorkStatus] (
        [WorkStatusID] INT IDENTITY(1,1) PRIMARY KEY,
        [EmployeeID] INT NOT NULL,
        [WorkDate] DATE NOT NULL,
        [FromTime] TIME NOT NULL,
        [ToTime] TIME NOT NULL,
        [TotalMinutes] INT NOT NULL,
        [Status] VARCHAR(20) DEFAULT 'Draft', -- Draft, Submitted
        [Remarks] NVARCHAR(500) NULL,
        [CreatedDate] DATETIME DEFAULT GETDATE(),
        [ModifiedDate] DATETIME DEFAULT GETDATE(),
        [CreatedBy] INT NOT NULL,
        [ModifiedBy] INT NULL,
        CONSTRAINT [FK_DailyWorkStatus_Employee] FOREIGN KEY ([EmployeeID])
            REFERENCES [dbo].[tbl_Employees]([EmployeeID]),
        CONSTRAINT [UQ_DailyWorkStatus_Employee_Date] UNIQUE ([EmployeeID], [WorkDate])
    );

    -- Indexes for better query performance
    CREATE INDEX [IX_DailyWorkStatus_EmployeeID] ON [dbo].[tbl_DailyWorkStatus]([EmployeeID]);
    CREATE INDEX [IX_DailyWorkStatus_WorkDate] ON [dbo].[tbl_DailyWorkStatus]([WorkDate]);
    CREATE INDEX [IX_DailyWorkStatus_Status] ON [dbo].[tbl_DailyWorkStatus]([Status]);
    CREATE INDEX [IX_DailyWorkStatus_Employee_Date] ON [dbo].[tbl_DailyWorkStatus]([EmployeeID], [WorkDate]);

    PRINT 'Table tbl_DailyWorkStatus created successfully.';
END
ELSE
BEGIN
    PRINT 'Table tbl_DailyWorkStatus already exists.';
END
GO

-- =============================================
-- Table: tbl_WorkStatusDetails (Line Items)
-- Stores individual task entries for each daily work status
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[tbl_WorkStatusDetails]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[tbl_WorkStatusDetails] (
        [WorkStatusDetailID] INT IDENTITY(1,1) PRIMARY KEY,
        [WorkStatusID] INT NOT NULL,
        [TaskAssignmentID] INT NULL, -- NULL for ad-hoc/unassigned work
        [TaskID] INT NULL,
        [ProjectID] INT NULL,
        [WorkDescription] NVARCHAR(500) NOT NULL,
        [TimeSpentMinutes] INT NOT NULL,
        [FromTime] TIME NULL,
        [ToTime] TIME NULL,
        [IsAutoFilled] BIT DEFAULT 0, -- 1 if auto-filled by system
        [IsPendingTask] BIT DEFAULT 0, -- 1 if this was from pending suggestions
        [SortOrder] INT DEFAULT 0,
        [CreatedDate] DATETIME DEFAULT GETDATE(),
        [ModifiedDate] DATETIME DEFAULT GETDATE(),
        CONSTRAINT [FK_WorkStatusDetails_WorkStatus] FOREIGN KEY ([WorkStatusID])
            REFERENCES [dbo].[tbl_DailyWorkStatus]([WorkStatusID]) ON DELETE CASCADE,
        CONSTRAINT [FK_WorkStatusDetails_TaskAssignment] FOREIGN KEY ([TaskAssignmentID])
            REFERENCES [dbo].[tbl_TaskAssignments]([TaskAssignmentID]),
        CONSTRAINT [FK_WorkStatusDetails_Task] FOREIGN KEY ([TaskID])
            REFERENCES [dbo].[tbl_Tasks]([TaskID]),
        CONSTRAINT [FK_WorkStatusDetails_Project] FOREIGN KEY ([ProjectID])
            REFERENCES [dbo].[tbl_ProjectMaster]([ProjectID])
    );

    -- Indexes for better query performance
    CREATE INDEX [IX_WorkStatusDetails_WorkStatusID] ON [dbo].[tbl_WorkStatusDetails]([WorkStatusID]);
    CREATE INDEX [IX_WorkStatusDetails_TaskID] ON [dbo].[tbl_WorkStatusDetails]([TaskID]);
    CREATE INDEX [IX_WorkStatusDetails_ProjectID] ON [dbo].[tbl_WorkStatusDetails]([ProjectID]);

    PRINT 'Table tbl_WorkStatusDetails created successfully.';
END
ELSE
BEGIN
    PRINT 'Table tbl_WorkStatusDetails already exists.';
END
GO

-- =============================================
-- Table: tbl_UserWorkSettings (Per-User Config)
-- Stores per-user configurable working hours and preferences
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[tbl_UserWorkSettings]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[tbl_UserWorkSettings] (
        [SettingID] INT IDENTITY(1,1) PRIMARY KEY,
        [EmployeeID] INT NOT NULL UNIQUE,
        [DefaultFromTime] TIME DEFAULT '09:00:00',
        [DefaultToTime] TIME DEFAULT '18:00:00',
        [DefaultWorkingMinutes] INT DEFAULT 480, -- 8 hours
        [BreakMinutes] INT DEFAULT 60, -- Lunch break
        [IsActive] BIT DEFAULT 1,
        [CreatedDate] DATETIME DEFAULT GETDATE(),
        [ModifiedDate] DATETIME DEFAULT GETDATE(),
        CONSTRAINT [FK_UserWorkSettings_Employee] FOREIGN KEY ([EmployeeID])
            REFERENCES [dbo].[tbl_Employees]([EmployeeID])
    );

    -- Index
    CREATE INDEX [IX_UserWorkSettings_EmployeeID] ON [dbo].[tbl_UserWorkSettings]([EmployeeID]);

    PRINT 'Table tbl_UserWorkSettings created successfully.';
END
ELSE
BEGIN
    PRINT 'Table tbl_UserWorkSettings already exists.';
END
GO

-- =============================================
-- Table: tbl_AdminWorkStatusSettings (Global Config)
-- Stores admin-configurable settings for the work status feature
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[tbl_AdminWorkStatusSettings]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[tbl_AdminWorkStatusSettings] (
        [SettingID] INT IDENTITY(1,1) PRIMARY KEY,
        [SettingKey] VARCHAR(50) NOT NULL UNIQUE,
        [SettingValue] VARCHAR(255) NOT NULL,
        [Description] NVARCHAR(255) NULL,
        [DataType] VARCHAR(20) DEFAULT 'string', -- string, int, bool, datetime
        [IsActive] BIT DEFAULT 1,
        [CreatedDate] DATETIME DEFAULT GETDATE(),
        [ModifiedDate] DATETIME DEFAULT GETDATE(),
        [ModifiedBy] INT NULL
    );

    -- Insert default settings
    INSERT INTO [dbo].[tbl_AdminWorkStatusSettings] ([SettingKey], [SettingValue], [Description], [DataType])
    VALUES
        ('EditablePastDays', '2', 'Number of past days that remain editable for users', 'int'),
        ('RequireApproval', 'false', 'Whether work status requires manager approval', 'bool'),
        ('MinTimePerEntry', '15', 'Minimum time (minutes) per entry', 'int'),
        ('MaxEntriesPerDay', '20', 'Maximum number of entries allowed per day', 'int'),
        ('AllowAdHocTasks', 'true', 'Allow entries without linked tasks/projects', 'bool'),
        ('DefaultFromTime', '09:00', 'Default start time for new users', 'string'),
        ('DefaultToTime', '18:00', 'Default end time for new users', 'string');

    PRINT 'Table tbl_AdminWorkStatusSettings created with default values.';
END
ELSE
BEGIN
    PRINT 'Table tbl_AdminWorkStatusSettings already exists.';
END
GO

PRINT 'All Daily Work Status tables have been processed.';
GO
