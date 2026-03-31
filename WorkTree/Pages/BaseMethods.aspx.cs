using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Threading;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class BaseMethods : System.Web.UI.Page
    {
        private static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        [WebMethod]
        public static Dictionary<string, object> GetFilteredData(Dictionary<string, string> filters, string sp_procedure, int pageIndex, int pageSize)
        {
            List<Dictionary<string, object>> data = new List<Dictionary<string, object>>();
            int totalRecords = 0;
            if (string.IsNullOrEmpty(sp_procedure))
            {
                throw new ArgumentException("Stored procedure name cannot be null or empty.");
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                using (SqlCommand cmd = new SqlCommand(sp_procedure, conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    foreach (var filter in filters)
                    {
                        cmd.Parameters.AddWithValue("@" + filter.Key, string.IsNullOrEmpty(filter.Value) ? (object)DBNull.Value : filter.Value);
                    }
                    cmd.Parameters.AddWithValue("@PageIndex", pageIndex);
                    cmd.Parameters.AddWithValue("@PageSize", pageSize);
                    conn.Open();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        // Read total records from the first result set
                        if (reader.Read())
                        {
                            totalRecords = reader.GetInt32(reader.GetOrdinal("TotalRecords"));
                        }

                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                Dictionary<string, object> row = new Dictionary<string, object>();
                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    row[reader.GetName(i)] = reader[i];
                                }
                                data.Add(row);
                            }
                        }
                    }
                }
            }
            return new Dictionary<string, object>
                 {
                     { "data", data },
                     { "totalRecords", totalRecords }
                 };
        }
        [WebMethod]
        public static void SetSessionValues(string key, string value)
        {
            HttpContext.Current.Session[key] = value;
        }
        [WebMethod(EnableSession = true)]
        public static object GetActiveProjects()
        {
            try
            {
                // Get employee ID from the authentication ticket
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);

                // Get projects using the stored procedure
                DataTable dt = Db.GetDataTable("usp_GetActiveProjects",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId)
                    });

                // Convert to list of objects for JSON serialization
                var projects = dt.AsEnumerable().Select(row => new
                {
                    ProjectID = row["ProjectID"],
                    ProjectName = row["ProjectName"].ToString(),
                    ClientName = row["ClientName"].ToString()
                }).ToList();

                return new { success = true, data = projects };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }
        [WebMethod]
        public static List<string> GetUserMenuPermissions()
        {
            List<string> permissions = new List<string>();
            try
            {
                if (HttpContext.Current.User.Identity.IsAuthenticated)
                {
                    FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                    string[] userData = ticket.UserData.Split('|');
                    string employeeId = userData[0]; // EmployeeID

                    // Get permissions using PageAccessManager
                    permissions = PageAccessManager.GetUserPagePermissions(employeeId);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error in GetUserMenuPermissions: {ex.Message}");
            }
            return permissions;
        }
    }
}