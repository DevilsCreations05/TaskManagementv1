using System;
using System.Web.Services;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.Security;
using System.Web.Script.Services;
using System.Web.Script.Serialization;

namespace WorkTree.Pages
{
    public partial class ExtendSession : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Request.IsAuthenticated)
            {
                Response.Redirect("~/Pages/Login.aspx");
            }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json, UseHttpGet = false)]
        public static string ExtendSessionTime(int minutes = 30)
        {
            try
            {
                System.Diagnostics.Debug.WriteLine("ExtendSessionTime method called");

                if (HttpContext.Current == null || HttpContext.Current.User == null)
                {
                    System.Diagnostics.Debug.WriteLine("No user context found");
                    return new JavaScriptSerializer().Serialize(new { success = false, message = "No user context" });
                }

                // Cap at 24 hours max
                if (minutes < 1) minutes = 30;
                if (minutes > 1440) minutes = 1440;

                // Get current authentication ticket
                FormsAuthenticationTicket oldTicket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                System.Diagnostics.Debug.WriteLine($"Current ticket expiration: {oldTicket.Expiration}");

                // Create new ticket with extended expiration
                FormsAuthenticationTicket newTicket = new FormsAuthenticationTicket(
                    oldTicket.Version,
                    oldTicket.Name,
                    oldTicket.IssueDate,
                    DateTime.Now.AddMinutes(minutes),
                    oldTicket.IsPersistent,
                    oldTicket.UserData,
                    oldTicket.CookiePath
                );

                // Encrypt the ticket
                string encryptedTicket = FormsAuthentication.Encrypt(newTicket);

                // Create new cookie
                HttpCookie authCookie = new HttpCookie(FormsAuthentication.FormsCookieName, encryptedTicket);
                authCookie.Expires = newTicket.Expiration;
                HttpContext.Current.Response.Cookies.Add(authCookie);

                var result = new
                {
                    success = true,
                    newExpiryTime = newTicket.Expiration.ToUniversalTime().ToString("o")
                };

                System.Diagnostics.Debug.WriteLine($"Session extended successfully. New expiration: {newTicket.Expiration}");
                return new JavaScriptSerializer().Serialize(result);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error extending session: {ex.Message}");
                System.Diagnostics.Debug.WriteLine($"Stack trace: {ex.StackTrace}");
                return new JavaScriptSerializer().Serialize(new { success = false, message = ex.Message });
            }
        }
    }
} 