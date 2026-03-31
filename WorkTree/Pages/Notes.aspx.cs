using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.Services;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class Notes : SecurePage
    {
        private static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        public static string result = null;
        protected void Page_Load(object sender, EventArgs e)
        {
        }
        // Method to retrieve notes from the database
        [WebMethod]
        public static List<Note> GetNotes()
        {
            List<Note> notes = new List<Note>();

            using (SqlConnection con = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("SELECT ID, Title, Content FROM Notes ORDER BY CreatedAt DESC", con);
                con.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                while (reader.Read())
                {
                    notes.Add(new Note
                    {
                        ID = reader["ID"].ToString(),
                        Title = reader["Title"].ToString(),
                        Content = reader["Content"].ToString()
                    });
                }
            }

            return notes;
        }


        [WebMethod]
        public static void AddNote(Note updatedNote)
        {
            using (SqlConnection con = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("INSERT INTO Notes (Title, Content, CreatedAt) VALUES (@Title, @Content, @CreatedAt)", con);
                cmd.Parameters.AddWithValue("@Title", updatedNote.Title);
                cmd.Parameters.AddWithValue("@Content", updatedNote.Content);
                cmd.Parameters.AddWithValue("@CreatedAt", DateTime.Now);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }
        [WebMethod]
        public static Note GetNoteById(string id)
        {
            Note note = null;

            using (SqlConnection con = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("SELECT ID, Title, Content FROM Notes WHERE ID = @ID", con);
                cmd.Parameters.AddWithValue("@ID", Convert.ToInt32(id));
                con.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    note = new Note
                    {
                        ID = reader["ID"].ToString(),
                        Title = reader["Title"].ToString(),
                        Content = reader["Content"].ToString()
                    };
                }
            }

            return note;
        }
        [WebMethod]
        public static void UpdateNote(Note updatedNote)
        {
            using (SqlConnection con = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("UPDATE Notes SET Title = @Title, Content = @Content WHERE Id = @Id", con);
                cmd.Parameters.AddWithValue("@Title", updatedNote.Title);
                cmd.Parameters.AddWithValue("@Content", updatedNote.Content);
                cmd.Parameters.AddWithValue("@Id", Convert.ToInt32(updatedNote.ID));
                con.Open();
                cmd.ExecuteNonQuery();
                con.Close();
            }
        }

        [WebMethod]
        public static void DeleteNote(string id)
        {
            using (SqlConnection con = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("DELETE FROM Notes WHERE Id = @Id", con);
                cmd.Parameters.AddWithValue("@Id", Convert.ToInt32(id));

                con.Open();
                cmd.ExecuteNonQuery();
                con.Close();
            }
        }
        [WebMethod]
        public static string GetModifiedMessage(string message)
        {
            StringBuilder sb = new StringBuilder();

            // Split the input message by both \r\n and \n to handle different newline types
            string[] lines = message.Split(new[] { "\r\n", "\n" }, StringSplitOptions.None);


            bool isTable = false;
            bool hasHeader = false;
            sb.Append("<br/>");

            foreach (var line in lines)
            {
                // Trim the line to remove extra spaces
                string trimmedLine = line.Trim();

                // Check if line starts with "table" keyword
                if (trimmedLine.Equals("table", StringComparison.OrdinalIgnoreCase))
                {
                    isTable = true;
                    hasHeader = false;
                    sb.Append("<table border='1' style='width:100%; border-collapse:collapse;'>");
                    continue;
                }

                // Check if it is the end of the table
                if (isTable && trimmedLine.Equals("end table", StringComparison.OrdinalIgnoreCase))
                {
                    isTable = false;
                    sb.Append("</tbody></table><br/>");
                    continue;
                }

                // If we are inside a table and encounter the header row
                if (isTable && !hasHeader && trimmedLine.StartsWith("hn"))
                {
                    hasHeader = true;
                    sb.Append("<thead><tr>");

                    // Split header keywords and create table headers
                    string[] headers = trimmedLine.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                    foreach (var header in headers)
                    {
                        if (header.StartsWith("hn")) // Identifying the header with prefix "hn"
                        {
                            sb.AppendFormat("<th style='padding:8px; text-align:left;'>{0}</th>", header.Substring(2));
                        }
                    }
                    sb.Append("</tr></thead><tbody>");
                    continue;
                }

                // If we are inside a table and there is a line without tabs but still a table row
                if (isTable && hasHeader && !trimmedLine.Equals("end table", StringComparison.OrdinalIgnoreCase))
                {
                    sb.Append("<tr>");
                    // Split by spaces assuming single entry data without tabs
                    string[] columns = trimmedLine.Split(new[] { '\t', ' ' }, StringSplitOptions.RemoveEmptyEntries);
                    foreach (var column in columns)
                    {
                        sb.AppendFormat("<td style='padding:8px;'>{0}</td>", column);
                    }
                    sb.Append("</tr>");
                }
                else if (!isTable)
                {
                    // If not a table line, append the text with <br/>
                    sb.Append(trimmedLine + "<br/>");
                }
            }

            // Ensure the table is closed properly if not ended with "end table"
            if (isTable)
            {
                sb.Append("</tbody></table><br/>");
            }

            
            result = sb.ToString();
            HttpContext.Current.Session["NotesResult"] = result;
            string mesg = result.Replace("<", "lst").Replace(">", "fsd").Replace("/", "scd");

            return mesg;
        }

        // Note class to represent notes
        public class Note
        {
            public string ID { get; set; }
            public string Title { get; set; }
            public string Content { get; set; }
        }
        public class AddNew
        {
            public string ID { get; set; }
            public string Title { get; set; }
            public string Content { get; set; }
        }
    }
}