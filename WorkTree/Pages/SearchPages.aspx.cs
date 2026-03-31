using System;
using System.Collections.Generic;
using System.Data;
using System.Web.Services;
using System.Web.Script.Services;
using WorkTree.Modules;
using WorkTree.Helpers;
using Newtonsoft.Json;
using System.Web;

namespace WorkTree.Pages
{
    public partial class SearchPages : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // No page load logic needed
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static string SearchPage(string searchQuery)
        {
            try
            {
                // Get the current user's employee ID
                string employeeId = HttpContext.Current.User.Identity.Name;

                // Query to search pages with permissions
                string query = @"
                    SELECT DISTINCT 
                        p.PageID,
                        p.PageCode,
                        p.PageName,
                         p.PageName + '.aspx' as PageUrl
                    FROM tbl_Pages p
                    INNER JOIN tbl_PageRolePermissions prp ON p.PageID = prp.PageID
                    INNER JOIN tbl_Roles r ON prp.RoleID = r.RoleID
                    INNER JOIN tbl_UserRole ur ON ur.RoleID = r.RoleID
                    WHERE ur.EmployeeID = @EmployeeID
                    AND p.IsActive = 1
                    AND prp.IsActive = 1
                    AND (
                        p.PageName LIKE @SearchQuery
                        OR p.PageCode LIKE @SearchQuery
                    )
                    ORDER BY p.PageName";

                var parameters = new DbParam[]
                {
                    new DbParam("@EmployeeID", DbType.String, employeeId),
                    new DbParam("@SearchQuery", DbType.String, $"%{searchQuery}%")
                };

                DataTable dt = Db.GetQueryTable(query, parameters);
                var results = new List<object>();

                foreach (DataRow row in dt.Rows)
                {
                    results.Add(new
                    {
                        PageID = row["PageID"],
                        PageCode = row["PageCode"],
                        PageName = row["PageName"],
                        PageUrl = row["PageUrl"]
                    });
                }

                return JsonConvert.SerializeObject(results);
            }
            catch (Exception ex)
            {
                // Log the error
                System.Diagnostics.Debug.WriteLine($"Error in SearchPages: {ex.Message}");
                return JsonConvert.SerializeObject(new List<object>());
            }
        }
    }
} 