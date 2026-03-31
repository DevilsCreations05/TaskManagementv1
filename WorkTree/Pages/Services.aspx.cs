using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class Services : SecurePage
    {
        private static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
        }
        [WebMethod]
        public static List<Record> GetRecords(int page)
        {
            int pageSize = 5;
            int offset = (page - 1) * pageSize;

            List<Record> records = new List<Record>();

            // Fetch records from the database
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = "SELECT header, creator, content FROM tblHelpWithTask ORDER BY ID OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@Offset", offset);
                    cmd.Parameters.AddWithValue("@PageSize", pageSize);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();
                    while (reader.Read())
                    {
                        records.Add(new Record
                        {
                            Header = reader["header"].ToString(),
                            Creator = reader["creator"].ToString(),
                            Content = reader["content"].ToString()
                        });
                    }
                }
            }

            return records; // Return the list of records (which will be converted to JSON)
        }

        [WebMethod]
        public static List<Dictionary<string, string>> GetProjectDetails(List<string> projectIDs)
        {
            string joinedIDs = projectIDs == null || projectIDs.Count == 0 ? null : string.Join(",", projectIDs);

            DataTable dt = Db.GetDataTable("GetProjectDetailsByIDs", new DbParam[]
            {
        new DbParam("@ProjectIDs", DbType.String, joinedIDs)
            });

            return dt.AsEnumerable().Select(row => dt.Columns.Cast<DataColumn>()
                .ToDictionary(col => col.ColumnName, col => row[col].ToString())).ToList();
        }

        [WebMethod]
        public static RepositoryResult PerformGitClone(string gitUrl, string destinationPath)
        {
            try
            {
                // Validate inputs
                if (string.IsNullOrWhiteSpace(gitUrl) || string.IsNullOrWhiteSpace(destinationPath))
                {
                    return new RepositoryResult
                    {
                        Success = false,
                        Message = "Git URL and destination path are required."
                    };
                }

                // Check if Git is available on the system
                if (!IsGitAvailable())
                {
                    return new RepositoryResult
                    {
                        Success = false,
                        Message = "Git client is not installed or not available in PATH."
                    };
                }

                // Prepare the Git clone command
                string arguments = $"clone \"{gitUrl}\" \"{destinationPath}\"";

                ProcessStartInfo startInfo = new ProcessStartInfo
                {
                    FileName = "git",
                    Arguments = arguments,
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true
                };

                using (Process process = Process.Start(startInfo))
                {
                    // Set a timeout (e.g., 5 minutes)
                    bool finished = process.WaitForExit(300000); // 5 minutes timeout

                    if (!finished)
                    {
                        process.Kill();
                        return new RepositoryResult
                        {
                            Success = false,
                            Message = "Git clone timed out after 5 minutes."
                        };
                    }

                    string output = process.StandardOutput.ReadToEnd();
                    string error = process.StandardError.ReadToEnd();

                    if (process.ExitCode == 0)
                    {
                        return new RepositoryResult
                        {
                            Success = true,
                            Message = "Git clone completed successfully.",
                            Output = output
                        };
                    }
                    else
                    {
                        return new RepositoryResult
                        {
                            Success = false,
                            Message = "Git clone failed: " + error,
                            Output = output
                        };
                    }
                }
            }
            catch (Exception ex)
            {
                return new RepositoryResult
                {
                    Success = false,
                    Message = "An error occurred generating the command: " + ex.Message
                };
            }
        }

        [WebMethod]
        public static RepositoryResult PerformSvnCheckout(string svnUrl, string destinationPath)
        {
            try
            {
                // Validate inputs
                if (string.IsNullOrWhiteSpace(svnUrl) || string.IsNullOrWhiteSpace(destinationPath))
                {
                    return new RepositoryResult
                    {
                        Success = false,
                        Message = "SVN URL and destination path are required."
                    };
                }

                // Create the parent directory if it doesn't exist
                string parentDirectory = Path.GetDirectoryName(destinationPath);
                if (!string.IsNullOrEmpty(parentDirectory) && !Directory.Exists(parentDirectory))
                {
                    try
                    {
                        Directory.CreateDirectory(parentDirectory);
                        System.Diagnostics.Debug.WriteLine($"Created parent directory: {parentDirectory}");
                    }
                    catch (Exception ex)
                    {
                        return new RepositoryResult
                        {
                            Success = false,
                            Message = $"Failed to create parent directory: {parentDirectory}. Error: {ex.Message}"
                        };
                    }
                }

                // Check if the destination path already exists
                if (Directory.Exists(destinationPath))
                {
                    return new RepositoryResult
                    {
                        Success = false,
                        Message = $"Destination directory already exists: {destinationPath}. Please choose a different location or delete the existing directory."
                    };
                }

                // Check if SVN is available on the system
                if (!IsSvnAvailable())
                {
                    return new RepositoryResult
                    {
                        Success = false,
                        Message = "SVN client is not installed or not available in PATH."
                    };
                }

                // Prepare the SVN checkout command
                string arguments = $"checkout \"{svnUrl}\" \"{destinationPath}\"";

                ProcessStartInfo startInfo = new ProcessStartInfo
                {
                    FileName = "svn",
                    Arguments = arguments,
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true,
                    WorkingDirectory = parentDirectory
                };

                using (Process process = Process.Start(startInfo))
                {
                    // Set a timeout (e.g., 5 minutes)
                    bool finished = process.WaitForExit(300000); // 5 minutes timeout

                    if (!finished)
                    {
                        process.Kill();
                        return new RepositoryResult
                        {
                            Success = false,
                            Message = "SVN checkout timed out after 5 minutes."
                        };
                    }

                    string output = process.StandardOutput.ReadToEnd();
                    string error = process.StandardError.ReadToEnd();

                    if (process.ExitCode == 0)
                    {
                        return new RepositoryResult
                        {
                            Success = true,
                            Message = "SVN checkout completed successfully.",
                            Output = output
                        };
                    }
                    else
                    {
                        return new RepositoryResult
                        {
                            Success = false,
                            Message = "SVN checkout failed: " + error,
                            Output = output
                        };
                    }
                }
            }
            catch (Exception ex)
            {
                // Log the exception (you may want to use your existing logging mechanism)
                System.Diagnostics.Debug.WriteLine($"SVN checkout error: {ex.Message}");

                return new RepositoryResult
                {
                    Success = false,
                    Message = "An error occurred during SVN checkout: " + ex.Message
                };
            }
        }

        private static bool IsGitAvailable()
        {
            try
            {
                ProcessStartInfo startInfo = new ProcessStartInfo
                {
                    FileName = "git",
                    Arguments = "--version",
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true
                };

                using (Process process = Process.Start(startInfo))
                {
                    process.WaitForExit(5000); // 5 seconds timeout
                    return process.ExitCode == 0;
                }
            }
            catch
            {
                return false;
            }
        }

        private static bool IsSvnAvailable()
        {
            try
            {
                ProcessStartInfo startInfo = new ProcessStartInfo
                {
                    FileName = "svn",
                    Arguments = "--version",
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true
                };

                using (Process process = Process.Start(startInfo))
                {
                    process.WaitForExit(5000); // 5 seconds timeout
                    return process.ExitCode == 0;
                }
            }
            catch
            {
                return false;
            }
        }

        [WebMethod]
        public static List<ProjectNote> GetProjectNotes(int projectId)
        {
            List<ProjectNote> notes = new List<ProjectNote>();
            DataTable dt = Db.GetDataTable("usp_GetProjectNotes", new DbParam[]
            {
                new DbParam("@ProjectID", DbType.Int32, projectId)
            });

            foreach (DataRow row in dt.Rows)
            {
                notes.Add(new ProjectNote
                {
                    NoteID = Convert.ToInt32(row["NoteID"]),
                    ProjectID = Convert.ToInt32(row["ProjectID"]),
                    NoteText = row["NoteText"].ToString(),
                    CreatedBy = Convert.ToInt32(row["CreatedBy"]),
                    CreatedByName = row["CreatedByName"].ToString(),
                    CreatedDate = Convert.ToDateTime(row["CreatedDate"]).ToString("yyyy-MM-dd HH:mm")
                });
            }
            return notes;
        }

        [WebMethod]
        public static object SaveProjectNote(int projectId, string noteText)
        {
            try
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                int employeeId = int.Parse(userData[0]);
                string employeeName = userData[1];

                DataTable dt = Db.GetDataTable("usp_SaveProjectNote", new DbParam[]
                {
                    new DbParam("@ProjectID", DbType.Int32, projectId),
                    new DbParam("@NoteText", DbType.String, noteText),
                    new DbParam("@CreatedBy", DbType.Int32, employeeId),
                    new DbParam("@CreatedByName", DbType.String, employeeName)
                });

                int noteId = Convert.ToInt32(dt.Rows[0]["NoteID"]);
                return new { success = true, noteId = noteId, createdByName = employeeName };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object DeleteProjectNote(int noteId)
        {
            try
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                int employeeId = int.Parse(userData[0]);
                string role = userData[2];

                DataTable dt = Db.GetDataTable("usp_DeleteProjectNote", new DbParam[]
                {
                    new DbParam("@NoteID", DbType.Int32, noteId),
                    new DbParam("@RequestedBy", DbType.Int32, employeeId),
                    new DbParam("@Role", DbType.String, role)
                });

                int rowsAffected = Convert.ToInt32(dt.Rows[0]["RowsAffected"]);
                return new { success = rowsAffected > 0, message = rowsAffected > 0 ? "Note deleted." : "Could not delete note." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        public class ProjectNote
        {
            public int NoteID { get; set; }
            public int ProjectID { get; set; }
            public string NoteText { get; set; }
            public int CreatedBy { get; set; }
            public string CreatedByName { get; set; }
            public string CreatedDate { get; set; }
        }

        // Define a class to map to the table columns
        public class Record
        {
            public string Header { get; set; }
            public string Creator { get; set; }
            public string Content { get; set; }
        }

        public class RepositoryResult
        {
            public bool Success { get; set; }
            public string Message { get; set; }
            public string Output { get; set; }
        }

        public class SvnCheckoutResult
        {
            public bool Success { get; set; }
            public string Message { get; set; }
            public string Output { get; set; }
        }
    }
}