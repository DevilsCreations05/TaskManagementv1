using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Services;
using WorkTree.Helpers;

namespace WorkTree.Pages
{
    public partial class ActivityReceiver : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        #region WebMethods

        /// <summary>
        /// Receives activity data from the tracker EXE and inserts into tbl_ActivityLog.
        /// </summary>
        [WebMethod]
        public static object ReceiveActivity(string email, string appName, string windowTitle, string projectName,
            string startTime, string endTime, int durationSeconds, string machineName)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(email))
                    return new { success = false, message = "Email is required." };

                if (string.IsNullOrWhiteSpace(appName))
                    return new { success = false, message = "AppName is required." };

                // Resolve email to EmployeeID
                DataTable dtEmp = Db.GetDataTable("usp_GetEmployeeByEmail",
                    new DbParam[]
                    {
                        new DbParam("@Email", DbType.String, email.Trim())
                    });

                if (dtEmp == null || dtEmp.Rows.Count == 0)
                    return new { success = false, message = "Employee not found for the provided email." };

                int employeeId = Convert.ToInt32(dtEmp.Rows[0]["EmployeeID"]);

                DateTime dtStart = DateTime.Parse(startTime);
                DateTime dtEnd = DateTime.Parse(endTime);

                // Insert the activity log
                DataTable dtResult = Db.GetDataTable("usp_InsertActivityLog",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@AppName", DbType.String, appName),
                        new DbParam("@WindowTitle", DbType.String, windowTitle ?? ""),
                        new DbParam("@ProjectName", DbType.String, projectName ?? ""),
                        new DbParam("@StartTime", DbType.DateTime, dtStart),
                        new DbParam("@EndTime", DbType.DateTime, dtEnd),
                        new DbParam("@DurationSeconds", DbType.Int32, durationSeconds),
                        new DbParam("@MachineName", DbType.String, machineName ?? "")
                    });

                long activityLogId = 0;
                if (dtResult != null && dtResult.Rows.Count > 0)
                {
                    activityLogId = Convert.ToInt64(dtResult.Rows[0]["ActivityLogID"]);
                }

                return new { success = true, activityLogId = activityLogId };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        /// <summary>
        /// Returns exclusion rules for the employee identified by email.
        /// </summary>
        [WebMethod]
        public static object GetExclusions(string email)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(email))
                    return new { success = false, message = "Email is required." };

                // Resolve email to EmployeeID
                DataTable dtEmp = Db.GetDataTable("usp_GetEmployeeByEmail",
                    new DbParam[]
                    {
                        new DbParam("@Email", DbType.String, email.Trim())
                    });

                if (dtEmp == null || dtEmp.Rows.Count == 0)
                    return new { success = false, message = "Employee not found for the provided email." };

                int employeeId = Convert.ToInt32(dtEmp.Rows[0]["EmployeeID"]);

                DataTable dt = Db.GetDataTable("usp_GetActivityExclusions",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId)
                    });

                var exclusions = dt.AsEnumerable().Select(row => new
                {
                    ExclusionType = row["ExclusionType"].ToString(),
                    ExclusionValue = row["ExclusionValue"].ToString()
                }).ToList();

                return new { success = true, exclusions = exclusions };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        /// <summary>
        /// Validates whether the given email exists in tbl_Employees.
        /// </summary>
        [WebMethod]
        public static object ValidateEmployee(string email)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(email))
                    return new { success = false, message = "Email is required." };

                DataTable dt = Db.GetDataTable("usp_GetEmployeeByEmail",
                    new DbParam[]
                    {
                        new DbParam("@Email", DbType.String, email.Trim())
                    });

                if (dt == null || dt.Rows.Count == 0)
                    return new { success = false, message = "Employee not found." };

                return new
                {
                    success = true,
                    employeeId = Convert.ToInt32(dt.Rows[0]["EmployeeID"]),
                    employeeName = dt.Rows[0]["EmployeeName"].ToString()
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        /// <summary>
        /// Gets activity logs with optional filters for the dashboard view.
        /// </summary>
        [WebMethod]
        public static object GetActivityLogs(string employeeId, string fromDate, string toDate, int pageNumber, int pageSize)
        {
            try
            {
                if (pageSize <= 0) pageSize = 50;
                if (pageNumber <= 0) pageNumber = 1;

                string whereClause = "WHERE 1=1";
                var paramList = new List<DbParam>();

                if (!string.IsNullOrWhiteSpace(employeeId) && employeeId != "0")
                {
                    whereClause += " AND a.EmployeeID = @EmployeeID";
                    paramList.Add(new DbParam("@EmployeeID", DbType.Int32, int.Parse(employeeId)));
                }

                if (!string.IsNullOrWhiteSpace(fromDate))
                {
                    whereClause += " AND a.StartTime >= @FromDate";
                    paramList.Add(new DbParam("@FromDate", DbType.DateTime, DateTime.Parse(fromDate)));
                }

                if (!string.IsNullOrWhiteSpace(toDate))
                {
                    whereClause += " AND a.StartTime <= @ToDate";
                    paramList.Add(new DbParam("@ToDate", DbType.DateTime, DateTime.Parse(toDate).AddDays(1)));
                }

                // Get total count
                string countQuery = "SELECT COUNT(*) as TotalCount FROM tbl_ActivityLog a " + whereClause;
                DataTable dtCount = Db.GetQueryTable(countQuery, paramList.ToArray());
                int totalCount = dtCount.Rows.Count > 0 ? Convert.ToInt32(dtCount.Rows[0]["TotalCount"]) : 0;

                // Get paged data
                int offset = (pageNumber - 1) * pageSize;
                string dataQuery = @"SELECT a.ActivityLogID, a.EmployeeID, e.EmployeeName, a.AppName, a.WindowTitle,
                    a.ProjectName, a.StartTime, a.EndTime, a.DurationSeconds, a.MachineName, a.CreatedDate
                    FROM tbl_ActivityLog a
                    LEFT JOIN tbl_Employees e ON a.EmployeeID = e.EmployeeID "
                    + whereClause +
                    " ORDER BY a.StartTime DESC OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY";

                paramList.Add(new DbParam("@Offset", DbType.Int32, offset));
                paramList.Add(new DbParam("@PageSize", DbType.Int32, pageSize));

                DataTable dtData = Db.GetQueryTable(dataQuery, paramList.ToArray());

                var logs = dtData.AsEnumerable().Select(row => new
                {
                    activityLogId = Convert.ToInt64(row["ActivityLogID"]),
                    employeeId = Convert.ToInt32(row["EmployeeID"]),
                    employeeName = row["EmployeeName"]?.ToString() ?? "",
                    appName = row["AppName"].ToString(),
                    windowTitle = row["WindowTitle"].ToString(),
                    projectName = row["ProjectName"]?.ToString() ?? "",
                    startTime = Convert.ToDateTime(row["StartTime"]).ToString("yyyy-MM-dd HH:mm:ss"),
                    endTime = Convert.ToDateTime(row["EndTime"]).ToString("yyyy-MM-dd HH:mm:ss"),
                    durationSeconds = Convert.ToInt32(row["DurationSeconds"]),
                    machineName = row["MachineName"]?.ToString() ?? ""
                }).ToList();

                return new { success = true, totalCount = totalCount, logs = logs };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        /// <summary>
        /// Gets list of employees who have activity logs (for filter dropdown).
        /// </summary>
        [WebMethod]
        public static object GetTrackedEmployees()
        {
            try
            {
                string query = @"SELECT DISTINCT a.EmployeeID, e.EmployeeName
                    FROM tbl_ActivityLog a
                    LEFT JOIN tbl_Employees e ON a.EmployeeID = e.EmployeeID
                    ORDER BY e.EmployeeName";
                DataTable dt = Db.GetQueryTable(query, null);

                var employees = dt.AsEnumerable().Select(row => new
                {
                    employeeId = Convert.ToInt32(row["EmployeeID"]),
                    employeeName = row["EmployeeName"]?.ToString() ?? "Unknown"
                }).ToList();

                return new { success = true, employees = employees };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        #endregion
    }
}
