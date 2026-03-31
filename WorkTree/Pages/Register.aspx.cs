using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;
using WorkTree.Helpers;

namespace WorkTree.Pages
{
    public partial class Register : System.Web.UI.Page
    {
        // Simulated in-memory storage for OTPs (in a real app, use a database or cache)
        private static readonly Dictionary<string, Tuple<string, DateTime>> OtpStorage = new Dictionary<string, Tuple<string, DateTime>>();
        string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        /// <summary>
        /// WebMethod to send OTP to the user's email address.
        /// </summary>
        [WebMethod]
        public static bool CheckEmployeeId(string empId)
        {
            string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
            using (SqlConnection con = new SqlConnection(connectionString))
            {
                using (SqlCommand cmd = new SqlCommand("SELECT COUNT(*) FROM tbl_Employees WHERE EmployeeID = @EmpID", con))
                {
                    cmd.Parameters.AddWithValue("@EmpID", empId);
                    con.Open();
                    int count = (int)cmd.ExecuteScalar();
                    return count > 0;
                }
            }
        }
        [WebMethod]
        public static List<string> GetSoftwareRoles()
        {
            List<string> roles = new List<string>();
            string query = "SELECT RoleName FROM tbl_Roles WHERE RoleCategory = 'Software'";

            using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString))
            {
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    con.Open();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            roles.Add(reader["RoleName"].ToString());
                        }
                    }
                }
            }

            return roles;
        }

        [WebMethod]
        public static string SendOtp(string email)
        {
            if (!string.IsNullOrEmpty(email) && IsValidEmail(email))
            {
                string otp = GenerateOtp();
                DateTime generationTime = DateTime.Now;

                OtpStorage[email] = new Tuple<string, DateTime>(otp, generationTime);

                try
                {
                    string smtpHost = ConfigurationManager.AppSettings["SmtpHost"];
                    int smtpPort = int.Parse(ConfigurationManager.AppSettings["SmtpPort"]);
                    string senderEmail = ConfigurationManager.AppSettings["SenderEmail"];
                    string senderPassword = ConfigurationManager.AppSettings["SenderPassword"];

                    using (var client = new SmtpClient(smtpHost, smtpPort))
                    {
                        client.Credentials = new NetworkCredential(senderEmail, senderPassword);
                        client.EnableSsl = true;

                        var mail = new MailMessage
                        {
                            From = new MailAddress(senderEmail),
                            Subject = "Your OTP Code",
                            Body = $@"
    <div style='font-family: Arial, sans-serif; color: #333; padding: 20px;'>
        <h2 style='color: #4CAF50;'>Your OTP Code</h2>
        <p style='font-size: 16px;'>
            Your OTP code is: 
            <span style='font-family: Comic Sans MS, cursive; font-size: 20px; font-weight: bold; color: #FF5733;'>{otp}</span>
        </p>
        <p style='font-size: 14px; color: #666;'>
            It is valid for <strong>10 minutes</strong>.
        </p>
        <hr style='border: 0; border-top: 1px solid #ddd; margin: 20px 0;'>
        <p style='font-size: 12px; color: #999;'>
            If you did not request this OTP, please ignore this email.
        </p>
    </div>"
,
                            IsBodyHtml = true,
                        };
                        mail.To.Add(email);

                        client.Send(mail);
                    }
                    return "OTP has been sent to " + email;
                }
                catch (Exception ex)
                {
                    return "Error sending OTP: " + ex.Message;
                }
            }
            return "Invalid email address.";
        }


        /// <summary>
        /// Generates a random 6-digit OTP.
        /// </summary>
        private static string GenerateOtp()
        {
            Random random = new Random();
            return random.Next(100000, 999999).ToString();
        }
        [WebMethod]
        public static List<object> GetAllRoles()
        {
            //string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
            //string[] userParts = userData.Split('|');
            int employeeId = 0;
            DataTable dt = Db.GetDataTable("usp_GetAllRolesByUser",
            new DbParam[]
                {
            new DbParam("@EmployeeID", DbType.Int32, employeeId)
                });

            return dt.AsEnumerable()
                     .Select(r => new {
                         RoleID = r["RoleID"].ToString(),
                         RoleName = r["RoleName"].ToString()
                     }).Cast<object>().ToList();
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            string selectedRoleId = Request.Form["hdnRoleId"];
            string employeeId = txtEmployeeId.Text.Trim();
            string name = txtName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string otp = txtOtp.Text.Trim();
            string password = txtPassword.Text.Trim();

            if (string.IsNullOrWhiteSpace(employeeId) || string.IsNullOrWhiteSpace(name) || string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
            {
                string InnerValidation = "showNotification('Please fill in all fields.', 'voilet', 3000);";
                ScriptManager.RegisterStartupScript(this, this.GetType(), "showNotification", InnerValidation, true);
                return;
            }

            if (ValidateOtp(email, otp))
            {
                string hashedPassword = HashPassword(password);
                DateTime createdAt = DateTime.Now;
                DateTime dateJoined = DateTime.Now;
                int status = 1;
                int totalPoints = 0;   
                string profilePicture = ""; 
                string phoneNumber = ""; 
                string department = "";
                //int roleId = int.Parse(hfRoleId.Value);
                string insertEmployeeQuery = @"
        INSERT INTO tbl_Employees
        (EmployeeID, EmployeeName, Email, PhoneNumber, Department, Role, DateJoined, Status, ProfilePicture, TotalPoints, Password, CTC)
        VALUES
        (@EmployeeID, @EmployeeName, @Email, @PhoneNumber, @Department, @Role, @DateJoined, @Status, @ProfilePicture, @TotalPoints, @hashedPassword, 0)";
                string insertRoleQuery = "INSERT INTO tbl_UserRole (EmployeeID, RoleID) VALUES (@EmployeeID, @RoleID)";


                using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString))
                {
                    con.Open();
                    using (SqlTransaction transaction = con.BeginTransaction())
                    {
                        try
                        {
                            using (SqlCommand cmd = new SqlCommand(insertEmployeeQuery, con, transaction))
                            {
                                cmd.Parameters.AddWithValue("@EmployeeID", employeeId);
                                cmd.Parameters.AddWithValue("@EmployeeName", name);
                                cmd.Parameters.AddWithValue("@Email", email);
                                cmd.Parameters.AddWithValue("@PhoneNumber", phoneNumber);
                                cmd.Parameters.AddWithValue("@Department", department);
                                cmd.Parameters.AddWithValue("@Role", selectedRoleId); 
                                cmd.Parameters.AddWithValue("@DateJoined", dateJoined);
                                cmd.Parameters.AddWithValue("@Status", status);
                                cmd.Parameters.AddWithValue("@ProfilePicture", profilePicture);
                                cmd.Parameters.AddWithValue("@TotalPoints", totalPoints);
                                cmd.Parameters.AddWithValue("@hashedPassword", hashedPassword);

                                cmd.ExecuteNonQuery();
                            }
                            using (SqlCommand cmd = new SqlCommand(insertRoleQuery, con, transaction))
                            {
                                cmd.Parameters.AddWithValue("@EmployeeID", employeeId);
                                cmd.Parameters.AddWithValue("@RoleID", selectedRoleId);
                                cmd.ExecuteNonQuery();
                            }
                            transaction.Commit();
                            string successScript = "showNotification('Registration successful!', 'green', 3000);";
                            ScriptManager.RegisterStartupScript(this, this.GetType(), "showNotification", successScript, true);

                            Response.Redirect("Login.aspx", false);
                            Context.ApplicationInstance.CompleteRequest();
                        }
                        catch (Exception ex)
                        {
                            transaction.Rollback();
                            string errorScript = $"showNotification('Error: {ex.Message}', 'red', 3000);";
                            ScriptManager.RegisterStartupScript(this, this.GetType(), "showNotification", errorScript, true);
                        }
                    }
                }
            }
            else
            {
                string otpErrorScript = "showNotification('Invalid OTP. Please try again.', 'red', 3000);";
                ScriptManager.RegisterStartupScript(this, this.GetType(), "showNotification", otpErrorScript, true);
            }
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
        private static bool ValidateOtp(string email, string otp)
        {
            if (OtpStorage.ContainsKey(email))
            {
                var otpData = OtpStorage[email];
                string storedOtp = otpData.Item1;
                DateTime generationTime = otpData.Item2;

                if (storedOtp == otp && (DateTime.Now - generationTime).TotalMinutes <= 10)
                {
                    OtpStorage.Remove(email); // OTP is used, remove it
                    return true;
                }
                else if ((DateTime.Now - generationTime).TotalMinutes > 10)
                {
                    OtpStorage.Remove(email); // Expired OTP, remove it
                }
            }
            return false;
        }


    
        private static bool IsValidEmail(string email)
        {
            try
            {
                var addr = new System.Net.Mail.MailAddress(email);
                return addr.Address == email;
            }
            catch
            {
                return false;
            }
        }

        [WebMethod]
        public static bool CheckEmailExists(string email)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString))
                {
                    conn.Open();
                    using (SqlCommand cmd = new SqlCommand("SELECT COUNT(*) FROM tbl_Employees WHERE Email = @Email", conn))
                    {
                        cmd.Parameters.AddWithValue("@Email", email);
                        int count = (int)cmd.ExecuteScalar();
                        return count > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                // Log the exception
                return false;
            }
        }
    }
}
