using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web.Services;
using System.Web.UI;
using WorkTree.Helpers;

namespace WorkTree.Pages
{
    public partial class UserMapping : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Initial page load logic if needed
            }
        }

        [WebMethod]
        public static List<Employee> GetEmployees()
        {
            string query = @"SELECT Id, EmployeeID, EmployeeName, Email, PhoneNumber, Department, 
                           Role as RoleID, DateJoined, Status, ProfilePicture, TotalPoints, password 
                           FROM tbl_Employees WHERE Status = 1";

            DataTable dt = Db.GetQueryTable(query);
            return dt.AsEnumerable().Select(row => new Employee
            {
                Id = Convert.ToInt32(row["Id"]),
                EmployeeID = row["EmployeeID"].ToString(),
                EmployeeName = row["EmployeeName"].ToString(),
                Email = row["Email"].ToString(),
                Department = row["Department"].ToString()
            }).ToList();
        }

        [WebMethod]
        public static List<Employees> GetRoles()
        {
            string query = @"select E.EmployeeID,EmployeeName,Email,PhoneNumber,Department,UR.RoleName, DateJoined,Status,TotalPoints from tbl_Employees E 
                           INNER JOIN tbl_Roles UR on UR.RoleID = E.Role
                           FROM tbl_Employees WHERE IsActive = 1";

            DataTable dt = Db.GetQueryTable(query);
            return dt.AsEnumerable().Select(row => new Employees
            {
                EmployeeID = Convert.ToInt32(row["EmployeeID"]),
                EmployeeName = row["EmployeeName"].ToString(),
                RoleName = row["RoleName"].ToString()
            }).ToList();
        }

        [WebMethod]
        public static List<UserRole> GetExistingMappings(int employeeId)
        {
            string query = @"SELECT ID, EmployeeID, RoleID, AssignedAt, IsActive 
                           FROM tbl_UserRole 
                           WHERE EmployeeID = @EmployeeID AND IsActive = 1";

            var parameters = new DbParam[]
            {
                new DbParam("EmployeeID", DbType.String, employeeId.ToString())
            };

            DataTable dt = Db.GetQueryTable(query, parameters);
            return dt.AsEnumerable().Select(row => new UserRole
            {
                ID = Convert.ToInt32(row["ID"]),
                EmployeeID = row["EmployeeID"].ToString(),
                RoleID = Convert.ToInt32(row["RoleID"])
            }).ToList();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string employeeId = Request.Form["selectedEmployeeId"];
            string[] selectedRoleIds = Request.Form["selectedRoleIds"]?.Split(',');

            if (string.IsNullOrEmpty(employeeId) || selectedRoleIds == null)
            {
                // Handle error - no employee or roles selected
                return;
            }

            // First, deactivate all existing mappings for this employee
            string deactivateQuery = @"UPDATE tbl_UserRole 
                                     SET IsActive = 0 
                                     WHERE EmployeeID = @EmployeeID";

            var deactivateParams = new DbParam[]
            {
                new DbParam("EmployeeID", DbType.String, employeeId)
            };

            Db.ExecuteQueryNonQuery(deactivateQuery, deactivateParams);

            // Then, insert new mappings
            foreach (string roleId in selectedRoleIds)
            {
                string insertQuery = @"INSERT INTO tbl_UserRole (EmployeeID, RoleID, AssignedAt, IsActive) 
                                     VALUES (@EmployeeID, @RoleID, @AssignedAt, 1)";

                var insertParams = new DbParam[]
                {
                    new DbParam("EmployeeID", DbType.String, employeeId),
                    new DbParam("RoleID", DbType.Int32, Convert.ToInt32(roleId)),
                    new DbParam("AssignedAt", DbType.DateTime, DateTime.Now)
                };

                Db.ExecuteQueryNonQuery(insertQuery, insertParams);
            }

            // Redirect or show success message
            Response.Redirect(Request.RawUrl);
        }
    }

    public class Employee
    {
        public int Id { get; set; }
        public string EmployeeID { get; set; }
        public string EmployeeName { get; set; }
        public string Email { get; set; }
        public string Department { get; set; }
    }

    public class Role
    {
        public int RoleID { get; set; }
        public string RoleName { get; set; }
        public string RoleCategory { get; set; }
    }
    public class Employees
    {
        public int EmployeeID { get; set; }
        public string EmployeeName { get; set; }
        public string RoleName { get; set; }
    }
    public class UserRole
    {
        public int ID { get; set; }
        public string EmployeeID { get; set; }
        public int RoleID { get; set; }
    }
} 