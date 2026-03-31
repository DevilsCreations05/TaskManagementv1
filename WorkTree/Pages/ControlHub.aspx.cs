using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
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
    public partial class ControlHub : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindMasterCards();
            }
        }

        private void BindMasterCards()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("TableName");
            dt.Rows.Add("tbl_Roles");
            dt.Rows.Add("tbl_Employees");
            dt.Rows.Add("tbl_ProjectMaster");
            dt.Rows.Add("tbl_ProjectInfra");

            rptMasterCards.DataSource = dt;
            rptMasterCards.DataBind();
        }
        [System.Web.Services.WebMethod(EnableSession = true)]
        public static object GetTableData(string tableName)
        {
            DataTable dt = new DataTable();
            try
            {
                dt = Db.GetDataTable("usp_GetTableDataDynamic", new DbParam[]
                {
                 new DbParam("@TableName", DbType.String, tableName)
                });
            }catch(Exception ex)
            {
                return new
                {
                    error = ex.Message
                };
            }
            var result = new List<Dictionary<string, object>>();
            foreach (DataRow row in dt.Rows)
            {
                var dict = new Dictionary<string, object>();
                foreach (DataColumn col in dt.Columns)
                {
                    dict[col.ColumnName] = row[col];
                }
                result.Add(dict);
            }

            return result;
        }
        [WebMethod(EnableSession = true)]
        public static object GetRowForEdit(string tableName, int rowId)
        {
            // Get column metadata
            DataTable columns = Db.GetDataTable("usp_GetTableSchema", new DbParam[]
            {
        new DbParam("@TableName", DbType.String, tableName)
            });

            // Get row data
            DataTable row = Db.GetDataTable("usp_GetRowById", new DbParam[]
            {
        new DbParam("@TableName", DbType.String, tableName),
        new DbParam("@RowId", DbType.Int32, rowId)
            });

            // If no rows found, return safe defaults
            if (row.Rows.Count == 0)
            {
                return new
                {
                    fields = columns.AsEnumerable().Select(r => new
                    {
                        ColumnName = r["ColumnName"].ToString(),
                        DataType = r["DataType"].ToString(),
                        IsIdentity = (bool)r["IsIdentity"]
                    }),
                    rowData = new Dictionary<string, object>()
                };
            }

            return new
            {
                fields = columns.AsEnumerable().Select(r => new
                {
                    ColumnName = r["ColumnName"].ToString(),
                    DataType = r["DataType"].ToString(),
                    IsIdentity = (bool)r["IsIdentity"]
                }),
                rowData = row.Rows[0].Table.Columns.Cast<DataColumn>()
                            .ToDictionary(c => c.ColumnName, c => row.Rows[0][c])
            };
        }
        [WebMethod]
        public static object SaveRowData(string tableName, Dictionary<string, object> rowData)
        {
            try
            {
                if (string.IsNullOrEmpty(tableName) || rowData == null)
                    throw new ArgumentException("Invalid table name or data.");

                // Step 1: Fetch table metadata dynamically
                var metadata = DbParam.GetTableMetadata(tableName);

                // Step 2: Determine if it's an Insert or Update based on primary key
                var primaryKeyColumn = metadata.FirstOrDefault(c => c.IsIdentity)?.ColumnName;
                bool isUpdate = !string.IsNullOrEmpty(primaryKeyColumn) &&
                                rowData.ContainsKey(primaryKeyColumn) &&
                                rowData[primaryKeyColumn] != null &&
                                rowData[primaryKeyColumn].ToString() != "-1"; // Check for valid PK

                bool isInsert = !isUpdate;

                // Step 3: Initialize the dynamic SQL and parameters
                var columnNames = new List<string>();
                var values = new List<string>();
                var setClauses = new List<string>();
                var parameters = new List<DbParam>();

                foreach (var column in metadata)
                {
                    string columnName = column.ColumnName;

                    // Skip identity columns for insert
                    if (column.IsIdentity && isInsert) continue;

                    // Skip primary key column for update
                    if (isUpdate && columnName == primaryKeyColumn) continue;

                    // Check if rowData contains the column, if not, assign DBNull.Value
                    object value = rowData.ContainsKey(columnName) ? rowData[columnName] : DBNull.Value;

                    // Handle conversion to appropriate DBType
                    value = DbParam.ConvertToDbType(column.DataType, value);

                    // Add the column and corresponding parameter for SQL
                    if (isInsert)
                    {
                        columnNames.Add(columnName);
                        values.Add("@" + columnName);
                    }
                    else
                    {
                        setClauses.Add($"{columnName} = @{columnName}");
                    }

                    parameters.Add(new DbParam(columnName, column.DataType, value));
                }

                // Step 4: Build the dynamic SQL for Insert or Update
                string sqlQuery;

                if (isInsert)
                {
                    // Build INSERT query
                    string sqlColumns = string.Join(", ", columnNames);
                    string sqlValues = string.Join(", ", values);

                    sqlQuery = $"INSERT INTO {tableName} ({sqlColumns}) VALUES ({sqlValues})";
                }
                else
                {
                    // Construct the SET clause for UPDATE
                    string setClause = string.Join(", ", setClauses);

                    // Ensure primary key is passed in the WHERE clause only
                    sqlQuery = $"UPDATE {tableName} SET {setClause} WHERE {primaryKeyColumn} = @{primaryKeyColumn}";

                    // Add the primary key parameter to the list of parameters for UPDATE
                    parameters.Add(new DbParam(primaryKeyColumn, metadata.FirstOrDefault(c => c.ColumnName == primaryKeyColumn)?.DataType ?? DbType.String, rowData[primaryKeyColumn]));
                }

                // Step 5: Execute the dynamic SQL with parameters
                Db.ExecuteQueryNonQuery(sqlQuery, parameters.ToArray());

                return new { success = true };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        [WebMethod]
        public static List<object> GetAllRoles()
        {
            string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
            string[] userParts = userData.Split('|');
            int employeeId = int.Parse(userParts[0]);
            DataTable dt = Db.GetDataTable("usp_GetAllRolesByUser",
            new DbParam[]
                {
            new DbParam("@EmployeeID", DbType.Int32, employeeId)
                });

            return dt.AsEnumerable()
                     .Select(r => new {
                         RoleID = r["RoleID"].ToString(),
                         RoleName = r["RoleName"].ToString()
                     }).Cast<object>().ToList();
        }


        [WebMethod(EnableSession = true)]
        public static object GetActiveProjects()
        {
            try
            {
                DataTable dt = Db.GetDataTable("usp_GetActiveProjects",
                    new DbParam[]
                    {
                        new DbParam("@EmployeeID", DbType.Int32, 0)
                    });

                var projects = dt.AsEnumerable().Select(row => new
                {
                    ProjectID = row["ProjectID"].ToString(),
                    ProjectName = row["ProjectName"].ToString()
                }).ToList();

                return new { success = true, data = projects };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }
    }
}