using System;
using System.Web.UI;

namespace WorkTree.Pages
{
    public partial class AccessDenied : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Store the previous page URL in session if not already stored
                if (Session["PreviousPage"] == null && Request.UrlReferrer != null)
                {
                    Session["PreviousPage"] = Request.UrlReferrer.ToString();
                }
            }
        }

        protected void btnGoBack_Click(object sender, EventArgs e)
        {
            if (Session["PreviousPage"] != null)
            {
                Response.Redirect(Session["PreviousPage"].ToString());
            }
            else
            {
                Response.Redirect("~/Pages/TaskStatus.aspx");
            }
        }

        protected void btnGoHome_Click(object sender, EventArgs e)
        {
            Response.Redirect("~/Pages/TaskStatus.aspx");
        }
    }
} 