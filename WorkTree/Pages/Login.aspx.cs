using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Security.Cryptography;
using System.Text;
using System.Data.SqlClient;
using System.Web.Security;
using System.Configuration;
using System.Data;
using WorkTree.Helpers;

namespace WorkTree.Pages
{
    public partial class Login : System.Web.UI.Page
    {
        //string connectionString = "Server=localhost; Database=WorkTree; Integrated Security=True;";
        string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        string UserID;
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text.Trim();

            if (!int.TryParse(username, out int userId))
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "showNotification", "showNotification('UserName must be a code [Integer].');", true);
                return;
            }

            var result = ValidateUser(username, password);
            if (result.IsValid)
            {
                staticContainer.username = username;

                DataTable dtRoles = Db.GetUserRoles(username);

                if (dtRoles.Rows.Count == 1)
                {
                    string role = dtRoles.Rows[0]["RoleName"].ToString();
                    FinalizeLogin(username, result.EmployeeID, result.EmployeeName, role);
                }
                else if (dtRoles.Rows.Count > 1)
                {
                    // Store info for final login step
                    Session["ValidatedUser"] = username;
                    Session["ValidatedUserID"] = result.EmployeeID;
                    Session["ValidatedUserName"] = result.EmployeeName;

                    string rolesJson = Newtonsoft.Json.JsonConvert.SerializeObject(
                        dtRoles.AsEnumerable().Select(r => r["RoleName"].ToString()).ToList()
                    );

                    ScriptManager.RegisterStartupScript(this, GetType(), "selectRole", $"showRoleSelection({rolesJson});", true);
                }
                else
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "showNotification", "showNotification('No roles assigned to this user.');", true);
                }
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "showNotification", "showNotification('Invalid username or password.');", true);
            }
        }

        private void FinalizeLogin(string username, int employeeId, string employeeName, string role)
        {
            try
            {
                // Build the user data string
                string userData = $"{employeeId}|{employeeName}|{role}";

                // Create the authentication ticket
                FormsAuthenticationTicket ticket = new FormsAuthenticationTicket(
                    version: 1,
                    name: username,
                    issueDate: DateTime.Now,
                    expiration: DateTime.Now.AddMinutes(30),
                    isPersistent: false,
                    userData: userData,
                    cookiePath: FormsAuthentication.FormsCookiePath
                );

                // Encrypt the ticket
                string encryptedTicket = FormsAuthentication.Encrypt(ticket);

                // Create the authentication cookie
                HttpCookie authCookie = new HttpCookie(FormsAuthentication.FormsCookieName, encryptedTicket)
                {
                    HttpOnly = true,
                    Secure = FormsAuthentication.RequireSSL,
                    Domain = FormsAuthentication.CookieDomain,
                    Path = FormsAuthentication.FormsCookiePath
                };

                // Add the cookie to the response
                Response.Cookies.Add(authCookie);

                // Determine the redirect URL (sanitize: never redirect to Logout)
                string redirectUrl = Request.QueryString["ReturnUrl"];
                if (!string.IsNullOrWhiteSpace(redirectUrl) &&
                    redirectUrl.IndexOf("Logout", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    redirectUrl = null;
                }
                if (string.IsNullOrWhiteSpace(redirectUrl))
                {
                    if (!string.IsNullOrWhiteSpace(role))
                    {
                        string roleLower = role.ToLowerInvariant();
                        if (roleLower.Contains("admin"))
                            redirectUrl = "~/Pages/AdminDashBoard.aspx";
                        else if (roleLower.Contains("manager"))
                            redirectUrl = "~/Pages/ViewAssignedTasks.aspx";
                        else
                            redirectUrl = "~/Pages/TaskStatus.aspx";
                    }
                    else
                    {
                        redirectUrl = "~/Pages/TaskStatus.aspx";
                    }
                }

                // Redirect without ending the response abruptly
                Response.Redirect(redirectUrl, endResponse: false);
                HttpContext.Current.ApplicationInstance.CompleteRequest(); // Prevent ThreadAbortException
            }
            catch (Exception ex)
            {
                // Log and notify the user
                System.Diagnostics.Debug.WriteLine($"Login error: {ex.Message}");
                ScriptManager.RegisterStartupScript(this, GetType(), "showNotification", "showNotification('An error occurred during login. Please try again.');", true);
            }
        }


        protected void btnConfirmRole_Click(object sender, EventArgs e)
        {
            string selectedRole = hiddenRole.Value;
            string username = Session["ValidatedUser"]?.ToString();
            int employeeId = Convert.ToInt32(Session["ValidatedUserID"]);
            string employeeName = Session["ValidatedUserName"]?.ToString();

            if (!string.IsNullOrEmpty(selectedRole) && !string.IsNullOrEmpty(username))
            {
                FinalizeLogin(username, employeeId, employeeName, selectedRole);
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "showNotification", "showNotification('Role selection failed. Please try again.');", true);
            }
        }

        private (bool IsValid, string EmployeeName, int EmployeeID) ValidateUser(string username, string password)
        {
            string hashedPassword = HashPassword(password);
            string query = "SELECT EmployeeID, EmployeeName FROM tbl_Employees WHERE EmployeeID = @Username AND [password] = @Password";

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@Username", username);
                cmd.Parameters.AddWithValue("@Password", hashedPassword);

                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    return (true, reader["EmployeeName"].ToString(), Convert.ToInt32(reader["EmployeeID"]));
                }
                else
                {
                    return (false, null, 0);
                }
            }
        }

        private string GetUserRole(string username)
        {
            string role = "";
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                string query = "SELECT Role,EmployeeID FROM tbl_Employees WHERE EmployeeID= @Username";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@Username", username);
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    role = reader["Role"].ToString();
                    staticContainer.userID = reader["EmployeeID"].ToString();
                    UserID = reader["EmployeeID"].ToString();
                }
            }

            return role;
        }

        private string HashPassword(string password)
        {
            using (SHA256 sha256 = SHA256.Create())
            {
                byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder builder = new StringBuilder();
                for (int i = 0; i < bytes.Length; i++)
                {
                    builder.Append(bytes[i].ToString("x2"));
                }
                return builder.ToString();
            }
        }
    }
    public class UserValidationResult
    {
        public bool IsValid { get; set; }
        public int EmployeeID { get; set; }
        public string EmployeeName { get; set; }
    }

}