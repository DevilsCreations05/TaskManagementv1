using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;
using WorkTree.Modules;
using Newtonsoft;

namespace WorkTree.MasterPages
{
    public partial class MasterPage : System.Web.UI.MasterPage
    {
        private static string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;
        protected string userCode;
        protected string userName;
        protected string role;
        
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (HttpContext.Current.User.Identity.IsAuthenticated)
                {
                    FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                    string[] userData = ticket.UserData.Split('|');
                    userCode = userData[0]; // EmployeeID
                    userName = userData[1]; // EmployeeName
                    role = userData[2];     // Role

                    LoadUserInfo();
                    LoadMenuBasedOnPermissions();
                }
                else
                {
                    Response.Redirect("~/Pages/Login.aspx");
                }
            }
        }

        private void LoadUserInfo()
        {
            if (HttpContext.Current.User.Identity.IsAuthenticated)
            {
                // Top bar label
                userLabel.InnerText = $"[{userCode}] {userName} ({role})";

                // Dropdown binding
                lblUserCode.InnerText = userCode;
                lblUserName.InnerText = userName;
                lblUserRole.InnerText = role;

                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                DateTime expiry = ticket.Expiration;
                ScriptManager.RegisterStartupScript(this, GetType(), "setSessionExpiry",
                    $"setSessionExpiry('{expiry.ToUniversalTime().ToString("o")}');", true);
            }
        }

        private void LoadMenuBasedOnPermissions()
        {
            try
            {
                // Get permissions using PageAccessManager
                var permissions = PageAccessManager.GetUserPagePermissions(userCode);
                ViewState["UserPermissions"] = permissions;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error in LoadMenuBasedOnPermissions: {ex.Message}");
            }
        }



        protected void SendEmail()
        {
            try
            {
                string toAddressList = "";
                string subject = "";
                string messageBody = HttpContext.Current.Session["NotesResult"] != null? HttpContext.Current.Session["NotesResult"] as string:"WINIT";

                var fromAddress = new MailAddress("ak52592600@gmail.com", "Kalyan");
                const string fromPassword = "ghhq vttq npiu qpzg";

                // Set up the SMTP client
                var smtpClient = new SmtpClient
                {
                    Host = "smtp.gmail.com",
                    Port = 587,
                    EnableSsl = true,
                    Credentials = new NetworkCredential(fromAddress.Address, fromPassword)
                };

                using (var message = new MailMessage())
                {
                    message.From = fromAddress;
                    message.Subject = subject;
                    message.Body = messageBody;
                    message.IsBodyHtml = true;
                    try
                    {
                        ServicePointManager.SecurityProtocol = (SecurityProtocolType)12288
                                                             | (SecurityProtocolType)3072
                                                             | (SecurityProtocolType)768
                                                             | SecurityProtocolType.Tls;
                    }
                    catch (NotSupportedException)
                    {
                        try
                        { //try TLS 1.2
                            ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072
                                                                 | (SecurityProtocolType)768
                                                                 | SecurityProtocolType.Tls;
                        }
                        catch (NotSupportedException)
                        {
                            try
                            { //try TLS 1.1
                                ServicePointManager.SecurityProtocol = (SecurityProtocolType)768
                                                                     | SecurityProtocolType.Tls;
                            }
                            catch (NotSupportedException)
                            { //TLS 1.0
                                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls;
                            }
                        }
                    }

                    var recipients = toAddressList.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                    foreach (var recipient in recipients)
                    {
                        string email = recipient.Trim();
                        if (!string.IsNullOrEmpty(email))
                        {
                            message.To.Add(new MailAddress(email));
                        }
                    }

                    if (message.To.Count > 0)
                    {
                        smtpClient.Send(message);
                    }
                    else
                    {
                    }
                }
            }
            catch (SmtpException ex)
            {
                // Additional logging details
            }
            catch (IOException ioEx)
            {
                // Additional logging details
            }


            catch (Exception ex)
            {
            }
        }
       

        protected void btnSendMail_Click(object sender, EventArgs e)
        {
            SendEmail();
        }
    }
}