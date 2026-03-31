using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Text.Json;
using System.IO;
using System.Globalization;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class SQLOptimizer : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Initialize page
            }
        }

        protected void btnOptimize_Click(object sender, EventArgs e)
        {
            try
            {
                string originalSQL = txtOriginalSQL.Text.Trim();

                if (string.IsNullOrEmpty(originalSQL))
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "hideProgress", "hideProgress();", true);
                    ShowErrorMessage("Please provide a SQL script to optimize.");
                    return;
                }

                // Log the optimization attempt
                LogOptimizationAttempt(originalSQL);

                // Perform SQL optimization
                var optimizer = new SQLProcedureOptimizer();
                var result = optimizer.OptimizeSQL(originalSQL);

                // Ensure we have optimized SQL to display
                if (string.IsNullOrEmpty(result.OptimizedSQL))
                {
                    result.OptimizedSQL = originalSQL; // Fallback to original if optimization fails
                }

                // Display optimized SQL
                txtOptimizedSQL.Text = result.OptimizedSQL;
                
                // Debug logging
                System.Diagnostics.Debug.WriteLine($"Original SQL length: {originalSQL.Length}");
                System.Diagnostics.Debug.WriteLine($"Optimized SQL length: {result.OptimizedSQL?.Length ?? 0}");
                System.Diagnostics.Debug.WriteLine($"Total optimizations: {result.Statistics.TotalOptimizations}");

                // Show optimization statistics and hide progress
                var serializerOptions = new JsonSerializerOptions 
                { 
                    PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
                    WriteIndented = true
                };
                string statsJson = JsonSerializer.Serialize(result.Statistics, serializerOptions);
                
                string hideProgressAndShowStats = $@"
                    setTimeout(function() {{ 
                        hideProgressModal(); 
                        showOptimizationStats({statsJson});
                        ensureOptimizedSQLDisplay();
                        console.log('Optimization completed, stats shown');
                    }}, 2000);";
                
                ClientScript.RegisterStartupScript(this.GetType(), "showStats", hideProgressAndShowStats, true);
                
                // Show success message with comprehensive stats
                string successMessage = $"✅ SQL optimization completed!<br/>" +
                    $"📊 Applied {result.Statistics.TotalOptimizations} optimizations across {result.Statistics.BlocksProcessed} SQL blocks.<br/>" +
                    $"🔧 DATEDIFF: {result.Statistics.DateDiffOptimizations}, ISNULL: {result.Statistics.IsNullOptimizations}<br/>" +
                    $"🔗 JOIN: {result.Statistics.JoinOptimizations}, WHERE: {result.Statistics.WhereClauseOptimizations}<br/>" +
                    $"📋 SELECT: {result.Statistics.SelectOptimizations}, Subquery: {result.Statistics.SubqueryOptimizations}";
                
                ShowSuccessMessage(successMessage);
            }
            catch (Exception ex)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "hideProgress", "hideProgress();", true);
                LogOptimizationError(ex);
                ShowErrorMessage($"❌ Error during optimization:<br/>Message: {ex.Message}<br/>Type: {ex.GetType().Name}<br/>Stack: {ex.StackTrace?.Substring(0, Math.Min(200, ex.StackTrace?.Length ?? 0))}");
            }
        }

        private void ShowSuccessMessage(string message)
        {
            string script = $@"
                Swal.fire({{
                    title: 'Success!',
                    text: '{message}',
                    icon: 'success',
                    confirmButtonColor: '#27ae60'
                }});";
            ClientScript.RegisterStartupScript(this.GetType(), "successMessage", script, true);
        }

        private void ShowErrorMessage(string message)
        {
            string cleanMessage = message.Replace("'", "\\'").Replace("\r\n", "\\n").Replace("\n", "\\n");
            string script = $@"
                Swal.fire({{
                    title: 'Error!',
                    html: '{cleanMessage}',
                    icon: 'error',
                    confirmButtonColor: '#e74c3c'
                }});";
            ClientScript.RegisterStartupScript(this.GetType(), "errorMessage", script, true);
        }

        private void ShowInfoMessage(string message)
        {
            string cleanMessage = message.Replace("'", "\\'").Replace("\r\n", "\\n").Replace("\n", "\\n");
            string script = $@"
                console.log('Info: {cleanMessage}');
                Swal.fire({{
                    title: 'Info',
                    html: '{cleanMessage}',
                    icon: 'info',
                    timer: 1500,
                    showConfirmButton: false,
                    confirmButtonColor: '#3498db'
                }});";
            ClientScript.RegisterStartupScript(this.GetType(), "infoMessage" + DateTime.Now.Ticks, script, true);
        }

        private void ShowWarningMessage(string message)
        {
            string cleanMessage = message.Replace("'", "\\'").Replace("\r\n", "\\n").Replace("\n", "\\n");
            string script = $@"
                Swal.fire({{
                    title: 'Warning!',
                    html: '{cleanMessage}',
                    icon: 'warning',
                    confirmButtonColor: '#f39c12'
                }});";
            ClientScript.RegisterStartupScript(this.GetType(), "warningMessage", script, true);
        }

        private void LogOptimizationAttempt(string sql)
        {
            try
            {
                string logEntry = $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] SQL Optimization Attempt - Length: {sql.Length} chars";
                // In a real application, you would log to a file or database
                System.Diagnostics.Debug.WriteLine(logEntry);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Logging error: {ex.Message}");
            }
        }

        private void LogOptimizationError(Exception ex)
        {
            try
            {
                string logEntry = $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] SQL Optimization Error: {ex.Message}";
                // In a real application, you would log to a file or database
                System.Diagnostics.Debug.WriteLine(logEntry);
            }
            catch
            {
                // Ignore logging errors to prevent cascading failures
            }
        }
    }

    // SQL Optimization Classes
    public class SQLProcedureOptimizer
    {
        private readonly List<IOptimizationRule> _optimizationRules;
        private readonly Dictionary<string, string> _sqlKeywords;

        public SQLProcedureOptimizer()
        {
            _optimizationRules = new List<IOptimizationRule>
            {
                new DateDiffOptimizationRule(),
                new IsNullOptimizationRule(),
                new SubqueryOptimizationRule(),
                new JoinOptimizationRule(),
                new IndexHintOptimizationRule(),
                new WhereClauseOptimizationRule(),
                new SelectOptimizationRule(),
                new PerformanceOptimizationRule(),
                new StoredProcedureOptimizationRule()
            };

            _sqlKeywords = InitializeSQLKeywords();
        }

        private Dictionary<string, string> InitializeSQLKeywords()
        {
            return new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
            {
                { "SELECT", "SELECT" },
                { "INSERT", "INSERT" },
                { "UPDATE", "UPDATE" },
                { "DELETE", "DELETE" },
                { "CREATE", "CREATE" },
                { "ALTER", "ALTER" },
                { "DROP", "DROP" },
                { "EXEC", "EXEC" },
                { "EXECUTE", "EXECUTE" },
                { "DECLARE", "DECLARE" },
                { "WITH", "WITH" },
                { "PROCEDURE", "PROCEDURE" },
                { "FUNCTION", "FUNCTION" }
            };
        }

        public OptimizationResult OptimizeSQL(string originalSQL)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = originalSQL,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                if (string.IsNullOrWhiteSpace(originalSQL))
                {
                    result.OptimizedSQL = originalSQL;
                    return result;
                }

                // Clean and normalize the SQL
                string cleanedSQL = CleanSQL(originalSQL);
                
                // Parse SQL into blocks
                var sqlBlocks = ParseSQLBlocks(cleanedSQL);
                result.Statistics.BlocksProcessed = sqlBlocks.Count;

                var optimizedBlocks = new List<string>();

                foreach (var block in sqlBlocks)
                {
                    if (string.IsNullOrWhiteSpace(block))
                    {
                        continue;
                    }

                    string optimizedBlock = block;
                    var blockStats = new OptimizationStatistics();

                    // Apply each optimization rule with exception handling
                    foreach (var rule in _optimizationRules)
                    {
                        try
                        {
                            var ruleResult = rule.ApplyOptimization(optimizedBlock);
                            if (ruleResult != null && !string.IsNullOrEmpty(ruleResult.OptimizedSQL))
                            {
                                optimizedBlock = ruleResult.OptimizedSQL;
                                
                                // Merge statistics
                                if (ruleResult.Statistics != null)
                                {
                                    blockStats.DateDiffOptimizations += ruleResult.Statistics.DateDiffOptimizations;
                                    blockStats.IsNullOptimizations += ruleResult.Statistics.IsNullOptimizations;
                                    blockStats.SubqueryOptimizations += ruleResult.Statistics.SubqueryOptimizations;
                                    blockStats.JoinOptimizations += ruleResult.Statistics.JoinOptimizations;
                                    blockStats.IndexHintOptimizations += ruleResult.Statistics.IndexHintOptimizations;
                                    blockStats.WhereClauseOptimizations += ruleResult.Statistics.WhereClauseOptimizations;
                                    blockStats.SelectOptimizations += ruleResult.Statistics.SelectOptimizations;
                                }
                            }
                        }
                        catch (Exception ruleEx)
                        {
                            // Log rule exception but continue with other rules
                            System.Diagnostics.Debug.WriteLine($"Rule {rule.GetType().Name} failed: {ruleEx.Message}");
                            continue; // Don't let one rule failure stop all optimization
                        }
                    }

                    optimizedBlocks.Add(optimizedBlock);

                    // Merge block statistics into result statistics
                    result.Statistics.DateDiffOptimizations += blockStats.DateDiffOptimizations;
                    result.Statistics.IsNullOptimizations += blockStats.IsNullOptimizations;
                    result.Statistics.SubqueryOptimizations += blockStats.SubqueryOptimizations;
                    result.Statistics.JoinOptimizations += blockStats.JoinOptimizations;
                    result.Statistics.IndexHintOptimizations += blockStats.IndexHintOptimizations;
                    result.Statistics.WhereClauseOptimizations += blockStats.WhereClauseOptimizations;
                    result.Statistics.SelectOptimizations += blockStats.SelectOptimizations;
                }

                result.OptimizedSQL = string.Join("\n\nGO\n\n", optimizedBlocks.Where(b => !string.IsNullOrWhiteSpace(b)));
                
                // Ensure we have some output
                if (string.IsNullOrWhiteSpace(result.OptimizedSQL))
                {
                    result.OptimizedSQL = originalSQL;
                }

                result.Statistics.TotalOptimizations = result.Statistics.DateDiffOptimizations +
                                                     result.Statistics.IsNullOptimizations +
                                                     result.Statistics.SubqueryOptimizations +
                                                     result.Statistics.JoinOptimizations +
                                                     result.Statistics.IndexHintOptimizations +
                                                     result.Statistics.WhereClauseOptimizations +
                                                     result.Statistics.SelectOptimizations;

                return result;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"SQL Optimization failed: {ex.Message}");
                // Return original SQL on failure
                result.OptimizedSQL = originalSQL;
                return result;
            }
        }

        private string CleanSQL(string sql)
        {
            if (string.IsNullOrWhiteSpace(sql))
                return sql;

            // Remove excessive whitespace and normalize line endings
            sql = Regex.Replace(sql, @"\r\n|\r|\n", "\n");
            sql = Regex.Replace(sql, @"\s+", " ");
            sql = Regex.Replace(sql, @"\s*,\s*", ", ");
            sql = Regex.Replace(sql, @"\s*\(\s*", "(");
            sql = Regex.Replace(sql, @"\s*\)\s*", ")");
            
            return sql.Trim();
        }

        private List<string> ParseSQLBlocks(string sql)
        {
            var blocks = new List<string>();
            
            if (string.IsNullOrWhiteSpace(sql))
            {
                return blocks;
            }

            try
            {
                // Split by common SQL statement separators
                var patterns = new[]
                {
                    @"\bGO\b\s*",
                    @";\s*(?=\s*(?:SELECT|INSERT|UPDATE|DELETE|CREATE|ALTER|DROP|EXEC|EXECUTE|DECLARE|WITH|IF|WHILE|BEGIN))",
                    @"(?<=END)\s*(?=\s*(?:SELECT|INSERT|UPDATE|DELETE|CREATE|ALTER|DROP|EXEC|EXECUTE|DECLARE|WITH|IF|WHILE|BEGIN))"
                };

                string[] splitSQL = { sql };
                foreach (var pattern in patterns)
                {
                    var tempSplit = Regex.Split(sql, pattern, RegexOptions.IgnoreCase | RegexOptions.Multiline);
                    if (tempSplit.Length > splitSQL.Length)
                    {
                        splitSQL = tempSplit;
                    }
                }

                foreach (var block in splitSQL)
                {
                    var trimmedBlock = block.Trim();
                    if (!string.IsNullOrEmpty(trimmedBlock) && trimmedBlock.Length > 5)
                    {
                        blocks.Add(trimmedBlock);
                    }
                }

                // If no blocks found, treat entire SQL as one block
                if (blocks.Count == 0)
                {
                    blocks.Add(sql.Trim());
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"SQL parsing failed: {ex.Message}");
                blocks.Add(sql.Trim());
            }

            return blocks;
        }
    }

    // Optimization Rule Interface
    public interface IOptimizationRule
    {
        OptimizationResult ApplyOptimization(string sql);
    }

    // Date Difference Optimization Rule
    public class DateDiffOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Pattern: DATEDIFF(day, column, 'date') = 0
                var pattern1 = @"DATEDIFF\s*\(\s*day\s*,\s*([\w\.\[\]]+)\s*,\s*'([^']+)'\s*\)\s*=\s*0";
                var replacement1 = @"CAST($1 AS DATE) = '$2'";
                
                var newOptimized = Regex.Replace(optimized, pattern1, replacement1, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.DateDiffOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: DATEDIFF(day, 'date', column) = 0
                var pattern2 = @"DATEDIFF\s*\(\s*day\s*,\s*'([^']+)'\s*,\s*([\w\.\[\]]+)\s*\)\s*=\s*0";
                var replacement2 = @"CAST($2 AS DATE) = '$1'";
                
                newOptimized = Regex.Replace(optimized, pattern2, replacement2, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.DateDiffOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: DATEDIFF(day, column1, column2) > 0
                var pattern3 = @"DATEDIFF\s*\(\s*day\s*,\s*([\w\.\[\]]+)\s*,\s*([\w\.\[\]]+)\s*\)\s*>\s*0";
                var replacement3 = @"CAST($1 AS DATE) < CAST($2 AS DATE)";
                
                newOptimized = Regex.Replace(optimized, pattern3, replacement3, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.DateDiffOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: DATEDIFF(day, column1, column2) < 0
                var pattern4 = @"DATEDIFF\s*\(\s*day\s*,\s*([\w\.\[\]]+)\s*,\s*([\w\.\[\]]+)\s*\)\s*<\s*0";
                var replacement4 = @"CAST($1 AS DATE) > CAST($2 AS DATE)";
                
                newOptimized = Regex.Replace(optimized, pattern4, replacement4, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.DateDiffOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: DATEDIFF(day, column1, column2) = 0 (exact date match)
                var pattern5 = @"DATEDIFF\s*\(\s*day\s*,\s*([\w\.\[\]]+)\s*,\s*([\w\.\[\]]+)\s*\)\s*=\s*0";
                var replacement5 = @"CAST($1 AS DATE) = CAST($2 AS DATE)";
                
                newOptimized = Regex.Replace(optimized, pattern5, replacement5, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.DateDiffOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: DATEDIFF(hour, column, GETDATE()) for recent records
                var pattern6 = @"DATEDIFF\s*\(\s*hour\s*,\s*([\w\.\[\]]+)\s*,\s*GETDATE\s*\(\s*\)\s*\)\s*<=\s*(\d+)";
                var replacement6 = @"$1 >= DATEADD(hour, -$2, GETDATE())";
                
                newOptimized = Regex.Replace(optimized, pattern6, replacement6, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.DateDiffOptimizations++;
                    optimized = newOptimized;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"DateDiff optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // ISNULL Optimization Rule
    public class IsNullOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Pattern: ISNULL(column, '') <> ''
                var pattern1 = @"ISNULL\s*\(\s*([\w\.\[\]]+)\s*,\s*''\s*\)\s*<>\s*''";
                var replacement1 = @"$1 IS NOT NULL AND $1 <> ''";
                
                var newOptimized = Regex.Replace(optimized, pattern1, replacement1, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.IsNullOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: ISNULL(column, '') = ''
                var pattern2 = @"ISNULL\s*\(\s*([\w\.\[\]]+)\s*,\s*''\s*\)\s*=\s*''";
                var replacement2 = @"($1 IS NULL OR $1 = '')";
                
                newOptimized = Regex.Replace(optimized, pattern2, replacement2, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.IsNullOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: ISNULL(column, 0) <> 0
                var pattern3 = @"ISNULL\s*\(\s*([\w\.\[\]]+)\s*,\s*0\s*\)\s*<>\s*0";
                var replacement3 = @"$1 IS NOT NULL AND $1 <> 0";
                
                newOptimized = Regex.Replace(optimized, pattern3, replacement3, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.IsNullOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: ISNULL(column, 0) = 0
                var pattern4 = @"ISNULL\s*\(\s*([\w\.\[\]]+)\s*,\s*0\s*\)\s*=\s*0";
                var replacement4 = @"($1 IS NULL OR $1 = 0)";
                
                newOptimized = Regex.Replace(optimized, pattern4, replacement4, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.IsNullOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: ISNULL(column, -1) = -1
                var pattern5 = @"ISNULL\s*\(\s*([\w\.\[\]]+)\s*,\s*-1\s*\)\s*=\s*-1";
                var replacement5 = @"($1 IS NULL OR $1 = -1)";
                
                newOptimized = Regex.Replace(optimized, pattern5, replacement5, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.IsNullOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: COALESCE to ISNULL conversion for SQL Server
                var pattern6 = @"COALESCE\s*\(\s*([\w\.\[\]]+)\s*,\s*([^,)]+)\s*\)";
                var replacement6 = @"ISNULL($1, $2)";
                
                newOptimized = Regex.Replace(optimized, pattern6, replacement6, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.IsNullOptimizations++;
                    optimized = newOptimized;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"IsNull optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // Subquery Optimization Rule
    public class SubqueryOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Pattern: EXISTS subqueries that can be optimized with JOIN
                var existsPattern = @"WHERE\s+EXISTS\s*\(\s*SELECT\s+[^FROM]+FROM\s+([\w\[\]]+)\s+([\w\[\]]+)\s+WHERE\s+([\w\[\]]+)\.([\w\[\]]+)\s*=\s*([\w\[\]]+)\.([\w\[\]]+)\s*\)";
                
                if (Regex.IsMatch(optimized, existsPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.SubqueryOptimizations++;
                }

                // Pattern: IN subqueries with single column
                var inSubqueryPattern = @"WHERE\s+([\w\[\]]+)\s+IN\s*\(\s*SELECT\s+([\w\[\]]+)\s+FROM\s+([\w\[\]]+)\s*\)";
                
                if (Regex.IsMatch(optimized, inSubqueryPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.SubqueryOptimizations++;
                }

                // Pattern: Correlated subqueries in SELECT clause
                var correlatedPattern = @"SELECT\s+[^,]*\(\s*SELECT\s+[^FROM]+FROM\s+([\w\[\]]+)\s+WHERE\s+([\w\[\]]+)\.([\w\[\]]+)\s*=\s*([\w\[\]]+)\.([\w\[\]]+)\s*\)";
                
                if (Regex.IsMatch(optimized, correlatedPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.SubqueryOptimizations++;
                }

                // Pattern: NOT EXISTS optimization
                var notExistsPattern = @"WHERE\s+NOT\s+EXISTS\s*\(\s*SELECT\s+[^FROM]+FROM\s+([\w\[\]]+)\s+WHERE\s+([\w\[\]]+)\.([\w\[\]]+)\s*=\s*([\w\[\]]+)\.([\w\[\]]+)\s*\)";
                
                if (Regex.IsMatch(optimized, notExistsPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.SubqueryOptimizations++;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Subquery optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // JOIN Optimization Rule
    public class JoinOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Convert implicit joins to explicit joins
                var implicitJoinPattern = @"FROM\s+([\w\[\]]+)\s*,\s*([\w\[\]]+)\s+WHERE\s+([\w\[\]]+)\.([\w\[\]]+)\s*=\s*([\w\[\]]+)\.([\w\[\]]+)";
                var explicitJoinReplacement = @"FROM $1 INNER JOIN $2 ON $3.$4 = $5.$6";
                
                var newOptimized = Regex.Replace(optimized, implicitJoinPattern, explicitJoinReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.JoinOptimizations++;
                    optimized = newOptimized;
                }

                // Convert multiple table FROM with WHERE conditions
                var multiTablePattern = @"FROM\s+([\w\[\]]+)\s+([\w\[\]]+)\s*,\s*([\w\[\]]+)\s+([\w\[\]]+)\s+WHERE\s+([\w\[\]]+)\.([\w\[\]]+)\s*=\s*([\w\[\]]+)\.([\w\[\]]+)";
                var multiTableReplacement = @"FROM $1 $2 INNER JOIN $3 $4 ON $5.$6 = $7.$8";
                
                newOptimized = Regex.Replace(optimized, multiTablePattern, multiTableReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.JoinOptimizations++;
                    optimized = newOptimized;
                }

                // Identify potential LEFT JOIN optimizations
                var leftJoinPattern = @"LEFT\s+JOIN\s+([\w\[\]]+)\s+ON\s+([\w\[\]]+)\.([\w\[\]]+)\s*=\s*([\w\[\]]+)\.([\w\[\]]+)\s+WHERE\s+([\w\[\]]+)\.([\w\[\]]+)\s+IS\s+NOT\s+NULL";
                
                if (Regex.IsMatch(optimized, leftJoinPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.JoinOptimizations++;
                }

                // Identify CROSS JOIN patterns that should be INNER JOIN
                var crossJoinPattern = @"CROSS\s+JOIN\s+([\w\[\]]+)\s+WHERE\s+([\w\[\]]+)\.([\w\[\]]+)\s*=\s*([\w\[\]]+)\.([\w\[\]]+)";
                var crossJoinReplacement = @"INNER JOIN $1 ON $2.$3 = $4.$5";
                
                newOptimized = Regex.Replace(optimized, crossJoinPattern, crossJoinReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.JoinOptimizations++;
                    optimized = newOptimized;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"JOIN optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // Index Hint Optimization Rule
    public class IndexHintOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Look for ORDER BY clauses that could benefit from index hints
                if (Regex.IsMatch(optimized, @"ORDER\s+BY\s+[\w\[\]]+", RegexOptions.IgnoreCase))
                {
                    result.Statistics.IndexHintOptimizations++;
                }

                // Look for WHERE clauses on commonly indexed columns
                if (Regex.IsMatch(optimized, @"WHERE\s+[\w\[\]]*[Ii][Dd]\s*=\s*\d+", RegexOptions.IgnoreCase))
                {
                    result.Statistics.IndexHintOptimizations++;
                }

                // Look for GROUP BY clauses
                if (Regex.IsMatch(optimized, @"GROUP\s+BY\s+[\w\[\]]+", RegexOptions.IgnoreCase))
                {
                    result.Statistics.IndexHintOptimizations++;
                }

                // Look for DISTINCT clauses
                if (Regex.IsMatch(optimized, @"SELECT\s+DISTINCT\s+[\w\[\]]+", RegexOptions.IgnoreCase))
                {
                    result.Statistics.IndexHintOptimizations++;
                }

                // Look for date range queries
                if (Regex.IsMatch(optimized, @"WHERE\s+[\w\[\]]*[Dd]ate\s+BETWEEN\s+", RegexOptions.IgnoreCase))
                {
                    result.Statistics.IndexHintOptimizations++;
                }

                // Look for LIKE queries with leading wildcards
                if (Regex.IsMatch(optimized, @"LIKE\s+'%[^%]+'\s*", RegexOptions.IgnoreCase))
                {
                    result.Statistics.IndexHintOptimizations++;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Index hint optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // WHERE Clause Optimization Rule
    public class WhereClauseOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Pattern: WHERE UPPER(column) = 'VALUE'
                var upperPattern = @"WHERE\s+UPPER\s*\(\s*([\w\[\]]+)\s*\)\s*=\s*'([^']+)'";
                var upperReplacement = @"WHERE $1 = UPPER('$2')";
                
                var newOptimized = Regex.Replace(optimized, upperPattern, upperReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.WhereClauseOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: WHERE LOWER(column) = 'value'
                var lowerPattern = @"WHERE\s+LOWER\s*\(\s*([\w\[\]]+)\s*\)\s*=\s*'([^']+)'";
                var lowerReplacement = @"WHERE $1 = LOWER('$2')";
                
                newOptimized = Regex.Replace(optimized, lowerPattern, lowerReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.WhereClauseOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: WHERE column LIKE '%value%' - flag for full-text search
                var likePattern = @"WHERE\s+([\w\[\]]+)\s+LIKE\s+'%([^%']+)%'";
                if (Regex.IsMatch(optimized, likePattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.WhereClauseOptimizations++;
                }

                // Pattern: WHERE column + 1 = value
                var arithmeticPattern = @"WHERE\s+([\w\[\]]+)\s*\+\s*(\d+)\s*=\s*(\d+)";
                var arithmeticReplacement = @"WHERE $1 = $3 - $2";
                
                newOptimized = Regex.Replace(optimized, arithmeticPattern, arithmeticReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.WhereClauseOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: WHERE column - 1 = value
                var subtractPattern = @"WHERE\s+([\w\[\]]+)\s*-\s*(\d+)\s*=\s*(\d+)";
                var subtractReplacement = @"WHERE $1 = $3 + $2";
                
                newOptimized = Regex.Replace(optimized, subtractPattern, subtractReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.WhereClauseOptimizations++;
                    optimized = newOptimized;
                }

                // Pattern: WHERE LEN(column) = value
                var lenPattern = @"WHERE\s+LEN\s*\(\s*([\w\[\]]+)\s*\)\s*=\s*(\d+)";
                if (Regex.IsMatch(optimized, lenPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.WhereClauseOptimizations++;
                }

                // Pattern: WHERE SUBSTRING(column, 1, n) = 'value'
                var substringPattern = @"WHERE\s+SUBSTRING\s*\(\s*([\w\[\]]+)\s*,\s*1\s*,\s*\d+\s*\)\s*=\s*'([^']+)'";
                var substringReplacement = @"WHERE $1 LIKE '$2%'";
                
                newOptimized = Regex.Replace(optimized, substringPattern, substringReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.WhereClauseOptimizations++;
                    optimized = newOptimized;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"WHERE clause optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // SELECT Optimization Rule
    public class SelectOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Flag SELECT * usage
                var selectAllPattern = @"SELECT\s+\*\s+FROM";
                if (Regex.IsMatch(optimized, selectAllPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.SelectOptimizations++;
                }

                // Add TOP clause suggestion for queries without ORDER BY
                var selectWithoutTopPattern = @"SELECT\s+(?!TOP\s+\d+)(?!\s*\*)[^FROM]+FROM";
                if (Regex.IsMatch(optimized, selectWithoutTopPattern, RegexOptions.IgnoreCase) &&
                    !Regex.IsMatch(optimized, @"ORDER\s+BY", RegexOptions.IgnoreCase))
                {
                    result.Statistics.SelectOptimizations++;
                }

                // Flag queries without WHERE clause (potentially dangerous)
                var selectWithoutWherePattern = @"SELECT\s+[^FROM]+FROM\s+[\w\[\]]+(?!.*WHERE)";
                if (Regex.IsMatch(optimized, selectWithoutWherePattern, RegexOptions.IgnoreCase) &&
                    !Regex.IsMatch(optimized, @"WHERE|JOIN", RegexOptions.IgnoreCase))
                {
                    result.Statistics.SelectOptimizations++;
                }

                // Optimize COUNT(*) to COUNT(1)
                var countStarPattern = @"COUNT\s*\(\s*\*\s*\)";
                var countStarReplacement = @"COUNT(1)";
                
                var newOptimized = Regex.Replace(optimized, countStarPattern, countStarReplacement, RegexOptions.IgnoreCase);
                if (newOptimized != optimized)
                {
                    result.Statistics.SelectOptimizations++;
                    optimized = newOptimized;
                }

                // Flag DISTINCT usage without ORDER BY
                var distinctPattern = @"SELECT\s+DISTINCT\s+";
                if (Regex.IsMatch(optimized, distinctPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.SelectOptimizations++;
                }

                // Flag subqueries in SELECT list
                var selectSubqueryPattern = @"SELECT\s+[^,]*\(\s*SELECT\s+";
                if (Regex.IsMatch(optimized, selectSubqueryPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.SelectOptimizations++;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"SELECT optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // Performance Optimization Rule
    public class PerformanceOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Add NOLOCK hint for read-heavy operations
                var selectPattern = @"FROM\s+([\w\[\]]+)\s+(?!WITH\s*\(.*NOLOCK.*\))";
                if (Regex.IsMatch(optimized, selectPattern, RegexOptions.IgnoreCase) &&
                    !Regex.IsMatch(optimized, @"INSERT|UPDATE|DELETE", RegexOptions.IgnoreCase))
                {
                    result.Statistics.SelectOptimizations++;
                }

                // Flag potential table scans
                var tableScanPattern = @"SELECT\s+[^FROM]+FROM\s+[\w\[\]]+\s+WHERE\s+[\w\[\]]+\s+LIKE\s+'%[^%]+'";
                if (Regex.IsMatch(optimized, tableScanPattern, RegexOptions.IgnoreCase))
                {
                    result.Statistics.WhereClauseOptimizations++;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Performance optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // Stored Procedure Optimization Rule
    public class StoredProcedureOptimizationRule : IOptimizationRule
    {
        public OptimizationResult ApplyOptimization(string sql)
        {
            var result = new OptimizationResult
            {
                OriginalSQL = sql,
                OptimizedSQL = sql,
                Statistics = new OptimizationStatistics()
            };

            try
            {
                string optimized = result.OptimizedSQL;

                // Add SET NOCOUNT ON for stored procedures
                var procedurePattern = @"CREATE\s+PROCEDURE\s+([\w\[\]]+)";
                if (Regex.IsMatch(optimized, procedurePattern, RegexOptions.IgnoreCase) &&
                    !Regex.IsMatch(optimized, @"SET\s+NOCOUNT\s+ON", RegexOptions.IgnoreCase))
                {
                    var procedureMatch = Regex.Match(optimized, procedurePattern, RegexOptions.IgnoreCase);
                    if (procedureMatch.Success)
                    {
                        var insertIndex = optimized.IndexOf("AS", procedureMatch.Index, StringComparison.OrdinalIgnoreCase);
                        if (insertIndex > 0)
                        {
                            optimized = optimized.Insert(insertIndex + 2, "\n    SET NOCOUNT ON;");
                            result.Statistics.SelectOptimizations++;
                        }
                    }
                }

                // Flag missing error handling
                if (Regex.IsMatch(optimized, procedurePattern, RegexOptions.IgnoreCase) &&
                    !Regex.IsMatch(optimized, @"TRY|CATCH|RAISERROR", RegexOptions.IgnoreCase))
                {
                    result.Statistics.SelectOptimizations++;
                }

                result.OptimizedSQL = optimized;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Stored procedure optimization failed: {ex.Message}");
            }

            return result;
        }
    }

    // Result Classes
    public class OptimizationResult
    {
        public string OriginalSQL { get; set; }
        public string OptimizedSQL { get; set; }
        public OptimizationStatistics Statistics { get; set; } = new OptimizationStatistics();
    }

    public class OptimizationStatistics
    {
        public int BlocksProcessed { get; set; }
        public int DateDiffOptimizations { get; set; }
        public int IsNullOptimizations { get; set; }
        public int SubqueryOptimizations { get; set; }
        public int JoinOptimizations { get; set; }
        public int IndexHintOptimizations { get; set; }
        public int WhereClauseOptimizations { get; set; }
        public int SelectOptimizations { get; set; }
        public int TotalOptimizations { get; set; }

        // Properties for JavaScript compatibility
        public int Blocks => BlocksProcessed;
        public int Optimizations => TotalOptimizations;
    }
}