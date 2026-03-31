using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WorkTree.Pages
{
    public partial class WebForm6 : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                //BindMessages();
            }
        }

        //private void BindMessages()
        //{
        //    // Bind messages from the static list
        //    repeaterMessages.DataSource = Webhook.Messages;
        //    repeaterMessages.DataBind();
        //}
    }
}