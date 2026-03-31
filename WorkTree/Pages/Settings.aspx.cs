using System;
using System.Collections.Generic;
using System.Data;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class Settings : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var identity = HttpContext.Current.User.Identity as FormsIdentity;
                if (identity != null)
                {
                    string[] parts = identity.Ticket.UserData.Split('|');
                    string role = parts.Length > 2 ? parts[2] : "";
                    hfUserRole.Value = role;
                }
            }
        }

        [WebMethod(EnableSession = true)]
        public static object ChangePassword(string currentPassword, string newPassword)
        {
            try
            {
                var identity = HttpContext.Current.User.Identity as FormsIdentity;
                if (identity == null)
                    return new { success = false, message = "Not authenticated." };

                string[] parts = identity.Ticket.UserData.Split('|');
                int employeeId = int.Parse(parts[0]);

                string currentHash = HashPassword(currentPassword);

                DataTable dt = Db.GetQueryTable(
                    "SELECT EmployeeID FROM tbl_Employees WHERE EmployeeID = @EmpId AND [password] = @CurrentHash",
                    new DbParam[]
                    {
                        new DbParam("@EmpId", DbType.Int32, employeeId),
                        new DbParam("@CurrentHash", DbType.String, currentHash)
                    });

                if (dt.Rows.Count == 0)
                    return new { success = false, message = "Current password is incorrect." };

                string newHash = HashPassword(newPassword);

                Db.ExecuteQueryNonQuery(
                    "UPDATE tbl_Employees SET [password] = @NewHash WHERE EmployeeID = @EmpId",
                    new DbParam[]
                    {
                        new DbParam("@NewHash", DbType.String, newHash),
                        new DbParam("@EmpId", DbType.Int32, employeeId)
                    });

                return new { success = true, message = "Password changed successfully." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        private static string HashPassword(string password)
        {
            using (SHA256 sha256 = SHA256.Create())
            {
                byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < bytes.Length; i++)
                    sb.Append(bytes[i].ToString("x2"));
                return sb.ToString();
            }
        }

        private static string GetUserRole()
        {
            var identity = HttpContext.Current.User.Identity as FormsIdentity;
            if (identity == null) return "";
            string[] parts = identity.Ticket.UserData.Split('|');
            return parts.Length > 2 ? parts[2] : "";
        }

        [WebMethod(EnableSession = true)]
        public static object GetStatuses()
        {
            try
            {
                string role = GetUserRole();
                bool isAdmin = string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase);

                DataTable dt = Db.GetDataTable("usp_SM_GetStatuses",
                    new DbParam[] { new DbParam("@ShowAll", DbType.Boolean, isAdmin) });

                var list = new List<object>();
                foreach (DataRow row in dt.Rows)
                {
                    list.Add(new
                    {
                        statusId = Convert.ToInt32(row["StatusID"]),
                        statusName = row["StatusName"].ToString(),
                        isClosingStatus = Convert.ToBoolean(row["IsClosingStatus"]),
                        sortOrder = Convert.ToInt32(row["SortOrder"]),
                        isActive = Convert.ToBoolean(row["IsActive"])
                    });
                }
                return new { success = true, statuses = list };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object SaveStatus(int statusId, string statusName, bool isClosingStatus)
        {
            try
            {
                string role = GetUserRole();
                if (!string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase))
                    return new { success = false, message = "Unauthorized." };

                if (string.IsNullOrWhiteSpace(statusName))
                    return new { success = false, message = "Status name is required." };

                DataTable dt = Db.GetDataTable("usp_SM_UpsertStatus",
                    new DbParam[]
                    {
                        new DbParam("@StatusID", DbType.Int32, statusId == 0 ? (object)DBNull.Value : statusId),
                        new DbParam("@StatusName", DbType.String, statusName.Trim()),
                        new DbParam("@IsClosingStatus", DbType.Boolean, isClosingStatus)
                    });

                if (dt.Rows.Count > 0)
                {
                    bool ok = Convert.ToInt32(dt.Rows[0]["Success"]) == 1;
                    return new { success = ok, message = dt.Rows[0]["Message"].ToString() };
                }
                return new { success = false, message = "Unexpected error." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object ToggleStatusActive(int statusId)
        {
            try
            {
                string role = GetUserRole();
                if (!string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase))
                    return new { success = false, message = "Unauthorized." };

                Db.ExecuteQueryNonQuery(
                    "UPDATE tbl_StatusMaster SET IsActive = CASE WHEN IsActive = 1 THEN 0 ELSE 1 END WHERE StatusID = @StatusID",
                    new DbParam[] { new DbParam("@StatusID", DbType.Int32, statusId) });

                return new { success = true, message = "Status toggled." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object ReorderStatuses(string statusIds)
        {
            try
            {
                string role = GetUserRole();
                if (!string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase))
                    return new { success = false, message = "Unauthorized." };

                DataTable dt = Db.GetDataTable("usp_SM_ReorderStatuses",
                    new DbParam[] { new DbParam("@StatusIDs", DbType.String, statusIds) });

                return new { success = true, message = "Order updated." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }
    }
}
