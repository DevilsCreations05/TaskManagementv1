using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using WorkTree.Helpers;
using System.Runtime.Serialization;

namespace WorkTree.Modules
{
    public class PageAccessManager
    {
        private static Dictionary<string, List<string>> _pagePermissionsCache;
        private static DateTime _lastCacheUpdate = DateTime.MinValue;
        private static readonly TimeSpan _cacheDuration = TimeSpan.FromMinutes(5);

        [Serializable]
        public class PageInfo
        {
            public int PageID { get; set; }
            public string PageCode { get; set; }
            public string PageName { get; set; }
            public bool IsActive { get; set; }
        }

        [Serializable]
        public class PageInfoDTO
        {
            public int PageID { get; set; }
            public string PageCode { get; set; }
            public string PageName { get; set; }
            public bool IsActive { get; set; }

            public static PageInfoDTO FromPageInfo(PageInfo page)
            {
                return new PageInfoDTO
                {
                    PageID = page.PageID,
                    PageCode = page.PageCode,
                    PageName = page.PageName,
                    IsActive = page.IsActive
                };
            }

            public static List<PageInfoDTO> FromPageInfoList(List<PageInfo> pages)
            {
                return pages.Select(p => FromPageInfo(p)).ToList();
            }

            public PageInfo ToPageInfo()
            {
                return new PageInfo
                {
                    PageID = this.PageID,
                    PageCode = this.PageCode,
                    PageName = this.PageName,
                    IsActive = this.IsActive
                };
            }
        }

        public static List<PageInfo> GetAllPages()
        {
            string query = @"SELECT PageID, PageCode, PageName, IsActive 
                           FROM tbl_Pages 
                           WHERE IsActive = 1 
                           ORDER BY PageName";

            DataTable dt = Db.GetQueryTable(query);
            return dt.AsEnumerable().Select(row => new PageInfo
            {
                PageID = Convert.ToInt32(row["PageID"]),
                PageCode = row["PageCode"].ToString(),
                PageName = row["PageName"].ToString(),
                IsActive = Convert.ToBoolean(row["IsActive"])
            }).ToList();
        }

        public static List<string> GetUserPagePermissions(string employeeId)
        {
            // Check cache first
            if (_pagePermissionsCache != null && 
                _pagePermissionsCache.ContainsKey(employeeId) && 
                (DateTime.Now - _lastCacheUpdate) < _cacheDuration)
            {
                return _pagePermissionsCache[employeeId];
            }

            string query = @"SELECT DISTINCT p.PageCode
                           FROM tbl_Pages p
                           INNER JOIN tbl_PageRolePermissions prp ON p.PageID = prp.PageID
                           INNER JOIN tbl_Roles r ON prp.RoleID = r.RoleID
                           INNER JOIN tbl_UserRole ur ON ur.RoleID = r.RoleID
                           WHERE ur.EmployeeID = @EmployeeID
                           AND p.IsActive = 1
                           AND prp.IsActive = 1";

            var parameters = new DbParam[]
            {
                new DbParam("@EmployeeID", DbType.String, employeeId)
            };

            DataTable dt = Db.GetQueryTable(query, parameters);
            var permissions = dt.AsEnumerable()
                              .Select(row => row["PageCode"].ToString())
                              .ToList();

            // Update cache
            if (_pagePermissionsCache == null)
                _pagePermissionsCache = new Dictionary<string, List<string>>();

            _pagePermissionsCache[employeeId] = permissions;
            _lastCacheUpdate = DateTime.Now;

            return permissions;
        }

        public static bool HasPageAccess(string pageCode, string employeeId)
        {
            var userPermissions = GetUserPagePermissions(employeeId);
            return userPermissions.Contains(pageCode);
        }

        public static void AssignPageToRole(int pageId, int roleId)
        {
            string query = @"
                IF EXISTS (SELECT 1 FROM tbl_PageRolePermissions 
                          WHERE PageID = @PageID AND RoleID = @RoleID)
                BEGIN
                    UPDATE tbl_PageRolePermissions 
                    SET IsActive = 1,
                        ModifiedDate = GETDATE()
                    WHERE PageID = @PageID AND RoleID = @RoleID
                END
                ELSE
                BEGIN
                    INSERT INTO tbl_PageRolePermissions (PageID, RoleID, IsActive, CreatedDate, ModifiedDate)
                    VALUES (@PageID, @RoleID, 1, GETDATE(), GETDATE())
                END";

            var parameters = new DbParam[]
            {
                new DbParam("@PageID", DbType.Int32, pageId),
                new DbParam("@RoleID", DbType.Int32, roleId)
            };

            Db.ExecuteQueryNonQuery(query, parameters);
            ClearCache();
        }

        public static void RemovePageFromRole(int pageId, int roleId)
        {
            string query = @"UPDATE tbl_PageRolePermissions 
                           SET IsActive = 0 
                           WHERE PageID = @PageID AND RoleID = @RoleID";

            var parameters = new DbParam[]
            {
                new DbParam("@PageID", DbType.Int32, pageId),
                new DbParam("@RoleID", DbType.Int32, roleId)
            };

            Db.ExecuteQueryNonQuery(query, parameters);
            ClearCache();
        }

        public static void ClearCache()
        {
            _pagePermissionsCache = null;
            _lastCacheUpdate = DateTime.MinValue;
        }
    }
} 