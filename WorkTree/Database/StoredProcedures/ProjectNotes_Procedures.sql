-- =============================================
-- Project Notes - Table & Stored Procedures
-- =============================================

-- Create table if not exists
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_ProjectNotes')
BEGIN
    CREATE TABLE tbl_ProjectNotes (
        NoteID INT IDENTITY(1,1) PRIMARY KEY,
        ProjectID INT NOT NULL,
        NoteText NVARCHAR(MAX) NOT NULL,
        CreatedBy INT NOT NULL,
        CreatedByName NVARCHAR(100) NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_ProjectNotes_Project FOREIGN KEY (ProjectID) REFERENCES tbl_ProjectMaster(ProjectID)
    );
END
GO

-- =============================================
-- Get notes for a project
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_GetProjectNotes' AND type = 'P')
    DROP PROCEDURE usp_GetProjectNotes
GO

CREATE PROCEDURE usp_GetProjectNotes
    @ProjectID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        NoteID,
        ProjectID,
        NoteText,
        CreatedBy,
        CreatedByName,
        CreatedDate
    FROM tbl_ProjectNotes
    WHERE ProjectID = @ProjectID
    ORDER BY CreatedDate DESC;
END
GO

-- =============================================
-- Save a new project note
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_SaveProjectNote' AND type = 'P')
    DROP PROCEDURE usp_SaveProjectNote
GO

CREATE PROCEDURE usp_SaveProjectNote
    @ProjectID INT,
    @NoteText NVARCHAR(MAX),
    @CreatedBy INT,
    @CreatedByName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO tbl_ProjectNotes (ProjectID, NoteText, CreatedBy, CreatedByName)
    VALUES (@ProjectID, @NoteText, @CreatedBy, @CreatedByName);

    SELECT SCOPE_IDENTITY() AS NoteID;
END
GO

-- =============================================
-- Delete a project note
-- =============================================
IF EXISTS (SELECT * FROM sys.objects WHERE name = 'usp_DeleteProjectNote' AND type = 'P')
    DROP PROCEDURE usp_DeleteProjectNote
GO

CREATE PROCEDURE usp_DeleteProjectNote
    @NoteID INT,
    @RequestedBy INT,
    @Role NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    -- Admin can delete any note, others can only delete their own
    IF @Role = 'Admin'
    BEGIN
        DELETE FROM tbl_ProjectNotes WHERE NoteID = @NoteID;
    END
    ELSE
    BEGIN
        DELETE FROM tbl_ProjectNotes WHERE NoteID = @NoteID AND CreatedBy = @RequestedBy;
    END

    SELECT @@ROWCOUNT AS RowsAffected;
END
GO
