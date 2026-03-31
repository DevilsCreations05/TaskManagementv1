using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WorkTree.Pages
{
    public partial class WebForm2 : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        protected void Unnamed_Click(object sender, EventArgs e)
        {
            string msg = txtPass.Text;
            Response.Redirect("~/Pages/webform3.aspx?id="+CryptoHelper.EncryptForUrl(msg));
        }
    }
}