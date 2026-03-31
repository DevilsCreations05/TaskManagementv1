using System;
using System.Collections.Generic;
using System.Data;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using WorkTree.Helpers;

namespace WorkTree.Pages
{
    public partial class AIAssistantService : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // This page is used only for WebMethods
        }

        // ---- Auth Helpers ----
        private static FormsAuthenticationTicket GetTicket()
        {
            if (!HttpContext.Current.User.Identity.IsAuthenticated) return null;
            return ((FormsIdentity)HttpContext.Current.User.Identity).Ticket;
        }

        private static int GetEmployeeId()
        {
            var t = GetTicket();
            return t != null ? int.Parse(t.UserData.Split('|')[0]) : -1;
        }

        private static string GetEmployeeName()
        {
            var t = GetTicket();
            return t != null ? t.UserData.Split('|')[1] : "";
        }

        private static string GetRole()
        {
            var t = GetTicket();
            return t != null ? t.UserData.Split('|')[2] : "";
        }

        private static bool IsAdmin()
        {
            return GetRole().Equals("Admin", StringComparison.OrdinalIgnoreCase);
        }

        // ============================================
        // AssistantGetMyTasks
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetMyTasks()
        {
            try
            {
                int empId = GetEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                string sql = @"
                    SELECT TOP 20 t.TaskID, t.TaskTitle, t.Status, t.DueDate, t.Points,
                           p.ProjectName
                    FROM tbl_Tasks t
                    INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
                    LEFT JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
                    LEFT JOIN tbl_StatusMaster sm ON t.Status = sm.StatusName
                    WHERE ta.EmployeeID = @EmpId
                      AND (sm.IsClosingStatus = 0 OR sm.IsClosingStatus IS NULL)
                    ORDER BY t.DueDate ASC";

                DataTable dt = Db.GetQueryTable(sql, new DbParam[] {
                    new DbParam("@EmpId", DbType.Int32, empId)
                });

                var tasks = new List<object>();
                foreach (DataRow r in dt.Rows)
                {
                    tasks.Add(new
                    {
                        taskId = Convert.ToInt32(r["TaskID"]),
                        title = r["TaskTitle"].ToString(),
                        status = r["Status"] != DBNull.Value ? r["Status"].ToString() : "Unknown",
                        dueDate = r["DueDate"] != DBNull.Value
                            ? Convert.ToDateTime(r["DueDate"]).ToString("MMM dd, yyyy") : "No date",
                        points = r["Points"] != DBNull.Value ? Convert.ToInt32(r["Points"]) : 0,
                        project = r["ProjectName"] != DBNull.Value ? r["ProjectName"].ToString() : "Unassigned"
                    });
                }
                return new { success = true, tasks = tasks };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetTaskStats
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetTaskStats()
        {
            try
            {
                int empId = GetEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                string sql;
                DbParam[] parms;

                if (IsAdmin())
                {
                    sql = @"SELECT t.Status, COUNT(*) AS Cnt
                            FROM tbl_Tasks t
                            GROUP BY t.Status
                            ORDER BY t.Status";
                    parms = null;
                }
                else
                {
                    sql = @"SELECT t.Status, COUNT(*) AS Cnt
                            FROM tbl_Tasks t
                            INNER JOIN tbl_TaskAssignments ta ON t.TaskID = ta.TaskID
                            WHERE ta.EmployeeID = @EmpId
                            GROUP BY t.Status
                            ORDER BY t.Status";
                    parms = new DbParam[] { new DbParam("@EmpId", DbType.Int32, empId) };
                }

                DataTable dt = Db.GetQueryTable(sql, parms);
                var stats = new List<object>();
                int total = 0;
                foreach (DataRow r in dt.Rows)
                {
                    int cnt = Convert.ToInt32(r["Cnt"]);
                    total += cnt;
                    stats.Add(new
                    {
                        status = r["Status"] != DBNull.Value ? r["Status"].ToString() : "Unknown",
                        count = cnt
                    });
                }
                return new { success = true, stats = stats, total = total };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetProjectInfo
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetProjectInfo(string projectName)
        {
            try
            {
                if (GetEmployeeId() == -1)
                    return new { success = false, message = "Not authenticated." };

                string sql = @"
                    SELECT TOP 1 p.ProjectID, p.ProjectName, p.ClientName, p.Status, p.EndDate,
                           ISNULL(p.Budget, 0) AS Budget, ISNULL(p.Income, 0) AS Income,
                           (SELECT COUNT(*) FROM tbl_Tasks t
                            WHERE t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))) AS TaskCount
                    FROM tbl_ProjectMaster p
                    WHERE p.ProjectName LIKE @Name
                    ORDER BY p.ProjectName";

                DataTable dt = Db.GetQueryTable(sql, new DbParam[] {
                    new DbParam("@Name", DbType.String, "%" + projectName.Trim() + "%")
                });

                if (dt.Rows.Count == 0)
                    return new { success = false, message = "No project found matching '" + projectName + "'." };

                DataRow r = dt.Rows[0];

                // Fetch infrastructure data (SVN, Git, etc.)
                var infra = new List<object>();
                try
                {
                    string infraSql = @"SELECT * FROM tbl_ProjectInfra i
                        INNER JOIN tbl_ProjectMaster p ON i.ProjectID = p.ProjectID
                        WHERE p.ProjectName LIKE @InfraName";
                    DataTable idt = Db.GetQueryTable(infraSql, new DbParam[] {
                        new DbParam("@InfraName", DbType.String, "%" + projectName.Trim() + "%")
                    });

                    if (idt.Rows.Count > 0)
                    {
                        foreach (DataColumn col in idt.Columns)
                        {
                            if (col.ColumnName == "ProjectID" || col.ColumnName == "InfraID"
                                || col.ColumnName == "CreatedDate" || col.ColumnName == "ModifiedDate"
                                || col.ColumnName == "ProjectName" || col.ColumnName == "IsActive"
                                || col.ColumnName == "ClientName" || col.ColumnName == "Status"
                                || col.ColumnName == "EndDate" || col.ColumnName == "Budget"
                                || col.ColumnName == "Income" || col.ColumnName == "StartDate")
                                continue;

                            string val = idt.Rows[0][col] != DBNull.Value ? idt.Rows[0][col].ToString() : "";
                            if (!string.IsNullOrWhiteSpace(val))
                            {
                                infra.Add(new
                                {
                                    key = col.ColumnName,
                                    value = val
                                });
                            }
                        }
                    }
                }
                catch { /* tbl_ProjectInfra may not exist */ }

                return new
                {
                    success = true,
                    project = new
                    {
                        projectId = Convert.ToInt32(r["ProjectID"]),
                        projectName = r["ProjectName"].ToString(),
                        clientName = r["ClientName"] != DBNull.Value ? r["ClientName"].ToString() : "N/A",
                        status = r["Status"] != DBNull.Value ? r["Status"].ToString() : "Unknown",
                        endDate = r["EndDate"] != DBNull.Value
                            ? Convert.ToDateTime(r["EndDate"]).ToString("MMM dd, yyyy") : "No date",
                        taskCount = Convert.ToInt32(r["TaskCount"]),
                        budget = Convert.ToDecimal(r["Budget"]),
                        income = Convert.ToDecimal(r["Income"])
                    },
                    infra = infra
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetProjectTeam
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetProjectTeam(string projectName)
        {
            try
            {
                if (GetEmployeeId() == -1)
                    return new { success = false, message = "Not authenticated." };

                string sql = @"
                    SELECT DISTINCT e.EmployeeID, e.EmployeeName, e.Department
                    FROM tbl_TaskAssignments ta
                    INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
                    INNER JOIN tbl_ProjectMaster p ON t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))
                    INNER JOIN tbl_Employees e ON ta.EmployeeID = e.EmployeeID
                    WHERE p.ProjectName LIKE @Name AND e.Status = 'Active'
                    ORDER BY e.EmployeeName";

                DataTable dt = Db.GetQueryTable(sql, new DbParam[] {
                    new DbParam("@Name", DbType.String, "%" + projectName.Trim() + "%")
                });

                var members = new List<object>();
                foreach (DataRow r in dt.Rows)
                {
                    members.Add(new
                    {
                        id = Convert.ToInt32(r["EmployeeID"]),
                        name = r["EmployeeName"].ToString(),
                        department = r["Department"] != DBNull.Value ? r["Department"].ToString() : ""
                    });
                }
                return new { success = true, members = members };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantSearchEmployee
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantSearchEmployee(string name)
        {
            try
            {
                if (GetEmployeeId() == -1)
                    return new { success = false, message = "Not authenticated." };

                string sql = @"
                    SELECT TOP 10 e.EmployeeID, e.EmployeeName, e.Department, e.Status
                    FROM tbl_Employees e
                    WHERE e.EmployeeName LIKE @Name
                    ORDER BY e.EmployeeName";

                DataTable dt = Db.GetQueryTable(sql, new DbParam[] {
                    new DbParam("@Name", DbType.String, "%" + name.Trim() + "%")
                });

                var employees = new List<object>();
                foreach (DataRow r in dt.Rows)
                {
                    employees.Add(new
                    {
                        id = Convert.ToInt32(r["EmployeeID"]),
                        name = r["EmployeeName"].ToString(),
                        department = r["Department"] != DBNull.Value ? r["Department"].ToString() : "",
                        isActive = r["Status"] != DBNull.Value && r["Status"].ToString().Equals("Active", StringComparison.OrdinalIgnoreCase)
                    });
                }
                return new { success = true, employees = employees };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetMyProfile
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetMyProfile()
        {
            try
            {
                int empId = GetEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };

                string sql = @"
                    SELECT e.EmployeeID, e.EmployeeName, e.Department, e.TotalPoints
                    FROM tbl_Employees e
                    WHERE e.EmployeeID = @EmpId";

                DataTable dt = Db.GetQueryTable(sql, new DbParam[] {
                    new DbParam("@EmpId", DbType.Int32, empId)
                });

                if (dt.Rows.Count == 0)
                    return new { success = false, message = "Employee not found." };

                DataRow r = dt.Rows[0];
                return new
                {
                    success = true,
                    profile = new
                    {
                        id = Convert.ToInt32(r["EmployeeID"]),
                        name = r["EmployeeName"].ToString(),
                        department = r["Department"] != DBNull.Value ? r["Department"].ToString() : "",
                        totalPoints = r["TotalPoints"] != DBNull.Value ? Convert.ToInt32(r["TotalPoints"]) : 0
                    }
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetProjectConfig
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetProjectConfig(string projectName, string configType)
        {
            try
            {
                if (GetEmployeeId() == -1)
                    return new { success = false, message = "Not authenticated." };

                string sql;
                var parms = new List<DbParam>();

                if (string.IsNullOrWhiteSpace(projectName))
                {
                    // Global configs only
                    sql = @"SELECT c.ConfigID, c.ConfigType, c.ConfigKey, c.ConfigValue,
                                   c.IsSensitive, c.Notes, NULL AS ProjectName
                            FROM tbl_ProjectConfig c
                            WHERE c.ProjectID IS NULL";
                }
                else
                {
                    sql = @"SELECT c.ConfigID, c.ConfigType, c.ConfigKey, c.ConfigValue,
                                   c.IsSensitive, c.Notes, p.ProjectName
                            FROM tbl_ProjectConfig c
                            INNER JOIN tbl_ProjectMaster p ON c.ProjectID = p.ProjectID
                            WHERE p.ProjectName LIKE @Name";
                    parms.Add(new DbParam("@Name", DbType.String, "%" + projectName.Trim() + "%"));
                }

                if (!string.IsNullOrWhiteSpace(configType) && configType.Trim().ToLower() != "all")
                {
                    sql += " AND c.ConfigType LIKE @Type";
                    parms.Add(new DbParam("@Type", DbType.String, "%" + configType.Trim() + "%"));
                }

                sql += " ORDER BY c.ConfigType, c.ConfigKey";

                DataTable dt = Db.GetQueryTable(sql, parms.Count > 0 ? parms.ToArray() : null);

                var configs = new List<object>();
                foreach (DataRow r in dt.Rows)
                {
                    bool isSensitive = r["IsSensitive"] != DBNull.Value && Convert.ToBoolean(r["IsSensitive"]);
                    string val = r["ConfigValue"].ToString();

                    configs.Add(new
                    {
                        id = Convert.ToInt32(r["ConfigID"]),
                        type = r["ConfigType"].ToString(),
                        key = r["ConfigKey"].ToString(),
                        value = isSensitive && val.Length > 4
                            ? new string('*', val.Length - 4) + val.Substring(val.Length - 4)
                            : val,
                        isSensitive = isSensitive,
                        notes = r["Notes"] != DBNull.Value ? r["Notes"].ToString() : "",
                        project = r["ProjectName"] != DBNull.Value ? r["ProjectName"].ToString() : "Global"
                    });
                }

                // Also query tbl_ProjectInfra if project-specific
                var infra = new List<object>();
                if (!string.IsNullOrWhiteSpace(projectName))
                {
                    try
                    {
                        string infraSql = @"SELECT * FROM tbl_ProjectInfra i
                            INNER JOIN tbl_ProjectMaster p ON i.ProjectID = p.ProjectID
                            WHERE p.ProjectName LIKE @InfraName";
                        DataTable idt = Db.GetQueryTable(infraSql, new DbParam[] {
                            new DbParam("@InfraName", DbType.String, "%" + projectName.Trim() + "%")
                        });

                        if (idt.Rows.Count > 0)
                        {
                            foreach (DataColumn col in idt.Columns)
                            {
                                if (col.ColumnName == "ProjectID" || col.ColumnName == "InfraID"
                                    || col.ColumnName == "CreatedDate" || col.ColumnName == "ModifiedDate"
                                    || col.ColumnName == "ProjectName" || col.ColumnName == "IsActive")
                                    continue;

                                string val = idt.Rows[0][col] != DBNull.Value ? idt.Rows[0][col].ToString() : "";
                                if (!string.IsNullOrWhiteSpace(val))
                                {
                                    infra.Add(new
                                    {
                                        key = col.ColumnName,
                                        value = val
                                    });
                                }
                            }
                        }
                    }
                    catch { /* tbl_ProjectInfra may not exist */ }
                }

                return new { success = true, configs = configs, infra = infra };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantSaveProjectConfig (Admin only)
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantSaveProjectConfig(string projectName, string configType,
            string configKey, string configValue, bool isSensitive, string notes)
        {
            try
            {
                int empId = GetEmployeeId();
                if (empId == -1) return new { success = false, message = "Not authenticated." };
                if (!IsAdmin()) return new { success = false, message = "Only admins can save configurations." };

                if (string.IsNullOrWhiteSpace(configType) || string.IsNullOrWhiteSpace(configKey) ||
                    string.IsNullOrWhiteSpace(configValue))
                    return new { success = false, message = "Type, Key, and Value are required." };

                int? projectId = null;

                if (!string.IsNullOrWhiteSpace(projectName))
                {
                    string findSql = @"SELECT TOP 1 ProjectID FROM tbl_ProjectMaster
                                       WHERE ProjectName LIKE @Name";
                    DataTable pdt = Db.GetQueryTable(findSql, new DbParam[] {
                        new DbParam("@Name", DbType.String, "%" + projectName.Trim() + "%")
                    });
                    if (pdt.Rows.Count == 0)
                        return new { success = false, message = "Project '" + projectName + "' not found." };
                    projectId = Convert.ToInt32(pdt.Rows[0]["ProjectID"]);
                }

                string sql = @"INSERT INTO tbl_ProjectConfig
                    (ProjectID, ConfigType, ConfigKey, ConfigValue, IsSensitive, Notes, CreatedBy)
                    VALUES (@ProjId, @Type, @Key, @Value, @Sensitive, @Notes, @EmpId)";

                Db.ExecuteQueryNonQuery(sql, new DbParam[] {
                    new DbParam("@ProjId", DbType.Int32, projectId.HasValue ? (object)projectId.Value : DBNull.Value),
                    new DbParam("@Type", DbType.String, configType.Trim()),
                    new DbParam("@Key", DbType.String, configKey.Trim()),
                    new DbParam("@Value", DbType.String, configValue.Trim()),
                    new DbParam("@Sensitive", DbType.Boolean, isSensitive),
                    new DbParam("@Notes", DbType.String, string.IsNullOrWhiteSpace(notes) ? (object)DBNull.Value : notes.Trim()),
                    new DbParam("@EmpId", DbType.Int32, empId)
                });

                return new { success = true, message = "Configuration saved." };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetProjectFullDetails
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetProjectFullDetails(string projectName)
        {
            try
            {
                if (GetEmployeeId() == -1)
                    return new { success = false, message = "Not authenticated." };

                // Get project info
                string projSql = @"
                    SELECT TOP 1 p.ProjectID, p.ProjectName, p.ClientName, p.Status, p.StartDate, p.EndDate,
                           (SELECT COUNT(*) FROM tbl_Tasks t
                            WHERE t.ProjectName = CAST(p.ProjectID AS VARCHAR(50))) AS TaskCount
                    FROM tbl_ProjectMaster p
                    WHERE p.ProjectName LIKE @Name
                    ORDER BY p.ProjectName";

                DataTable pdt = Db.GetQueryTable(projSql, new DbParam[] {
                    new DbParam("@Name", DbType.String, "%" + projectName.Trim() + "%")
                });

                if (pdt.Rows.Count == 0)
                    return new { success = false, message = "No project found matching '" + projectName + "'." };

                DataRow pr = pdt.Rows[0];
                int projectId = Convert.ToInt32(pr["ProjectID"]);

                // Get team members
                string teamSql = @"
                    SELECT DISTINCT e.EmployeeName, e.Department
                    FROM tbl_TaskAssignments ta
                    INNER JOIN tbl_Tasks t ON ta.TaskID = t.TaskID
                    INNER JOIN tbl_Employees e ON ta.EmployeeID = e.EmployeeID
                    WHERE t.ProjectName = CAST(@ProjId AS VARCHAR(50)) AND e.Status = 'Active'
                    ORDER BY e.EmployeeName";

                DataTable tdt = Db.GetQueryTable(teamSql, new DbParam[] {
                    new DbParam("@ProjId", DbType.Int32, projectId)
                });

                var team = new List<object>();
                foreach (DataRow tr in tdt.Rows)
                {
                    team.Add(new
                    {
                        name = tr["EmployeeName"].ToString(),
                        department = tr["Department"] != DBNull.Value ? tr["Department"].ToString() : ""
                    });
                }

                // Get configs
                string cfgSql = @"
                    SELECT ConfigType, ConfigKey, ConfigValue, IsSensitive, Notes
                    FROM tbl_ProjectConfig
                    WHERE ProjectID = @ProjId
                    ORDER BY ConfigType, ConfigKey";

                DataTable cdt = Db.GetQueryTable(cfgSql, new DbParam[] {
                    new DbParam("@ProjId", DbType.Int32, projectId)
                });

                var configs = new List<object>();
                foreach (DataRow cr in cdt.Rows)
                {
                    bool isSensitive = cr["IsSensitive"] != DBNull.Value && Convert.ToBoolean(cr["IsSensitive"]);
                    string val = cr["ConfigValue"].ToString();
                    configs.Add(new
                    {
                        type = cr["ConfigType"].ToString(),
                        key = cr["ConfigKey"].ToString(),
                        value = isSensitive && val.Length > 4
                            ? new string('*', val.Length - 4) + val.Substring(val.Length - 4)
                            : val,
                        isSensitive = isSensitive,
                        notes = cr["Notes"] != DBNull.Value ? cr["Notes"].ToString() : ""
                    });
                }

                return new
                {
                    success = true,
                    project = new
                    {
                        projectId = projectId,
                        projectName = pr["ProjectName"].ToString(),
                        clientName = pr["ClientName"] != DBNull.Value ? pr["ClientName"].ToString() : "N/A",
                        status = pr["Status"] != DBNull.Value ? pr["Status"].ToString() : "Unknown",
                        startDate = pr["StartDate"] != DBNull.Value
                            ? Convert.ToDateTime(pr["StartDate"]).ToString("MMM dd, yyyy") : "No date",
                        endDate = pr["EndDate"] != DBNull.Value
                            ? Convert.ToDateTime(pr["EndDate"]).ToString("MMM dd, yyyy") : "No date",
                        taskCount = Convert.ToInt32(pr["TaskCount"])
                    },
                    team = team,
                    configs = configs
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetEmployeeDetails — rich employee view
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetEmployeeDetails(string name)
        {
            try
            {
                int callerId = GetEmployeeId();
                if (callerId == -1)
                    return new { success = false, message = "Not authenticated." };

                bool isAdmin = IsAdmin();

                // Table 0: Employee info, Table 1: Active tasks
                DataSet ds = Db.GetDataSet("usp_AI_GetEmployeeDetails", new DbParam[] {
                    new DbParam("@SearchName", DbType.String, name.Trim())
                });

                if (ds.Tables[0].Rows.Count == 0)
                    return new { success = false, message = "No employee found matching '" + name + "'." };

                DataRow e = ds.Tables[0].Rows[0];
                int empId = Convert.ToInt32(e["EmployeeID"]);
                bool isSelf = empId == callerId;

                var employee = new
                {
                    id = empId,
                    name = e["EmployeeName"].ToString(),
                    department = e["Department"] != DBNull.Value ? e["Department"].ToString() : "",
                    email = e["Email"] != DBNull.Value ? e["Email"].ToString() : "",
                    role = e["RoleName"] != DBNull.Value ? e["RoleName"].ToString() : "N/A",
                    points = e["TotalPoints"] != DBNull.Value ? Convert.ToInt32(e["TotalPoints"]) : 0,
                    ctc = (isAdmin || isSelf) && e["CTC"] != DBNull.Value ? Convert.ToDecimal(e["CTC"]) : -1m,
                    isActive = e["Status"] != DBNull.Value &&
                        (e["Status"].ToString().Equals("Active", StringComparison.OrdinalIgnoreCase)
                         || e["Status"].ToString() == "1"),
                    dateJoined = e["DateJoined"] != DBNull.Value
                        ? Convert.ToDateTime(e["DateJoined"]).ToString("MMM dd, yyyy") : "N/A"
                };

                var tasks = new List<object>();
                if (ds.Tables.Count > 1)
                {
                    foreach (DataRow t in ds.Tables[1].Rows)
                    {
                        tasks.Add(new
                        {
                            taskId = Convert.ToInt32(t["TaskID"]),
                            title = t["TaskTitle"].ToString(),
                            status = t["Status"] != DBNull.Value ? t["Status"].ToString() : "Unknown",
                            dueDate = t["DueDate"] != DBNull.Value
                                ? Convert.ToDateTime(t["DueDate"]).ToString("MMM dd, yyyy") : "No date",
                            points = t["Points"] != DBNull.Value ? Convert.ToInt32(t["Points"]) : 0,
                            project = t["ProjectName"] != DBNull.Value ? t["ProjectName"].ToString() : "N/A"
                        });
                    }
                }

                return new { success = true, employee = employee, tasks = tasks, isAdmin = isAdmin };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantGetOrgStatistics — Admin only
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantGetOrgStatistics()
        {
            try
            {
                if (GetEmployeeId() == -1)
                    return new { success = false, message = "Not authenticated." };
                if (!IsAdmin())
                    return new { success = false, message = "Organization statistics are restricted to administrators." };

                DataSet ds = Db.GetDataSet("usp_AI_GetOrgStatistics");

                // Table 0: Task summary
                DataRow ts = ds.Tables[0].Rows[0];
                var taskStats = new
                {
                    total = Convert.ToInt32(ts["TotalTasks"]),
                    notStarted = Convert.ToInt32(ts["NotStarted"]),
                    inProgress = Convert.ToInt32(ts["InProgress"]),
                    onHold = Convert.ToInt32(ts["OnHold"]),
                    completed = Convert.ToInt32(ts["Completed"])
                };

                // Table 1: Project financials
                var projects = new List<object>();
                foreach (DataRow r in ds.Tables[1].Rows)
                {
                    projects.Add(new
                    {
                        name = r["ProjectName"].ToString(),
                        client = r["ClientName"] != DBNull.Value ? r["ClientName"].ToString() : "",
                        status = r["Status"] != DBNull.Value ? r["Status"].ToString() : "",
                        budget = Convert.ToDecimal(r["Budget"]),
                        income = Convert.ToDecimal(r["Income"]),
                        balance = Convert.ToDecimal(r["Balance"])
                    });
                }

                // Table 2: Employee cost
                DataRow ec = ds.Tables[2].Rows[0];
                var empStats = new
                {
                    total = Convert.ToInt32(ec["TotalEmployees"]),
                    active = Convert.ToInt32(ec["ActiveEmployees"]),
                    totalCTC = Convert.ToDecimal(ec["TotalActiveCTC"])
                };

                // Table 3: Financial totals
                DataRow ft = ds.Tables[3].Rows[0];
                var financials = new
                {
                    totalBudget = Convert.ToDecimal(ft["TotalBudget"]),
                    totalIncome = Convert.ToDecimal(ft["TotalIncome"]),
                    balance = Convert.ToDecimal(ft["TotalBalance"])
                };

                return new { success = true, taskStats, projects, empStats, financials };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        // ============================================
        // AssistantAIChat — Ollama LLM proxy (synchronous)
        // ============================================
        [WebMethod(EnableSession = true)]
        public static object AssistantAIChat(string message, object[] history)
        {
            try
            {
                int empId = GetEmployeeId();
                if (empId == -1)
                    return new { success = false, message = "Not authenticated.", fallback = false };

                string empName = GetEmployeeName();
                string role = GetRole();

                string systemPrompt = @"You are WorkTree Assistant, a helpful AI inside a project management app.
The current user is: " + empName + " (ID: " + empId + ", Role: " + role + @").

Respond with ONLY valid JSON. No markdown, no code blocks, no explanation outside JSON.
Format: { ""action"": ""ACTION_NAME"", ""params"": { ... }, ""message"": ""friendly text"" }

ACTIONS:
- SHOW_TASKS: params: {}
- TASK_STATS: params: {}
- PROJECT_INFO: params: { ""projectName"": ""..."" }
- PROJECT_TEAM: params: { ""projectName"": ""..."" }
- PROJECT_CONFIG: params: { ""projectName"": ""..."", ""configType"": ""SVN|Git|Database|API|Server|all"" }
- FULL_DETAILS: params: { ""projectName"": ""..."" }
- SEARCH_EMPLOYEE: params: { ""name"": ""..."" }
- EMPLOYEE_DETAILS: params: { ""name"": ""..."" }
- MY_PROFILE: params: {}
- ORG_STATS: params: {}
- NAVIGATE: params: { ""page"": ""dashboard|tasks|assign|settings|services|controlhub|devhub|portfolio|workstatus|exception|import|roleaccess|taskcontrol|adminreport|invoice|register"" }
- CREATE_POST: params: {}
- CREATE_TASK: params: {}
- ADD_CONFIG: params: {}
- CLEAR: params: {}
- CHAT: params: {}

EXAMPLES:
User: ""show my tasks"" → {""action"":""SHOW_TASKS"",""params"":{},""message"":""Here are your active tasks.""}
User: ""arla project info"" → {""action"":""PROJECT_INFO"",""params"":{""projectName"":""arla""},""message"":""Here are the details for Arla.""}
User: ""who is John"" → {""action"":""SEARCH_EMPLOYEE"",""params"":{""name"":""John""},""message"":""Let me find John for you.""}
User: ""tell me a joke"" → {""action"":""CHAT"",""params"":{},""message"":""Why do programmers prefer dark mode? Because light attracts bugs!""}
User: ""take me to settings"" → {""action"":""NAVIGATE"",""params"":{""page"":""settings""},""message"":""Opening Settings page.""}
User: ""and the team?"" (after asking about a project) → {""action"":""PROJECT_TEAM"",""params"":{""projectName"":""<from context>""},""message"":""Here is the team.""}
User: ""svn password for almal"" → {""action"":""PROJECT_CONFIG"",""params"":{""projectName"":""almal"",""configType"":""SVN""},""message"":""Here are the SVN credentials.""}
User: ""what is Kalyan working on"" → {""action"":""EMPLOYEE_DETAILS"",""params"":{""name"":""Kalyan""},""message"":""Let me check Kalyan's current work.""}
User: ""show profit and loss"" → {""action"":""ORG_STATS"",""params"":{},""message"":""Here are the organization statistics.""}
User: ""project info"" (no name given) → {""action"":""CHAT"",""params"":{},""message"":""Which project would you like info on?""}

RULES:
1. Only extract params explicitly mentioned or resolvable from conversation history.
2. If user says ""project info"" with no name, ask which project via CHAT.
3. Use conversation history to resolve references like ""that project"", ""the team"", ""and credentials"".
4. If input is vague (""show me stuff""), ask for clarification via CHAT.
5. If user seems frustrated, respond with empathy before providing the action.
6. Correct obvious typos: ""tacks""→tasks, ""employes""→employees, ""progect""→project.
7. For ambiguous requests, prefer the most likely action.
8. Keep ""message"" concise (1-2 sentences).
9. Always respond with valid JSON. Nothing else.";

                // Build messages array with history for context
                var messages = new List<object>();
                messages.Add(new { role = "system", content = systemPrompt });

                // Add chat history entries for follow-up context
                if (history != null)
                {
                    foreach (var entry in history)
                    {
                        try
                        {
                            var dict = entry as Dictionary<string, object>;
                            if (dict != null && dict.ContainsKey("role") && dict.ContainsKey("content"))
                            {
                                string r = dict["role"]?.ToString() ?? "";
                                string c = dict["content"]?.ToString() ?? "";
                                if ((r == "user" || r == "assistant") && !string.IsNullOrEmpty(c))
                                {
                                    messages.Add(new { role = r, content = c });
                                }
                            }
                        }
                        catch { /* skip malformed history entries */ }
                    }
                }

                messages.Add(new { role = "user", content = message });

                var requestBody = new
                {
                    model = "deepseek-r1:1.5b",
                    messages = messages,
                    stream = false,
                    options = new { temperature = 0.3 }
                };

                string json = JsonConvert.SerializeObject(requestBody);

                using (var client = new HttpClient())
                {
                    client.Timeout = TimeSpan.FromSeconds(60);
                    var content = new StringContent(json, Encoding.UTF8, "application/json");
                    var response = client.PostAsync("http://localhost:11434/api/chat", content).GetAwaiter().GetResult();
                    var responseString = response.Content.ReadAsStringAsync().GetAwaiter().GetResult();

                    if (!response.IsSuccessStatusCode)
                    {
                        return new { success = false, message = "Ollama returned error: " + response.StatusCode, fallback = true };
                    }

                    var ollamaResult = JObject.Parse(responseString);
                    string aiContent = ollamaResult["message"]?["content"]?.ToString() ?? "";

                    // Strip <think>...</think> tags (complete and incomplete)
                    aiContent = System.Text.RegularExpressions.Regex.Replace(aiContent, @"<think>[\s\S]*?</think>", "").Trim();
                    aiContent = System.Text.RegularExpressions.Regex.Replace(aiContent, @"<think>[\s\S]*$", "").Trim();

                    // Extract JSON robustly
                    string jsonContent = ExtractJson(aiContent);

                    try
                    {
                        var parsed = JObject.Parse(jsonContent);

                        // Validate action is known
                        string action = parsed["action"]?.ToString() ?? "CHAT";
                        var validActions = new HashSet<string> {
                            "SHOW_TASKS","TASK_STATS","PROJECT_INFO","PROJECT_TEAM","PROJECT_CONFIG",
                            "FULL_DETAILS","SEARCH_EMPLOYEE","EMPLOYEE_DETAILS","MY_PROFILE",
                            "ORG_STATS","NAVIGATE","CREATE_POST","CREATE_TASK","ADD_CONFIG","CLEAR","CHAT"
                        };
                        if (!validActions.Contains(action.ToUpper()))
                            action = "CHAT";

                        return new
                        {
                            success = true,
                            action = action.ToUpper(),
                            @params = parsed["params"] ?? new JObject(),
                            message = parsed["message"]?.ToString() ?? "",
                            fallback = false
                        };
                    }
                    catch
                    {
                        // LLM didn't return valid JSON — treat as conversational
                        return new
                        {
                            success = true,
                            action = "CHAT",
                            @params = (object)new { },
                            message = aiContent,
                            fallback = false
                        };
                    }
                }
            }
            catch (Exception ex)
            {
                // Check if it's a connection or timeout issue
                var inner = ex.InnerException ?? ex;
                bool isConnectionIssue = inner is HttpRequestException
                    || inner is TaskCanceledException
                    || ex is AggregateException;

                if (isConnectionIssue)
                {
                    return new
                    {
                        success = false,
                        message = "AI service unavailable. Please ensure Ollama is running. Falling back to pattern mode.",
                        fallback = true
                    };
                }

                return new { success = false, message = "AI error: " + ex.Message, fallback = false };
            }
        }

        /// <summary>
        /// Extracts the first valid JSON object from LLM output, handling code blocks and unbalanced text.
        /// </summary>
        private static string ExtractJson(string text)
        {
            if (string.IsNullOrWhiteSpace(text)) return "{}";

            text = text.Trim();

            // Try direct parse first
            if (text.StartsWith("{"))
            {
                try { JObject.Parse(text); return text; }
                catch { }
            }

            // Strip code blocks
            var codeBlock = System.Text.RegularExpressions.Regex.Match(text, @"```(?:json)?\s*([\s\S]*?)```");
            if (codeBlock.Success)
            {
                var inner = codeBlock.Groups[1].Value.Trim();
                try { JObject.Parse(inner); return inner; }
                catch { }
            }

            // Find balanced braces
            int depth = 0, start = -1;
            for (int i = 0; i < text.Length; i++)
            {
                if (text[i] == '{')
                {
                    if (depth == 0) start = i;
                    depth++;
                }
                else if (text[i] == '}')
                {
                    depth--;
                    if (depth == 0 && start >= 0)
                    {
                        var candidate = text.Substring(start, i - start + 1);
                        try { JObject.Parse(candidate); return candidate; }
                        catch { start = -1; }
                    }
                }
            }

            return text; // fallback — will fail parse, caller handles it
        }
    }
}
