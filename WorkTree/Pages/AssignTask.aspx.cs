using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Collections.Generic;
using System.Web.Services;
using WorkTree.Modules;
using System.Web.Security;
using System.Web.UI.WebControls;
using WorkTree.Helpers;
using System.Web;

namespace WorkTree.Pages
{
    public partial class AssignTask : SecurePage
    {
       static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        private static string userCode;
        private static string userName;
        private static  string role;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');

                 userCode = userData[0]; // EmployeeID
                 userName = userData[1]; // EmployeeName
                 role          = userData[2];     // Role

                LoadProjects();
                //LoadEmployees();
            }
        }

        //    [WebMethod]
        //    public static List<Employee> GetEmployees()
        //    {
        //        List<Employee> employees = new List<Employee>();
        //        using (SqlConnection conn = new SqlConnection(connectionString))
        //        {
        //            SqlCommand cmd = new SqlCommand("usp_GetEmployees", conn);
        //            cmd.CommandType = CommandType.StoredProcedure;
        //            conn.Open();
        //            SqlDataReader reader = cmd.ExecuteReader();

        //            while (reader.Read())
        //            {
        //                employees.Add(new Employee
        //                {
        //                    Id = Convert.ToInt32(reader["EmployeeID"]),
        //                    Name = reader["EmployeeName"].ToString()
        //                });
        //            }
        //        }
        //        return employees;
        //    }

        //    [WebMethod]
        //    public static List<string> GetEmployeeProjects(int employeeId)
        //    {
        //        List<string> projects = new List<string>();
        //        using (SqlConnection conn = new SqlConnection(connectionString))
        //        {
        //            SqlCommand cmd = new SqlCommand("usp_GetEmployeeProjects", conn);
        //            cmd.CommandType = CommandType.StoredProcedure;
        //            cmd.Parameters.AddWithValue("@EmployeeID", employeeId);
        //            conn.Open();
        //            SqlDataReader reader = cmd.ExecuteReader();

        //            while (reader.Read())
        //            {
        //                projects.Add(reader["ProjectName"].ToString());
        //            }
        //        }
        //        return projects;
        //    }


        //public class Employee
        //{
        //    public int Id { get; set; }
        //    public string Name { get; set; }
        //}

        [WebMethod]
        public static List<Employee> GetEmployees()
        {
            List<Employee> employees = new List<Employee>();


            using (SqlConnection con = new SqlConnection(connectionString))
            {
                string query = "SELECT EmployeeID, EmployeeName FROM tbl_employees";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    while (reader.Read())
                    {
                        employees.Add(new Employee
                        {
                            Id = Convert.ToInt32(reader["EmployeeID"]),
                            Name = reader["EmployeeName"].ToString()
                        });
                    }
                }
            }

            return employees;
        }

        [WebMethod]
        public static List<TaskInfo> CheckEmployeeAssignments(int employeeId)
        {
            List<TaskInfo> tasks = new List<TaskInfo>();

            using (SqlConnection conn = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("GetEmployeeActiveTasks", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@EmployeeID", employeeId);

                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        tasks.Add(new TaskInfo
                        {
                            TaskID = Convert.ToInt32(reader["TaskID"]),
                            ProjectName = reader["ProjectName"].ToString(),
                            TaskTitle = reader["TaskTitle"].ToString(),
                            Description = reader["Description"].ToString(),
                            DueDate = (Convert.ToDateTime(reader["DueDate"])).ToString("yyyy-MM-dd"),
                            Status = reader["Status"].ToString()
                        });
                    }
                }
            }

            return tasks;
        }

        public class TaskInfo
        {
            public int TaskID { get; set; }
            public string ProjectName { get; set; }
            public string TaskTitle { get; set; }
            public string Description { get; set; }
            public string DueDate { get; set; }
            public string Status { get; set; }
        }


        // Employee Model
        public class Employee
    {
        public int Id { get; set; }
        public string Name { get; set; }
    }
    private void LoadProjects()
        {
            try
            {
                // Get employee ID from the authentication ticket
                FormsAuthenticationTicket ticket = ((FormsIdentity)User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                int employeeId = int.Parse(userData[0]);

                // Get projects using the stored procedure
                DataTable dt = Db.GetDataTable("usp_GetActiveProjects",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, employeeId)
                    });

                // Clear existing items
                ddlProject.Items.Clear();

                // Add default item
                ddlProject.Items.Add(new ListItem("Select Project", ""));

                // Add projects from database
                foreach (DataRow row in dt.Rows)
                {
                    string projectName = row["ProjectName"].ToString();
                    string projectId = row["ProjectID"].ToString();
                    ddlProject.Items.Add(new ListItem(projectName, projectId));
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading projects: {ex.Message}");
            }
        }

        //private void LoadEmployees()
        //{
        //    ddlEmployee.Items.Add("John Doe");
        //    ddlEmployee.Items.Add("Jane Smith");
        //}

        protected void btnAssignTask_Click(object sender, EventArgs e)
        {
            string selectedEmployees = hfSelectedEmployees.Value;
            string approvalData = hfApprovalData.Value;

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                int newTaskId = 0;

                using (SqlCommand cmd = new SqlCommand("sp_InsertTask", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ProjectName", ddlProject.SelectedValue);
                    cmd.Parameters.AddWithValue("@TaskTitle", txtTaskTitle.Text);
                    cmd.Parameters.AddWithValue("@Description", txtDescription.Text);
                    cmd.Parameters.AddWithValue("@Points", int.Parse(txtPoints.Text));
                    cmd.Parameters.AddWithValue("@DueDate", txtDueDate.Text);
                    cmd.Parameters.AddWithValue("@Status", ddlStatus.SelectedValue);
                    cmd.Parameters.AddWithValue("@EmployeeIDs", selectedEmployees);
                    cmd.Parameters.AddWithValue("@UserCode", userCode);

                    object result = cmd.ExecuteScalar();
                    if (result != null && result != DBNull.Value)
                        newTaskId = Convert.ToInt32(result);
                }

                // Save approval levels if any
                if (newTaskId > 0 && !string.IsNullOrWhiteSpace(approvalData))
                {
                    using (SqlCommand apCmd = new SqlCommand("usp_TA_InsertApprovals", conn))
                    {
                        apCmd.CommandType = CommandType.StoredProcedure;
                        apCmd.Parameters.AddWithValue("@TaskID", newTaskId);
                        apCmd.Parameters.AddWithValue("@Approvals", approvalData);
                        apCmd.ExecuteNonQuery();
                    }
                }

                conn.Close();
            }
        }

        [WebMethod]
        public static object GetRoles()
        {
            var roles = new List<object>();
            DataTable dt = Db.GetQueryTable("SELECT RoleID, RoleName FROM tbl_Roles WHERE IsActive = 1 ORDER BY RoleName");
            foreach (DataRow row in dt.Rows)
            {
                roles.Add(new { id = Convert.ToInt32(row["RoleID"]), name = row["RoleName"].ToString() });
            }
            return roles;
        }

        [WebMethod]
        public static object GetEmployeesByRole(int roleId)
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
            return employees;
        }

        [WebMethod]
        public static object GetActiveStatuses()
        {
            var statuses = new List<object>();
            DataTable dt = Db.GetDataTable("usp_SM_GetStatuses",
                new DbParam[] { new DbParam("@ShowAll", DbType.Boolean, false) });
            foreach (DataRow row in dt.Rows)
            {
                statuses.Add(new { name = row["StatusName"].ToString(), isClosing = Convert.ToBoolean(row["IsClosingStatus"]) });
            }
            return statuses;
        }

        // Bulk Import WebMethod
        [WebMethod]
        public static BulkImportResult BulkImportTask(BulkTaskData task)
        {
            try
            {
                // Validate required fields
                if (string.IsNullOrWhiteSpace(task.ProjectID))
                    return new BulkImportResult { Success = false, Message = "ProjectID is required" };

                if (string.IsNullOrWhiteSpace(task.TaskTitle))
                    return new BulkImportResult { Success = false, Message = "TaskTitle is required" };

                if (string.IsNullOrWhiteSpace(task.EmployeeIDs))
                    return new BulkImportResult { Success = false, Message = "EmployeeIDs is required" };

                // Validate Points
                int points;
                if (!int.TryParse(task.Points, out points) || points <= 0)
                    return new BulkImportResult { Success = false, Message = "Points must be a positive number" };

                // Validate Status against StatusMaster
                DataTable statusDt = Db.GetQueryTable(
                    "SELECT StatusName FROM tbl_StatusMaster WHERE IsActive = 1 AND StatusName = @Status",
                    new DbParam[] { new DbParam("@Status", DbType.String, task.Status) });
                if (statusDt.Rows.Count == 0)
                    return new BulkImportResult { Success = false, Message = "Invalid Status. Check Status Master for valid options." };

                // Validate DueDate
                DateTime dueDate;
                if (!DateTime.TryParse(task.DueDate, out dueDate))
                    return new BulkImportResult { Success = false, Message = "Invalid DueDate format. Use YYYY-MM-DD" };

                // Validate ProjectID exists
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Check if project exists
                    using (SqlCommand checkProject = new SqlCommand(
                        "SELECT COUNT(*) FROM tbl_ProjectMaster WHERE ProjectID = @ProjectID AND IsActive = 1", conn))
                    {
                        checkProject.Parameters.AddWithValue("@ProjectID", task.ProjectID);
                        int projectCount = (int)checkProject.ExecuteScalar();
                        if (projectCount == 0)
                            return new BulkImportResult { Success = false, Message = "Project ID not found or inactive" };
                    }

                    // Validate EmployeeIDs exist
                    string[] empIds = task.EmployeeIDs.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                    foreach (string empId in empIds)
                    {
                        using (SqlCommand checkEmp = new SqlCommand(
                            "SELECT COUNT(*) FROM tbl_Employees WHERE EmployeeID = @EmpID", conn))
                        {
                            checkEmp.Parameters.AddWithValue("@EmpID", empId.Trim());
                            int empCount = (int)checkEmp.ExecuteScalar();
                            if (empCount == 0)
                                return new BulkImportResult { Success = false, Message = $"Employee ID {empId.Trim()} not found" };
                        }
                    }

                    // Get user code from session/context
                    string importUserCode = "BULK_IMPORT";
                    if (HttpContext.Current.User.Identity.IsAuthenticated)
                    {
                        FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                        string[] userData = ticket.UserData.Split('|');
                        importUserCode = userData[0];
                    }

                    // Insert task using existing stored procedure
                    int newTaskId = 0;
                    using (SqlCommand cmd = new SqlCommand("sp_InsertTask", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@ProjectName", task.ProjectID);
                        cmd.Parameters.AddWithValue("@TaskTitle", task.TaskTitle);
                        cmd.Parameters.AddWithValue("@Description", task.Description ?? "");
                        cmd.Parameters.AddWithValue("@Points", points);
                        cmd.Parameters.AddWithValue("@DueDate", dueDate.ToString("yyyy-MM-dd"));
                        cmd.Parameters.AddWithValue("@Status", task.Status);
                        cmd.Parameters.AddWithValue("@EmployeeIDs", task.EmployeeIDs);
                        cmd.Parameters.AddWithValue("@UserCode", importUserCode);

                        object result = cmd.ExecuteScalar();
                        if (result != null && result != DBNull.Value)
                            newTaskId = Convert.ToInt32(result);
                    }

                    // Save approval levels if provided
                    if (newTaskId > 0 && !string.IsNullOrWhiteSpace(task.Approvals))
                    {
                        using (SqlCommand apCmd = new SqlCommand("usp_TA_InsertApprovals", conn))
                        {
                            apCmd.CommandType = CommandType.StoredProcedure;
                            apCmd.Parameters.AddWithValue("@TaskID", newTaskId);
                            apCmd.Parameters.AddWithValue("@Approvals", task.Approvals.Trim());
                            apCmd.ExecuteNonQuery();
                        }
                    }
                }

                return new BulkImportResult
                {
                    Success = true,
                    Message = $"Task '{task.TaskTitle}' created successfully"
                };
            }
            catch (Exception ex)
            {
                return new BulkImportResult
                {
                    Success = false,
                    Message = "Error: " + ex.Message
                };
            }
        }

        // Data class for bulk import
        public class BulkTaskData
        {
            public int rowNum { get; set; }
            public string ProjectID { get; set; }
            public string TaskTitle { get; set; }
            public string Description { get; set; }
            public string Points { get; set; }
            public string DueDate { get; set; }
            public string Status { get; set; }
            public string EmployeeIDs { get; set; }
            public string Approvals { get; set; }
        }

        // Result class for bulk import
        public class BulkImportResult
        {
            public bool Success { get; set; }
            public string Message { get; set; }
        }
    }
}
