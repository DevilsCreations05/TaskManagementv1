-- Update sp_GetUserConversations to include online status
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_GetUserConversations]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_GetUserConversations]
GO

CREATE PROCEDURE [dbo].[sp_GetUserConversations]
    @UserCode NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        c.ConversationID,
        CASE 
            WHEN c.ConversationType = 'Direct' THEN 
                (SELECT TOP 1 em.employee_name 
                 FROM tbl_ChatParticipants cp2 
                 INNER JOIN employee_master em ON cp2.UserCode = em.employee_code 
                 WHERE cp2.ConversationID = c.ConversationID 
                 AND cp2.UserCode != @UserCode)
            ELSE c.ConversationName
        END AS DisplayName,
        c.ConversationType,
        CASE 
            WHEN c.ConversationType = 'Direct' THEN 
                (SELECT TOP 1 cp2.UserCode 
                 FROM tbl_ChatParticipants cp2 
                 WHERE cp2.ConversationID = c.ConversationID 
                 AND cp2.UserCode != @UserCode)
            ELSE NULL
        END AS OtherUserCode,
        ISNULL(lm.MessageText, '') AS LastMessage,
        ISNULL(lms.employee_name, '') AS LastMessageSender,
        lm.SentDate AS LastMessageDate,
        ISNULL(uc.UnreadCount, 0) AS UnreadCount,
        CASE 
            WHEN c.ConversationType = 'Direct' THEN 
                ISNULL(ou.IsOnline, 0)
            ELSE 0
        END AS IsOnline
    FROM tbl_ChatConversations c
    INNER JOIN tbl_ChatParticipants cp ON c.ConversationID = cp.ConversationID
    LEFT JOIN tbl_ChatMessages lm ON c.LastMessageID = lm.MessageID
    LEFT JOIN employee_master lms ON lm.SenderCode = lms.employee_code
    LEFT JOIN tbl_ChatUnreadCounts uc ON c.ConversationID = uc.ConversationID AND uc.UserCode = @UserCode
    LEFT JOIN tbl_ChatParticipants cp_other ON c.ConversationID = cp_other.ConversationID AND cp_other.UserCode != @UserCode AND c.ConversationType = 'Direct'
    LEFT JOIN tbl_ChatOnlineUsers ou ON cp_other.UserCode = ou.UserCode AND c.ConversationType = 'Direct'
    WHERE cp.UserCode = @UserCode
    ORDER BY 
        CASE WHEN lm.SentDate IS NULL THEN c.CreatedDate ELSE lm.SentDate END DESC;
END
GO