using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class AdminWorkStatusReport : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is admin
            string userData = ((FormsIdentity)User.Identity).Ticket.UserData;
            string[] parts = userData.Split('|');
            string role = parts.Length > 2 ? parts[2] : "";

            if (role != "Admin")
            {
                Response.Redirect("~/Pages/AccessDenied.aspx");
            }
        }

        #region WebMethods

        /// <summary>
        /// Gets all employees for the filter dropdown
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetAllEmployees()
        {
            try
            {
                DataTable dt = Db.GetDataTable("usp_GetAllEmployeesForFilter", new DbParam[] { });

                if (dt == null || dt.Rows.Count == 0)
                {
                    return new { success = true, data = new List<object>() };
                }

                var employees = dt.AsEnumerable().Select(row => new
                {
                    EmployeeID = Convert.ToInt32(row["EmployeeID"]),
                    EmployeeName = row["EmployeeName"].ToString(),
                    Department = row["Department"]?.ToString() ?? ""
                }).ToList();

                return new { success = true, data = employees };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets admin work status report with pagination
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetAdminWorkStatusReport(int? employeeId, string fromDate, string toDate, string status, int pageNumber, int pageSize)
        {
            try
            {
                // Parse dates
                DateTime? parsedFromDate = string.IsNullOrEmpty(fromDate) ? (DateTime?)null : DateTime.Parse(fromDate);
                DateTime? parsedToDate = string.IsNullOrEmpty(toDate) ? (DateTime?)null : DateTime.Parse(toDate);

                DataSet ds = Db.GetDataSet("usp_GetAdminWorkStatusReport",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId ?? (object)DBNull.Value),
                        new DbParam("@FromDate", DbType.Date, parsedFromDate ?? (object)DBNull.Value),
                        new DbParam("@ToDate", DbType.Date, parsedToDate ?? (object)DBNull.Value),
                        new DbParam("@Status", DbType.String, string.IsNullOrEmpty(status) ? (object)DBNull.Value : status),
                        new DbParam("@PageNumber", DbType.Int32, pageNumber),
                        new DbParam("@PageSize", DbType.Int32, pageSize)
                    });

                // Get total count
                int totalCount = 0;
                if (ds.Tables[0].Rows.Count > 0)
                {
                    totalCount = Convert.ToInt32(ds.Tables[0].Rows[0]["TotalCount"]);
                }

                // Get records
                var records = ds.Tables[1].AsEnumerable().Select(row => new
                {
                    WorkStatusID = Convert.ToInt32(row["WorkStatusID"]),
                    EmployeeID = Convert.ToInt32(row["EmployeeID"]),
                    EmployeeName = row["EmployeeName"].ToString(),
                    Department = row["Department"]?.ToString() ?? "",
                    WorkDate = Convert.ToDateTime(row["WorkDate"]).ToString("yyyy-MM-dd"),
                    FromTime = row["FromTime"].ToString(),
                    ToTime = row["ToTime"].ToString(),
                    TotalMinutes = Convert.ToInt32(row["TotalMinutes"]),
                    Status = row["Status"].ToString(),
                    Remarks = row["Remarks"]?.ToString() ?? "",
                    TaskCount = Convert.ToInt32(row["TaskCount"]),
                    TotalAllocatedMinutes = Convert.ToInt32(row["TotalAllocatedMinutes"])
                }).ToList();

                // Get summary
                object summary = null;
                if (ds.Tables[2].Rows.Count > 0)
                {
                    var summaryRow = ds.Tables[2].Rows[0];
                    summary = new
                    {
                        TotalEmployees = Convert.ToInt32(summaryRow["TotalEmployees"]),
                        TotalEntries = Convert.ToInt32(summaryRow["TotalEntries"]),
                        TotalMinutes = Convert.ToInt32(summaryRow["TotalMinutes"]),
                        AvgMinutesPerEntry = Convert.ToInt32(summaryRow["AvgMinutesPerEntry"]),
                        SubmittedCount = Convert.ToInt32(summaryRow["SubmittedCount"]),
                        DraftCount = Convert.ToInt32(summaryRow["DraftCount"])
                    };
                }

                return new
                {
                    success = true,
                    totalCount = totalCount,
                    records = records,
                    summary = summary
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        #endregion
    }
}
