using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.Security;
using System.Web.Services;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class DailyWorkStatus : SecurePage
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

        private static string GetUserRole()
        {
            var data = GetUserData();
            return data.Length > 2 ? data[2] : "";
        }

        #endregion

        #region WebMethods

        /// <summary>
        /// Gets daily work status for a specific date
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetDailyWorkStatus(string workDate, object employeeId)
        {
            try
            {
                // Use provided employeeId (for admin view) or get from current user
                int empId;
                if (employeeId != null && int.TryParse(employeeId.ToString(), out int parsedId))
                {
                    empId = parsedId;
                }
                else
                {
                    empId = GetEmployeeId();
                }
                DateTime date = DateTime.Parse(workDate);

                DataSet ds = Db.GetDataSet("usp_GetDailyWorkStatus",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, empId),
                        new DbParam("@WorkDate", DbType.Date, date)
                    });

                // Check if we have valid data
                if (ds == null || ds.Tables.Count < 2)
                {
                    return new { success = true, header = (object)null, details = new List<object>() };
                }

                // Header data
                object header = null;
                if (ds.Tables[0].Rows.Count > 0)
                {
                    var row = ds.Tables[0].Rows[0];
                    header = new
                    {
                        WorkStatusID = Convert.ToInt32(row["WorkStatusID"]),
                        EmployeeID = Convert.ToInt32(row["EmployeeID"]),
                        WorkDate = Convert.ToDateTime(row["WorkDate"]).ToString("yyyy-MM-dd"),
                        FromTime = row["FromTime"].ToString(),
                        ToTime = row["ToTime"].ToString(),
                        TotalMinutes = Convert.ToInt32(row["TotalMinutes"]),
                        Status = row["Status"].ToString(),
                        Remarks = row["Remarks"]?.ToString() ?? ""
                    };
                }

                // Details data
                var details = ds.Tables[1].AsEnumerable().Select(row => new
                {
                    WorkStatusDetailID = Convert.ToInt32(row["WorkStatusDetailID"]),
                    WorkStatusID = Convert.ToInt32(row["WorkStatusID"]),
                    TaskAssignmentID = row["TaskAssignmentID"] != DBNull.Value ? Convert.ToInt32(row["TaskAssignmentID"]) : (int?)null,
                    TaskID = row["TaskID"] != DBNull.Value ? Convert.ToInt32(row["TaskID"]) : (int?)null,
                    ProjectID = row["ProjectID"] != DBNull.Value ? Convert.ToInt32(row["ProjectID"]) : (int?)null,
                    WorkDescription = row["WorkDescription"] != DBNull.Value ? row["WorkDescription"].ToString() : "",
                    TimeSpentMinutes = Convert.ToInt32(row["TimeSpentMinutes"]),
                    FromTime = row["FromTime"] != DBNull.Value ? row["FromTime"].ToString() : "",
                    ToTime = row["ToTime"] != DBNull.Value ? row["ToTime"].ToString() : "",
                    IsAutoFilled = row["IsAutoFilled"] != DBNull.Value && Convert.ToBoolean(row["IsAutoFilled"]),
                    IsPendingTask = row["IsPendingTask"] != DBNull.Value && Convert.ToBoolean(row["IsPendingTask"]),
                    TaskTitle = row["TaskTitle"] != DBNull.Value ? row["TaskTitle"].ToString() : "",
                    ProjectName = row["ProjectName"] != DBNull.Value ? row["ProjectName"].ToString() : ""
                }).ToList();

                return new { success = true, header = header, details = details };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets assigned tasks for auto-fill functionality
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetAutoFillTasks(string workDate)
        {
            try
            {
                int employeeId = GetEmployeeId();
                DateTime date = DateTime.Parse(workDate);

                DataTable dt = Db.GetDataTable("usp_GetAssignedTasksForAutoFill",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@WorkDate", DbType.Date, date)
                    });

                var tasks = dt.AsEnumerable().Select(row => new
                {
                    TaskAssignmentID = Convert.ToInt32(row["TaskAssignmentID"]),
                    TaskID = Convert.ToInt32(row["TaskID"]),
                    ProjectID = Convert.ToInt32(row["ProjectID"]),
                    TaskTitle = row["TaskTitle"].ToString(),
                    Description = row["Description"]?.ToString() ?? "",
                    Points = Convert.ToInt32(row["Points"]),
                    DueDate = row["DueDate"] != DBNull.Value ? Convert.ToDateTime(row["DueDate"]).ToString("yyyy-MM-dd") : "",
                    Status = row["Status"].ToString(),
                    ProjectName = row["ProjectName"].ToString(),
                    PriorityScore = Convert.ToInt32(row["PriorityScore"])
                }).ToList();

                return new { success = true, data = tasks };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets pending tasks from past days as suggestions
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetPendingTasksSuggestions(string workDate)
        {
            try
            {
                int employeeId = GetEmployeeId();
                DateTime date = DateTime.Parse(workDate);

                DataTable dt = Db.GetDataTable("usp_GetPendingTasksSuggestions",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@WorkDate", DbType.Date, date)
                    });

                var tasks = dt.AsEnumerable().Select(row => new
                {
                    TaskAssignmentID = Convert.ToInt32(row["TaskAssignmentID"]),
                    TaskID = Convert.ToInt32(row["TaskID"]),
                    ProjectID = Convert.ToInt32(row["ProjectID"]),
                    TaskTitle = row["TaskTitle"].ToString(),
                    Description = row["Description"]?.ToString() ?? "",
                    Points = Convert.ToInt32(row["Points"]),
                    DueDate = row["DueDate"] != DBNull.Value ? Convert.ToDateTime(row["DueDate"]).ToString("yyyy-MM-dd") : "",
                    Status = row["Status"].ToString(),
                    ProjectName = row["ProjectName"].ToString(),
                    AssignedDate = row["AssignedDate"] != DBNull.Value ? Convert.ToDateTime(row["AssignedDate"]).ToString("yyyy-MM-dd") : "",
                    DaysOverdue = Convert.ToInt32(row["DaysOverdue"])
                }).ToList();

                return new { success = true, data = tasks };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Saves daily work status
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object SaveDailyWorkStatus(DailyWorkStatusModel model)
        {
            try
            {
                int employeeId = GetEmployeeId();
                DateTime date = DateTime.Parse(model.WorkDate);

                // Serialize details to JSON
                var serializer = new JavaScriptSerializer();
                string detailsJson = serializer.Serialize(model.Details);

                // Pass time as string - SQL Server will handle the conversion
                DataTable dt = Db.GetDataTable("usp_SaveDailyWorkStatus",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@WorkDate", DbType.Date, date),
                        new DbParam("@FromTime", DbType.String, model.FromTime ?? "09:00"),
                        new DbParam("@ToTime", DbType.String, model.ToTime ?? "18:00"),
                        new DbParam("@TotalMinutes", DbType.Int32, model.TotalMinutes),
                        new DbParam("@Status", DbType.String, model.Status ?? "Draft"),
                        new DbParam("@Remarks", DbType.String, model.Remarks ?? ""),
                        new DbParam("@CreatedBy", DbType.Int32, employeeId),
                        new DbParam("@Details", DbType.String, detailsJson)
                    });

                if (dt.Rows.Count > 0)
                {
                    string result = dt.Rows[0]["Result"].ToString();
                    if (result == "Success")
                    {
                        return new { success = true, workStatusId = Convert.ToInt32(dt.Rows[0]["WorkStatusID"]) };
                    }
                    return new { success = false, error = result };
                }

                return new { success = false, error = "No response from database" };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets user's work settings
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetUserWorkSettings()
        {
            try
            {
                int employeeId = GetEmployeeId();

                DataTable dt = Db.GetDataTable("usp_GetUserWorkSettings",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId)
                    });

                if (dt.Rows.Count > 0)
                {
                    var row = dt.Rows[0];
                    return new
                    {
                        success = true,
                        data = new
                        {
                            SettingID = Convert.ToInt32(row["SettingID"]),
                            EmployeeID = Convert.ToInt32(row["EmployeeID"]),
                            DefaultFromTime = row["DefaultFromTime"].ToString(),
                            DefaultToTime = row["DefaultToTime"].ToString(),
                            DefaultWorkingMinutes = Convert.ToInt32(row["DefaultWorkingMinutes"]),
                            BreakMinutes = Convert.ToInt32(row["BreakMinutes"])
                        }
                    };
                }

                return new { success = false, error = "No settings found" };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Saves user's work settings
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object SaveUserWorkSettings(UserWorkSettingsModel model)
        {
            try
            {
                int employeeId = GetEmployeeId();

                // Pass time as string - SQL Server will handle the conversion
                Db.ExecuteNonQuery("usp_SaveUserWorkSettings",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@DefaultFromTime", DbType.String, model.DefaultFromTime ?? "09:00"),
                        new DbParam("@DefaultToTime", DbType.String, model.DefaultToTime ?? "18:00"),
                        new DbParam("@DefaultWorkingMinutes", DbType.Int32, model.DefaultWorkingMinutes),
                        new DbParam("@BreakMinutes", DbType.Int32, model.BreakMinutes)
                    });

                return new { success = true };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Checks if a date is editable
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object CheckEditPermission(string workDate)
        {
            try
            {
                int employeeId = GetEmployeeId();
                string userRole = GetUserRole();
                DateTime date = DateTime.Parse(workDate);

                DataTable dt = Db.GetDataTable("usp_CheckEditPermission",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@WorkDate", DbType.Date, date),
                        new DbParam("@UserRole", DbType.String, userRole)
                    });

                if (dt.Rows.Count > 0)
                {
                    return new
                    {
                        success = true,
                        canEdit = Convert.ToBoolean(dt.Rows[0]["CanEdit"]),
                        reason = dt.Rows[0]["Reason"].ToString()
                    };
                }

                return new { success = false, canEdit = false, reason = "Unable to check permissions" };
            }
            catch (Exception ex)
            {
                return new { success = false, canEdit = false, reason = ex.Message };
            }
        }

        /// <summary>
        /// Gets admin work status settings
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetAdminSettings()
        {
            try
            {
                DataTable dt = Db.GetDataTable("usp_GetAdminWorkStatusSettings", new DbParam[] { });

                if (dt == null || dt.Rows.Count == 0)
                {
                    return new { success = true, data = new Dictionary<string, object>() };
                }

                var settings = dt.AsEnumerable().ToDictionary(
                    row => row["SettingKey"].ToString(),
                    row => new
                    {
                        Value = row["SettingValue"].ToString(),
                        DataType = row["DataType"].ToString(),
                        Description = row["Description"]?.ToString() ?? ""
                    });

                return new { success = true, data = settings };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets active projects for dropdown
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetActiveProjectsForWorkStatus()
        {
            try
            {
                DataTable dt = Db.GetDataTable("usp_GetActiveProjectsForWorkStatus", new DbParam[] { });

                if (dt == null || dt.Rows.Count == 0)
                {
                    return new { success = true, data = new List<object>() };
                }

                var projects = dt.AsEnumerable().Select(row => new
                {
                    ProjectID = Convert.ToInt32(row["ProjectID"]),
                    ProjectName = row["ProjectName"].ToString()
                }).ToList();

                return new { success = true, data = projects };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets tasks for a specific project
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetTasksByProject(int projectId)
        {
            try
            {
                int employeeId = GetEmployeeId();

                DataTable dt = Db.GetDataTable("usp_GetTasksByProject",
                    new DbParam[]
                    {
                        new DbParam("@ProjectID", DbType.Int32, projectId),
                        new DbParam("@EmployeeID", DbType.Int32, employeeId)
                    });

                var tasks = dt.AsEnumerable().Select(row => new
                {
                    TaskID = Convert.ToInt32(row["TaskID"]),
                    TaskTitle = row["TaskTitle"].ToString()
                }).ToList();

                return new { success = true, data = tasks };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Calculates auto-fill time allocation based on task priority
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object CalculateAutoFill(string workDate, int totalMinutes)
        {
            try
            {
                int employeeId = GetEmployeeId();
                DateTime date = DateTime.Parse(workDate);

                DataTable dt = Db.GetDataTable("usp_GetAssignedTasksForAutoFill",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@WorkDate", DbType.Date, date)
                    });

                if (dt.Rows.Count == 0)
                {
                    return new { success = true, data = new List<object>() };
                }

                var tasks = dt.AsEnumerable().Select(row => new
                {
                    TaskAssignmentID = Convert.ToInt32(row["TaskAssignmentID"]),
                    TaskID = Convert.ToInt32(row["TaskID"]),
                    ProjectID = Convert.ToInt32(row["ProjectID"]),
                    TaskTitle = row["TaskTitle"].ToString(),
                    ProjectName = row["ProjectName"].ToString(),
                    Points = Convert.ToInt32(row["Points"]),
                    PriorityScore = Convert.ToInt32(row["PriorityScore"])
                }).ToList();

                // Calculate total points for proportional distribution
                int totalPoints = tasks.Sum(t => t.Points);
                if (totalPoints == 0) totalPoints = tasks.Count;

                int remainingMinutes = totalMinutes;
                var result = new List<object>();

                foreach (var task in tasks)
                {
                    // Calculate proportional time
                    double proportion = (double)task.Points / totalPoints;
                    int allocatedMinutes = (int)(totalMinutes * proportion);

                    // Ensure minimum 15 minutes
                    allocatedMinutes = Math.Max(15, allocatedMinutes);
                    allocatedMinutes = Math.Min(allocatedMinutes, remainingMinutes);

                    if (allocatedMinutes > 0)
                    {
                        result.Add(new
                        {
                            TaskAssignmentID = task.TaskAssignmentID,
                            TaskID = task.TaskID,
                            ProjectID = task.ProjectID,
                            WorkDescription = task.TaskTitle,
                            ProjectName = task.ProjectName,
                            TimeSpentMinutes = allocatedMinutes,
                            IsAutoFilled = true,
                            IsPendingTask = false
                        });

                        remainingMinutes -= allocatedMinutes;
                    }

                    if (remainingMinutes <= 0) break;
                }

                return new { success = true, data = result };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        #endregion
    }

    #region Models

    public class DailyWorkStatusModel
    {
        public int WorkStatusID { get; set; }
        public string WorkDate { get; set; }
        public string FromTime { get; set; }
        public string ToTime { get; set; }
        public int TotalMinutes { get; set; }
        public string Status { get; set; }
        public string Remarks { get; set; }
        public List<WorkStatusDetailModel> Details { get; set; }
    }

    public class WorkStatusDetailModel
    {
        public int WorkStatusDetailID { get; set; }
        public int? TaskAssignmentID { get; set; }
        public int? TaskID { get; set; }
        public int? ProjectID { get; set; }
        public string WorkDescription { get; set; }
        public int TimeSpentMinutes { get; set; }
        public string FromTime { get; set; }
        public string ToTime { get; set; }
        public bool IsAutoFilled { get; set; }
        public bool IsPendingTask { get; set; }
    }

    public class UserWorkSettingsModel
    {
        public int SettingID { get; set; }
        public string DefaultFromTime { get; set; }
        public string DefaultToTime { get; set; }
        public int DefaultWorkingMinutes { get; set; }
        public int BreakMinutes { get; set; }
    }

    #endregion
}
