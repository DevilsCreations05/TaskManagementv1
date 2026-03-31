using System;
using System.Web;
using System.Web.UI;
using System.Web.Security;
using System.Collections.Generic;
using System.Linq;
using WorkTree.Modules;
using WorkTree.Helpers;
using System.Data;

namespace WorkTree.Modules
{
    /// <summary>
    /// A module that can be added to any page to handle role-based access control
    /// </summary>
    public class PageAccessModule : IHttpModule
    {
        private static Dictionary<string, string> _pageCodeCache;
        private static DateTime _lastCacheUpdate = DateTime.MinValue;
        private static readonly TimeSpan _cacheDuration = TimeSpan.FromMinutes(5);

        public void Init(HttpApplication context)
        {
            context.BeginRequest += Context_BeginRequest;
        }

        protected void Context_BeginRequest(object sender, EventArgs e)
        {
            HttpApplication application = (HttpApplication)sender;
            HttpContext context = application.Context;

            // Skip validation for login, register, and access denied pages
            string currentPath = context.Request.Path.ToLower();
            if (currentPath.Contains("login.aspx") || 
                currentPath.Contains("register.aspx") || 
                currentPath.Contains("accessdenied.aspx"))
            {
                return;
            }

            // Skip validation for static files
            if (IsStaticFile(currentPath))
            {
                return;
            }

            // Check Forms Authentication
            if (!FormsAuthentication.IsEnabled || !context.Request.IsAuthenticated)
            {
                context.Response.Redirect("~/Pages/Login.aspx");
                return;
            }

            // Get employee ID from authentication ticket
            FormsAuthenticationTicket ticket = ((FormsIdentity)context.User.Identity).Ticket;
            string[] userData = ticket.UserData.Split('|');
            string employeeId = userData[0]; // EmployeeID is the first element

            // Extract page code from URL
            string pageCode = GetPageCodeFromPath(context.Request.Url.AbsolutePath);
            if (string.IsNullOrEmpty(pageCode))
            {
                // If we can't determine the page code, deny access
                context.Response.Redirect("~/Pages/AccessDenied.aspx");
                return;
            }

            // Validate page access using PageAccessManager
            if (!PageAccessManager.HasPageAccess(pageCode, employeeId))
            {
                context.Response.Redirect("~/Pages/AccessDenied.aspx");
            }
        }

        public string GetPageCodeFromPath(string path)
        {
            // Check cache first
            if (_pageCodeCache != null && (DateTime.Now - _lastCacheUpdate) < _cacheDuration)
            {
                string pageNames = GetPageNameFromPath(path);
                if (_pageCodeCache.ContainsKey(pageNames))
                {
                    return _pageCodeCache[pageNames];
                }
            }

            // Remove application path and query string
            string appPath = HttpContext.Current.Request.ApplicationPath;
            string virtualPath = path.Replace(appPath, "").TrimStart('/');
            virtualPath = virtualPath.Split('?')[0]; // remove query string if any

            // Extract page name without extension and folder path
            string pageName = System.IO.Path.GetFileNameWithoutExtension(virtualPath);
            
            // Remove any folder prefixes (like "Pages/") from the page name
            if (pageName.Contains("/"))
            {
                pageName = pageName.Split('/').Last();
            }

            // Remove "Pages" prefix if it exists
            if (pageName.StartsWith("Pages", StringComparison.OrdinalIgnoreCase))
            {
                pageName = pageName.Substring(5); // Remove "Pages" prefix
            }

            if (string.IsNullOrEmpty(pageName))
            {
                return "HOME"; // Default to HOME for root path
            }

            // Try to get page code from database
            string pageCode = GetPageCodeFromDatabase(pageName);
            if (!string.IsNullOrEmpty(pageCode))
            {
                // Update cache
                UpdatePageCodeCache(pageName, pageCode);
                return pageCode;
            }

            // If page not found in database, try to generate a code
            pageCode = GeneratePageCode(pageName);
            if (!string.IsNullOrEmpty(pageCode))
            {
                // Register the new page
                RegisterNewPage(pageName, pageCode);
                // Update cache
                UpdatePageCodeCache(pageName, pageCode);
                return pageCode;
            }

            return null;
        }

        private string GetPageNameFromPath(string path)
        {
            string appPath = HttpContext.Current.Request.ApplicationPath;
            string virtualPath = path.Replace(appPath, "").TrimStart('/');
            virtualPath = virtualPath.Split('?')[0];
            
            // Get the filename without extension
            string pageName = System.IO.Path.GetFileNameWithoutExtension(virtualPath);
            
            // Remove any folder prefixes (like "Pages/") from the page name
            if (pageName.Contains("/"))
            {
                pageName = pageName.Split('/').Last();
            }

            // Remove "Pages" prefix if it exists
            if (pageName.StartsWith("Pages", StringComparison.OrdinalIgnoreCase))
            {
                pageName = pageName.Substring(5); // Remove "Pages" prefix
            }
            
            return pageName;
        }

        private string GetPageCodeFromDatabase(string pageName)
        {
            string query = @"SELECT PageCode 
                           FROM tbl_Pages 
                           WHERE PageName = @PageName 
                           OR PageCode = @PageCode 
                           AND IsActive = 1";

            var parameters = new DbParam[]
            {
                new DbParam("@PageName", DbType.String, pageName),
                new DbParam("@PageCode", DbType.String, pageName.ToUpper().Replace(" ", "_"))
            };

            DataTable dt = Db.GetQueryTable(query, parameters);
            if (dt.Rows.Count > 0)
            {
                return dt.Rows[0]["PageCode"].ToString();
            }

            return null;
        }

        private string GeneratePageCode(string pageName)
        {
            // Convert page name to uppercase and replace spaces with underscores
            string code = pageName.ToUpper().Replace(" ", "_");

            // Add module prefix based on common patterns
            if (pageName.ToLower().Contains("task") || pageName.ToLower().Contains("work"))
                code = "TASK_" + code;
            else if (pageName.ToLower().Contains("system") || pageName.ToLower().Contains("admin") || 
                     pageName.ToLower().Contains("role") || pageName.ToLower().Contains("permission"))
                code = "SYS_" + code;
            else if (pageName.ToLower().Contains("communication") || pageName.ToLower().Contains("comm") || 
                     pageName.ToLower().Contains("note") || pageName.ToLower().Contains("message"))
                code = "COMM_" + code;
            else if (pageName.ToLower().Contains("general") || pageName.ToLower().Contains("gen") || 
                     pageName.ToLower().Contains("import") || pageName.ToLower().Contains("export"))
                code = "GEN_" + code;
            else if (pageName.ToLower().Contains("portfolio") || pageName.ToLower().Contains("project"))
                code = "PORT_" + code;
            else if (pageName.ToLower().Contains("report") || pageName.ToLower().Contains("analytics"))
                code = "REPT_" + code;
            else if (pageName.ToLower().Contains("user") || pageName.ToLower().Contains("profile"))
                code = "USER_" + code;
            else if (pageName.ToLower().Contains("setting") || pageName.ToLower().Contains("config"))
                code = "CONF_" + code;
            else if (pageName.ToLower().Contains("dashboard") || pageName.ToLower().Contains("home"))
                code = "HOME_" + code;
            else if (pageName.ToLower().Contains("service") || pageName.ToLower().Contains("api"))
                code = "SVC_" + code;
            else if (pageName.ToLower().Contains("invoice") || pageName.ToLower().Contains("billing"))
                code = "BILL_" + code;
            else if (pageName.ToLower().Contains("document") || pageName.ToLower().Contains("file"))
                code = "DOC_" + code;
            else if (pageName.ToLower().Contains("audit") || pageName.ToLower().Contains("log"))
                code = "AUDIT_" + code;
            else if (pageName.ToLower().Contains("notification") || pageName.ToLower().Contains("alert"))
                code = "NOTIF_" + code;
            else if (pageName.ToLower().Contains("calendar") || pageName.ToLower().Contains("schedule"))
                code = "CAL_" + code;
            else if (pageName.ToLower().Contains("search") || pageName.ToLower().Contains("find"))
                code = "SRCH_" + code;
            else if (pageName.ToLower().Contains("help") || pageName.ToLower().Contains("support"))
                code = "HELP_" + code;
                

            return code;
        }

        private void RegisterNewPage(string pageName, string pageCode)
        {
            string query = @"IF NOT EXISTS (SELECT 1 FROM tbl_Pages WHERE PageCode = @PageCode)
                           INSERT INTO tbl_Pages (PageCode, PageName, IsActive)
                           VALUES (@PageCode, @PageName, 1)";

            var parameters = new DbParam[]
            {
                new DbParam("@PageCode", DbType.String, pageCode),
                new DbParam("@PageName", DbType.String, pageName) // Store without "Pages" prefix
            };

            Db.ExecuteQueryNonQuery(query, parameters);
        }

        private void UpdatePageCodeCache(string pageName, string pageCode)
        {
            if (_pageCodeCache == null)
            {
                _pageCodeCache = new Dictionary<string, string>();
            }

            _pageCodeCache[pageName] = pageCode;
            _lastCacheUpdate = DateTime.Now;
        }

        private bool IsStaticFile(string path)
        {
            string[] staticExtensions = {
                ".css", ".js", ".jpg", ".jpeg", ".png", ".gif", ".ico",
                ".woff", ".woff2", ".ttf", ".eot", ".svg", ".pdf"
            };

            return Array.Exists(staticExtensions, ext => path.EndsWith(ext, StringComparison.OrdinalIgnoreCase));
        }

        public void Dispose()
        {
            // Clean up if needed
        }
    }

    /// <summary>
    /// A base page class that can be inherited by any page that needs role-based access control
    /// </summary>
    public class SecurePage : Page
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            ValidatePageAccess();
        }

        protected virtual void ValidatePageAccess()
        {
            // Skip validation for login, register, and access denied pages
            if (Request.Path.ToLower().Contains("login.aspx") || 
                Request.Path.ToLower().Contains("register.aspx") ||
                Request.Path.ToLower().Contains("accessdenied.aspx"))
            {
                return;
            }

            // Check Forms Authentication
            if (!FormsAuthentication.IsEnabled || !Request.IsAuthenticated)
            {
                Response.Redirect("~/Pages/Login.aspx");
                return;
            }

            // Get employee ID from authentication ticket
            FormsAuthenticationTicket ticket = ((FormsIdentity)User.Identity).Ticket;
            string[] userData = ticket.UserData.Split('|');
            string employeeId = userData[0]; // EmployeeID is the first element

            // Extract page code from URL
            string pageCode = GetPageCodeFromPath(Request.Url.AbsolutePath);
            if (string.IsNullOrEmpty(pageCode))
            {
                // If we can't determine the page code, deny access
                Response.Redirect("~/Pages/AccessDenied.aspx");
                return;
            }

            // Validate page access using PageAccessManager
            if (!PageAccessManager.HasPageAccess(pageCode, employeeId))
            {
                Response.Redirect("~/Pages/AccessDenied.aspx");
            }
        }

        private string GetPageCodeFromPath(string path)
        {
            // Use the same method from PageAccessModule
            var module = new PageAccessModule();
            return module.GetPageCodeFromPath(path);
        }

        /// <summary>
        /// Check if the current user has a specific role
        /// </summary>
        protected bool IsUserInRole(string role)
        {
            return RoleAccess.IsInRole(role);
        }

        /// <summary>
        /// Check if the current user has any of the specified roles
        /// </summary>
        protected bool IsUserInAnyRole(string[] roles)
        {
            return RoleAccess.IsInAnyRole(roles);
        }

        /// <summary>
        /// Get all roles assigned to the current user
        /// </summary>
        protected string[] GetUserRoles()
        {
            return RoleAccess.GetUserRoles();
        }
    }
} 