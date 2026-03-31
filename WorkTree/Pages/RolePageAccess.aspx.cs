using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class RolePageAccess : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadRoles();
            }
            else
            {
                // Recreate the module permissions on postback
                if (ddlRoles.SelectedValue != "")
                {
                    LoadModulePermissions();
                }
            }
        }

        protected override void ValidatePageAccess()
        {
            // Skip base validation for admin users
            if (IsUserInRole("Admin"))
            {
                // Ensure the page is registered in the database
                string pageName = "RolePageAccess";
                string pageCode = "SYS_ROLE_PAGE_ACCESS"; // Using SYS_ prefix as it's a system page

                // Check if page exists in database
                string query = @"SELECT PageID FROM tbl_Pages WHERE PageCode = @PageCode";
                var parameters = new DbParam[]
                {
                    new DbParam("@PageCode", DbType.String, pageCode)
                };

                DataTable dt = Db.GetQueryTable(query, parameters);
                if (dt.Rows.Count == 0)
                {
                    // Page doesn't exist, insert it
                    string insertQuery = @"INSERT INTO tbl_Pages (PageCode, PageName, IsActive) 
                                        VALUES (@PageCode, @PageName, 1)";
                    var insertParams = new DbParam[]
                    {
                        new DbParam("@PageCode", DbType.String, pageCode),
                        new DbParam("@PageName", DbType.String, pageName)
                    };

                    Db.ExecuteQueryNonQuery(insertQuery, insertParams);

                    // Get the new PageID
                    dt = Db.GetQueryTable(query, parameters);
                    if (dt.Rows.Count > 0)
                    {
                        int pageId = Convert.ToInt32(dt.Rows[0]["PageID"]);
                        // Assign this page to Admin role by default
                        PageAccessManager.AssignPageToRole(pageId, 1); // Assuming 1 is Admin role ID
                    }
                }

                return;
            }

            // For non-admin users, perform normal validation
            base.ValidatePageAccess();
        }

        private void LoadRoles()
        {
            string query = "SELECT RoleID, RoleName FROM tbl_Roles WHERE IsActive = 1 ORDER BY RoleName";
            DataTable dt = Db.GetQueryTable(query);
            
            ddlRoles.DataSource = dt;
            ddlRoles.DataTextField = "RoleName";
            ddlRoles.DataValueField = "RoleID";
            ddlRoles.DataBind();

            // Add "Select Role" option
            ddlRoles.Items.Insert(0, new ListItem("Select Role", ""));
        }

        protected void ddlRoles_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ddlRoles.SelectedValue != "")
            {
                LoadModulePermissions();
            }
            else
            {
                moduleContainer.Controls.Clear();
            }
        }

        private void LoadModulePermissions()
        {
            // Clear the container first to avoid duplicates
            moduleContainer.Controls.Clear();

            // Get all pages from PageAccessManager
            var allPages = PageAccessManager.GetAllPages();
            
            // Get current role's permissions
            int roleId = Convert.ToInt32(ddlRoles.SelectedValue);
            string query = @"SELECT p.PageID
                           FROM tbl_Pages p
                           INNER JOIN tbl_PageRolePermissions prp ON p.PageID = prp.PageID
                           WHERE prp.RoleID = @RoleID
                           AND p.IsActive = 1
                           AND prp.IsActive = 1";

            var parameters = new DbParam[]
            {
                new DbParam("@RoleID", DbType.Int32, roleId)
            };

            DataTable dtPermissions = Db.GetQueryTable(query, parameters);
            var rolePermissions = dtPermissions.AsEnumerable()
                                             .Select(row => Convert.ToInt32(row["PageID"]))
                                             .ToList();

            // Group pages by module (first part of PageCode before underscore)
            var moduleGroups = allPages.GroupBy(p => p.PageCode.Split('_')[0])
                                     .OrderBy(g => g.Key);

            foreach (var moduleGroup in moduleGroups)
            {
                // Create module card
                Panel moduleCard = new Panel { CssClass = "col-md-4 mb-4" };
                Panel cardBody = new Panel { CssClass = "module-card" };

                // Module header
                Panel moduleHeader = new Panel { CssClass = "module-header" };
                moduleHeader.Controls.Add(new LiteralControl($"<i class='fas fa-folder module-icon'></i> {moduleGroup.Key}"));

                // Module body with checkboxes
                Panel moduleBody = new Panel { CssClass = "module-body" };
                foreach (var page in moduleGroup)
                {
                    // Create a container for each checkbox
                    Panel checkboxContainer = new Panel { CssClass = "page-item" };
                    
                    CheckBox chkPage = new CheckBox
                    {
                        ID = $"chkPage_{page.PageID}",
                        Text = page.PageName,
                        CssClass = "form-check",
                        Checked = rolePermissions.Contains(page.PageID),
                        AutoPostBack = false
                    };

                    // Add the checkbox to the container
                    checkboxContainer.Controls.Add(chkPage);
                    moduleBody.Controls.Add(checkboxContainer);
                }

                cardBody.Controls.Add(moduleHeader);
                cardBody.Controls.Add(moduleBody);
                moduleCard.Controls.Add(cardBody);
                moduleContainer.Controls.Add(moduleCard);
            }

            // Store the pages data in ViewState using DTO
            ViewState["PagesData"] = PageAccessManager.PageInfoDTO.FromPageInfoList(allPages);
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (ddlRoles.SelectedValue == "")
            {
                ShowMessage("Please select a role first.", "danger");
                return;
            }

            int roleId = Convert.ToInt32(ddlRoles.SelectedValue);

            try
            {
                // Get all pages from ViewState using DTO
                var pageDTOs = (List<PageAccessManager.PageInfoDTO>)ViewState["PagesData"];
                if (pageDTOs != null)
                {
                    foreach (var pageDTO in pageDTOs)
                    {
                        var page = pageDTO.ToPageInfo();
                        CheckBox chkPage = (CheckBox)moduleContainer.FindControl($"chkPage_{page.PageID}");
                        
                        if (chkPage != null)
                        {
                            if (chkPage.Checked)
                            {
                                PageAccessManager.AssignPageToRole(page.PageID, roleId);
                            }
                            else
                            {
                                PageAccessManager.RemovePageFromRole(page.PageID, roleId);
                            }
                        }
                    }
                }

                ShowMessage("Permissions saved successfully!", "success");
            }
            catch (Exception ex)
            {
                ShowMessage("Error saving permissions: " + ex.Message, "danger");
            }
        }

        private void ShowMessage(string message, string type)
        {
            // Register the JavaScript function to show the toast
            string script = $"showToast('{message.Replace("'", "\\'")}', '{type}');";
            ScriptManager.RegisterStartupScript(this, GetType(), "ShowToast", script, true);
        }
    }
} 