using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

namespace WorkTree.Pages
{
    public partial class WorkManagement : System.Web.UI.Page
    {
        private static string _connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadTasks();
            }
        }
        private void LoadTasks()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(_connectionString))
                {
                    string query = "SELECT Id, ProjectName, PendingPoints AS TaskDescription,'' Comments,0 Status FROM WorkStatus";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        conn.Open();
                        SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                        DataTable dt = new DataTable();
                        adapter.Fill(dt);

                        // Create a new DataTable to hold individual tasks
                        DataTable tasksDataTable = new DataTable();
                        tasksDataTable.Columns.Add("Id", typeof(int));
                        tasksDataTable.Columns.Add("ProjectName", typeof(string));
                        tasksDataTable.Columns.Add("TaskDescription", typeof(string));
                        tasksDataTable.Columns.Add("Comments", typeof(string));
                        tasksDataTable.Columns.Add("Status", typeof(bool));

                        // Iterate through each row in the fetched DataTable
                        foreach (DataRow row in dt.Rows)
                        {
                            // Split the PendingPoints into individual tasks
                            string pendingPoints = row["TaskDescription"].ToString();
                            string[] tasks = pendingPoints.Split(new[] { "\r\n", "\n", "\r" }, StringSplitOptions.RemoveEmptyEntries);

                            foreach (var task in tasks)
                            {
                                // Add each task as a new row in the new DataTable
                                tasksDataTable.Rows.Add(
                                    row["Id"],
                                    row["ProjectName"],
                                    task.Trim(),
                                    row["Comments"],
                                    row["Status"]
                                );
                            }
                        }

                        // Bind the new DataTable with individual tasks to the GridView
                        TasksGridView.DataSource = tasksDataTable;
                        TasksGridView.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                
            }
        }


        protected void TasksGridView_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Save")
            {
                int rowIndex = Convert.ToInt32(e.CommandArgument);
                GridViewRow row = TasksGridView.Rows[rowIndex];

                int taskId = Convert.ToInt32(TasksGridView.DataKeys[rowIndex].Value);
                string comments = ((TextBox)row.FindControl("CommentsTextBox")).Text;
                bool status = ((CheckBox)row.FindControl("StatusCheckBox")).Checked;

                SaveTask(taskId, comments, status);
                LoadTasks();
            }
        }

        private void SaveTask(int taskId, string comments, bool status)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                string query = "UPDATE WorkStatus SET Comments = @Comments, Status = @Status WHERE Id = @Id";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@Id", taskId);
                    cmd.Parameters.AddWithValue("@Comments", comments);
                    cmd.Parameters.AddWithValue("@Status", status);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
        }
    }
}