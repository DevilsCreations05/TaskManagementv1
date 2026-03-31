using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using WorkTree.Helpers;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class TPorfolio : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
            }
        }
        [WebMethod(EnableSession = true)]
        public static object GetPortfolioData()
        {
            try
            {
                string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
                string[] userParts = userData.Split('|');
                string employeeId = userParts[0];
                bool isAdmin = userParts.Length > 1 && userParts[1].Equals("admin", StringComparison.OrdinalIgnoreCase);

                DbParam[] parameters = new DbParam[]
                {
            new DbParam("@EmployeeID", DbType.String, isAdmin ? (object)DBNull.Value : employeeId)
                };

                DataSet ds = Db.GetDataSet("usp_GetEmployeePortfolio", parameters);

                var profileData = ToDictionaryList(ds.Tables[0]);
                var recentTasks = ToDictionaryList(ds.Tables[1]);

                return new { success = true, profile = profileData, tasks = recentTasks };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        private static List<Dictionary<string, object>> ToDictionaryList(DataTable dt)
        {
            var list = new List<Dictionary<string, object>>();

            foreach (DataRow row in dt.Rows)
            {
                var dict = new Dictionary<string, object>();
                foreach (DataColumn col in dt.Columns)
                {
                    dict[col.ColumnName] = row[col] == DBNull.Value ? null : row[col];
                }
                list.Add(dict);
            }

            return list;
        }

    }
}