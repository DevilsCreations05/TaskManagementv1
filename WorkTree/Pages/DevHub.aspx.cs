using System;
using System.Collections.Generic;
using System.Data;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class DevHub : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        private static int GetCurrentEmployeeId()
        {
            var identity = HttpContext.Current.User.Identity as FormsIdentity;
            if (identity == null) return -1;
            return int.Parse(identity.Ticket.UserData.Split('|')[0]);
        }

        [WebMethod(EnableSession = true)]
        public static object GetPosts(int page, int pageSize, string search)
        {
            try
            {
                int empId = GetCurrentEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                var parms = new List<DbParam>();
                string where = "WHERE p.IsActive = 1";

                if (!string.IsNullOrWhiteSpace(search))
                {
                    where += " AND p.Title LIKE @Search";
                    parms.Add(new DbParam("@Search", DbType.String, "%" + search.Trim() + "%"));
                }

                // Total count
                DataTable countDt = Db.GetQueryTable(
                    "SELECT COUNT(*) AS Total FROM tbl_DevPosts p " + where, parms.ToArray());
                int total = Convert.ToInt32(countDt.Rows[0]["Total"]);

                // Paginated posts
                int offset = (page - 1) * pageSize;
                parms.Add(new DbParam("@Offset", DbType.Int32, offset));
                parms.Add(new DbParam("@PageSize", DbType.Int32, pageSize));
                parms.Add(new DbParam("@Me", DbType.Int32, empId));

                string sql = @"
                    SELECT p.PostID, p.Title, p.Content, p.EmployeeID, p.CreatedDate, p.UpdatedDate,
                           e.EmployeeName,
                           (SELECT COUNT(*) FROM tbl_DevPostLikes l WHERE l.PostID = p.PostID) AS LikeCount,
                           CASE WHEN EXISTS(SELECT 1 FROM tbl_DevPostLikes l2 WHERE l2.PostID = p.PostID AND l2.EmployeeID = @Me) THEN 1 ELSE 0 END AS UserLiked
                    FROM tbl_DevPosts p
                    INNER JOIN tbl_Employees e ON p.EmployeeID = e.EmployeeID
                    " + where + @"
                    ORDER BY p.CreatedDate DESC
                    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY";

                DataTable dt = Db.GetQueryTable(sql, parms.ToArray());
                var posts = new List<object>();

                foreach (DataRow r in dt.Rows)
                {
                    posts.Add(new
                    {
                        postId = Convert.ToInt32(r["PostID"]),
                        title = r["Title"].ToString(),
                        content = r["Content"].ToString(),
                        employeeId = Convert.ToInt32(r["EmployeeID"]),
                        employeeName = r["EmployeeName"].ToString(),
                        createdDate = Convert.ToDateTime(r["CreatedDate"]).ToString("MMM dd, yyyy hh:mm tt"),
                        updatedDate = r["UpdatedDate"] != DBNull.Value
                            ? Convert.ToDateTime(r["UpdatedDate"]).ToString("MMM dd, yyyy hh:mm tt") : null,
                        likeCount = Convert.ToInt32(r["LikeCount"]),
                        userLiked = Convert.ToInt32(r["UserLiked"]) == 1,
                        isOwner = Convert.ToInt32(r["EmployeeID"]) == empId
                    });
                }

                return new
                {
                    success = true,
                    posts,
                    totalCount = total,
                    totalPages = (int)Math.Ceiling((double)total / pageSize),
                    currentPage = page
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object CreatePost(string title, string content)
        {
            try
            {
                int empId = GetCurrentEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                if (string.IsNullOrWhiteSpace(title) || string.IsNullOrWhiteSpace(content))
                    return new { success = false, message = "Title and content are required." };

                Db.ExecuteQueryNonQuery(
                    "INSERT INTO tbl_DevPosts (Title, Content, EmployeeID, CreatedDate, IsActive) VALUES (@Title, @Content, @EmpId, GETDATE(), 1)",
                    new DbParam[] {
                        new DbParam("@Title", DbType.String, title.Trim()),
                        new DbParam("@Content", DbType.String, content.Trim()),
                        new DbParam("@EmpId", DbType.Int32, empId)
                    });

                return new { success = true, message = "Post created!" };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object UpdatePost(int postId, string title, string content)
        {
            try
            {
                int empId = GetCurrentEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                DataTable dt = Db.GetQueryTable(
                    "SELECT EmployeeID FROM tbl_DevPosts WHERE PostID = @PostID AND IsActive = 1",
                    new DbParam[] { new DbParam("@PostID", DbType.Int32, postId) });

                if (dt.Rows.Count == 0)
                    return new { success = false, message = "Post not found." };
                if (Convert.ToInt32(dt.Rows[0]["EmployeeID"]) != empId)
                    return new { success = false, message = "You can only edit your own posts." };

                Db.ExecuteQueryNonQuery(
                    "UPDATE tbl_DevPosts SET Title = @Title, Content = @Content, UpdatedDate = GETDATE() WHERE PostID = @PostID",
                    new DbParam[] {
                        new DbParam("@Title", DbType.String, title.Trim()),
                        new DbParam("@Content", DbType.String, content.Trim()),
                        new DbParam("@PostID", DbType.Int32, postId)
                    });

                return new { success = true, message = "Post updated!" };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object DeletePost(int postId)
        {
            try
            {
                int empId = GetCurrentEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                DataTable dt = Db.GetQueryTable(
                    "SELECT EmployeeID FROM tbl_DevPosts WHERE PostID = @PostID AND IsActive = 1",
                    new DbParam[] { new DbParam("@PostID", DbType.Int32, postId) });

                if (dt.Rows.Count == 0)
                    return new { success = false, message = "Post not found." };
                if (Convert.ToInt32(dt.Rows[0]["EmployeeID"]) != empId)
                    return new { success = false, message = "You can only delete your own posts." };

                Db.ExecuteQueryNonQuery(
                    "UPDATE tbl_DevPosts SET IsActive = 0 WHERE PostID = @PostID",
                    new DbParam[] { new DbParam("@PostID", DbType.Int32, postId) });

                return new { success = true };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }

        [WebMethod(EnableSession = true)]
        public static object ToggleLike(int postId)
        {
            try
            {
                int empId = GetCurrentEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                // Get post author
                DataTable postDt = Db.GetQueryTable(
                    "SELECT EmployeeID FROM tbl_DevPosts WHERE PostID = @PostID AND IsActive = 1",
                    new DbParam[] { new DbParam("@PostID", DbType.Int32, postId) });

                if (postDt.Rows.Count == 0)
                    return new { success = false, message = "Post not found." };

                int authorId = Convert.ToInt32(postDt.Rows[0]["EmployeeID"]);

                // Check existing like
                DataTable likeDt = Db.GetQueryTable(
                    "SELECT LikeID FROM tbl_DevPostLikes WHERE PostID = @PostID AND EmployeeID = @EmpId",
                    new DbParam[] {
                        new DbParam("@PostID", DbType.Int32, postId),
                        new DbParam("@EmpId", DbType.Int32, empId)
                    });

                bool liked;

                if (likeDt.Rows.Count > 0)
                {
                    // Unlike
                    Db.ExecuteQueryNonQuery(
                        "DELETE FROM tbl_DevPostLikes WHERE PostID = @PostID AND EmployeeID = @EmpId",
                        new DbParam[] {
                            new DbParam("@PostID", DbType.Int32, postId),
                            new DbParam("@EmpId", DbType.Int32, empId)
                        });
                    // Decrement author points
                    Db.ExecuteQueryNonQuery(
                        "UPDATE tbl_Employees SET TotalPoints = CASE WHEN TotalPoints > 0 THEN TotalPoints - 1 ELSE 0 END WHERE EmployeeID = @AuthorId",
                        new DbParam[] { new DbParam("@AuthorId", DbType.Int32, authorId) });
                    liked = false;
                }
                else
                {
                    // Like
                    Db.ExecuteQueryNonQuery(
                        "INSERT INTO tbl_DevPostLikes (PostID, EmployeeID, CreatedDate) VALUES (@PostID, @EmpId, GETDATE())",
                        new DbParam[] {
                            new DbParam("@PostID", DbType.Int32, postId),
                            new DbParam("@EmpId", DbType.Int32, empId)
                        });
                    // Increment author points
                    Db.ExecuteQueryNonQuery(
                        "UPDATE tbl_Employees SET TotalPoints = ISNULL(TotalPoints, 0) + 1 WHERE EmployeeID = @AuthorId",
                        new DbParam[] { new DbParam("@AuthorId", DbType.Int32, authorId) });
                    liked = true;
                }

                // Get new count
                DataTable countDt = Db.GetQueryTable(
                    "SELECT COUNT(*) AS C FROM tbl_DevPostLikes WHERE PostID = @PostID",
                    new DbParam[] { new DbParam("@PostID", DbType.Int32, postId) });
                int likeCount = Convert.ToInt32(countDt.Rows[0]["C"]);

                return new { success = true, liked, likeCount };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Error: " + ex.Message };
            }
        }
    }
}
