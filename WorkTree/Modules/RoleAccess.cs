using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Configuration;
using System.Data;
using WorkTree.Helpers;
using System.Data.SqlClient;

namespace WorkTree.Modules
{
    public class RoleAccess
    {
        // Per-user cache: keyed by EmployeeID
        private static readonly Dictionary<string, Dictionary<string, string[]>> _userPermissionsCache = new Dictionary<string, Dictionary<string, string[]>>();
        private static readonly Dictionary<string, DateTime> _userCacheTimestamps = new Dictionary<string, DateTime>();
        private static readonly TimeSpan _cacheDuration = TimeSpan.FromMinutes(5);
        private static readonly object _cacheLock = new object();

        private static Dictionary<string, string[]> GetPagePermissionsFromDb(string UserCode)
        {
            lock (_cacheLock)
            {
                // Check if cache is still valid for THIS user
                if (_userPermissionsCache.ContainsKey(UserCode) &&
                    _userCacheTimestamps.ContainsKey(UserCode) &&
                    (DateTime.Now - _userCacheTimestamps[UserCode]) < _cacheDuration)
                {
                    return _userPermissionsCache[UserCode];
                }
            }

            var permissions = new Dictionary<string, string[]>();

            string query = @"SELECT p.PagePath, r.RoleName, r.RoleId
                           FROM tbl_PagePermissions p
                           INNER JOIN tbl_Roles r ON p.RoleName = r.RoleName
                           INNER JOIN tbl_UserRole ur ON ur.RoleID = r.RoleID
                           WHERE ur.EmployeeID = @EmployeeID";

            DbParam[] parameters = new DbParam[]
            {
                new DbParam("@EmployeeID", DbType.Int32, int.Parse(UserCode))
            };

            DataTable dt = Db.GetQueryTable(query, parameters);

            foreach (DataRow row in dt.Rows)
            {
                string pagePath = row["PagePath"].ToString();
                string roleName = row["RoleName"].ToString();

                if (!permissions.ContainsKey(pagePath))
                {
                    permissions[pagePath] = new string[] { roleName };
                }
                else
                {
                    var roles = permissions[pagePath].ToList();
                    roles.Add(roleName);
                    permissions[pagePath] = roles.ToArray();
                }
            }

            // Update cache for this specific user
            lock (_cacheLock)
            {
                _userPermissionsCache[UserCode] = permissions;
                _userCacheTimestamps[UserCode] = DateTime.Now;
            }

            return permissions;
        }

        public static bool HasPageAccess(string pagePath)
        {
            try
            {
                // Get user's role
                string userRole = GetCurrentUserRole();
                if (string.IsNullOrEmpty(userRole))
                {
                    return false;
                }

                // Admin users have access to all pages
                if (userRole.Equals("Admin", StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }

                // First check if the page exists and is active
                string checkPageQuery = "SELECT COUNT(*) as PageCount FROM tbl_AvailablePages WHERE PagePath = @PagePath AND IsActive = 1";
                DbParam[] pageParams = new DbParam[]
                {
                    new DbParam("@PagePath", DbType.String, pagePath)
                };

                DataTable dt = Db.GetQueryTable(checkPageQuery, pageParams);
                int pageCount = Convert.ToInt32(dt.Rows[0]["PageCount"]);
                if (pageCount == 0)
                {
                    return false;
                }

                // Check if user has permission for this page
                string checkPermissionQuery = "SELECT COUNT(*) as PermissionCount FROM tbl_PagePermissions WHERE RoleName = @RoleName AND PagePath = @PagePath";
                DbParam[] permissionParams = new DbParam[]
                {
                    new DbParam("@RoleName", DbType.String, userRole),
                    new DbParam("@PagePath", DbType.String, pagePath)
                };

                dt = Db.GetQueryTable(checkPermissionQuery, permissionParams);
                int permissionCount = Convert.ToInt32(dt.Rows[0]["PermissionCount"]);
                return permissionCount > 0;
            }
            catch (Exception ex)
            {
                // Log the error
                System.Diagnostics.Debug.WriteLine($"Error in HasPageAccess: {ex.Message}");
                return false;
            }
        }

        public static bool HasAccess(string pagePath)
        {
            FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
            string[] userData = ticket.UserData.Split('|');

            string userCode = userData[0]; // EmployeeID
            string userName = userData[1]; // EmployeeName
            string role = userData[2];

            if (string.IsNullOrEmpty(pagePath))
                return false;

            string appPath = HttpContext.Current.Request.ApplicationPath;
            string virtualPath = pagePath.Replace(appPath, "").TrimStart('/');
            virtualPath = virtualPath.Split('?')[0]; // remove query string if any

            var pagePermissions = GetPagePermissionsFromDb(userCode);

            return pagePermissions.ContainsKey(virtualPath) ||
                   pagePermissions.Keys.Any(k => k.Equals(virtualPath, StringComparison.OrdinalIgnoreCase));
        }


        public static string[] GetUserRoles()
        {
            if (!HttpContext.Current.User.Identity.IsAuthenticated)
                return null;

            string username = HttpContext.Current.User.Identity.Name;
            string query = @"SELECT r.RoleCategory as RoleName 
                           FROM tbl_UserRole ur 
                           INNER JOIN tbl_Roles r ON ur.RoleID = r.RoleID 
                           WHERE ur.EmployeeID = @EmployeeID";

            var parameters = new DbParam[]
            {
                new DbParam("EmployeeID", DbType.String, username)
            };

            DataTable dt = Db.GetQueryTable(query, parameters);
            return dt.AsEnumerable()
                    .Select(row => row["RoleName"].ToString())
                    .ToArray();
        }

        public static void ValidateAccess()
        {
            string currentPage = HttpContext.Current.Request.Url.AbsolutePath;
            if (!HasAccess(currentPage))
            {
                // Redirect to access denied page
                HttpContext.Current.Response.Redirect("~/Pages/AccessDenied.aspx");
            }
        }

        public static bool IsInRole(string roleName)
        {
            if (!HttpContext.Current.User.Identity.IsAuthenticated)
                return false;

            // First check session
            string sessionRole = GetCurrentUserRole();
            if (!string.IsNullOrEmpty(sessionRole) && 
                sessionRole.Equals(roleName, StringComparison.OrdinalIgnoreCase))
                return true;

            // If not in session, check database
            string username = HttpContext.Current.User.Identity.Name;
            string query = @"SELECT COUNT(*) as RoleCount 
                           FROM tbl_UserRole ur 
                           INNER JOIN tbl_Roles r ON ur.RoleID = r.RoleID 
                           WHERE ur.EmployeeID = @EmployeeID 
                           AND r.RoleCategory = @RoleName";

            var parameters = new DbParam[]
            {
                new DbParam("@EmployeeID", DbType.String, username),
                new DbParam("@RoleName", DbType.String, roleName)
            };

            DataTable dt = Db.GetQueryTable(query, parameters);
            int count = Convert.ToInt32(dt.Rows[0]["RoleCount"]);
            return count > 0;
        }

        public static bool IsInAnyRole(string[] roles)
        {
            if (!HttpContext.Current.User.Identity.IsAuthenticated)
                return false;

            return roles.Any(role => IsInRole(role));
        }

        // Method to clear the permissions cache (call this when permissions are updated)
        public static void ClearPermissionsCache()
        {
            lock (_cacheLock)
            {
                _userPermissionsCache.Clear();
                _userCacheTimestamps.Clear();
            }
        }

        public static string GetCurrentUserRole()
        {
            if (!HttpContext.Current.User.Identity.IsAuthenticated)
                return null;

            try
            {
                FormsAuthenticationTicket ticket = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
                string[] userData = ticket.UserData.Split('|');
                if (userData.Length >= 3)
                {
                    return userData[2]; // Role is the third element
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error getting user role: {ex.Message}");
            }
            return null;
        }

        public static void SetUserRole(string roleName)
        {
            HttpContext.Current.Session["UserRole"] = roleName;
        }

        public static void ClearUserRole()
        {
            HttpContext.Current.Session.Remove("UserRole");
        }
    }
} 