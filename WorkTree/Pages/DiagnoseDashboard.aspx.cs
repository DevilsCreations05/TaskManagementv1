using System;
using System.Data;
using System.Text;
using System.Web.UI;
using WorkTree.Helpers;

namespace WorkTree.Pages
{
    public partial class DiagnoseDashboard : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnDiagnose_Click(object sender, EventArgs e)
        {
            StringBuilder sb = new StringBuilder();
            
            try
            {
                sb.Append("<div class='result success'><h3>✅ Starting Dashboard Diagnosis</h3></div>");
                
                // Test stored procedure
                DataSet ds = Db.GetDataSet("sp_GetAdminDashboardStats");
                
                if (ds == null)
                {
                    sb.Append("<div class='result error'><h3>❌ DataSet is NULL</h3><p>The stored procedure returned no data.</p></div>");
                    resultsLiteral.Text = sb.ToString();
                    return;
                }
                
                sb.Append($"<div class='result success'><h3>✅ DataSet Retrieved</h3><p>Number of tables returned: {ds.Tables.Count}</p></div>");
                
                // Check each table
                for (int i = 0; i < ds.Tables.Count; i++)
                {
                    DataTable table = ds.Tables[i];
                    sb.Append($"<div class='result'>");
                    sb.Append($"<h4>Table[{i}] - {GetTableDescription(i)}</h4>");
                    sb.Append($"<p>Rows: {table.Rows.Count}, Columns: {table.Columns.Count}</p>");
                    
                    if (table.Rows.Count > 0)
                    {
                        sb.Append("<table>");
                        
                        // Headers
                        sb.Append("<tr>");
                        foreach (DataColumn col in table.Columns)
                        {
                            sb.Append($"<th>{col.ColumnName}</th>");
                        }
                        sb.Append("</tr>");
                        
                        // Data (limit to first 10 rows)
                        int rowCount = Math.Min(10, table.Rows.Count);
                        for (int r = 0; r < rowCount; r++)
                        {
                            sb.Append("<tr>");
                            foreach (DataColumn col in table.Columns)
                            {
                                var value = table.Rows[r][col] ?? "NULL";
                                sb.Append($"<td>{value}</td>");
                            }
                            sb.Append("</tr>");
                        }
                        
                        if (table.Rows.Count > 10)
                        {
                            sb.Append($"<tr><td colspan='{table.Columns.Count}'>... and {table.Rows.Count - 10} more rows</td></tr>");
                        }
                        
                        sb.Append("</table>");
                    }
                    else
                    {
                        sb.Append("<p class='error'>⚠️ No data in this table</p>");
                    }
                    
                    sb.Append("</div>");
                }
                
                // Specific check for Department data (Table[6])
                if (ds.Tables.Count > 6)
                {
                    DataTable deptTable = ds.Tables[6];
                    sb.Append("<div class='result'>");
                    sb.Append("<h3>🎯 Department Performance Analysis (Table[6])</h3>");
                    
                    if (deptTable.Rows.Count == 0)
                    {
                        sb.Append("<p class='error'>❌ No department data found. Possible causes:</p>");
                        sb.Append("<ul>");
                        sb.Append("<li>No employees have departments assigned</li>");
                        sb.Append("<li>No tasks are assigned to employees</li>");
                        sb.Append("<li>Department field is NULL or empty</li>");
                        sb.Append("</ul>");
                        
                        // Test individual components
                        sb.Append("<h4>Debug Information:</h4>");
                        
                        // Check employees
                        DataSet empDs = Db.GetDataSet("SELECT COUNT(*) as EmployeeCount, COUNT(Department) as WithDepartment FROM tbl_Employees WHERE Department IS NOT NULL AND Department != ''");
                        if (empDs.Tables[0].Rows.Count > 0)
                        {
                            sb.Append($"<p>Employees with departments: {empDs.Tables[0].Rows[0]["WithDepartment"]} / {empDs.Tables[0].Rows[0]["EmployeeCount"]}</p>");
                        }
                        
                        // Check tasks
                        DataSet taskDs = Db.GetDataSet("SELECT COUNT(*) as TaskCount FROM tbl_Tasks");
                        if (taskDs.Tables[0].Rows.Count > 0)
                        {
                            sb.Append($"<p>Total tasks: {taskDs.Tables[0].Rows[0]["TaskCount"]}</p>");
                        }
                        
                        // Check task assignments
                        DataSet assignDs = Db.GetDataSet("SELECT COUNT(*) as AssignmentCount FROM tbl_TaskAssignments");
                        if (assignDs.Tables[0].Rows.Count > 0)
                        {
                            sb.Append($"<p>Task assignments: {assignDs.Tables[0].Rows[0]["AssignmentCount"]}</p>");
                        }
                    }
                    else
                    {
                        sb.Append($"<p class='success'>✅ Found {deptTable.Rows.Count} departments with data</p>");
                        
                        // Show department breakdown
                        foreach (DataRow row in deptTable.Rows)
                        {
                            string dept = row["Department"]?.ToString() ?? "NULL";
                            string totalTasks = row["TotalTasks"]?.ToString() ?? "0";
                            string completedTasks = row["CompletedTasks"]?.ToString() ?? "0";
                            sb.Append($"<p>📊 {dept}: {totalTasks} total tasks, {completedTasks} completed</p>");
                        }
                    }
                    
                    sb.Append("</div>");
                }
                else
                {
                    sb.Append("<div class='result error'><h3>❌ Missing Department Table</h3><p>Expected Table[6] for department data, but only found " + ds.Tables.Count + " tables.</p></div>");
                }
                
            }
            catch (Exception ex)
            {
                sb.Append($"<div class='result error'><h3>❌ Error During Diagnosis</h3>");
                sb.Append($"<p><strong>Message:</strong> {ex.Message}</p>");
                sb.Append($"<p><strong>Stack Trace:</strong></p><pre>{ex.StackTrace}</pre>");
                sb.Append("</div>");
            }
            
            resultsLiteral.Text = sb.ToString();
        }
        
        private string GetTableDescription(int index)
        {
            switch (index)
            {
                case 0: return "Task Statistics";
                case 1: return "Employee Statistics";
                case 2: return "Project Statistics";
                case 3: return "Current Projects";
                case 4: return "Top Performing Employees";
                case 5: return "Recent Tasks";
                case 6: return "Department Performance";
                default: return "Unknown";
            }
        }
    }
}