using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class ProjectDetails : SecurePage
    {
        private static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        [WebMethod]
        public static List<Dictionary<string, string>> GetProjectDetails(List<string> projectIDs)
        {
            try
            {
                string joinedIDs = projectIDs == null || projectIDs.Count == 0 ? null : string.Join(",", projectIDs);

                DataTable dt = Db.GetDataTable("GetProjectDetailsByIDs", new DbParam[]
                {
                    new DbParam("@ProjectIDs", DbType.String, joinedIDs)
                });

                var result = dt.AsEnumerable().Select(row => dt.Columns.Cast<DataColumn>()
                    .ToDictionary(col => col.ColumnName, col => row[col]?.ToString() ?? string.Empty)).ToList();

                return result;
            }
            catch (Exception ex)
            {
                // Log the exception (you may want to use your existing logging mechanism)
                System.Diagnostics.Debug.WriteLine($"Error in GetProjectDetails: {ex.Message}");
                
                // Return empty list on error rather than throwing
                return new List<Dictionary<string, string>>();
            }
        }

        [WebMethod]
        public static List<Dictionary<string, string>> GetActiveProjects()
        {
            try
            {
                DataTable dt = Db.GetDataTable("GetActiveProjects", new DbParam[] { });

                var result = dt.AsEnumerable().Select(row => dt.Columns.Cast<DataColumn>()
                    .ToDictionary(col => col.ColumnName, col => row[col]?.ToString() ?? string.Empty)).ToList();

                return result;
            }
            catch (Exception ex)
            {
                // Log the exception
                System.Diagnostics.Debug.WriteLine($"Error in GetActiveProjects: {ex.Message}");
                
                // Return empty list on error
                return new List<Dictionary<string, string>>();
            }
        }

        [WebMethod]
        public static Dictionary<string, object> GetProjectStatistics(List<string> projectIDs)
        {
            try
            {
                string joinedIDs = projectIDs == null || projectIDs.Count == 0 ? null : string.Join(",", projectIDs);

                var stats = new Dictionary<string, object>
                {
                    ["totalProjects"] = 0,
                    ["activeConnections"] = 0,
                    ["selectedCount"] = projectIDs?.Count ?? 0
                };

                // Get total projects count
                DataTable dtTotal = Db.GetDataTable("GetActiveProjects", new DbParam[] { });
                stats["totalProjects"] = dtTotal.Rows.Count;

                // Get selected projects details for active connections count
                if (!string.IsNullOrEmpty(joinedIDs))
                {
                    DataTable dtSelected = Db.GetDataTable("GetProjectDetailsByIDs", new DbParam[]
                    {
                        new DbParam("@ProjectIDs", DbType.String, joinedIDs)
                    });

                    // Count projects with valid FTP connections
                    int activeConnections = dtSelected.AsEnumerable()
                        .Count(row => !string.IsNullOrEmpty(row["FTPSLink"]?.ToString()) && 
                                     !string.IsNullOrEmpty(row["FTPSUserID"]?.ToString()));
                    
                    stats["activeConnections"] = activeConnections;
                }

                return stats;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error in GetProjectStatistics: {ex.Message}");
                
                return new Dictionary<string, object>
                {
                    ["totalProjects"] = 0,
                    ["activeConnections"] = 0,
                    ["selectedCount"] = 0
                };
            }
        }
    }
}