using System;
using System.Data;
using System.Data.OleDb;
using System.Data.SqlClient;
using System.IO;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

namespace WorkTree.Pages
{
    public partial class Import : System.Web.UI.Page
    {
    private string DefaultConnectionString = "Server=20.70.5.192;Database=CocColaFBNZ;user id=cocacola;password=cocacola;Connect Timeout=300;";
    private DataTable excelData;
    private string currentFileName;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            LoadImportHistory();
        }
    }


    protected void btnPreview_Click(object sender, EventArgs e)
    {
        if (FileUpload1.HasFile)
        {
            try
            {
                DataTable dt = ReadExcelFile();
                if (dt != null)
                {
                    GridView1.DataSource = dt;
                    GridView1.DataBind();
                    previewSection.Visible = true;
                    
                    string script = "hideLoading(); showToast('success', 'Data preview loaded successfully!');"; 
                    ScriptManager.RegisterStartupScript(this, GetType(), "showPreview", script, true);
                }
            }
            catch (Exception ex)
            {
                string script = $"hideLoading(); showToast('error', 'Error loading preview: {ex.Message}');"; 
                ScriptManager.RegisterStartupScript(this, GetType(), "showError", script, true);
            }
        }
        else
        {
            string script = "hideLoading(); showToast('error', 'Please select a file to upload.');"; 
            ScriptManager.RegisterStartupScript(this, GetType(), "showError", script, true);
        }
    }

    protected void btnImport_Click(object sender, EventArgs e)
    {
        if (FileUpload1.HasFile)
        {
            try
            {
                DataTable dt = ReadExcelFile();
                if (dt != null)
                {
                    string connectionString = GetConnectionString();
                    string tableName = GetTableName();
                    
                    // Check if table exists
                    if (TableExists(connectionString, tableName))
                    {
                        string script = $"hideLoading(); showToast('warning', 'Table {tableName} already exists!');"; 
                        ScriptManager.RegisterStartupScript(this, GetType(), "showWarning", script, true);
                        return;
                    }
                    
                    // Initialize progress tracking
                    string initProgressScript = $"setTotalRecords({dt.Rows.Count});";
                    ScriptManager.RegisterStartupScript(this, GetType(), "initProgress", initProgressScript, true);
                    
                    // Create table and import data with progress
                    CreateTableAndImportDataWithProgress(connectionString, tableName, dt);
                    
                    // Log import history
                    LogImportHistory(tableName, currentFileName, dt.Rows.Count, "Success");
                    
                    // Show table structure
                    ShowTableStructure(connectionString, tableName, dt.Rows.Count);
                    
                    // Refresh history
                    LoadImportHistory();
                    
                    string script2 = $"hideLoading(); showToast('success', 'Data imported successfully to table {tableName}! Total records: {dt.Rows.Count}');"; 
                    ScriptManager.RegisterStartupScript(this, GetType(), "showSuccess", script2, true);
                }
            }
            catch (Exception ex)
            {
                // Log failed import
                try
                {
                    LogImportHistory(GetTableName(), currentFileName, 0, "Failed: " + ex.Message);
                    LoadImportHistory();
                }
                catch { }
                
                string script = $"hideLoading(); showToast('error', 'Import failed: {ex.Message}');"; 
                ScriptManager.RegisterStartupScript(this, GetType(), "showError", script, true);
            }
        }
        else
        {
            string script = "hideLoading(); showToast('error', 'Please select a file to upload.');"; 
            ScriptManager.RegisterStartupScript(this, GetType(), "showError", script, true);
        }
    }

    private DataTable ReadExcelFile()
    {
        string filePath = Path.Combine(Server.MapPath("~/Uploads"), FileUpload1.FileName);
        currentFileName = FileUpload1.FileName;
        
        try
        {
            FileUpload1.SaveAs(filePath);
            
            string fileExtension = Path.GetExtension(filePath);
            string connectionString = string.Empty;

            if (fileExtension == ".xls")
            {
                connectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" + filePath +
                                   ";Extended Properties='Excel 8.0;HDR=Yes;IMEX=1;'";
            }
            else if (fileExtension == ".xlsx")
            {
                connectionString = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + filePath +
                                   ";Extended Properties='Excel 12.0 Xml;HDR=Yes;IMEX=1;'";
            }
            else
            {
                throw new Exception("Only Excel files (.xls, .xlsx) are supported.");
            }

            using (OleDbConnection conn = new OleDbConnection(connectionString))
            {
                conn.Open();
                DataTable schemaTable = conn.GetOleDbSchemaTable(OleDbSchemaGuid.Tables, null);
                string sheetName = schemaTable.Rows[0]["TABLE_NAME"].ToString();

                OleDbCommand cmd = new OleDbCommand("SELECT * FROM [" + sheetName + "]", conn);
                OleDbDataAdapter adapter = new OleDbDataAdapter(cmd);

                DataTable dt = new DataTable();
                adapter.Fill(dt);
                
                return dt;
            }
        }
        finally
        {
            if (File.Exists(filePath))
            {
                File.Delete(filePath);
            }
        }
    }

    private string GetConnectionString()
    {
        if (ddlConnectionType.SelectedValue == "custom" && !string.IsNullOrEmpty(txtCustomConnection.Text))
        {
            return txtCustomConnection.Text;
        }
        return DefaultConnectionString;
    }

    private string GetTableName()
    {
        if (!string.IsNullOrEmpty(txtTableName.Text))
        {
            return txtTableName.Text.Trim();
        }
        return Path.GetFileNameWithoutExtension(currentFileName);
    }

    private string ConvertToSnakeCase(string input)
    {
        if (string.IsNullOrEmpty(input))
            return string.Empty;

        // Remove special characters and replace spaces with underscores
        string result = Regex.Replace(input, @"[^a-zA-Z0-9\s]", "");
        result = Regex.Replace(result, @"\s+", "_");
        
        // Convert camelCase to snake_case
        result = Regex.Replace(result, @"([a-z])([A-Z])", "$1_$2");
        
        return result.ToLower();
    }

    private string ConvertColumnToSnakeCase(string columnName)
    {
        if (string.IsNullOrEmpty(columnName))
            return "col_" + Guid.NewGuid().ToString("N").Substring(0, 8);

        // Remove special characters except spaces and underscores
        string result = Regex.Replace(columnName, @"[^a-zA-Z0-9\s_]", "");
        
        // Replace multiple spaces with single space
        result = Regex.Replace(result, @"\s+", " ");
        
        // Replace spaces with underscores
        result = result.Replace(" ", "_");
        
        // Convert camelCase to snake_case
        result = Regex.Replace(result, @"([a-z])([A-Z])", "$1_$2");
        
        return result.ToLower();
    }

    private object ConvertExcelValue(object value, string columnName)
    {
        if (value == null || value == DBNull.Value)
            return DBNull.Value;

        string stringValue = value.ToString().Trim();
        
        // Handle empty strings
        if (string.IsNullOrEmpty(stringValue))
            return DBNull.Value;

        // Check if it's a scientific notation number (like 5.05336e+008)
        if (IsScientificNotation(stringValue))
        {
            try
            {
                // Convert scientific notation to decimal
                double doubleValue = Convert.ToDouble(stringValue);
                
                // Check if column name suggests it should be an ID (integer)
                if (IsIdColumn(columnName))
                {
                    // Convert to long integer, then to string to preserve full number
                    long longValue = Convert.ToInt64(doubleValue);
                    return longValue.ToString();
                }
                else
                {
                    // For other numeric columns, return as decimal string
                    return doubleValue.ToString("F0"); // No decimal places for whole numbers
                }
            }
            catch
            {
                // If conversion fails, return as string
                return stringValue;
            }
        }

        // Check if it's a regular number that might be too large for display
        if (IsNumeric(stringValue) && stringValue.Length > 10)
        {
            try
            {
                // Try to parse as double first
                double doubleValue = Convert.ToDouble(stringValue);
                
                if (IsIdColumn(columnName))
                {
                    // Convert to long integer, then to string
                    long longValue = Convert.ToInt64(doubleValue);
                    return longValue.ToString();
                }
                else
                {
                    // Return as formatted number string
                    return doubleValue.ToString("F0");
                }
            }
            catch
            {
                // If conversion fails, return as string
                return stringValue;
            }
        }

        // For date columns, try to format properly
        if (IsDateColumn(columnName))
        {
            if (DateTime.TryParse(stringValue, out DateTime dateValue))
            {
                return dateValue.ToString("yyyy-MM-dd HH:mm:ss");
            }
            
            // Handle Excel date serial numbers
            if (double.TryParse(stringValue, out double serialDate))
            {
                try
                {
                    DateTime excelDate = DateTime.FromOADate(serialDate);
                    return excelDate.ToString("yyyy-MM-dd HH:mm:ss");
                }
                catch
                {
                    return stringValue;
                }
            }
        }

        // Clean up text values
        return CleanTextValue(stringValue);
    }

    private bool IsScientificNotation(string value)
    {
        // Check for scientific notation patterns like 1.23e+10, 5.05336e+008, etc.
        return Regex.IsMatch(value, @"^-?\d+\.?\d*[eE][+-]?\d+$", RegexOptions.IgnoreCase);
    }

    private bool IsNumeric(string value)
    {
        return double.TryParse(value, out _);
    }

    private bool IsIdColumn(string columnName)
    {
        string lowerColumn = columnName.ToLower();
        return lowerColumn.Contains("id") || 
               lowerColumn.Contains("code") || 
               lowerColumn.Contains("number") ||
               lowerColumn.Contains("ref") ||
               lowerColumn.Contains("key");
    }

    private bool IsDateColumn(string columnName)
    {
        string lowerColumn = columnName.ToLower();
        return lowerColumn.Contains("date") || 
               lowerColumn.Contains("time") || 
               lowerColumn.Contains("created") ||
               lowerColumn.Contains("modified") ||
               lowerColumn.Contains("updated");
    }

    private string CleanTextValue(string value)
    {
        if (string.IsNullOrEmpty(value))
            return null;

        // Remove extra whitespace
        value = Regex.Replace(value, @"\s+", " ").Trim();
        
        // Handle special characters that might cause issues
        value = value.Replace("'", "''"); // Escape single quotes for SQL
        
        return value;
    }

    private bool TableExists(string connectionString, string tableName)
    {
        using (SqlConnection conn = new SqlConnection(connectionString))
        {
            conn.Open();
            SqlCommand cmd = new SqlCommand("SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = @tableName", conn);
            cmd.Parameters.AddWithValue("@tableName", tableName);
            int count = (int)cmd.ExecuteScalar();
            return count > 0;
        }
    }

    private void CreateTableAndImportDataWithProgress(string connectionString, string tableName, DataTable dt)
    {
        using (SqlConnection conn = new SqlConnection(connectionString))
        {
            conn.Open();
            conn.InfoMessage += (sender, e) => { }; // Handle info messages
            
            // Increase command timeout
            SqlCommand cmd = conn.CreateCommand();
            cmd.CommandTimeout = 300; // 5 minutes
            
            // Create table SQL
            string createTableSql = GenerateCreateTableSql(tableName, dt);
            cmd.CommandText = createTableSql;
            cmd.ExecuteNonQuery();
            
            // Update progress - Table created
            string progressScript = $"updateProgress(0, {dt.Rows.Count}, 'Table created successfully', 'Preparing data for bulk import...');";
            ScriptManager.RegisterStartupScript(this, GetType(), "progress0", progressScript, true);
            Response.Flush();
            
            // Use bulk insert for much faster performance
            BulkInsertDataWithProgress(conn, tableName, dt);
        }
    }

    private string GenerateCreateTableSql(string tableName, DataTable dt)
    {
        List<string> columns = new List<string>();
        
        // Add standard columns at the beginning
        columns.Add("id INT IDENTITY(1,1) PRIMARY KEY");
        columns.Add("uid VARCHAR(250)");
        
        // Add Excel columns
        foreach (DataColumn column in dt.Columns)
        {
            string columnName = ConvertColumnToSnakeCase(column.ColumnName);
            columns.Add($"{columnName} NVARCHAR(MAX)");
        }
        
        // Add standard columns at the end
        columns.Add("created_time DATETIME DEFAULT GETDATE()");
        columns.Add("status VARCHAR(50) DEFAULT 'Active'");
        columns.Add("modified_time DATETIME");
        columns.Add("server_add_time DATETIME DEFAULT GETDATE()");
        columns.Add("server_modified_time DATETIME");
        
        return $"CREATE TABLE [{tableName}] ({string.Join(", ", columns)})";
    }

    private void BulkInsertDataWithProgress(SqlConnection conn, string tableName, DataTable dt)
    {
        int totalRows = dt.Rows.Count;
        int batchSize = 5000; // Larger batch size for bulk insert
        int processedRows = 0;
        
        // Prepare data table with proper column mapping
        DataTable bulkTable = PrepareDataTableForBulkInsert(dt);
        
        // Process in batches for progress updates
        for (int i = 0; i < totalRows; i += batchSize)
        {
            int currentBatchSize = Math.Min(batchSize, totalRows - i);
            
            // Create batch data table
            DataTable batchTable = bulkTable.Clone();
            
            for (int j = 0; j < currentBatchSize; j++)
            {
                if (i + j < bulkTable.Rows.Count)
                {
                    batchTable.ImportRow(bulkTable.Rows[i + j]);
                }
            }
            
            // Bulk insert this batch
            using (SqlBulkCopy bulkCopy = new SqlBulkCopy(conn))
            {
                bulkCopy.DestinationTableName = tableName;
                bulkCopy.BulkCopyTimeout = 300;
                bulkCopy.BatchSize = currentBatchSize;
                
                // Map columns
                bulkCopy.ColumnMappings.Add("uid", "uid");
                foreach (DataColumn column in dt.Columns)
                {
                    string columnName = ConvertColumnToSnakeCase(column.ColumnName);
                    bulkCopy.ColumnMappings.Add(columnName, columnName);
                }
                
                // Perform bulk insert
                bulkCopy.WriteToServer(batchTable);
            }
            
            processedRows += currentBatchSize;
            
            // Update progress
            int batchNumber = (i / batchSize) + 1;
            int totalBatches = (int)Math.Ceiling((double)totalRows / batchSize);
            double percentage = (double)processedRows / totalRows * 100;
            
            string progressScript = $"updateProgress({processedRows}, {totalRows}, 'Bulk importing data...', 'Batch {batchNumber} of {totalBatches} completed ({percentage:F1}%)');";
            ScriptManager.RegisterStartupScript(this, GetType(), $"bulkProgress{i}", progressScript, true);
            Response.Flush();
            
            // Small delay to allow UI update
            Thread.Sleep(100);
        }
    }
    
    private DataTable PrepareDataTableForBulkInsert(DataTable originalDt)
    {
        DataTable bulkTable = new DataTable();
        
        // Add uid column
        bulkTable.Columns.Add("uid", typeof(string));
        
        // Add Excel columns with snake_case names
        foreach (DataColumn column in originalDt.Columns)
        {
            string columnName = ConvertColumnToSnakeCase(column.ColumnName);
            bulkTable.Columns.Add(columnName, typeof(string)); // Store all as strings to avoid type issues
        }
        
        // Copy and convert data
        foreach (DataRow row in originalDt.Rows)
        {
            DataRow newRow = bulkTable.NewRow();
            
            // Add uid
            newRow["uid"] = Guid.NewGuid().ToString();
            
            // Add Excel data
            foreach (DataColumn column in originalDt.Columns)
            {
                string columnName = ConvertColumnToSnakeCase(column.ColumnName);
                object value = ConvertExcelValue(row[column], column.ColumnName);
                newRow[columnName] = value ?? DBNull.Value;
            }
            
            bulkTable.Rows.Add(newRow);
        }
        
        return bulkTable;
    }

    private void LogImportHistory(string tableName, string fileName, int recordsCount, string status)
    {
        try
        {
            CreateImportHistoryTableIfNotExists();
            
            string connectionString = GetConnectionString();
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                string insertSql = @"INSERT INTO ImportHistory (ImportDate, TableName, FileName, RecordsCount, Status) 
                                   VALUES (@ImportDate, @TableName, @FileName, @RecordsCount, @Status)";
                
                using (SqlCommand cmd = new SqlCommand(insertSql, conn))
                {
                    cmd.Parameters.AddWithValue("@ImportDate", DateTime.Now);
                    cmd.Parameters.AddWithValue("@TableName", tableName);
                    cmd.Parameters.AddWithValue("@FileName", fileName);
                    cmd.Parameters.AddWithValue("@RecordsCount", recordsCount);
                    cmd.Parameters.AddWithValue("@Status", status);
                    cmd.ExecuteNonQuery();
                }
            }
        }
        catch (Exception ex)
        {
            // Log error but don't fail the import
            System.Diagnostics.Debug.WriteLine($"Error logging import history: {ex.Message}");
        }
    }

    private void CreateImportHistoryTableIfNotExists()
    {
        string connectionString = GetConnectionString();
        using (SqlConnection conn = new SqlConnection(connectionString))
        {
            conn.Open();
            string createTableSql = @"IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'ImportHistory')
                                    CREATE TABLE ImportHistory (
                                        Id INT IDENTITY(1,1) PRIMARY KEY,
                                        ImportDate DATETIME,
                                        TableName VARCHAR(255),
                                        FileName VARCHAR(255),
                                        RecordsCount INT,
                                        Status VARCHAR(500)
                                    )";
            
            using (SqlCommand cmd = new SqlCommand(createTableSql, conn))
            {
                cmd.ExecuteNonQuery();
            }
        }
    }

    private void ShowTableStructure(string connectionString, string tableName, int recordCount)
    {
        try
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                string structureSql = @"SELECT 
                    COLUMN_NAME as ColumnName,
                    DATA_TYPE + CASE 
                        WHEN CHARACTER_MAXIMUM_LENGTH IS NOT NULL 
                        THEN '(' + CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR) + ')' 
                        ELSE '' 
                    END as DataType,
                    IS_NULLABLE as IsNullable,
                    COLUMN_DEFAULT as DefaultValue
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_NAME = @tableName 
                ORDER BY ORDINAL_POSITION";
                
                using (SqlCommand cmd = new SqlCommand(structureSql, conn))
                {
                    cmd.Parameters.AddWithValue("@tableName", tableName);
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    
                    GridViewTableStructure.DataSource = dt;
                    GridViewTableStructure.DataBind();
                    
                    createdTableName.InnerText = tableName;
                    totalRecords.InnerText = recordCount.ToString();
                    tableStructureSection.Visible = true;
                }
            }
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine($"Error showing table structure: {ex.Message}");
        }
    }

    private void LoadImportHistory()
    {
        try
        {
            CreateImportHistoryTableIfNotExists();
            
            string connectionString = GetConnectionString();
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                string selectSql = "SELECT TOP 10 ImportDate, TableName, FileName, RecordsCount, Status FROM ImportHistory ORDER BY ImportDate DESC";
                
                using (SqlCommand cmd = new SqlCommand(selectSql, conn))
                {
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    
                    GridViewHistory.DataSource = dt;
                    GridViewHistory.DataBind();
                }
            }
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine($"Error loading import history: {ex.Message}");
        }
    }
}
}
