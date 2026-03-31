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
    public partial class WorkStatusReport : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        #region Helper Methods

        private static string[] GetUserData()
        {
            string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
            return userData.Split('|');
        }

        private static int GetEmployeeId()
        {
            return int.Parse(GetUserData()[0]);
        }

        #endregion

        #region WebMethods

        /// <summary>
        /// Gets user's work status report with pagination
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetUserWorkStatusReport(string fromDate, string toDate, string status, int pageNumber, int pageSize)
        {
            try
            {
                int employeeId = GetEmployeeId();

                // Parse dates
                DateTime? parsedFromDate = string.IsNullOrEmpty(fromDate) ? (DateTime?)null : DateTime.Parse(fromDate);
                DateTime? parsedToDate = string.IsNullOrEmpty(toDate) ? (DateTime?)null : DateTime.Parse(toDate);

                DataSet ds = Db.GetDataSet("usp_GetUserWorkStatusReport",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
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
                        TotalDays = Convert.ToInt32(summaryRow["TotalDays"]),
                        TotalMinutes = Convert.ToInt32(summaryRow["TotalMinutes"]),
                        AvgMinutesPerDay = Convert.ToInt32(summaryRow["AvgMinutesPerDay"]),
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
