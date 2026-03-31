-- ============================================
-- Project Configuration / Credentials Store
-- Run this script to create the tbl_ProjectConfig table
-- ============================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_ProjectConfig')
BEGIN
    CREATE TABLE tbl_ProjectConfig (
        ConfigID     INT IDENTITY(1,1) PRIMARY KEY,
        ProjectID    INT NULL,                          -- NULL = global / system-level config
        ConfigType   VARCHAR(50)  NOT NULL,             -- SVN, Git, Database, API, Server, FTP, SSH, VPN, Other
        ConfigKey    VARCHAR(100) NOT NULL,             -- URL, Username, Password, Host, Port, ConnectionString, etc.
        ConfigValue  NVARCHAR(500) NOT NULL,
        IsSensitive  BIT DEFAULT 0,                    -- 1 = mask value in display (passwords, keys)
        Notes        NVARCHAR(200) NULL,
        CreatedBy    INT NOT NULL,
        CreatedDate  DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_ProjectConfig_Project FOREIGN KEY (ProjectID) REFERENCES tbl_ProjectMaster(ProjectID)
    );

    CREATE INDEX IX_ProjectConfig_ProjectID ON tbl_ProjectConfig(ProjectID);
    CREATE INDEX IX_ProjectConfig_Type ON tbl_ProjectConfig(ConfigType);

    PRINT 'tbl_ProjectConfig created successfully.';
END
ELSE
BEGIN
    PRINT 'tbl_ProjectConfig already exists.';
END
GO
