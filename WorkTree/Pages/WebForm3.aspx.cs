using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Data.SQLite;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WorkTree.Pages
{
    public partial class WebForm3 : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlTables.Items.Clear();
                ddlTables.Items.Add(new ListItem("-- Select a table --", ""));
                lblStatus.Text = "";
                lblTableInfo.Text = "";
            }
        }

        protected void btnConnect_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(txtConnectionString.Text))
                {
                    ShowStatus("Please enter a connection string.", "error");
                    return;
                }

                LoadTables();
                ShowStatus("Connected successfully! Tables loaded.", "success");
            }
            catch (Exception ex)
            {
                ShowStatus($"Connection failed: {ex.Message}", "error");
            }
        }

        private void LoadTables()
        {
            ddlTables.Items.Clear();
            ddlTables.Items.Add(new ListItem("-- Select a table --", ""));

            using (SqlConnection conn = new SqlConnection(txtConnectionString.Text))
            {
                conn.Open();
                DataTable tables = conn.GetSchema("Tables");
                
                foreach (DataRow row in tables.Rows)
                {
                    string tableName = row["TABLE_NAME"].ToString();
                    string tableSchema = row["TABLE_SCHEMA"].ToString();
                    
                    if (tableSchema == "dbo" || string.IsNullOrEmpty(tableSchema))
                    {
                        ddlTables.Items.Add(new ListItem(tableName, tableName));
                    }
                    else
                    {
                        ddlTables.Items.Add(new ListItem($"{tableSchema}.{tableName}", $"{tableSchema}.{tableName}"));
                    }
                }
            }
        }

        protected void ddlTables_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlTables.SelectedValue))
            {
                ShowTableInfo();
            }
            else
            {
                lblTableInfo.Text = "";
            }
        }

        private void ShowTableInfo()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(txtConnectionString.Text))
                {
                    conn.Open();
                    string query = $"SELECT COUNT(*) FROM {ddlTables.SelectedValue}";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        int rowCount = (int)cmd.ExecuteScalar();
                        lblTableInfo.Text = $"<div class='info'>Selected table: {ddlTables.SelectedValue} ({rowCount} rows)</div>";
                    }
                }
            }
            catch (Exception ex)
            {
                lblTableInfo.Text = $"<div class='error'>Error getting table info: {ex.Message}</div>";
            }
        }

        protected void btnTransfer_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(txtConnectionString.Text))
                {
                    ShowStatus("Please enter a connection string.", "error");
                    return;
                }

                if (string.IsNullOrWhiteSpace(ddlTables.SelectedValue))
                {
                    ShowStatus("Please select a table.", "error");
                    return;
                }

                if (string.IsNullOrWhiteSpace(txtSQLitePath.Text))
                {
                    ShowStatus("Please enter SQLite database path.", "error");
                    return;
                }

                TransferData();
                ShowStatus("Data transferred successfully!", "success");
            }
            catch (Exception ex)
            {
                ShowStatus($"Transfer failed: {ex.Message}", "error");
            }
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            try
            {
                if (fileUpload.HasFile)
                {
                    string fileName = fileUpload.FileName;
                    string serverPath = Server.MapPath("~/uploads/");
                    
                    if (!Directory.Exists(serverPath))
                    {
                        Directory.CreateDirectory(serverPath);
                    }
                    
                    string filePath = Path.Combine(serverPath, fileName);
                    fileUpload.SaveAs(filePath);
                    txtSQLitePath.Text = filePath;
                    
                    ShowStatus($"SQLite database uploaded successfully: {fileName}", "success");
                }
                else
                {
                    ShowStatus("Please select a SQLite database file to upload.", "error");
                }
            }
            catch (Exception ex)
            {
                ShowStatus($"Upload failed: {ex.Message}", "error");
            }
        }

        private void TransferData()
        {
            string tableName = ddlTables.SelectedValue;
            string sqlitePath = txtSQLitePath.Text;
            
            // Check if SQLite database exists
            if (!File.Exists(sqlitePath))
            {
                ShowStatus("SQLite database file not found. Please provide a valid path or upload a database.", "error");
                return;
            }
            
            // Validate file extension
            string extension = Path.GetExtension(sqlitePath).ToLower();
            if (extension != ".db" && extension != ".sqlite" && extension != ".sqlite3")
            {
                ShowStatus("Invalid file type. Please provide a .db, .sqlite, or .sqlite3 file.", "error");
                return;
            }
            
            string sqliteConnectionString = $"Data Source={sqlitePath};Version=3;";

            // Get table schema from SQL Server
            DataTable schemaTable = GetTableSchema(tableName);
            
            // Create table in SQLite (or recreate if exists)
            CreateSQLiteTable(sqliteConnectionString, tableName, schemaTable);
            
            // Transfer data
            TransferTableData(sqliteConnectionString, tableName);
        }

        private DataTable GetTableSchema(string tableName)
        {
            using (SqlConnection conn = new SqlConnection(txtConnectionString.Text))
            {
                conn.Open();
                string query = $"SELECT TOP 0 * FROM {tableName}";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        return reader.GetSchemaTable();
                    }
                }
            }
        }

        private void CreateSQLiteTable(string sqliteConnectionString, string tableName, DataTable schemaTable)
        {
            using (SQLiteConnection conn = new SQLiteConnection(sqliteConnectionString))
            {
                conn.Open();
                
                // Drop table if exists
                string dropQuery = $"DROP TABLE IF EXISTS {tableName}";
                using (SQLiteCommand cmd = new SQLiteCommand(dropQuery, conn))
                {
                    cmd.ExecuteNonQuery();
                }

                // Create table
                string createQuery = $"CREATE TABLE {tableName} (";
                List<string> columns = new List<string>();

                foreach (DataRow row in schemaTable.Rows)
                {
                    string columnName = row["ColumnName"].ToString();
                    string dataType = GetSQLiteDataType(row["DataType"].ToString());
                    bool allowNull = (bool)row["AllowDBNull"];
                    
                    string columnDef = $"{columnName} {dataType}";
                    if (!allowNull)
                    {
                        columnDef += " NOT NULL";
                    }
                    
                    columns.Add(columnDef);
                }

                createQuery += string.Join(", ", columns) + ")";
                
                using (SQLiteCommand cmd = new SQLiteCommand(createQuery, conn))
                {
                    cmd.ExecuteNonQuery();
                }
            }
        }

        private string GetSQLiteDataType(string sqlServerType)
        {
            switch (sqlServerType.ToLower())
            {
                case "system.int32":
                case "system.int16":
                case "system.int64":
                case "system.byte":
                    return "INTEGER";
                case "system.decimal":
                case "system.double":
                case "system.single":
                    return "REAL";
                case "system.boolean":
                    return "INTEGER";
                case "system.datetime":
                    return "TEXT";
                case "system.string":
                default:
                    return "TEXT";
            }
        }

        private void TransferTableData(string sqliteConnectionString, string tableName)
        {
            using (SqlConnection sqlConn = new SqlConnection(txtConnectionString.Text))
            {
                sqlConn.Open();
                string selectQuery = $"SELECT * FROM {tableName}";
                
                using (SqlCommand cmd = new SqlCommand(selectQuery, sqlConn))
                {
                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        DataTable dataTable = new DataTable();
                        adapter.Fill(dataTable);
                        
                        using (SQLiteConnection sqliteConn = new SQLiteConnection(sqliteConnectionString))
                        {
                            sqliteConn.Open();
                            using (SQLiteTransaction transaction = sqliteConn.BeginTransaction())
                            {
                                foreach (DataRow row in dataTable.Rows)
                                {
                                    List<string> columnNames = new List<string>();
                                    List<string> paramNames = new List<string>();
                                    
                                    foreach (DataColumn col in dataTable.Columns)
                                    {
                                        columnNames.Add(col.ColumnName);
                                        paramNames.Add($"@{col.ColumnName}");
                                    }
                                    
                                    string insertQuery = $"INSERT INTO {tableName} ({string.Join(", ", columnNames)}) VALUES ({string.Join(", ", paramNames)})";
                                    
                                    using (SQLiteCommand insertCmd = new SQLiteCommand(insertQuery, sqliteConn, transaction))
                                    {
                                        foreach (DataColumn col in dataTable.Columns)
                                        {
                                            object value = row[col.ColumnName];
                                            if (value == DBNull.Value)
                                                value = null;
                                            insertCmd.Parameters.AddWithValue($"@{col.ColumnName}", value);
                                        }
                                        insertCmd.ExecuteNonQuery();
                                    }
                                }
                                transaction.Commit();
                            }
                        }
                    }
                }
            }
        }

        private void ShowStatus(string message, string type)
        {
            lblStatus.Text = $"<div class='{type}'>{message}</div>";
        }
    }
}