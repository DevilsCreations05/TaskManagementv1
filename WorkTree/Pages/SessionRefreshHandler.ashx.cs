using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.Services;

namespace WorkTree.Handlers
{
    /// <summary>
    /// Summary description for SessionRefreshHandler
    /// </summary>
    public class SessionRefreshHandler : IHttpHandler
    {
        [WebMethod]
        public void ProcessRequest(HttpContext context)
        {
            if (context.User.Identity.IsAuthenticated)
            {
                FormsAuthenticationTicket oldTicket = ((FormsIdentity)context.User.Identity).Ticket;
                string[] userData = oldTicket.UserData.Split('|');

                string username = oldTicket.Name;
                string userCode = userData[0];
                string name = userData[1];
                string role = userData[2];

                var newTicket = new FormsAuthenticationTicket(
                    1,
                    username,
                    DateTime.Now,
                    DateTime.Now.AddMinutes(30),
                    false,
                    $"{userCode}|{name}|{role}",
                    FormsAuthentication.FormsCookiePath
                );

                string encrypted = FormsAuthentication.Encrypt(newTicket);
                var cookie = new HttpCookie(FormsAuthentication.FormsCookieName, encrypted);
                context.Response.Cookies.Add(cookie);

                context.Response.ContentType = "application/json";
                context.Response.Write("{ \"success\": true, \"newExpiry\": \"" + newTicket.Expiration.ToUniversalTime().ToString("o") + "\" }");
            }
            else
            {
                context.Response.ContentType = "application/json";
                context.Response.Write("{ \"success\": false }");
            }
        }

        public bool IsReusable => false;
    }
}