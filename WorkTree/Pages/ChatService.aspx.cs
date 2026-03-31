using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;
using Newtonsoft.Json;

namespace WorkTree.Pages
{
    public partial class ChatService : System.Web.UI.Page
    {
        private static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // This page is used only for WebMethods
        }

        private static string GetCurrentUserCode()
        {
            if (HttpContext.Current.User.Identity.IsAuthenticated)
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                return userData[0]; // EmployeeID
            }
            return null;
        }

        private static string GetCurrentUserName()
        {
            if (HttpContext.Current.User.Identity.IsAuthenticated)
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                return userData[1]; // EmployeeName
            }
            return null;
        }

        [WebMethod]
        public static object GetUserConversations()
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                List<object> conversations = new List<object>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_GetUserConversations", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@UserCode", userCode);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                // Check if IsOnline column exists
                                bool hasIsOnlineColumn = false;
                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    if (reader.GetName(i).Equals("IsOnline", StringComparison.OrdinalIgnoreCase))
                                    {
                                        hasIsOnlineColumn = true;
                                        break;
                                    }
                                }

                                conversations.Add(new
                                {
                                    conversationId = reader["ConversationID"],
                                    displayName = reader["DisplayName"],
                                    conversationType = reader["ConversationType"],
                                    otherUserCode = reader["OtherUserCode"],
                                    lastMessage = reader["LastMessage"],
                                    lastMessageSender = reader["LastMessageSender"],
                                    lastMessageDate = reader["LastMessageDate"] != DBNull.Value ? 
                                        ((DateTime)reader["LastMessageDate"]).ToString("yyyy-MM-ddTHH:mm:ss.fffZ") : null,
                                    unreadCount = reader["UnreadCount"],
                                    isOnline = hasIsOnlineColumn && reader["IsOnline"] != DBNull.Value ? reader["IsOnline"] : false
                                });
                            }
                        }
                    }
                }

                return new { success = true, conversations = conversations };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object GetConversationMessages(int conversationId, int pageSize = 50, int? lastMessageId = null)
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                List<object> messages = new List<object>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_GetConversationMessages", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@ConversationID", conversationId);
                        cmd.Parameters.AddWithValue("@UserCode", userCode);
                        cmd.Parameters.AddWithValue("@PageSize", pageSize);
                        cmd.Parameters.AddWithValue("@LastMessageID", lastMessageId ?? (object)DBNull.Value);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                messages.Add(new
                                {
                                    messageId = reader["MessageID"],
                                    conversationId = reader["ConversationID"],
                                    senderCode = reader["SenderCode"],
                                    senderName = reader["SenderName"],
                                    messageText = reader["MessageText"],
                                    messageType = reader["MessageType"],
                                    sentDate = reader["SentDate"] != DBNull.Value ? 
                                        ((DateTime)reader["SentDate"]).ToString("yyyy-MM-ddTHH:mm:ss.fffZ") : null,
                                    editedDate = reader["EditedDate"] != DBNull.Value ? 
                                        ((DateTime)reader["EditedDate"]).ToString("yyyy-MM-ddTHH:mm:ss.fffZ") : null,
                                    replyToMessageId = reader["ReplyToMessageID"],
                                    replyToMessage = reader["ReplyToMessage"],
                                    replyToSender = reader["ReplyToSender"]
                                });
                            }
                        }
                    }
                }

                return new { success = true, messages = messages };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object SendMessage(int conversationId, string messageText, int messageType = 1, int? replyToMessageId = null)
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            if (string.IsNullOrWhiteSpace(messageText))
            {
                return new { success = false, message = "Message cannot be empty" };
            }

            try
            {
                int messageId = 0;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_SendChatMessage", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@ConversationID", conversationId);
                        cmd.Parameters.AddWithValue("@SenderCode", userCode);
                        cmd.Parameters.AddWithValue("@MessageText", messageText);
                        cmd.Parameters.AddWithValue("@MessageType", messageType);
                        cmd.Parameters.AddWithValue("@ReplyToMessageID", replyToMessageId ?? (object)DBNull.Value);

                        conn.Open();
                        messageId = Convert.ToInt32(cmd.ExecuteScalar());
                    }
                }

                return new { 
                    success = true, 
                    messageId = messageId,
                    senderCode = userCode,
                    senderName = GetCurrentUserName(),
                    sentDate = DateTime.Now.ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object GetOrCreateDirectConversation(string otherUserCode)
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                int conversationId = 0;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_GetOrCreateDirectConversation", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@User1Code", userCode);
                        cmd.Parameters.AddWithValue("@User2Code", otherUserCode);

                        conn.Open();
                        conversationId = Convert.ToInt32(cmd.ExecuteScalar());
                    }
                }

                return new { success = true, conversationId = conversationId };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object MarkMessagesAsRead(int conversationId)
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_MarkMessagesAsRead", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@ConversationID", conversationId);
                        cmd.Parameters.AddWithValue("@UserCode", userCode);

                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }

                return new { success = true };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object GetAvailableUsers()
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                List<object> users = new List<object>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_GetAvailableUsersForChat", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@CurrentUserCode", userCode);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                users.Add(new
                                {
                                    userCode = reader["UserCode"],
                                    userName = reader["UserName"],
                                    isOnline = reader["IsOnline"],
                                    lastSeenDate = reader["LastSeenDate"] != DBNull.Value ? 
                                        ((DateTime)reader["LastSeenDate"]).ToString("yyyy-MM-ddTHH:mm:ss.fffZ") : null
                                });
                            }
                        }
                    }
                }

                return new { success = true, users = users };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object UpdateOnlineStatus(bool isOnline)
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"
                        MERGE tbl_ChatOnlineUsers AS target
                        USING (SELECT @UserCode as UserCode) AS source
                        ON target.UserCode = source.UserCode
                        WHEN MATCHED THEN
                            UPDATE SET IsOnline = @IsOnline, LastSeenDate = GETDATE()
                        WHEN NOT MATCHED THEN
                            INSERT (UserCode, IsOnline, LastSeenDate)
                            VALUES (@UserCode, @IsOnline, GETDATE());";

                    using (SqlCommand cmd = new SqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserCode", userCode);
                        cmd.Parameters.AddWithValue("@IsOnline", isOnline);

                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }

                return new { success = true };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object GetUnreadMessageCount()
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                int totalUnreadCount = 0;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT ISNULL(SUM(UnreadCount), 0) FROM tbl_ChatUnreadCounts WHERE UserCode = @UserCode";
                    using (SqlCommand cmd = new SqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserCode", userCode);

                        conn.Open();
                        totalUnreadCount = Convert.ToInt32(cmd.ExecuteScalar());
                    }
                }

                return new { success = true, unreadCount = totalUnreadCount };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object ClearChatHistory(int conversationId)
        {
            string userCode = GetCurrentUserCode();
            if (string.IsNullOrEmpty(userCode))
            {
                return new { success = false, message = "User not authenticated" };
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Check if user is participant in this conversation
                    string checkSql = @"
                        SELECT COUNT(*) FROM tbl_ChatParticipants 
                        WHERE ConversationID = @ConversationID AND UserCode = @UserCode";
                    
                    using (SqlCommand checkCmd = new SqlCommand(checkSql, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@ConversationID", conversationId);
                        checkCmd.Parameters.AddWithValue("@UserCode", userCode);

                        conn.Open();
                        int participantCount = Convert.ToInt32(checkCmd.ExecuteScalar());
                        
                        if (participantCount == 0)
                        {
                            return new { success = false, message = "You are not authorized to clear this conversation" };
                        }
                    }

                    // Clear all messages for this conversation
                    string deleteSql = "DELETE FROM tbl_ChatMessages WHERE ConversationID = @ConversationID";
                    using (SqlCommand deleteCmd = new SqlCommand(deleteSql, conn))
                    {
                        deleteCmd.Parameters.AddWithValue("@ConversationID", conversationId);
                        deleteCmd.ExecuteNonQuery();
                    }

                    // Update conversation last message
                    string updateSql = @"
                        UPDATE tbl_ChatConversations 
                        SET LastMessageID = NULL, LastMessageDate = GETDATE() 
                        WHERE ConversationID = @ConversationID";
                    
                    using (SqlCommand updateCmd = new SqlCommand(updateSql, conn))
                    {
                        updateCmd.Parameters.AddWithValue("@ConversationID", conversationId);
                        updateCmd.ExecuteNonQuery();
                    }

                    // Clear unread counts for this conversation
                    string clearUnreadSql = @"
                        DELETE FROM tbl_ChatUnreadCounts 
                        WHERE ConversationID = @ConversationID";
                    
                    using (SqlCommand clearCmd = new SqlCommand(clearUnreadSql, conn))
                    {
                        clearCmd.Parameters.AddWithValue("@ConversationID", conversationId);
                        clearCmd.ExecuteNonQuery();
                    }
                }

                return new { success = true, message = "Chat history cleared successfully" };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }
    }
}