using System;
using System.Web.UI;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public class BasePage : Page
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            ValidatePageAccess();
        }

        protected virtual void ValidatePageAccess()
        {
            // Skip validation for login and register pages
            if (Request.Path.ToLower().Contains("login.aspx") || 
                Request.Path.ToLower().Contains("register.aspx") ||
                Request.Path.ToLower().Contains("accessdenied.aspx"))
            {
                return;
            }

            // Validate user access
            RoleAccess.ValidateAccess();
        }

        protected bool IsUserInRole(string role)
        {
            return RoleAccess.IsInRole(role);
        }

        protected bool IsUserInAnyRole(string[] roles)
        {
            return RoleAccess.IsInAnyRole(roles);
        }

        protected string[] GetUserRoles()
        {
            return RoleAccess.GetUserRoles();
        }
    }
} 