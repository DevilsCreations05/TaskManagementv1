-- Chat System Database Tables
-- Execute these scripts to create the chat functionality tables

-- Table to store chat conversations
CREATE TABLE tbl_ChatConversations (
    ConversationID INT IDENTITY(1,1) PRIMARY KEY,
    ConversationName NVARCHAR(100) NULL, -- For group chats, NULL for direct messages
    CreatedBy NVARCHAR(50) NOT NULL,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1,
    LastMessageDate DATETIME2 NULL,
    ConversationType TINYINT DEFAULT 1 -- 1=Direct, 2=Group
);

-- Table to store conversation participants
CREATE TABLE tbl_ChatParticipants (
    ParticipantID INT IDENTITY(1,1) PRIMARY KEY,
    ConversationID INT NOT NULL,
    UserCode NVARCHAR(50) NOT NULL,
    JoinedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1,
    LastReadDate DATETIME2 NULL,
    FOREIGN KEY (ConversationID) REFERENCES tbl_ChatConversations(ConversationID)
);

-- Table to store chat messages
CREATE TABLE tbl_ChatMessages (
    MessageID INT IDENTITY(1,1) PRIMARY KEY,
    ConversationID INT NOT NULL,
    SenderCode NVARCHAR(50) NOT NULL,
    MessageText NVARCHAR(MAX) NOT NULL,
    MessageType TINYINT DEFAULT 1, -- 1=Text, 2=File, 3=Image, 4=System
    SentDate DATETIME2 DEFAULT GETDATE(),
    IsDeleted BIT DEFAULT 0,
    EditedDate DATETIME2 NULL,
    ReplyToMessageID INT NULL,
    FOREIGN KEY (ConversationID) REFERENCES tbl_ChatConversations(ConversationID),
    FOREIGN KEY (ReplyToMessageID) REFERENCES tbl_ChatMessages(MessageID)
);

-- Table to track online users
CREATE TABLE tbl_ChatOnlineUsers (
    UserCode NVARCHAR(50) PRIMARY KEY,
    LastSeenDate DATETIME2 DEFAULT GETDATE(),
    ConnectionId NVARCHAR(100) NULL,
    IsOnline BIT DEFAULT 1
);

-- Table to store unread message counts
CREATE TABLE tbl_ChatUnreadCounts (
    UserCode NVARCHAR(50) NOT NULL,
    ConversationID INT NOT NULL,
    UnreadCount INT DEFAULT 0,
    LastUpdated DATETIME2 DEFAULT GETDATE(),
    PRIMARY KEY (UserCode, ConversationID),
    FOREIGN KEY (ConversationID) REFERENCES tbl_ChatConversations(ConversationID)
);

-- Indexes for better performance
CREATE INDEX IX_ChatMessages_ConversationID_SentDate ON tbl_ChatMessages(ConversationID, SentDate DESC);
CREATE INDEX IX_ChatMessages_SenderCode ON tbl_ChatMessages(SenderCode);
CREATE INDEX IX_ChatParticipants_ConversationID ON tbl_ChatParticipants(ConversationID);
CREATE INDEX IX_ChatParticipants_UserCode ON tbl_ChatParticipants(UserCode);
CREATE INDEX IX_ChatConversations_LastMessageDate ON tbl_ChatConversations(LastMessageDate DESC);

-- Stored procedures for chat operations

-- Get or create conversation between two users
CREATE PROCEDURE sp_GetOrCreateDirectConversation
    @User1Code NVARCHAR(50),
    @User2Code NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @ConversationID INT;
    
    -- Check if conversation already exists
    SELECT TOP 1 @ConversationID = c.ConversationID
    FROM tbl_ChatConversations c
    INNER JOIN tbl_ChatParticipants p1 ON c.ConversationID = p1.ConversationID AND p1.UserCode = @User1Code
    INNER JOIN tbl_ChatParticipants p2 ON c.ConversationID = p2.ConversationID AND p2.UserCode = @User2Code
    WHERE c.ConversationType = 1 AND c.IsActive = 1
    AND p1.IsActive = 1 AND p2.IsActive = 1;
    
    IF @ConversationID IS NULL
    BEGIN
        -- Create new conversation
        INSERT INTO tbl_ChatConversations (CreatedBy, ConversationType)
        VALUES (@User1Code, 1);
        
        SET @ConversationID = SCOPE_IDENTITY();
        
        -- Add participants
        INSERT INTO tbl_ChatParticipants (ConversationID, UserCode)
        VALUES (@ConversationID, @User1Code), (@ConversationID, @User2Code);
    END
    
    SELECT @ConversationID as ConversationID;
END;

-- Get user conversations with last message and unread count
CREATE PROCEDURE sp_GetUserConversations
    @UserCode NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        c.ConversationID,
        c.ConversationName,
        c.ConversationType,
        c.LastMessageDate,
        CASE 
            WHEN c.ConversationType = 1 THEN 
                (SELECT e.EmployeeName FROM tbl_Employees e 
                 INNER JOIN tbl_ChatParticipants p ON e.EmployeeID = p.UserCode 
                 WHERE p.ConversationID = c.ConversationID AND p.UserCode != @UserCode AND p.IsActive = 1)
            ELSE c.ConversationName
        END as DisplayName,
        ISNULL(uc.UnreadCount, 0) as UnreadCount,
        CASE 
            WHEN c.ConversationType = 1 THEN 
                (SELECT p.UserCode FROM tbl_ChatParticipants p 
                 WHERE p.ConversationID = c.ConversationID AND p.UserCode != @UserCode AND p.IsActive = 1)
            ELSE NULL
        END as OtherUserCode,
        (SELECT TOP 1 MessageText FROM tbl_ChatMessages 
         WHERE ConversationID = c.ConversationID AND IsDeleted = 0 
         ORDER BY SentDate DESC) as LastMessage,
        (SELECT TOP 1 SenderCode FROM tbl_ChatMessages 
         WHERE ConversationID = c.ConversationID AND IsDeleted = 0 
         ORDER BY SentDate DESC) as LastMessageSender
    FROM tbl_ChatConversations c
    INNER JOIN tbl_ChatParticipants p ON c.ConversationID = p.ConversationID
    LEFT JOIN tbl_ChatUnreadCounts uc ON c.ConversationID = uc.ConversationID AND uc.UserCode = @UserCode
    WHERE p.UserCode = @UserCode AND p.IsActive = 1 AND c.IsActive = 1
    ORDER BY c.LastMessageDate DESC;
END;

-- Get conversation messages
CREATE PROCEDURE sp_GetConversationMessages
    @ConversationID INT,
    @UserCode NVARCHAR(50),
    @PageSize INT = 50,
    @LastMessageID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Verify user is participant
    IF NOT EXISTS (SELECT 1 FROM tbl_ChatParticipants WHERE ConversationID = @ConversationID AND UserCode = @UserCode AND IsActive = 1)
    BEGIN
        RAISERROR('User is not a participant in this conversation', 16, 1);
        RETURN;
    END
    
    SELECT TOP (@PageSize)
        m.MessageID,
        m.ConversationID,
        m.SenderCode,
        e.EmployeeName as SenderName,
        m.MessageText,
        m.MessageType,
        m.SentDate,
        m.EditedDate,
        m.ReplyToMessageID,
        rm.MessageText as ReplyToMessage,
        rm.SenderCode as ReplyToSender
    FROM tbl_ChatMessages m
    INNER JOIN tbl_Employees e ON m.SenderCode = e.EmployeeID
    LEFT JOIN tbl_ChatMessages rm ON m.ReplyToMessageID = rm.MessageID
    WHERE m.ConversationID = @ConversationID 
    AND m.IsDeleted = 0
    AND (@LastMessageID IS NULL OR m.MessageID < @LastMessageID)
    ORDER BY m.SentDate DESC;
END;

-- Send message
CREATE PROCEDURE sp_SendChatMessage
    @ConversationID INT,
    @SenderCode NVARCHAR(50),
    @MessageText NVARCHAR(MAX),
    @MessageType TINYINT = 1,
    @ReplyToMessageID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Verify user is participant
    IF NOT EXISTS (SELECT 1 FROM tbl_ChatParticipants WHERE ConversationID = @ConversationID AND UserCode = @SenderCode AND IsActive = 1)
    BEGIN
        RAISERROR('User is not a participant in this conversation', 16, 1);
        RETURN;
    END
    
    DECLARE @MessageID INT;
    
    -- Insert message
    INSERT INTO tbl_ChatMessages (ConversationID, SenderCode, MessageText, MessageType, ReplyToMessageID)
    VALUES (@ConversationID, @SenderCode, @MessageText, @MessageType, @ReplyToMessageID);
    
    SET @MessageID = SCOPE_IDENTITY();
    
    -- Update conversation last message date
    UPDATE tbl_ChatConversations 
    SET LastMessageDate = GETDATE()
    WHERE ConversationID = @ConversationID;
    
    -- Update unread counts for other participants
    UPDATE tbl_ChatUnreadCounts 
    SET UnreadCount = UnreadCount + 1, LastUpdated = GETDATE()
    WHERE ConversationID = @ConversationID AND UserCode != @SenderCode;
    
    -- Insert unread counts for participants who don't have records yet
    INSERT INTO tbl_ChatUnreadCounts (UserCode, ConversationID, UnreadCount)
    SELECT p.UserCode, @ConversationID, 1
    FROM tbl_ChatParticipants p
    WHERE p.ConversationID = @ConversationID 
    AND p.UserCode != @SenderCode 
    AND p.IsActive = 1
    AND NOT EXISTS (SELECT 1 FROM tbl_ChatUnreadCounts WHERE UserCode = p.UserCode AND ConversationID = @ConversationID);
    
    SELECT @MessageID as MessageID;
END;

-- Mark messages as read
CREATE PROCEDURE sp_MarkMessagesAsRead
    @ConversationID INT,
    @UserCode NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Reset unread count
    UPDATE tbl_ChatUnreadCounts 
    SET UnreadCount = 0, LastUpdated = GETDATE()
    WHERE ConversationID = @ConversationID AND UserCode = @UserCode;
    
    -- Update participant last read date
    UPDATE tbl_ChatParticipants 
    SET LastReadDate = GETDATE()
    WHERE ConversationID = @ConversationID AND UserCode = @UserCode;
END;

-- Get available users for chat
CREATE PROCEDURE sp_GetAvailableUsersForChat
    @CurrentUserCode NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        e.EmployeeID as UserCode,
        e.EmployeeName as UserName,
        ISNULL(ou.IsOnline, 0) as IsOnline,
        ou.LastSeenDate
    FROM tbl_Employees e
    LEFT JOIN tbl_ChatOnlineUsers ou ON e.EmployeeID = ou.UserCode
    WHERE e.EmployeeID != @CurrentUserCode
    AND e.IsActive = 1
    ORDER BY ISNULL(ou.IsOnline, 0) DESC, e.EmployeeName;
END;