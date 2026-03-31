<%@ WebHandler Language="C#" Class="WorkTree.Handlers.BulkTaskTemplate" %>

using System;
using System.Web;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using OfficeOpenXml;
using OfficeOpenXml.Style;
using System.Drawing;

namespace WorkTree.Handlers
{
    public class BulkTaskTemplate : IHttpHandler
    {
        public void ProcessRequest(HttpContext context)
        {
            string connectionString = ConfigurationManager.ConnectionStrings["MyDbConnection"].ConnectionString;

            // Set EPPlus license context (required for EPPlus 5+)
            ExcelPackage.LicenseContext = LicenseContext.NonCommercial;

            using (var package = new ExcelPackage())
            {
                // Create main data sheet
                var dataSheet = package.Workbook.Worksheets.Add("Task Import Data");

                // Header row
                string[] headers = { "ProjectID", "TaskTitle", "Description", "Points", "DueDate", "Status", "EmployeeIDs", "Approvals" };
                for (int i = 0; i < headers.Length; i++)
                {
                    dataSheet.Cells[1, i + 1].Value = headers[i];
                }

                // Style header row
                using (var range = dataSheet.Cells[1, 1, 1, headers.Length])
                {
                    range.Style.Font.Bold = true;
                    range.Style.Fill.PatternType = ExcelFillStyle.Solid;
                    range.Style.Fill.BackgroundColor.SetColor(Color.Black);
                    range.Style.Font.Color.SetColor(Color.White);
                    range.Style.Border.BorderAround(ExcelBorderStyle.Thick);
                }

                // Add sample data rows
                dataSheet.Cells[2, 1].Value = 1;
                dataSheet.Cells[2, 2].Value = "Sample Task Title";
                dataSheet.Cells[2, 3].Value = "This is a sample task description";
                dataSheet.Cells[2, 4].Value = 10;
                dataSheet.Cells[2, 5].Value = DateTime.Now.AddDays(7).ToString("yyyy-MM-dd");
                dataSheet.Cells[2, 6].Value = "Not Started";
                dataSheet.Cells[2, 7].Value = "1";
                dataSheet.Cells[2, 8].Value = "";

                dataSheet.Cells[3, 1].Value = 1;
                dataSheet.Cells[3, 2].Value = "Another Task";
                dataSheet.Cells[3, 3].Value = "Another description here";
                dataSheet.Cells[3, 4].Value = 5;
                dataSheet.Cells[3, 5].Value = DateTime.Now.AddDays(14).ToString("yyyy-MM-dd");
                dataSheet.Cells[3, 6].Value = "Not Started";
                dataSheet.Cells[3, 7].Value = "1,2";
                dataSheet.Cells[3, 8].Value = "1:3:5,2:4:8";

                // Add borders to data area
                using (var range = dataSheet.Cells[1, 1, 3, headers.Length])
                {
                    range.Style.Border.Top.Style = ExcelBorderStyle.Thin;
                    range.Style.Border.Left.Style = ExcelBorderStyle.Thin;
                    range.Style.Border.Right.Style = ExcelBorderStyle.Thin;
                    range.Style.Border.Bottom.Style = ExcelBorderStyle.Thin;
                }

                // Auto-fit columns
                dataSheet.Cells.AutoFitColumns();

                // Create reference sheet for Projects
                var projectSheet = package.Workbook.Worksheets.Add("Available Projects");
                projectSheet.Cells[1, 1].Value = "ProjectID";
                projectSheet.Cells[1, 2].Value = "ProjectName";

                using (var range = projectSheet.Cells[1, 1, 1, 2])
                {
                    range.Style.Font.Bold = true;
                    range.Style.Fill.PatternType = ExcelFillStyle.Solid;
                    range.Style.Fill.BackgroundColor.SetColor(Color.Black);
                    range.Style.Font.Color.SetColor(Color.White);
                }

                int projectRow = 2;
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Get projects
                    using (SqlCommand cmd = new SqlCommand("SELECT ProjectID, ProjectName FROM tbl_ProjectMaster WHERE IsActive = 1", conn))
                    {
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                projectSheet.Cells[projectRow, 1].Value = reader["ProjectID"];
                                projectSheet.Cells[projectRow, 2].Value = reader["ProjectName"];
                                projectRow++;
                            }
                        }
                    }
                }
                projectSheet.Cells.AutoFitColumns();

                // Create reference sheet for Employees
                var employeeSheet = package.Workbook.Worksheets.Add("Available Employees");
                employeeSheet.Cells[1, 1].Value = "EmployeeID";
                employeeSheet.Cells[1, 2].Value = "EmployeeName";

                using (var range = employeeSheet.Cells[1, 1, 1, 2])
                {
                    range.Style.Font.Bold = true;
                    range.Style.Fill.PatternType = ExcelFillStyle.Solid;
                    range.Style.Fill.BackgroundColor.SetColor(Color.Black);
                    range.Style.Font.Color.SetColor(Color.White);
                }

                int empRow = 2;
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Get employees
                    using (SqlCommand cmd = new SqlCommand("SELECT EmployeeID, EmployeeName FROM tbl_Employees", conn))
                    {
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                employeeSheet.Cells[empRow, 1].Value = reader["EmployeeID"];
                                employeeSheet.Cells[empRow, 2].Value = reader["EmployeeName"];
                                empRow++;
                            }
                        }
                    }
                }
                employeeSheet.Cells.AutoFitColumns();

                // Create reference sheet for Roles
                var roleSheet = package.Workbook.Worksheets.Add("Available Roles");
                roleSheet.Cells[1, 1].Value = "RoleID";
                roleSheet.Cells[1, 2].Value = "RoleName";

                using (var range = roleSheet.Cells[1, 1, 1, 2])
                {
                    range.Style.Font.Bold = true;
                    range.Style.Fill.PatternType = ExcelFillStyle.Solid;
                    range.Style.Fill.BackgroundColor.SetColor(Color.Black);
                    range.Style.Font.Color.SetColor(Color.White);
                }

                int roleRow = 2;
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    using (SqlCommand cmd = new SqlCommand("SELECT RoleID, RoleName FROM tbl_Roles WHERE IsActive = 1 ORDER BY RoleName", conn))
                    {
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                roleSheet.Cells[roleRow, 1].Value = reader["RoleID"];
                                roleSheet.Cells[roleRow, 2].Value = reader["RoleName"];
                                roleRow++;
                            }
                        }
                    }
                }
                roleSheet.Cells.AutoFitColumns();

                // Create Instructions sheet
                var instructionSheet = package.Workbook.Worksheets.Add("Instructions");
                instructionSheet.Cells[1, 1].Value = "BULK TASK IMPORT INSTRUCTIONS";
                instructionSheet.Cells[1, 1].Style.Font.Bold = true;
                instructionSheet.Cells[1, 1].Style.Font.Size = 16;

                string[] instructions = {
                    "",
                    "1. Enter your task data in the 'Task Import Data' sheet",
                    "2. Keep the header row (row 1) unchanged",
                    "3. Delete the sample data rows before adding your own data",
                    "",
                    "Column Descriptions:",
                    "- ProjectID: Use the project ID from 'Available Projects' sheet (numeric)",
                    "- TaskTitle: Name of the task (text, required)",
                    "- Description: Task description (text)",
                    "- Points: Point value for the task (positive number, required)",
                    "- DueDate: Due date in format YYYY-MM-DD (e.g., 2026-02-15)",
                    "- Status: Must match an active status from the Status Master (e.g., Not Started, In Progress, etc.)",
                    "- EmployeeIDs: Employee IDs from 'Available Employees' sheet, comma-separated for multiple (e.g., 1,2,3)",
                    "- Approvals: (Optional) Approval levels in format Level:RoleID:EmployeeID separated by commas",
                    "  Example: 1:3:5,2:4:8 means Level 1 approver is EmployeeID 5 (RoleID 3), Level 2 is EmployeeID 8 (RoleID 4)",
                    "  Leave empty if no approval is needed. See 'Available Roles' and 'Available Employees' sheets for IDs.",
                    "",
                    "Notes:",
                    "- You can import directly from this Excel file or save as CSV",
                    "- Ensure all ProjectIDs and EmployeeIDs exist in the reference sheets",
                    "- Date format must be YYYY-MM-DD"
                };

                for (int i = 0; i < instructions.Length; i++)
                {
                    instructionSheet.Cells[i + 2, 1].Value = instructions[i];
                }
                instructionSheet.Column(1).Width = 80;

                // Set response headers for Excel download
                context.Response.Clear();
                context.Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                context.Response.AddHeader("Content-Disposition", "attachment; filename=BulkTaskTemplate.xlsx");

                // Write to response
                context.Response.BinaryWrite(package.GetAsByteArray());
                context.Response.End();
            }
        }

        public bool IsReusable
        {
            get { return false; }
        }
    }
}
