using System;
using System.Web.Services;
using System.Web;
using System.Data;
using WorkTree.Modules;
using WorkTree.Helpers;
using System.Collections.Generic;
using System.Web.Script.Serialization;
using System.Web.Security;
using System.Linq;

namespace WorkTree
{
    public partial class GetUserPermissions : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Ensure user is authenticated
            if (!Request.IsAuthenticated)
            {
                Response.Redirect("~/Pages/Login.aspx");
            }
        }

        [WebMethod]
        public static string GetUserPermittedPages()
        {
            try
            {
                // Get current user's employee ID from authentication ticket
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                string employeeId = userData[0];

                // Get user's permitted pages
                var permittedPages = PageAccessManager.GetUserPagePermissions(employeeId);

                // Get all active pages
                var allPages = PageAccessManager.GetAllPages();

                // Filter pages based on permissions
                var userPages = allPages.Where(p => permittedPages.Contains(p.PageCode)).ToList();

                // Convert to DTO
                var pageDTOs = PageAccessManager.PageInfoDTO.FromPageInfoList(userPages);

                // Serialize to JSON
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(pageDTOs);
            }
            catch (Exception ex)
            {
                // Log the error
                return "[]"; // Return empty array on error
            }
        }
    }
} 