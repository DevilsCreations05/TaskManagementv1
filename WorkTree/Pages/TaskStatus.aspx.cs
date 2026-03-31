using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class TaskStatus : SecurePage
    {
        static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        [WebMethod]
        public static string SaveNote(int taskId, int empId, string noteText)
        {
            try
            {
                DbParam[] param = new DbParam[]
                {
                    new DbParam("@TaskID", DbType.Int32, taskId),
                    new DbParam("@EmployeeID", DbType.Int32, empId),
                    new DbParam("@NoteText", DbType.String, noteText)
                };

                Db.ExecuteNonQuery("usp_SaveTaskNote", param);
                return "success";
            }
            catch (Exception ex)
            {
                return "error: " + ex.Message;
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetAssignedTasks(int pageNumber, int pageSize, string projectId = null, string status = null, string date = null)
        {
            // Extract from FormsAuthenticationTicket
            string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
            string[] userParts = userData.Split('|');
            int employeeId = int.Parse(userParts[0]);

            // Get paginated data with total count
            DataSet ds = Db.GetDataSet("usp_GetAssignedTasksPaged",
                new DbParam[]
                {
                    new DbParam("@EmployeeID", DbType.Int32, employeeId),
                    new DbParam("@PageNumber", DbType.Int32, pageNumber),
                    new DbParam("@PageSize", DbType.Int32, pageSize),
                    new DbParam("@ProjectID", DbType.String, projectId),
                    new DbParam("@Status", DbType.String, status),
                    new DbParam("@Date", DbType.String, date)
                });

            // First table: tasks data
            var tasks = ds.Tables[0].AsEnumerable().Select(row => new
            {
                TaskAssignmentID = row["TaskAssignmentID"],
                TaskID = row["TaskID"],
                ProjectName = row["ProjectName"],
                TaskTitle = row["TaskTitle"],
                Description = row["Description"],
                Points = row["Points"],
                EmployeeID = row["EmployeeID"],
                DueDate = Convert.ToDateTime(row["DueDate"]).ToString("yyyy-MM-dd"),
                Status = row["Status"],
                AssignedDate = Convert.ToDateTime(row["AssignedDate"]).ToString("yyyy-MM-dd"),
                IsApproverTask = ds.Tables[0].Columns.Contains("IsApproverTask") ? Convert.ToBoolean(row["IsApproverTask"]) : false
            }).ToList();

            // Second table: total count (if available)
            int totalCount = tasks.Count;
            if (ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
            {
                totalCount = Convert.ToInt32(ds.Tables[1].Rows[0]["TotalCount"]);
            }

            return new
            {
                tasks = tasks,
                totalCount = totalCount,
                pageNumber = pageNumber,
                pageSize = pageSize,
                totalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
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

        [WebMethod(EnableSession = true)]
        public static object GetTaskNotes(int taskId, int empId)
        {
            try
            {
                DataTable dt = Db.GetDataTable("usp_GetTaskNotes",
                    new DbParam[]
                    {
                        new DbParam("@TaskID", DbType.Int32, taskId),
                        new DbParam("@EmployeeID", DbType.Int32, empId)
                    });

                if (dt.Rows.Count > 0)
                {
                    return new { success = true, note = dt.Rows[0]["NoteText"].ToString() };
                }
                return new { success = true, note = "" };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static string UpdateTaskStatus(int taskId, string status)
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);
                string role = userParts[2];
                bool isAdmin = string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase);

                // Block "Sent for Approval" via this endpoint (must use SubmitForApproval)
                if (status == "Sent for Approval")
                    return "error: Use the Submit for Approval action instead.";

                // Block any status change while task is "Sent for Approval" (except admin)
                if (!isAdmin)
                {
                    DataTable currentDt = Db.GetQueryTable(
                        "SELECT Status FROM tbl_Tasks WHERE TaskID = @TaskID",
                        new DbParam[] { new DbParam("@TaskID", DbType.Int32, taskId) });

                    if (currentDt.Rows.Count > 0 && currentDt.Rows[0]["Status"].ToString() == "Sent for Approval")
                        return "error: This task is awaiting approval. Status can only be changed by the approver.";
                }

                // Block "Completed" for non-admin, non-approver on tasks with approvals
                if (!isAdmin && status == "Completed")
                {
                    DataTable approvalDt = Db.GetQueryTable(
                        "SELECT COUNT(*) AS Cnt FROM tbl_TaskApprovals WHERE TaskID = @TaskID AND IsActive = 1",
                        new DbParam[] { new DbParam("@TaskID", DbType.Int32, taskId) });

                    if (Convert.ToInt32(approvalDt.Rows[0]["Cnt"]) > 0)
                    {
                        // Allow if user is an approver for this task
                        DataTable isApproverDt = Db.GetQueryTable(
                            "SELECT COUNT(*) AS Cnt FROM tbl_TaskApprovals WHERE TaskID = @TaskID AND ApproverEmployeeID = @EmpId AND IsActive = 1",
                            new DbParam[]
                            {
                                new DbParam("@TaskID", DbType.Int32, taskId),
                                new DbParam("@EmpId", DbType.Int32, employeeId)
                            });

                        if (Convert.ToInt32(isApproverDt.Rows[0]["Cnt"]) == 0)
                            return "error: Tasks with approvers must be completed through the approval chain.";
                    }
                }

                Db.ExecuteNonQuery("usp_UpdateTaskStatus",
                    new DbParam[]
                    {
                        new DbParam("@TaskID", DbType.Int32, taskId),
                        new DbParam("@Status", DbType.String, status)
                    });

                return "success";
            }
            catch (Exception ex)
            {
                return "error: " + ex.Message;
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetStatusContext()
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);
                string role = userParts[2];
                bool isAdmin = string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase);

                // Get all active statuses
                DataTable statusDt = Db.GetDataTable("usp_SM_GetStatuses",
                    new DbParam[] { new DbParam("@ShowAll", DbType.Boolean, false) });

                var statuses = statusDt.AsEnumerable().Select(r => new
                {
                    name = r["StatusName"].ToString(),
                    isClosing = Convert.ToBoolean(r["IsClosingStatus"])
                }).ToList();

                // Get tasks where current user is an approver
                DataTable approverDt = Db.GetQueryTable(
                    "SELECT DISTINCT TaskID FROM tbl_TaskApprovals WHERE ApproverEmployeeID = @EmpId AND IsActive = 1",
                    new DbParam[] { new DbParam("@EmpId", DbType.Int32, employeeId) });

                var approverTaskIds = approverDt.AsEnumerable()
                    .Select(r => Convert.ToInt32(r["TaskID"])).ToList();

                // Get tasks that have ANY approval rows
                DataTable hasApprovalDt = Db.GetQueryTable(
                    "SELECT DISTINCT TaskID FROM tbl_TaskApprovals WHERE IsActive = 1");

                var tasksWithApprovals = hasApprovalDt.AsEnumerable()
                    .Select(r => Convert.ToInt32(r["TaskID"])).ToList();

                // Get approval progress for ALL tasks with approvals
                // Wrapped in its own try-catch so base context still loads if migration hasn't run
                var approvalProgress = new Dictionary<string, object>();
                try
                {
                    DataTable approvalProgressDt = Db.GetQueryTable(@"
                        SELECT tap.TaskID, tap.ApprovalLevel, tap.ApproverEmployeeID,
                               e.EmployeeName AS ApproverName, tap.ApprovalStatus,
                               tap.ApprovedDate, tap.Comments
                        FROM tbl_TaskApprovals tap
                        INNER JOIN tbl_Employees e ON tap.ApproverEmployeeID = e.EmployeeID
                        WHERE tap.IsActive = 1
                        ORDER BY tap.TaskID, tap.ApprovalLevel");

                    var grouped = approvalProgressDt.AsEnumerable()
                        .GroupBy(r => Convert.ToInt32(r["TaskID"]));

                    foreach (var grp in grouped)
                    {
                        var levels = grp.Select(r => new
                        {
                            level = Convert.ToInt32(r["ApprovalLevel"]),
                            approverEmployeeId = Convert.ToInt32(r["ApproverEmployeeID"]),
                            approverName = r["ApproverName"].ToString(),
                            status = r["ApprovalStatus"].ToString(),
                            approvedDate = r["ApprovedDate"] != DBNull.Value
                                ? Convert.ToDateTime(r["ApprovedDate"]).ToString("yyyy-MM-dd HH:mm") : null,
                            comments = r["Comments"] != DBNull.Value ? r["Comments"].ToString() : null
                        }).ToList();

                        var currentLevel = levels.Where(l => l.status == "Pending").OrderBy(l => l.level).FirstOrDefault();

                        approvalProgress[grp.Key.ToString()] = new
                        {
                            levels = levels,
                            totalLevels = levels.Count,
                            approvedCount = levels.Count(l => l.status == "Approved"),
                            currentLevel = currentLevel != null ? currentLevel.level : (int?)null,
                            currentApproverName = currentLevel != null ? currentLevel.approverName : null,
                            currentApproverEmployeeId = currentLevel != null ? currentLevel.approverEmployeeId : (int?)null
                        };
                    }
                }
                catch { /* Migration not yet run — approval columns don't exist yet */ }

                return new
                {
                    success = true,
                    statuses = statuses,
                    approverTaskIds = approverTaskIds,
                    tasksWithApprovals = tasksWithApprovals,
                    isAdmin = isAdmin,
                    employeeId = employeeId,
                    approvalProgress = approvalProgress
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object SubmitForApproval(int taskId)
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);

                DataTable dt = Db.GetDataTable("usp_TA_SubmitForApproval",
                    new DbParam[]
                    {
                        new DbParam("@TaskID", DbType.Int32, taskId),
                        new DbParam("@EmployeeID", DbType.Int32, employeeId)
                    });

                if (dt.Rows.Count > 0)
                {
                    bool success = Convert.ToInt32(dt.Rows[0]["Success"]) == 1;
                    return new
                    {
                        success = success,
                        message = dt.Rows[0]["Message"].ToString(),
                        approverName = dt.Rows[0]["ApproverName"] != DBNull.Value ? dt.Rows[0]["ApproverName"].ToString() : null,
                        currentLevel = dt.Rows[0]["CurrentLevel"] != DBNull.Value ? Convert.ToInt32(dt.Rows[0]["CurrentLevel"]) : 0
                    };
                }
                return new { success = false, message = "No response from server." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object ProcessApproval(int taskId, string action, string comments)
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);

                DataTable dt = Db.GetDataTable("usp_TA_ProcessApproval",
                    new DbParam[]
                    {
                        new DbParam("@TaskID", DbType.Int32, taskId),
                        new DbParam("@EmployeeID", DbType.Int32, employeeId),
                        new DbParam("@Action", DbType.String, action),
                        new DbParam("@Comments", DbType.String, string.IsNullOrEmpty(comments) ? (object)DBNull.Value : comments)
                    });

                if (dt.Rows.Count > 0)
                {
                    bool success = Convert.ToInt32(dt.Rows[0]["Success"]) == 1;
                    return new
                    {
                        success = success,
                        message = dt.Rows[0]["Message"].ToString(),
                        newStatus = dt.Rows[0]["NewStatus"] != DBNull.Value ? dt.Rows[0]["NewStatus"].ToString() : null,
                        nextApproverName = dt.Rows[0]["NextApproverName"] != DBNull.Value ? dt.Rows[0]["NextApproverName"].ToString() : null
                    };
                }
                return new { success = false, message = "No response from server." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetApprovalProgress(int taskId)
        {
            try
            {
                DataTable dt = Db.GetDataTable("usp_TA_GetApprovalProgress",
                    new DbParam[]
                    {
                        new DbParam("@TaskID", DbType.Int32, taskId)
                    });

                var levels = dt.AsEnumerable().Select(r => new
                {
                    level = Convert.ToInt32(r["ApprovalLevel"]),
                    approverEmployeeId = Convert.ToInt32(r["ApproverEmployeeID"]),
                    approverName = r["ApproverName"].ToString(),
                    status = r["ApprovalStatus"].ToString(),
                    approvedDate = r["ApprovedDate"] != DBNull.Value
                        ? Convert.ToDateTime(r["ApprovedDate"]).ToString("yyyy-MM-dd HH:mm") : null,
                    comments = r["Comments"] != DBNull.Value ? r["Comments"].ToString() : null
                }).ToList();

                var currentLevel = levels.Where(l => l.status == "Pending").OrderBy(l => l.level).FirstOrDefault();

                return new
                {
                    success = true,
                    levels = levels,
                    currentLevel = currentLevel != null ? currentLevel.level : (int?)null,
                    currentApproverName = currentLevel != null ? currentLevel.approverName : null,
                    currentApproverEmployeeId = currentLevel != null ? currentLevel.approverEmployeeId : (int?)null
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetDashboardData()
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);
                string role = userParts[2];

                DataSet ds = Db.GetDataSet("usp_TS_GetDashboardSummary", new DbParam[]
                {
                    new DbParam("@EmployeeID", DbType.Int32, employeeId),
                    new DbParam("@Role", DbType.String, role)
                });

                // Result Set 0: Stat cards
                var stats = ds.Tables[0].Rows[0];
                var statCards = new
                {
                    TotalAssignedTasks = Convert.ToInt32(stats["TotalAssignedTasks"]),
                    PendingTasks = Convert.ToInt32(stats["PendingTasks"]),
                    InProgressTasks = Convert.ToInt32(stats["InProgressTasks"]),
                    CompletedTasks = Convert.ToInt32(stats["CompletedTasks"]),
                    OverdueTasks = Convert.ToInt32(stats["OverdueTasks"]),
                    TotalProjects = Convert.ToInt32(stats["TotalProjects"]),
                    ActiveProjects = Convert.ToInt32(stats["ActiveProjects"])
                };

                // Result Set 1: Completion trend
                var trend = ds.Tables[1].AsEnumerable().Select(r => new
                {
                    Date = Convert.ToDateTime(r["TrendDate"]).ToString("yyyy-MM-dd"),
                    Completed = Convert.ToInt32(r["CompletedCount"]),
                    Assigned = Convert.ToInt32(r["AssignedCount"])
                }).ToList();

                // Result Set 2: Status distribution
                var statusDist = ds.Tables[2].AsEnumerable().Select(r => new
                {
                    Status = r["Status"].ToString(),
                    Count = Convert.ToInt32(r["TaskCount"])
                }).ToList();

                // Result Set 3: Work hours
                var workHours = ds.Tables[3].AsEnumerable().Select(r => new
                {
                    Date = Convert.ToDateTime(r["WorkDate"]).ToString("yyyy-MM-dd"),
                    Minutes = Convert.ToInt32(r["TotalMinutes"])
                }).ToList();

                // Result Set 4: Workload by employee
                var workload = ds.Tables[4].AsEnumerable().Select(r => new
                {
                    Name = r["EmployeeName"].ToString(),
                    Active = Convert.ToInt32(r["ActiveTaskCount"]),
                    Completed = Convert.ToInt32(r["CompletedTaskCount"])
                }).ToList();

                // Result Set 5: Project progress
                var projectProgress = ds.Tables[5].AsEnumerable().Select(r => new
                {
                    Name = r["ProjectName"].ToString(),
                    Total = Convert.ToInt32(r["TotalTasks"]),
                    Completed = Convert.ToInt32(r["CompletedTasks"]),
                    Pending = Convert.ToInt32(r["PendingTasks"]),
                    Progress = Convert.ToInt32(r["ProgressPercent"])
                }).ToList();

                return new
                {
                    success = true,
                    stats = statCards,
                    trend = trend,
                    statusDist = statusDist,
                    workHours = workHours,
                    workload = workload,
                    projectProgress = projectProgress,
                    isAdmin = role == "Admin"
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetProjectCards(int page, int pageSize)
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);
                string role = userParts[2];

                DataSet ds = Db.GetDataSet("usp_TS_GetProjectsWithTaskCounts", new DbParam[]
                {
                    new DbParam("@EmployeeID", DbType.Int32, employeeId),
                    new DbParam("@Role", DbType.String, role),
                    new DbParam("@PageNumber", DbType.Int32, page),
                    new DbParam("@PageSize", DbType.Int32, pageSize)
                });

                var projects = ds.Tables[0].AsEnumerable().Select(r => new
                {
                    ProjectID = Convert.ToInt32(r["ProjectID"]),
                    ProjectName = r["ProjectName"].ToString(),
                    ClientName = r["ClientName"].ToString(),
                    TotalTasks = Convert.ToInt32(r["TotalTasks"]),
                    PendingTasks = Convert.ToInt32(r["PendingTasks"]),
                    InProgressTasks = Convert.ToInt32(r["InProgressTasks"]),
                    CompletedTasks = Convert.ToInt32(r["CompletedTasks"]),
                    OverdueTasks = Convert.ToInt32(r["OverdueTasks"]),
                    LatestDueDate = r["LatestDueDate"] != DBNull.Value
                        ? Convert.ToDateTime(r["LatestDueDate"]).ToString("yyyy-MM-dd") : ""
                }).ToList();

                int totalCount = Convert.ToInt32(ds.Tables[1].Rows[0]["TotalCount"]);

                return new
                {
                    success = true,
                    projects = projects,
                    totalCount = totalCount,
                    totalPages = (int)Math.Ceiling((double)totalCount / pageSize)
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetProjectTasksPaged(int projectId, int page, int pageSize)
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);
                string role = userParts[2];

                DataSet ds = Db.GetDataSet("usp_TS_GetTasksByProjectPaged", new DbParam[]
                {
                    new DbParam("@ProjectID", DbType.Int32, projectId),
                    new DbParam("@EmployeeID", DbType.Int32, employeeId),
                    new DbParam("@Role", DbType.String, role),
                    new DbParam("@PageNumber", DbType.Int32, page),
                    new DbParam("@PageSize", DbType.Int32, pageSize)
                });

                var tasks = ds.Tables[0].AsEnumerable().Select(r => new
                {
                    TaskID = Convert.ToInt32(r["TaskID"]),
                    TaskTitle = r["TaskTitle"].ToString(),
                    Description = r["Description"].ToString(),
                    Points = Convert.ToInt32(r["Points"]),
                    DueDate = Convert.ToDateTime(r["DueDate"]).ToString("yyyy-MM-dd"),
                    Status = r["Status"].ToString(),
                    AssignedTo = r["AssignedEmployeeName"].ToString(),
                    AssignedDate = Convert.ToDateTime(r["AssignedDate"]).ToString("yyyy-MM-dd")
                }).ToList();

                int totalCount = Convert.ToInt32(ds.Tables[1].Rows[0]["TotalCount"]);

                return new
                {
                    success = true,
                    tasks = tasks,
                    totalCount = totalCount,
                    totalPages = (int)Math.Ceiling((double)totalCount / pageSize)
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }
    }

    public class NoteModel
    {
        public int TaskId { get; set; }
        public string PagesChanged { get; set; }
        public string ProceduresChanged { get; set; }
        public string Description { get; set; }
    }
}