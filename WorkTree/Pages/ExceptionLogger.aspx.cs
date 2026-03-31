using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.Services;
using System.Web.UI;

namespace WorkTree.Pages
{
    public partial class ExceptionLogger : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Simulated exception (Replace with actual logic)
            string errorMessage = Session["LastException"] != null ? Session["LastException"].ToString() : "No error details available.";

            // Display the exception message
            litExceptionMessage.Text = errorMessage.Replace("\n", "<br/>");
        }

        protected void btnReport_Click(object sender, EventArgs e)
        {
            // Logic to send error details to IT (e.g., email, database, etc.)
            string errorMessage = Session["LastException"] != null ? Session["LastException"].ToString() : "No error details available.";

            // Example: Sending email to IT (Implement email logic)
            // EmailHelper.SendErrorReport(errorMessage);

            // Confirmation message
            litExceptionMessage.Text = "<b style='color:green;'>Error reported to IT successfully!</b>";
        }
    }
}