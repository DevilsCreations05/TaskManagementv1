using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Threading.Tasks;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Text;
using System.Linq;
using WorkTree.Modules;
using Npgsql;

namespace WorkTree.Pages
{
    public partial class DataMigration : SecurePage
    {
        private static string _progressMessage = "";
        private static int _progressPercentage = 0;
        private static bool _migrationInProgress = false;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                lblMessage.Visible = false;
                lblSuccess.Visible = false;
            }
        }

        protected void btnTestSqlConnection_Click(object sender, EventArgs e)
        {
            try
            {
                string connectionString = GetSqlConnectionString();
                System.Diagnostics.Debug.WriteLine($"Testing SQL connection: {connectionString.Replace(txtSqlPassword.Text, "***")}");
                
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    System.Diagnostics.Debug.WriteLine("SQL connection successful");
                    ShowSuccessMessage("SQL Server connection successful!");
                    ShowInfoMessage("You can now load tables from this SQL Server database.");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"SQL connection failed: {ex.Message}");
                ShowErrorMessage($"SQL Server connection failed: {ex.Message}");
                
                // Add specific error guidance based on common issues
                if (ex.Message.Contains("Login failed"))
                {
                    ShowWarningMessage("Check your username and password. Ensure the SQL Server user has proper permissions.");
                }
                else if (ex.Message.Contains("server was not found") || ex.Message.Contains("network-related"))
                {
                    ShowInfoMessage("Verify the server name and ensure SQL Server is running and accessible.");
                }
            }
            finally
            {
                UpdatePanelSql.Update();
            }
        }

        protected void btnTestPgConnection_Click(object sender, EventArgs e)
        {
            try
            {
                string connectionString = GetPostgreSqlConnectionString();
                System.Diagnostics.Debug.WriteLine($"Testing PostgreSQL connection: {connectionString.Replace(txtPgPassword.Text, "***")}");
                
                using (NpgsqlConnection conn = new NpgsqlConnection(connectionString))
                {
                    conn.Open();
                    System.Diagnostics.Debug.WriteLine("PostgreSQL connection successful");
                    ShowSuccessMessage("PostgreSQL connection successful!");
                    ShowInfoMessage("You can now start migrating data to this PostgreSQL database.");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"PostgreSQL connection failed: {ex.Message}");
                ShowErrorMessage($"PostgreSQL connection failed: {ex.Message}");
                
                // Add specific error guidance based on common PostgreSQL issues
                if (ex.Message.Contains("password authentication failed") || ex.Message.Contains("FATAL"))
                {
                    ShowWarningMessage("Check your username and password. Ensure the PostgreSQL user has proper permissions.");
                }
                else if (ex.Message.Contains("could not connect") || ex.Message.Contains("Connection refused"))
                {
                    ShowInfoMessage("Verify the host, port, and ensure PostgreSQL is running and accepting connections.");
                }
                else if (ex.Message.Contains("database") && ex.Message.Contains("does not exist"))
                {
                    ShowWarningMessage("The specified database does not exist. Create it first or check the database name.");
                }
            }
            finally
            {
                UpdatePanelPg.Update();
            }
        }

        protected void btnLoadTables_Click(object sender, EventArgs e)
        {
            try
            {
                string connectionString = GetSqlConnectionString();
                List<string> tables = new List<string>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES 
                                   WHERE TABLE_TYPE = 'BASE TABLE' 
                                   ORDER BY TABLE_NAME";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                tables.Add(reader["TABLE_NAME"].ToString());
                            }
                        }
                    }
                }

                ddlTables.Items.Clear();
                ddlTables.Items.Add(new ListItem("-- Select Table --", ""));
                
                foreach (string table in tables)
                {
                    ddlTables.Items.Add(new ListItem(table, table));
                    System.Diagnostics.Debug.WriteLine($"Added table: {table}");
                }
                
                System.Diagnostics.Debug.WriteLine($"Total dropdown items: {ddlTables.Items.Count}");

                ShowSuccessMessage($"Loaded {tables.Count} tables successfully!");
                if (tables.Count > 0)
                {
                    ShowInfoMessage("Select a table from the dropdown to proceed with migration.");
                }
                else
                {
                    ShowWarningMessage("No tables found in the database. Please check your connection and permissions.");
                }
                
                UpdatePanelTables.Update();
                
                // Force Select2 reinitialization after UpdatePanel update with multiple retry attempts
                string script = @"
                    function reinitSelect2WithRetry(attempt) {
                        attempt = attempt || 1;
                        console.log('Attempt #' + attempt + ' to reinitialize Select2...');
                        
                        var dropdown = $('#" + ddlTables.ClientID + @"');
                        console.log('Dropdown found:', dropdown.length);
                        console.log('Options count:', dropdown.find('option').length);
                        
                        if (dropdown.length === 0) {
                            if (attempt < 5) {
                                console.log('Dropdown not found, retrying in 300ms...');
                                setTimeout(function() { reinitSelect2WithRetry(attempt + 1); }, 300);
                            } else {
                                console.error('Failed to find dropdown after 5 attempts');
                            }
                            return;
                        }
                        
                        if (dropdown.find('option').length <= 1) {
                            if (attempt < 5) {
                                console.log('Options not populated yet, retrying in 300ms...');
                                setTimeout(function() { reinitSelect2WithRetry(attempt + 1); }, 300);
                            } else {
                                console.error('Options not populated after 5 attempts');
                            }
                            return;
                        }
                        
                        // Destroy existing Select2
                        if (dropdown.hasClass('select2-hidden-accessible')) {
                            console.log('Destroying existing Select2...');
                            dropdown.select2('destroy');
                        }
                        
                        // Reinitialize Select2
                        try {
                            dropdown.select2({
                                placeholder: '-- Select Table --',
                                allowClear: true,
                                width: '60%',
                                minimumResultsForSearch: 0,
                                dropdownAutoWidth: false,
                                theme: 'default'
                            });
                            console.log('Select2 reinitialization completed successfully!');
                        } catch (e) {
                            console.error('Error reinitializing Select2:', e);
                        }
                    }
                    
                    setTimeout(function() { reinitSelect2WithRetry(1); }, 100);";
                
                ScriptManager.RegisterStartupScript(this, GetType(), "forceSelect2Init" + DateTime.Now.Ticks, script, true);
            }
            catch (Exception ex)
            {
                ShowErrorMessage($"Failed to load tables: {ex.Message}");
                UpdatePanelTables.Update();
            }
        }

        protected void btnStartMigration_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlTables.SelectedValue))
            {
                ShowErrorMessage("Please select a table to migrate.");
                return;
            }

            if (_migrationInProgress)
            {
                ShowErrorMessage("Migration is already in progress.");
                return;
            }

            // Validate PostgreSQL connection details are provided
            if (string.IsNullOrEmpty(txtPgHost.Text) || string.IsNullOrEmpty(txtPgDatabase.Text) || 
                string.IsNullOrEmpty(txtPgUsername.Text) || string.IsNullOrEmpty(txtPgPassword.Text))
            {
                ShowErrorMessage("Please fill in all PostgreSQL connection details and test the connection before starting migration.");
                return;
            }

            try
            {
                _migrationInProgress = true;
                _progressPercentage = 0;
                _progressMessage = "Starting migration...";
                
                Timer1.Enabled = true;
                
                ScriptManager.RegisterStartupScript(this, GetType(), "showProgress", "showProgress();", true);

                // Start migration in background thread
                System.Threading.Tasks.Task.Run(() => MigrateData(ddlTables.SelectedValue));
                
                ShowInfoMessage("Migration started! Monitor the progress below.");
                UpdatePanelMigration.Update();
            }
            catch (Exception ex)
            {
                ShowErrorMessage($"Migration failed: {ex.Message}");
                
                // Show additional troubleshooting info
                string troubleshootScript = $"setTimeout(() => {{ showToast('info', 'Troubleshooting', 'Check your database connections and table permissions. Review the error details for more information.', 8000); }}, 2000);";
                ScriptManager.RegisterStartupScript(this, GetType(), "troubleshoot", troubleshootScript, true);
                
                _migrationInProgress = false;
                Timer1.Enabled = false;
                UpdatePanelMigration.Update();
            }
        }

        protected void Timer1_Tick(object sender, EventArgs e)
        {
            lblProgress.Text = _progressMessage;
            
            string script = $"updateProgress({_progressPercentage}, '{EscapeForJavaScript(_progressMessage)}');";
            ScriptManager.RegisterStartupScript(this, GetType(), "updateProgress", script, true);

            if (!_migrationInProgress)
            {
                Timer1.Enabled = false;
                
                // Check if migration completed successfully (100%)
                if (_progressPercentage == 100 && _progressMessage.Contains("completed successfully"))
                {
                    string completionScript = @"
                        setTimeout(() => {
                            hideProgress();
                            showToast('success', 'Migration Complete!', 'Your data has been successfully migrated from SQL Server to PostgreSQL.', 8000);
                        }, 2000);";
                    ScriptManager.RegisterStartupScript(this, GetType(), "migrationCompleted", completionScript, true);
                }
                else
                {
                    // Hide progress for failed migrations
                    ScriptManager.RegisterStartupScript(this, GetType(), "hideProgress", "hideProgress();", true);
                }
            }
        }

        private async Task MigrateData(string tableName)
        {
            try
            {
                _progressMessage = "Connecting to databases...";
                _progressPercentage = 10;

                string sqlConnectionString = GetSqlConnectionString();
                string pgConnectionString = GetPostgreSqlConnectionString();

                _progressMessage = "Analyzing table structure...";
                _progressPercentage = 20;

                DataTable tableSchema = GetTableSchema(sqlConnectionString, tableName);
                
                _progressMessage = "Validating PostgreSQL compatibility...";
                _progressPercentage = 30;

                await ValidatePostgreSqlTable(pgConnectionString, tableName, tableSchema);

                _progressMessage = "Counting source records...";
                _progressPercentage = 40;

                int totalRecords = GetRecordCount(sqlConnectionString, tableName);
                
                if (totalRecords == 0)
                {
                    _progressMessage = "No records found to migrate.";
                    _progressPercentage = 100;
                    _migrationInProgress = false;
                    ShowWarningMessage($"Migration completed but no records were found in table '{tableName}'.");
                    ShowInfoMessage("The table exists but contains no data to migrate.");
                    return;
                }

                _progressMessage = $"Migrating {totalRecords} records...";
                _progressPercentage = 50;

                await MigrateTableData(sqlConnectionString, pgConnectionString, tableName, totalRecords);

                // Verify the migration
                int pgRecordCount = await GetPostgreSqlRecordCount(pgConnectionString, tableName);
                
                _progressMessage = $"Migration completed successfully! Migrated {pgRecordCount} records.";
                _progressPercentage = 100;
                _migrationInProgress = false;
                
                if (pgRecordCount != totalRecords)
                {
                    ShowWarningMessage($"Migration completed but record counts don't match. Source: {totalRecords}, Target: {pgRecordCount}");
                }
            }
            catch (Exception ex)
            {
                _progressMessage = $"Migration failed: {ex.Message}";
                _progressPercentage = 0;
                _migrationInProgress = false;
                ShowErrorMessage($"Migration failed: {ex.Message}");
                
                // Add helpful context based on error type
                if (ex.Message.Contains("connection") || ex.Message.Contains("timeout"))
                {
                    ShowWarningMessage("Connection issue detected. Please verify your database connection settings.");
                }
                else if (ex.Message.Contains("table") || ex.Message.Contains("column"))
                {
                    ShowInfoMessage("Table structure issue. Check if the table exists and has compatible column types.");
                }
            }
        }

        private DataTable GetTableSchema(string connectionString, string tableName)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                string query = @"SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE, 
                               CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION, NUMERIC_SCALE
                               FROM INFORMATION_SCHEMA.COLUMNS 
                               WHERE TABLE_NAME = @tableName 
                               ORDER BY ORDINAL_POSITION";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@tableName", tableName);
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable schema = new DataTable();
                    adapter.Fill(schema);
                    return schema;
                }
            }
        }

        private async Task ValidatePostgreSqlTable(string connectionString, string tableName, DataTable schema)
        {
            using (NpgsqlConnection conn = new NpgsqlConnection(connectionString))
            {
                await conn.OpenAsync();
                
                // Check if table exists
                string checkTableQuery = @"
                    SELECT EXISTS (
                        SELECT FROM information_schema.tables 
                        WHERE table_schema = 'public' 
                        AND table_name = @tableName
                    )";
                
                bool tableExists = false;
                using (NpgsqlCommand cmd = new NpgsqlCommand(checkTableQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@tableName", tableName.ToLower());
                    tableExists = (bool)await cmd.ExecuteScalarAsync();
                }
                
                if (!tableExists && !chkCreateTable.Checked)
                {
                    throw new Exception($"Table '{tableName}' does not exist in PostgreSQL database. Enable 'Create table if not exists' option to create it automatically.");
                }
                
                // Create or validate table
                if (!tableExists && chkCreateTable.Checked)
                {
                    await CreatePostgreSqlTable(connectionString, tableName, schema);
                }
                else if (tableExists)
                {
                    // Truncate if requested
                    if (chkTruncateTable.Checked)
                    {
                        _progressMessage = $"Truncating table '{tableName}'...";
                        using (NpgsqlCommand truncateCmd = new NpgsqlCommand($"TRUNCATE TABLE \"{tableName.ToLower()}\" CASCADE", conn))
                        {
                            await truncateCmd.ExecuteNonQueryAsync();
                        }
                    }
                    
                    // Validate structure
                    await ValidateTableStructure(connectionString, tableName, schema);
                }
            }
        }

        private async Task CreatePostgreSqlTable(string connectionString, string tableName, DataTable schema)
        {
            using (NpgsqlConnection conn = new NpgsqlConnection(connectionString))
            {
                await conn.OpenAsync();
                
                StringBuilder createTableQuery = new StringBuilder();
                createTableQuery.AppendLine($"CREATE TABLE IF NOT EXISTS \"{tableName.ToLower()}\" (");

                List<string> columns = new List<string>();
                List<string> primaryKeys = new List<string>();

                // Get primary key information from SQL Server
                string pkQuery = @"
                    SELECT COLUMN_NAME
                    FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
                    WHERE OBJECTPROPERTY(OBJECT_ID(CONSTRAINT_SCHEMA + '.' + CONSTRAINT_NAME), 'IsPrimaryKey') = 1
                    AND TABLE_NAME = @tableName";

                using (SqlConnection sqlConn = new SqlConnection(GetSqlConnectionString()))
                {
                    await sqlConn.OpenAsync();
                    using (SqlCommand pkCmd = new SqlCommand(pkQuery, sqlConn))
                    {
                        pkCmd.Parameters.AddWithValue("@tableName", tableName);
                        using (SqlDataReader reader = await pkCmd.ExecuteReaderAsync())
                        {
                            while (await reader.ReadAsync())
                            {
                                primaryKeys.Add(reader["COLUMN_NAME"].ToString().ToLower());
                            }
                        }
                    }
                }

                foreach (DataRow row in schema.Rows)
                {
                    string columnName = row["COLUMN_NAME"].ToString().ToLower();
                    string dataType = ConvertSqlTypeToPostgreSql(row);
                    string nullable = row["IS_NULLABLE"].ToString() == "YES" ? "" : " NOT NULL";

                    columns.Add($"    \"{columnName}\" {dataType}{nullable}");
                }

                createTableQuery.AppendLine(string.Join(",\n", columns));
                
                // Add primary key constraint if exists
                if (primaryKeys.Count > 0)
                {
                    createTableQuery.AppendLine($",    PRIMARY KEY ({string.Join(", ", primaryKeys.Select(pk => $"\"{pk}\""))})");
                }
                
                createTableQuery.AppendLine(");");

                _progressMessage = $"Creating PostgreSQL table '{tableName}'...";
                
                using (NpgsqlCommand createCmd = new NpgsqlCommand(createTableQuery.ToString(), conn))
                {
                    await createCmd.ExecuteNonQueryAsync();
                }
                
                _progressMessage = $"PostgreSQL table '{tableName}' created successfully!";
            }
        }

        private string ConvertSqlTypeToPostgreSql(DataRow columnInfo)
        {
            string sqlType = columnInfo["DATA_TYPE"].ToString().ToLower();
            object maxLength = columnInfo["CHARACTER_MAXIMUM_LENGTH"];
            object precision = columnInfo["NUMERIC_PRECISION"];
            object scale = columnInfo["NUMERIC_SCALE"];

            switch (sqlType)
            {
                case "int":
                case "integer":
                    return "INTEGER";
                case "bigint":
                    return "BIGINT";
                case "smallint":
                    return "SMALLINT";
                case "tinyint":
                    return "SMALLINT";
                case "bit":
                    return "BOOLEAN";
                case "decimal":
                case "numeric":
                    if (precision != DBNull.Value && scale != DBNull.Value)
                        return $"NUMERIC({precision},{scale})";
                    return "NUMERIC";
                case "money":
                case "smallmoney":
                    return "DECIMAL(19,4)";
                case "float":
                    return "DOUBLE PRECISION";
                case "real":
                    return "REAL";
                case "datetime":
                case "datetime2":
                case "smalldatetime":
                    return "TIMESTAMP";
                case "date":
                    return "DATE";
                case "time":
                    return "TIME";
                case "char":
                    return maxLength != DBNull.Value ? $"CHAR({maxLength})" : "CHAR(1)";
                case "varchar":
                    return maxLength != DBNull.Value ? $"VARCHAR({maxLength})" : "VARCHAR(255)";
                case "nchar":
                    return maxLength != DBNull.Value ? $"CHAR({maxLength})" : "CHAR(1)";
                case "nvarchar":
                    return maxLength != DBNull.Value && Convert.ToInt32(maxLength) != -1 ? $"VARCHAR({maxLength})" : "TEXT";
                case "text":
                case "ntext":
                    return "TEXT";
                case "binary":
                case "varbinary":
                case "image":
                    return "BYTEA";
                case "uniqueidentifier":
                    return "UUID";
                default:
                    return "TEXT";
            }
        }

        private async Task ValidateTableStructure(string connectionString, string tableName, DataTable schema)
        {
            using (NpgsqlConnection conn = new NpgsqlConnection(connectionString))
            {
                await conn.OpenAsync();
                
                // Get PostgreSQL table structure
                string pgSchemaQuery = @"
                    SELECT column_name, data_type, is_nullable, 
                           character_maximum_length, numeric_precision, numeric_scale
                    FROM information_schema.columns 
                    WHERE table_schema = 'public' 
                    AND table_name = @tableName 
                    ORDER BY ordinal_position";
                
                DataTable pgSchema = new DataTable();
                using (NpgsqlCommand cmd = new NpgsqlCommand(pgSchemaQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@tableName", tableName.ToLower());
                    using (NpgsqlDataAdapter adapter = new NpgsqlDataAdapter(cmd))
                    {
                        adapter.Fill(pgSchema);
                    }
                }
                
                // Compare columns
                List<string> sqlColumns = schema.AsEnumerable()
                    .Select(row => row["COLUMN_NAME"].ToString().ToLower())
                    .ToList();
                    
                List<string> pgColumns = pgSchema.AsEnumerable()
                    .Select(row => row["column_name"].ToString().ToLower())
                    .ToList();
                
                // Check for missing columns
                List<string> missingColumns = sqlColumns.Except(pgColumns).ToList();
                if (missingColumns.Count > 0)
                {
                    throw new Exception($"PostgreSQL table is missing columns: {string.Join(", ", missingColumns)}. Enable 'Create table if not exists' to recreate the table.");
                }
                
                // Warn about extra columns in PostgreSQL that aren't in SQL Server
                List<string> extraColumns = pgColumns.Except(sqlColumns).ToList();
                if (extraColumns.Count > 0)
                {
                    _progressMessage = $"Warning: PostgreSQL table has extra columns that will not receive data: {string.Join(", ", extraColumns)}";
                }
                
                _progressMessage = "Table structure validated successfully!";
            }
        }

        private int GetRecordCount(string connectionString, string tableName)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                string query = $"SELECT COUNT(*) FROM [{tableName}]";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
        }

        private async Task<int> GetPostgreSqlRecordCount(string connectionString, string tableName)
        {
            using (NpgsqlConnection conn = new NpgsqlConnection(connectionString))
            {
                await conn.OpenAsync();
                string query = $"SELECT COUNT(*) FROM \"{tableName.ToLower()}\"";
                using (NpgsqlCommand cmd = new NpgsqlCommand(query, conn))
                {
                    return Convert.ToInt32(await cmd.ExecuteScalarAsync());
                }
            }
        }

        private async Task MigrateTableData(string sqlConnectionString, string pgConnectionString, string tableName, int totalRecords)
        {
            const int batchSize = 1000;
            int processedRecords = 0;

            using (SqlConnection sqlConn = new SqlConnection(sqlConnectionString))
            using (NpgsqlConnection pgConn = new NpgsqlConnection(pgConnectionString))
            {
                await sqlConn.OpenAsync();
                await pgConn.OpenAsync();

                string selectQuery = $"SELECT * FROM [{tableName}] ORDER BY (SELECT NULL) OFFSET @offset ROWS FETCH NEXT @batchSize ROWS ONLY";

                for (int offset = 0; offset < totalRecords; offset += batchSize)
                {
                    using (SqlCommand selectCmd = new SqlCommand(selectQuery, sqlConn))
                    {
                        selectCmd.Parameters.AddWithValue("@offset", offset);
                        selectCmd.Parameters.AddWithValue("@batchSize", batchSize);

                        DataTable batch = new DataTable();
                        using (SqlDataAdapter adapter = new SqlDataAdapter(selectCmd))
                        {
                            adapter.Fill(batch);
                        }

                        if (batch.Rows.Count > 0)
                        {
                            await InsertBatchToPostgreSql(pgConn, tableName, batch);
                            processedRecords += batch.Rows.Count;

                            int progressPercent = 50 + (int)((double)processedRecords / totalRecords * 40);
                            _progressPercentage = Math.Min(progressPercent, 90);
                            _progressMessage = $"Migrated {processedRecords} of {totalRecords} records...";
                        }
                    }
                }
            }
        }

        private async Task InsertBatchToPostgreSql(NpgsqlConnection pgConn, string tableName, DataTable batch)
        {
            if (batch.Rows.Count == 0) return;

            // Build parameterized insert query
            StringBuilder insertQuery = new StringBuilder();
            insertQuery.Append($"INSERT INTO \"{tableName.ToLower()}\" (");

            List<string> columnNames = batch.Columns.Cast<DataColumn>()
                .Select(col => $"\"{col.ColumnName.ToLower()}\"")
                .ToList();

            insertQuery.Append(string.Join(", ", columnNames));
            insertQuery.Append(") VALUES ");

            // Use COPY command for better performance with large batches
            if (batch.Rows.Count > 100)
            {
                await BulkCopyToPostgreSql(pgConn, tableName, batch);
                return;
            }

            // For smaller batches, use parameterized INSERT
            List<string> valueTemplates = new List<string>();
            for (int i = 0; i < batch.Rows.Count; i++)
            {
                List<string> rowParams = new List<string>();
                for (int j = 0; j < batch.Columns.Count; j++)
                {
                    rowParams.Add($"@p{i}_{j}");
                }
                valueTemplates.Add($"({string.Join(", ", rowParams)})");
            }

            insertQuery.Append(string.Join(", ", valueTemplates));

            using (NpgsqlCommand cmd = new NpgsqlCommand(insertQuery.ToString(), pgConn))
            {
                // Add parameters
                for (int i = 0; i < batch.Rows.Count; i++)
                {
                    DataRow row = batch.Rows[i];
                    for (int j = 0; j < batch.Columns.Count; j++)
                    {
                        object value = row[j];
                        if (value == DBNull.Value)
                        {
                            cmd.Parameters.AddWithValue($"@p{i}_{j}", DBNull.Value);
                        }
                        else
                        {
                            cmd.Parameters.AddWithValue($"@p{i}_{j}", value);
                        }
                    }
                }

                await cmd.ExecuteNonQueryAsync();
            }
        }

        private async Task BulkCopyToPostgreSql(NpgsqlConnection pgConn, string tableName, DataTable batch)
        {
            // Use PostgreSQL COPY command for better performance
            List<string> columnNames = batch.Columns.Cast<DataColumn>()
                .Select(col => col.ColumnName.ToLower())
                .ToList();

            string copyCommand = $"COPY \"{tableName.ToLower()}\" ({string.Join(", ", columnNames.Select(c => $"\"{c}\""))}) FROM STDIN (FORMAT BINARY)";

            using (var writer = pgConn.BeginBinaryImport(copyCommand))
            {
                foreach (DataRow row in batch.Rows)
                {
                    writer.StartRow();
                    foreach (var value in row.ItemArray)
                    {
                        if (value == DBNull.Value)
                        {
                            writer.WriteNull();
                        }
                        else
                        {
                            writer.Write(value);
                        }
                    }
                }
                await writer.CompleteAsync();
            }
        }

        private string GetSqlConnectionString()
        {
            StringBuilder connectionString = new StringBuilder();
            connectionString.Append($"Server={txtSqlServer.Text};");
            connectionString.Append($"Database={txtSqlDatabase.Text};");
            
            if (!string.IsNullOrEmpty(txtSqlUsername.Text))
            {
                connectionString.Append($"User Id={txtSqlUsername.Text};");
                connectionString.Append($"Password={txtSqlPassword.Text};");
            }
            else
            {
                connectionString.Append("Integrated Security=true;");
            }
            
            connectionString.Append("Connection Timeout=30;");
            
            return connectionString.ToString();
        }

        private string GetPostgreSqlConnectionString()
        {
            return $"Host={txtPgHost.Text};Port={txtPgPort.Text};Database={txtPgDatabase.Text};Username={txtPgUsername.Text};Password={txtPgPassword.Text};";
        }

        private void ShowErrorMessage(string message)
        {
            // Hide the old label messages - we're using toast notifications now
            lblMessage.Visible = false;
            lblSuccess.Visible = false;
            
            // Show toast notification with multiple fallback approaches
            string script = $@"
                function showErrorWithFallback() {{
                    console.log('Attempting to show error message: {EscapeForJavaScript(message)}');
                    
                    // Try toast notification first
                    if (typeof showToast === 'function') {{
                        console.log('Using toast notification');
                        showToast('error', 'Error', '{EscapeForJavaScript(message)}');
                        return;
                    }}
                    
                    // Fallback to console and alert
                    console.error('showToast function not found, using alert');
                    alert('Error: {EscapeForJavaScript(message)}');
                }}
                
                // Try immediately, then with delays
                showErrorWithFallback();
                setTimeout(showErrorWithFallback, 100);
                setTimeout(showErrorWithFallback, 500);";
            
            ScriptManager.RegisterStartupScript(this, GetType(), "showErrorToast" + DateTime.Now.Ticks, script, true);
        }

        private void ShowSuccessMessage(string message)
        {
            // Hide the old label messages - we're using toast notifications now
            lblMessage.Visible = false;
            lblSuccess.Visible = false;
            
            // Show toast notification with fallback
            string script = $@"
                function showSuccessWithFallback() {{
                    console.log('Attempting to show success message: {EscapeForJavaScript(message)}');
                    if (typeof showToast === 'function') {{
                        showToast('success', 'Success', '{EscapeForJavaScript(message)}');
                    }} else {{
                        console.log('showToast not found, using alert');
                        alert('Success: {EscapeForJavaScript(message)}');
                    }}
                }}
                setTimeout(showSuccessWithFallback, 100);";
            ScriptManager.RegisterStartupScript(this, GetType(), "showSuccessToast" + DateTime.Now.Ticks, script, true);
        }
        
        private void ShowWarningMessage(string message)
        {
            // Show toast notification with fallback
            string script = $@"
                setTimeout(function() {{
                    if (typeof showToast === 'function') {{
                        showToast('warning', 'Warning', '{EscapeForJavaScript(message)}');
                    }} else {{
                        alert('Warning: {EscapeForJavaScript(message)}');
                    }}
                }}, 100);";
            ScriptManager.RegisterStartupScript(this, GetType(), "showWarningToast" + DateTime.Now.Ticks, script, true);
        }
        
        private void ShowInfoMessage(string message)
        {
            // Show toast notification with fallback
            string script = $@"
                setTimeout(function() {{
                    if (typeof showToast === 'function') {{
                        showToast('info', 'Information', '{EscapeForJavaScript(message)}');
                    }} else {{
                        alert('Info: {EscapeForJavaScript(message)}');
                    }}
                }}, 100);";
            ScriptManager.RegisterStartupScript(this, GetType(), "showInfoToast" + DateTime.Now.Ticks, script, true);
        }
        
        private string EscapeForJavaScript(string text)
        {
            if (string.IsNullOrEmpty(text))
                return string.Empty;
                
            return text.Replace("\\", "\\\\")
                      .Replace("'", "\\'")
                      .Replace("\"", "\\\"")
                      .Replace("\r", "")
                      .Replace("\n", "<br/>");
        }
    }
}