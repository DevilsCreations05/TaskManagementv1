using System;
using System.Data;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using System.Collections.Generic;
using System.Linq;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class AdminDashBoard : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        [WebMethod(EnableSession = true)]
        public static object GetAdminDashboard()
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);
                string employeeName = userParts[1];
                string role = userParts[2];

                // 1. Get org-wide stats from existing SP
                DataSet dsAdmin = Db.GetDataSet("sp_GetAdminDashboardStats");

                // Task Stats (Table 0)
                var taskRow = dsAdmin.Tables[0].Rows[0];
                var taskStats = new
                {
                    TotalActiveTasks = Convert.ToInt32(taskRow["TotalActiveTasks"]),
                    NotStarted = Convert.ToInt32(taskRow["NotStartedTasks"]),
                    InProgress = Convert.ToInt32(taskRow["InProgressTasks"]),
                    OnHold = Convert.ToInt32(taskRow["OnHoldTasks"])
                };

                // Employee Stats (Table 1)
                var empRow = dsAdmin.Tables[1].Rows[0];
                var empStats = new
                {
                    Total = Convert.ToInt32(empRow["TotalEmployees"]),
                    Active = Convert.ToInt32(empRow["ActiveEmployees"]),
                    Inactive = Convert.ToInt32(empRow["InactiveEmployees"]),
                    AvgPoints = empRow["AveragePoints"] != DBNull.Value ? Convert.ToDecimal(empRow["AveragePoints"]).ToString("N1") : "0"
                };

                // Project Stats (Table 2)
                var projRow = dsAdmin.Tables[2].Rows[0];
                decimal totalBudget = projRow["TotalBudget"] != DBNull.Value ? Convert.ToDecimal(projRow["TotalBudget"]) : 0;
                decimal totalIncome = projRow["TotalIncome"] != DBNull.Value ? Convert.ToDecimal(projRow["TotalIncome"]) : 0;
                var projStats = new
                {
                    Total = Convert.ToInt32(projRow["TotalProjects"]),
                    Active = Convert.ToInt32(projRow["ActiveProjects"]),
                    Completed = Convert.ToInt32(projRow["CompletedProjects"]),
                    OnHold = Convert.ToInt32(projRow["OnHoldProjects"]),
                    Budget = totalBudget.ToString("N0"),
                    Income = totalIncome.ToString("N0"),
                    Balance = (totalIncome - totalBudget).ToString("N0")
                };

                // Current Projects (Table 3)
                var currentProjects = dsAdmin.Tables[3].AsEnumerable().Select(r => new
                {
                    ProjectName = r["ProjectName"].ToString(),
                    ClientName = r["ClientName"].ToString(),
                    Status = r["Status"].ToString(),
                    ActiveTaskCount = Convert.ToInt32(r["ActiveTaskCount"]),
                    EndDate = r["EndDate"] != DBNull.Value ? Convert.ToDateTime(r["EndDate"]).ToString("yyyy-MM-dd") : ""
                }).ToList();

                // Top Performers (Table 4)
                var topPerformers = dsAdmin.Tables[4].AsEnumerable().Select(r => new
                {
                    Name = r["EmployeeName"].ToString(),
                    Department = r["Department"] != DBNull.Value ? r["Department"].ToString() : "",
                    Points = r["TotalPoints"] != DBNull.Value ? Convert.ToDecimal(r["TotalPoints"]).ToString("N0") : "0",
                    CompletedTasks = Convert.ToInt32(r["CompletedTasks"])
                }).ToList();

                // Recent Tasks (Table 5)
                var recentTasks = dsAdmin.Tables[5].AsEnumerable().Select(r => new
                {
                    TaskTitle = r["TaskTitle"].ToString(),
                    Status = r["Status"].ToString(),
                    DueDate = r["DueDate"] != DBNull.Value ? Convert.ToDateTime(r["DueDate"]).ToString("yyyy-MM-dd") : "",
                    AssignedTo = r["AssignedTo"] != DBNull.Value ? r["AssignedTo"].ToString() : "",
                    ProjectName = r["ProjectName"].ToString()
                }).ToList();

                // Department Stats (Table 6)
                var deptStats = new List<object>();
                if (dsAdmin.Tables.Count > 6)
                {
                    deptStats = dsAdmin.Tables[6].AsEnumerable()
                        .Where(r => r["Department"] != DBNull.Value && !string.IsNullOrEmpty(r["Department"].ToString()))
                        .Select(r => new
                        {
                            Department = r["Department"].ToString(),
                            TotalTasks = Convert.ToInt32(r["TotalTasks"]),
                            CompletedTasks = Convert.ToInt32(r["CompletedTasks"]),
                            InProgressTasks = Convert.ToInt32(r["InProgressTasks"])
                        }).ToList<object>();
                }

                // 2. Get chart data from dashboard summary SP
                DataSet dsCharts = Db.GetDataSet("usp_TS_GetDashboardSummary", new DbParam[]
                {
                    new DbParam("@EmployeeID", DbType.Int32, employeeId),
                    new DbParam("@Role", DbType.String, "Admin")
                });

                // Completion Trend (Table 1)
                var trend = dsCharts.Tables[1].AsEnumerable().Select(r => new
                {
                    Date = Convert.ToDateTime(r["TrendDate"]).ToString("yyyy-MM-dd"),
                    Completed = Convert.ToInt32(r["CompletedCount"]),
                    Assigned = Convert.ToInt32(r["AssignedCount"])
                }).ToList();

                // Status Distribution (Table 2)
                var statusDist = dsCharts.Tables[2].AsEnumerable().Select(r => new
                {
                    Status = r["Status"].ToString(),
                    Count = Convert.ToInt32(r["TaskCount"])
                }).ToList();

                // Work Hours (Table 3)
                var workHours = dsCharts.Tables[3].AsEnumerable().Select(r => new
                {
                    Date = Convert.ToDateTime(r["WorkDate"]).ToString("yyyy-MM-dd"),
                    Minutes = Convert.ToInt32(r["TotalMinutes"])
                }).ToList();

                // Workload by Employee (Table 4)
                var workload = dsCharts.Tables[4].AsEnumerable().Select(r => new
                {
                    Name = r["EmployeeName"].ToString(),
                    Active = Convert.ToInt32(r["ActiveTaskCount"]),
                    Completed = Convert.ToInt32(r["CompletedTaskCount"])
                }).ToList();

                // Project Progress (Table 5)
                var projectProgress = dsCharts.Tables[5].AsEnumerable().Select(r => new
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
                    userName = employeeName,
                    taskStats,
                    empStats,
                    projStats,
                    currentProjects,
                    topPerformers,
                    recentTasks,
                    deptStats,
                    trend,
                    statusDist,
                    workHours,
                    workload,
                    projectProgress
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetAdminProjectCards(int page, int pageSize)
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);

                DataSet ds = Db.GetDataSet("usp_TS_GetProjectsWithTaskCounts", new DbParam[]
                {
                    new DbParam("@EmployeeID", DbType.Int32, employeeId),
                    new DbParam("@Role", DbType.String, "Admin"),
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
                    projects,
                    totalCount,
                    totalPages = (int)Math.Ceiling((double)totalCount / pageSize)
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object GetAdminProjectTasks(int projectId, int page, int pageSize)
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                int employeeId = int.Parse(userParts[0]);

                DataSet ds = Db.GetDataSet("usp_TS_GetTasksByProjectPaged", new DbParam[]
                {
                    new DbParam("@ProjectID", DbType.Int32, projectId),
                    new DbParam("@EmployeeID", DbType.Int32, employeeId),
                    new DbParam("@Role", DbType.String, "Admin"),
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
                    tasks,
                    totalCount,
                    totalPages = (int)Math.Ceiling((double)totalCount / pageSize)
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }
    }
}
