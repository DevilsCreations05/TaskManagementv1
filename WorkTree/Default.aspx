<%@ Page Language="C#" AutoEventWireup="true" %>
<script runat="server">
    protected void Page_Load(object sender, EventArgs e)
    {
        if (Request.IsAuthenticated)
        {
            var ticket = ((System.Web.Security.FormsIdentity)Context.User.Identity).Ticket;
            string[] parts = ticket.UserData.Split('|');
            string role = parts.Length > 2 ? parts[2].ToLowerInvariant() : "";

            if (role.Contains("admin"))
                Response.Redirect("~/Pages/AdminDashBoard.aspx", false);
            else if (role.Contains("manager"))
                Response.Redirect("~/Pages/ViewAssignedTasks.aspx", false);
            else
                Response.Redirect("~/Pages/TaskStatus.aspx", false);
        }
        else
        {
            Response.Redirect("~/Pages/Login.aspx", false);
        }
        Context.ApplicationInstance.CompleteRequest();
    }
</script>
