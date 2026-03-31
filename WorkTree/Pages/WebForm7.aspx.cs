using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Collections.Generic;
using MailKit.Net.Imap;
using MailKit.Search;
using MimeKit;
using MailKit;
using System.Text.RegularExpressions;
using System.Web.Services;

namespace WorkTree.Pages
{
    public partial class WebForm7 : System.Web.UI.Page
    {
        private readonly string _userCode;
        private readonly string _connectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            var emailIds = GetEmailIdsFromDatabase(_userCode);

            if (emailIds.Length > 0)
            {
                ProcessEmailsForToday(emailIds);
            }
        }
        [WebMethod]
        [System.Web.Script.Services.ScriptMethod]
        public static object GetTasks()
        {
            var tasks = new List<TaskData>
    {
        new TaskData { Id = 1, Name = "Alice", Task = "Fix Backend Bug" },
        new TaskData { Id = 2, Name = "Bob", Task = "Optimize Database Query" },
        new TaskData { Id = 3, Name = "Charlie", Task = "Update UI Design" }
    };

            return new { data = tasks }; 
        }


        [WebMethod]
        public static string UpdateTask(int Id, string Name, string Task)
        {
            // Normally, update logic would involve a database
            return "Task updated successfully for " + Name;
        }

        private string[] GetEmailIdsFromDatabase(string userCode)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(_connectionString))
                {
                    conn.Open();
                    string query = "SELECT Email FROM tblUsers WHERE UserID = @UserCode";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserCode", userCode);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            var emailList = new List<string>();
                            while (reader.Read())
                            {
                                emailList.Add(reader["Email"].ToString());
                            }
                            return emailList.ToArray();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                return Array.Empty<string>();
            }
        }

        private void ProcessEmailsForToday(string[] emailIds)
        {
            try
            {
                // Get IMAP server details from App.config
                string imapServer = ConfigurationManager.AppSettings["ImapServer"];
                int imapPort = int.Parse(ConfigurationManager.AppSettings["ImapPort"]);
                bool useSsl = bool.Parse(ConfigurationManager.AppSettings["ImapUseSSL"]);

                using (var client = new ImapClient())
                {
                    foreach (var email in emailIds)
                    {

                        try
                        {
                            client.Connect(imapServer, imapPort, useSsl);
                            client.Authenticate("ak52592600@gmail.com", "ghhq vttq npiu qpzg");

                            client.Inbox.Open(FolderAccess.ReadOnly);

                            var today = DateTime.Today;
                            var uids = client.Inbox.Search(SearchQuery.DeliveredAfter(today));

                            foreach (var uid in uids)
                            {
                                var message = client.Inbox.GetMessage(uid);

                                var projectName = message.Subject;
                                var pendingPoints = message.TextBody;
                                var attachments = message.Attachments;

                                SaveWorkStatusToDatabase(projectName, pendingPoints, attachments);
                            }

                            client.Disconnect(true);
                        }
                        catch (Exception ex)
                        {
                        }
                    }
                }
            }
            catch (Exception ex)
            {
            }
        }


        private void SaveWorkStatusToDatabase(string projectName, string emailBody, IEnumerable<MimeEntity> attachments)
        {
            try
            {
                // Parse pending points from email body
                var pendingPoints = ExtractPendingPoints(emailBody);

                if (pendingPoints.Count == 0)
                {
                    return;
                }

                using (SqlConnection conn = new SqlConnection(_connectionString))
                {
                    conn.Open();
                    string query = @"
                INSERT INTO WorkStatus (ProjectName, PendingPoints, CreatedAt)
                VALUES (@ProjectName, @PendingPoints, @CreatedAt);
                SELECT SCOPE_IDENTITY();";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ProjectName", projectName ?? "Unknown Project");
                        cmd.Parameters.AddWithValue("@PendingPoints", string.Join(Environment.NewLine, pendingPoints));
                        cmd.Parameters.AddWithValue("@CreatedAt", DateTime.Now);

                        var workStatusId = Convert.ToInt32(cmd.ExecuteScalar());

                        SaveAttachments(attachments, workStatusId);
                    }
                }
            }
            catch (Exception ex)
            {
            }
        }

        private List<string> ExtractPendingPoints(string emailBody)
        {
            var pendingPoints = new List<string>();
            var lines = emailBody.Split(new[] { Environment.NewLine, "\n", "\r" }, StringSplitOptions.RemoveEmptyEntries);

            foreach (var line in lines)
            {
                var trimmedLine = line.Trim();

                // Check if the line starts with a number and is a valid pending point
                if (trimmedLine.StartsWith("1.") || trimmedLine.StartsWith("2.") || trimmedLine.StartsWith("3.") ||
                    trimmedLine.StartsWith("4.") || trimmedLine.StartsWith("5.") ||
                    Regex.IsMatch(trimmedLine, @"^\d+\.\s"))
                {
                    pendingPoints.Add(trimmedLine);
                }

                // Stop processing if "Thanks" or "Regards" is encountered
                if (trimmedLine.StartsWith("Thanks", StringComparison.OrdinalIgnoreCase) ||
                    trimmedLine.StartsWith("Regards", StringComparison.OrdinalIgnoreCase))
                {
                    break;
                }
            }

            return pendingPoints;
        }


        private void SaveAttachments(IEnumerable<MimeEntity> attachments, int workStatusId)
        {
            if (attachments == null) return;

            foreach (var attachment in attachments)
            {
                if (attachment is MimePart part && part.ContentDisposition != null)
                {
                    var fileName = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Attachments", part.FileName);

                    // Ensure the directory exists
                    Directory.CreateDirectory(Path.GetDirectoryName(fileName));

                    using (var stream = File.Create(fileName))
                    {
                        part.Content.DecodeTo(stream);
                    }

                    SaveAttachmentPathToDatabase(workStatusId, fileName);
                }
            }
        }

        private void SaveAttachmentPathToDatabase(int workStatusId, string filePath)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(_connectionString))
                {
                    conn.Open();
                    string query = @"
                        INSERT INTO WorkStatusAttachments (WorkStatusId, FilePath)
                        VALUES (@WorkStatusId, @FilePath);";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@WorkStatusId", workStatusId);
                        cmd.Parameters.AddWithValue("@FilePath", filePath);
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                //WriteToFile($"Error saving attachment: {ex.Message}");
            }
        }
    }
public class TaskData
{
    public int Id { get; set; }
    public string Name { get; set; }
    public string Task { get; set; }
}

}