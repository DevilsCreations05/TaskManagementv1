-- ================================================
-- DevHub Tables & Page Registration
-- ================================================

-- 1. Create tbl_DevPosts
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_DevPosts')
BEGIN
    CREATE TABLE tbl_DevPosts (
        PostID INT IDENTITY(1,1) PRIMARY KEY,
        Title NVARCHAR(200) NOT NULL,
        Content NVARCHAR(MAX) NOT NULL,
        EmployeeID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        UpdatedDate DATETIME NULL,
        IsActive BIT DEFAULT 1
    );
END
GO

-- 2. Create tbl_DevPostLikes
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_DevPostLikes')
BEGIN
    CREATE TABLE tbl_DevPostLikes (
        LikeID INT IDENTITY(1,1) PRIMARY KEY,
        PostID INT NOT NULL,
        EmployeeID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        CONSTRAINT UQ_DevPostLike UNIQUE (PostID, EmployeeID),
        CONSTRAINT FK_DevPostLike_Post FOREIGN KEY (PostID) REFERENCES tbl_DevPosts(PostID),
        CONSTRAINT FK_DevPostLike_Employee FOREIGN KEY (EmployeeID) REFERENCES tbl_Employees(EmployeeID)
    );
END
GO

-- 3. Register DevHub page (if not already registered)
IF NOT EXISTS (SELECT 1 FROM tbl_Pages WHERE PageCode = 'SYS_DEVHUB')
BEGIN
    INSERT INTO tbl_Pages (PageName, PageCode, IsActive) VALUES ('DevHub', 'SYS_DEVHUB', 1);

    -- Grant access to ALL active roles
    INSERT INTO tbl_PageRolePermissions (PageID, RoleID, IsActive, CreatedDate)
    SELECT (SELECT PageID FROM tbl_Pages WHERE PageCode = 'SYS_DEVHUB'), RoleID, 1, GETDATE()
    FROM tbl_Roles WHERE IsActive = 1;
END
GO
