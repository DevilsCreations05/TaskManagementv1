using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Collections.Generic;
using System.Web.Services;
using System.Web.Security;
using System.Web;
using WorkTree.Modules;
using WorkTree.Helpers;

namespace WorkTree.Pages
{
    public partial class TaskAssignmentControl : SecurePage
    {
        static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                hfUserRole.Value = userData[2];
            }
        }

        [WebMethod]
        public static List<ProjectItem> GetProjects()
        {
            FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
            string[] userData = ticket.UserData.Split('|');
            int employeeId = int.Parse(userData[0]);
            string role = userData[2];

            List<ProjectItem> projects = new List<ProjectItem>();
            DataTable dt = Db.GetDataTable("usp_TAC_GetProjectsForUser", new DbParam[]
            {
                new DbParam("@EmployeeID", DbType.Int32, employeeId),
                new DbParam("@Role", DbType.String, role)
            });

            foreach (DataRow row in dt.Rows)
            {
                projects.Add(new ProjectItem
                {
                    ProjectID = Convert.ToInt32(row["ProjectID"]),
                    ProjectName = row["ProjectName"].ToString()
                });
            }
            return projects;
        }

        [WebMethod]
        public static List<TaskAssignmentInfo> GetTasksByProject(int projectId)
        {
            FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
            string[] userData = ticket.UserData.Split('|');
            int employeeId = int.Parse(userData[0]);
            string role = userData[2];

            List<TaskAssignmentInfo> tasks = new List<TaskAssignmentInfo>();
            DataTable dt = Db.GetDataTable("usp_TAC_GetTasksByProject", new DbParam[]
            {
                new DbParam("@ProjectID", DbType.Int32, projectId),
                new DbParam("@EmployeeID", DbType.Int32, employeeId),
                new DbParam("@Role", DbType.String, role)
            });

            foreach (DataRow row in dt.Rows)
            {
                tasks.Add(new TaskAssignmentInfo
                {
                    TaskID = Convert.ToInt32(row["TaskID"]),
                    TaskTitle = row["TaskTitle"].ToString(),
                    Description = row["Description"].ToString(),
                    Points = Convert.ToInt32(row["Points"]),
                    DueDate = Convert.ToDateTime(row["DueDate"]).ToString("yyyy-MM-dd"),
                    TaskStatus = row["TaskStatus"].ToString(),
                    AssignedBy = row["AssignedBy"] == DBNull.Value ? "" : row["AssignedBy"].ToString(),
                    TaskAssignmentID = Convert.ToInt32(row["TaskAssignmentID"]),
                    AssignedEmployeeID = Convert.ToInt32(row["AssignedEmployeeID"]),
                    AssignedEmployeeName = row["AssignedEmployeeName"].ToString(),
                    AssignedDate = Convert.ToDateTime(row["AssignedDate"]).ToString("yyyy-MM-dd"),
                    HasWorkStatus = Convert.ToBoolean(row["HasWorkStatus"]),
                    ApprovalCount = dt.Columns.Contains("ApprovalCount") ? Convert.ToInt32(row["ApprovalCount"]) : 0
                });
            }
            return tasks;
        }

        [WebMethod]
        public static List<AvailableEmployee> GetAvailableEmployees(int excludeEmployeeId)
        {
            List<AvailableEmployee> employees = new List<AvailableEmployee>();
            DataTable dt = Db.GetDataTable("usp_TAC_GetAvailableEmployees", new DbParam[]
            {
                new DbParam("@ExcludeEmployeeID", DbType.Int32, excludeEmployeeId)
            });

            foreach (DataRow row in dt.Rows)
            {
                employees.Add(new AvailableEmployee
                {
                    EmployeeID = Convert.ToInt32(row["EmployeeID"]),
                    EmployeeName = row["EmployeeName"].ToString(),
                    Department = row["Department"].ToString(),
                    ActiveTaskCount = Convert.ToInt32(row["ActiveTaskCount"])
                });
            }
            return employees;
        }

        [WebMethod]
        public static object SwapAssignment(int taskAssignmentId, int newEmployeeId)
        {
            FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
            string[] userData = ticket.UserData.Split('|');
            int requestedBy = int.Parse(userData[0]);
            string role = userData[2];

            using (SqlConnection conn = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("usp_TAC_SwapTaskAssignment", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@TaskAssignmentID", taskAssignmentId);
                cmd.Parameters.AddWithValue("@NewEmployeeID", newEmployeeId);
                cmd.Parameters.AddWithValue("@RequestedBy", requestedBy);
                cmd.Parameters.AddWithValue("@Role", role);

                var resultParam = new SqlParameter("@Result", SqlDbType.Int) { Direction = ParameterDirection.Output };
                var messageParam = new SqlParameter("@Message", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };
                cmd.Parameters.Add(resultParam);
                cmd.Parameters.Add(messageParam);

                conn.Open();
                cmd.ExecuteNonQuery();

                return new
                {
                    result = (int)resultParam.Value,
                    message = messageParam.Value.ToString()
                };
            }
        }

        [WebMethod]
        public static object ForceSwapAssignment(int taskAssignmentId, int newEmployeeId)
        {
            FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
            string[] userData = ticket.UserData.Split('|');
            int requestedBy = int.Parse(userData[0]);
            string role = userData[2];

            if (!role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
            {
                return new { success = false, message = "Only Admin can force swap assignments." };
            }

            try
            {
                Db.ExecuteNonQuery("usp_TAC_ForceSwapTaskAssignment", new DbParam[]
                {
                    new DbParam("@TaskAssignmentID", DbType.Int32, taskAssignmentId),
                    new DbParam("@NewEmployeeID", DbType.Int32, newEmployeeId),
                    new DbParam("@RequestedBy", DbType.Int32, requestedBy)
                });

                return new { success = true, message = "Assignment force-swapped successfully." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod]
        public static List<EmployeeTaskInfo> GetEmployeeActiveTasks(int employeeId)
        {
            List<EmployeeTaskInfo> tasks = new List<EmployeeTaskInfo>();
            DataTable dt = Db.GetDataTable("usp_TAC_GetEmployeeActiveTasks", new DbParam[]
            {
                new DbParam("@EmployeeID", DbType.Int32, employeeId)
            });

            foreach (DataRow row in dt.Rows)
            {
                tasks.Add(new EmployeeTaskInfo
                {
                    TaskID = Convert.ToInt32(row["TaskID"]),
                    TaskTitle = row["TaskTitle"].ToString(),
                    ProjectName = row["ProjectName"].ToString(),
                    Points = Convert.ToInt32(row["Points"]),
                    DueDate = Convert.ToDateTime(row["DueDate"]).ToString("yyyy-MM-dd"),
                    Status = row["Status"].ToString(),
                    TaskAssignmentID = Convert.ToInt32(row["TaskAssignmentID"]),
                    AssignedDate = Convert.ToDateTime(row["AssignedDate"]).ToString("yyyy-MM-dd"),
                    AssignedBy = row["AssignedBy"] == DBNull.Value ? "" : row["AssignedBy"].ToString(),
                    HasWorkStatus = Convert.ToBoolean(row["HasWorkStatus"]),
                    ApprovalCount = dt.Columns.Contains("ApprovalCount") ? Convert.ToInt32(row["ApprovalCount"]) : 0
                });
            }
            return tasks;
        }

        [WebMethod(EnableSession = true)]
        public static object GetTaskApprovals(int taskId)
        {
            try
            {
                DataTable dt = Db.GetDataTable("usp_TA_GetTaskApprovals", new DbParam[]
                {
                    new DbParam("@TaskID", DbType.Int32, taskId)
                });

                var approvals = new List<object>();
                foreach (DataRow row in dt.Rows)
                {
                    approvals.Add(new
                    {
                        level = Convert.ToInt32(row["ApprovalLevel"]),
                        roleId = row["RoleID"] == DBNull.Value ? 0 : Convert.ToInt32(row["RoleID"]),
                        roleName = row["RoleName"] == DBNull.Value ? "" : row["RoleName"].ToString(),
                        employeeId = Convert.ToInt32(row["ApproverEmployeeID"]),
                        employeeName = row["ApproverName"] == DBNull.Value ? "" : row["ApproverName"].ToString()
                    });
                }

                return new { success = true, approvals = approvals };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object SaveTaskApprovals(int taskId, string approvals)
        {
            try
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                string role = userData[2];

                if (!role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
                    return new { success = false, message = "Only Admin can manage approvals." };

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    using (SqlCommand cmd = new SqlCommand("usp_TA_InsertApprovals", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@TaskID", taskId);
                        cmd.Parameters.AddWithValue("@Approvals", (approvals ?? "").Trim());
                        cmd.ExecuteNonQuery();
                    }
                }

                return new { success = true, message = "Approvals saved successfully." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod]
        public static object GetRolesForApproval()
        {
            try
            {
                var roles = new List<object>();
                DataTable dt = Db.GetQueryTable("SELECT RoleID, RoleName FROM tbl_Roles WHERE IsActive = 1 ORDER BY RoleName");
                foreach (DataRow row in dt.Rows)
                {
                    roles.Add(new { id = Convert.ToInt32(row["RoleID"]), name = row["RoleName"].ToString() });
                }
                return new { success = true, data = roles };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod]
        public static object GetEmployeesByRoleForApproval(int roleId)
        {
            try
            {
                var employees = new List<object>();
                DataTable dt = Db.GetQueryTable(
                    "SELECT e.EmployeeID, e.EmployeeName FROM tbl_Employees e " +
                    "INNER JOIN tbl_UserRole ur ON e.EmployeeID = ur.EmployeeID " +
                    "WHERE ur.RoleID = @RoleID AND ur.IsActive = 1 ORDER BY e.EmployeeName",
                    new DbParam[] { new DbParam("@RoleID", DbType.Int32, roleId) });
                foreach (DataRow row in dt.Rows)
                {
                    employees.Add(new { id = Convert.ToInt32(row["EmployeeID"]), name = row["EmployeeName"].ToString() });
                }
                return new { success = true, data = employees };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod]
        public static List<AvailableEmployee> GetAllEmployees()
        {
            List<AvailableEmployee> employees = new List<AvailableEmployee>();
            DataTable dt = Db.GetDataTable("usp_TAC_GetAvailableEmployees", new DbParam[]
            {
                new DbParam("@ExcludeEmployeeID", DbType.Int32, 0)
            });

            foreach (DataRow row in dt.Rows)
            {
                employees.Add(new AvailableEmployee
                {
                    EmployeeID = Convert.ToInt32(row["EmployeeID"]),
                    EmployeeName = row["EmployeeName"].ToString(),
                    Department = row["Department"].ToString(),
                    ActiveTaskCount = Convert.ToInt32(row["ActiveTaskCount"])
                });
            }
            return employees;
        }

        // Model classes
        public class ProjectItem
        {
            public int ProjectID { get; set; }
            public string ProjectName { get; set; }
        }

        public class TaskAssignmentInfo
        {
            public int TaskID { get; set; }
            public string TaskTitle { get; set; }
            public string Description { get; set; }
            public int Points { get; set; }
            public string DueDate { get; set; }
            public string TaskStatus { get; set; }
            public string AssignedBy { get; set; }
            public int TaskAssignmentID { get; set; }
            public int AssignedEmployeeID { get; set; }
            public string AssignedEmployeeName { get; set; }
            public string AssignedDate { get; set; }
            public bool HasWorkStatus { get; set; }
            public int ApprovalCount { get; set; }
        }

        public class AvailableEmployee
        {
            public int EmployeeID { get; set; }
            public string EmployeeName { get; set; }
            public string Department { get; set; }
            public int ActiveTaskCount { get; set; }
        }

        public class EmployeeTaskInfo
        {
            public int TaskID { get; set; }
            public string TaskTitle { get; set; }
            public string ProjectName { get; set; }
            public int Points { get; set; }
            public string DueDate { get; set; }
            public string Status { get; set; }
            public int TaskAssignmentID { get; set; }
            public string AssignedDate { get; set; }
            public string AssignedBy { get; set; }
            public bool HasWorkStatus { get; set; }
            public int ApprovalCount { get; set; }
        }
    }
}
