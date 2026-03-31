using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.Services;
using WorkTree.Modules;

namespace WorkTree.Pages
{
    public partial class GitServices : SecurePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        #region Helpers

        private static string[] GetUserData()
        {
            string userData = ((FormsIdentity)HttpContext.Current.User.Identity).Ticket.UserData;
            return userData.Split('|');
        }

        private static int GetEmployeeId()
        {
            return int.Parse(GetUserData()[0]);
        }

        private static string GetUserRole()
        {
            var data = GetUserData();
            return data.Length > 2 ? data[2] : "";
        }

        /// <summary>
        /// Executes a git command in the specified directory.
        /// Returns (exitCode, stdout, stderr).
        /// </summary>
        private static GitResult RunGit(string workDir, string arguments, int timeoutMs = 60000)
        {
            // Security: reject shell injection characters in arguments
            // Note: single | is safe since we call git.exe directly (not via shell)
            if (arguments.Contains("&&") || arguments.Contains("||") ||
                arguments.Contains(";") || arguments.Contains("`") ||
                arguments.Contains("$("))
            {
                return new GitResult { ExitCode = -1, Error = "Invalid characters in command" };
            }

            try
            {
                // Find git executable - try common locations
                string gitExe = "git";
                string[] gitPaths = new[]
                {
                    @"C:\Program Files\Git\bin\git.exe",
                    @"C:\Program Files (x86)\Git\bin\git.exe",
                    @"C:\Program Files\Git\cmd\git.exe",
                    @"C:\Program Files (x86)\Git\cmd\git.exe"
                };

                foreach (var gp in gitPaths)
                {
                    if (File.Exists(gp))
                    {
                        gitExe = gp;
                        break;
                    }
                }

                var psi = new ProcessStartInfo
                {
                    FileName = gitExe,
                    Arguments = arguments,
                    WorkingDirectory = workDir,
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true,
                    StandardOutputEncoding = System.Text.Encoding.UTF8,
                    StandardErrorEncoding = System.Text.Encoding.UTF8
                };

                // Set HOME so git finds .ssh and .gitconfig
                string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                psi.EnvironmentVariables["HOME"] = userProfile;
                psi.EnvironmentVariables["USERPROFILE"] = userProfile;

                using (var process = Process.Start(psi))
                {
                    // Read output and error asynchronously to avoid deadlock
                    string output = process.StandardOutput.ReadToEnd();
                    string error = process.StandardError.ReadToEnd();

                    bool finished = process.WaitForExit(timeoutMs);
                    if (!finished)
                    {
                        process.Kill();
                        return new GitResult { ExitCode = -1, Error = "Command timed out" };
                    }

                    return new GitResult
                    {
                        ExitCode = process.ExitCode,
                        Output = output,
                        Error = error
                    };
                }
            }
            catch (Exception ex)
            {
                return new GitResult { ExitCode = -1, Error = "Git error: " + ex.Message };
            }
        }

        /// <summary>
        /// Executes a generic process (for builds etc.)
        /// </summary>
        private static GitResult RunProcess(string fileName, string arguments, string workDir, int timeoutMs = 300000)
        {
            try
            {
                var psi = new ProcessStartInfo
                {
                    FileName = fileName,
                    Arguments = arguments,
                    WorkingDirectory = workDir,
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true,
                    StandardOutputEncoding = System.Text.Encoding.UTF8,
                    StandardErrorEncoding = System.Text.Encoding.UTF8
                };

                // Set HOME so tools like gh find their config
                string home = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                if (!string.IsNullOrEmpty(home))
                {
                    psi.EnvironmentVariables["HOME"] = home;
                    psi.EnvironmentVariables["USERPROFILE"] = home;
                }

                // Set GH_TOKEN and ensure git is in PATH for gh CLI
                if (fileName.Contains("gh"))
                {
                    string token = GetGhToken();
                    if (!string.IsNullOrEmpty(token))
                        psi.EnvironmentVariables["GH_TOKEN"] = token;

                    // gh needs git in PATH
                    string currentPath = psi.EnvironmentVariables["PATH"] ?? "";
                    string gitBinDir = @"C:\Program Files\Git\bin";
                    if (!currentPath.Contains(gitBinDir))
                        psi.EnvironmentVariables["PATH"] = gitBinDir + ";" + @"C:\Program Files\Git\cmd" + ";" + currentPath;
                }

                using (var process = Process.Start(psi))
                {
                    string output = process.StandardOutput.ReadToEnd();
                    string error = process.StandardError.ReadToEnd();

                    bool finished = process.WaitForExit(timeoutMs);
                    if (!finished)
                    {
                        process.Kill();
                        return new GitResult { ExitCode = -1, Error = "Build timed out (5 min limit)" };
                    }

                    return new GitResult
                    {
                        ExitCode = process.ExitCode,
                        Output = output,
                        Error = error
                    };
                }
            }
            catch (Exception ex)
            {
                return new GitResult { ExitCode = -1, Error = ex.Message };
            }
        }

        private static string ValidateAndNormalizePath(string path)
        {
            if (string.IsNullOrWhiteSpace(path))
                return null;

            path = path.Trim().Trim('"');

            // Security: block path traversal
            if (path.Contains(".."))
                return null;

            if (!Directory.Exists(path))
                return null;

            return Path.GetFullPath(path);
        }

        /// <summary>
        /// Gets the GH_TOKEN by running gh auth token, cached for the app lifetime
        /// </summary>
        private static string _ghToken;
        private static string GetGhToken()
        {
            if (_ghToken != null) return _ghToken;
            try
            {
                string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                if (string.IsNullOrEmpty(userProfile))
                    userProfile = @"C:\Users\" + Environment.UserName;

                // Read token from file (most reliable from IIS context)
                string tokenFile = Path.Combine(userProfile, ".gh-token");
                if (File.Exists(tokenFile))
                {
                    string token = File.ReadAllText(tokenFile).Trim();
                    if (token.StartsWith("gho") || token.StartsWith("ghp"))
                    {
                        _ghToken = token;
                        return _ghToken;
                    }
                }

                _ghToken = "";
                return _ghToken;
            }
            catch { _ghToken = ""; return ""; }
        }

        /// <summary>
        /// Finds the gh CLI executable, checking common locations
        /// </summary>
        private static string FindGhExe()
        {
            string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
            if (string.IsNullOrEmpty(userProfile))
                userProfile = @"C:\Users\" + Environment.UserName;

            string[] ghPaths = new[]
            {
                Path.Combine(userProfile, "gh-cli", "bin", "gh.exe"),
                @"C:\Users\adith\gh-cli\bin\gh.exe",
                @"C:\Program Files\GitHub CLI\gh.exe",
                @"C:\Program Files (x86)\GitHub CLI\gh.exe",
                @"C:\ProgramData\chocolatey\bin\gh.exe",
                "gh"
            };

            foreach (var p in ghPaths)
            {
                if (p == "gh") return p; // PATH fallback
                if (File.Exists(p)) return p;
            }
            return "gh";
        }

        /// <summary>
        /// Sets core.sshCommand in .git/config via git config --local so SSH works from IIS.
        /// Uses 8.3 short path to avoid space-in-path issues.
        /// </summary>
        private static string ConfigureSshForRepo(string repoPath, string customKeyPath = null)
        {
            try
            {
                string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                string sshDir = Path.Combine(userProfile, ".ssh");

                // Find SSH key — use custom key if provided, otherwise auto-detect
                string sshKey = "";
                if (!string.IsNullOrWhiteSpace(customKeyPath))
                {
                    customKeyPath = customKeyPath.Trim().Trim('"');
                    if (File.Exists(customKeyPath))
                        sshKey = customKeyPath.Replace("\\", "/");
                }

                if (string.IsNullOrEmpty(sshKey) && Directory.Exists(sshDir))
                {
                    string[] keyNames = { "id_ed25519", "id_rsa", "id_ecdsa" };
                    foreach (var kn in keyNames)
                    {
                        string kp = Path.Combine(sshDir, kn);
                        if (File.Exists(kp)) { sshKey = kp.Replace("\\", "/"); break; }
                    }
                }

                if (string.IsNullOrEmpty(sshKey))
                    return "No SSH key found";

                string gitSshExe = @"C:\Program Files\Git\usr\bin\ssh.exe";
                if (!File.Exists(gitSshExe))
                    return "Git SSH not found";

                // Use 8.3 short path to avoid space issues
                string gitSshShort = @"C:\PROGRA~1\Git\usr\bin\ssh.exe";
                string sshCommand = gitSshShort.Replace("\\", "/") + " -o StrictHostKeyChecking=accept-new -i " + sshKey;

                // Find git executable
                string gitExe = "git";
                string[] gitPaths = new[]
                {
                    @"C:\Program Files\Git\bin\git.exe",
                    @"C:\Program Files (x86)\Git\bin\git.exe",
                    @"C:\Program Files\Git\cmd\git.exe"
                };
                foreach (var gp in gitPaths)
                {
                    if (File.Exists(gp)) { gitExe = gp; break; }
                }

                // Use git config --local to set sshCommand (most reliable)
                var psi = new ProcessStartInfo
                {
                    FileName = gitExe,
                    Arguments = "config --local core.sshCommand \"" + sshCommand + "\"",
                    WorkingDirectory = repoPath,
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true
                };
                psi.EnvironmentVariables["HOME"] = userProfile;

                using (var process = Process.Start(psi))
                {
                    process.WaitForExit(5000);
                    if (process.ExitCode == 0)
                        return "SSH configured: " + sshKey;
                    return "Config failed: " + process.StandardError.ReadToEnd();
                }
            }
            catch (Exception ex)
            {
                return "Error: " + ex.Message;
            }
        }

        #endregion

        #region WebMethods

        /// <summary>
        /// Validates a path and checks if it's a git repository
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object ConnectRepository(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid or non-existent path" };

                string gitDir = Path.Combine(normPath, ".git");
                bool isRepo = Directory.Exists(gitDir);

                string repoName = new DirectoryInfo(normPath).Name;

                // Get remote URL if it's a repo
                string remoteUrl = "";
                string currentBranch = "";
                string remoteName = "";
                if (isRepo)
                {
                    // Get first available remote name (could be origin, upstream, or anything)
                    var remotesResult = RunGit(normPath, "remote");
                    if (remotesResult.ExitCode == 0 && !string.IsNullOrWhiteSpace(remotesResult.Output))
                    {
                        remoteName = remotesResult.Output.Split(new[] { '\n', '\r' }, StringSplitOptions.RemoveEmptyEntries).FirstOrDefault() ?? "";
                    }

                    // Get URL for the detected remote
                    if (!string.IsNullOrEmpty(remoteName))
                    {
                        var remoteResult = RunGit(normPath, "remote get-url " + remoteName);
                        remoteUrl = remoteResult.ExitCode == 0 ? remoteResult.Output.Trim() : "";
                    }

                    var branchResult = RunGit(normPath, "rev-parse --abbrev-ref HEAD");
                    currentBranch = branchResult.ExitCode == 0 ? branchResult.Output.Trim() : "";

                    // Auto-configure SSH for this repo so push/pull works from IIS
                    string sshResult = ConfigureSshForRepo(normPath);
                    System.Diagnostics.Debug.WriteLine("SSH config result: " + sshResult);
                }

                return new
                {
                    success = true,
                    isRepo = isRepo,
                    path = normPath,
                    repoName = repoName,
                    remoteName = remoteName,
                    remoteUrl = remoteUrl,
                    currentBranch = currentBranch
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Initialize a new git repository
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitInit(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var result = RunGit(normPath, "init");
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.Output + result.Error,
                    error = result.ExitCode != 0 ? result.Error : ""
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Get git status (parsed)
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetGitStatus(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var result = RunGit(normPath, "status --porcelain -u");
                if (result.ExitCode != 0)
                    return new { success = false, error = result.Error };

                var files = new List<object>();
                foreach (string line in result.Output.Split(new[] { '\n', '\r' }, StringSplitOptions.RemoveEmptyEntries))
                {
                    if (line.Length < 3) continue;

                    string indexStatus = line[0].ToString();
                    string workStatus = line[1].ToString();
                    string fileName = line.Substring(3).Trim();

                    // Determine file category
                    string category;
                    if (indexStatus == "?" && workStatus == "?")
                        category = "untracked";
                    else if (indexStatus != " " && indexStatus != "?")
                        category = "staged";
                    else
                        category = "modified";

                    string statusText;
                    string raw = (indexStatus + workStatus).Trim();
                    switch (raw)
                    {
                        case "??": statusText = "Untracked"; break;
                        case "A": statusText = "Added"; break;
                        case "M": statusText = "Modified (staged)"; break;
                        case "D": statusText = "Deleted (staged)"; break;
                        case "R": statusText = "Renamed"; break;
                        default:
                            if (workStatus == "M") statusText = "Modified";
                            else if (workStatus == "D") statusText = "Deleted";
                            else statusText = raw;
                            break;
                    }

                    files.Add(new
                    {
                        file = fileName,
                        indexStatus = indexStatus,
                        workStatus = workStatus,
                        category = category,
                        statusText = statusText
                    });
                }

                // Get branch info
                var branchResult = RunGit(normPath, "rev-parse --abbrev-ref HEAD");
                string branch = branchResult.ExitCode == 0 ? branchResult.Output.Trim() : "unknown";

                // Get ahead/behind counts
                var aheadBehind = RunGit(normPath, "rev-list --left-right --count HEAD...@{upstream}");
                int ahead = 0, behind = 0;
                if (aheadBehind.ExitCode == 0)
                {
                    var parts = aheadBehind.Output.Trim().Split('\t');
                    if (parts.Length == 2)
                    {
                        int.TryParse(parts[0], out ahead);
                        int.TryParse(parts[1], out behind);
                    }
                }

                return new
                {
                    success = true,
                    branch = branch,
                    ahead = ahead,
                    behind = behind,
                    files = files,
                    staged = files.Count(f => ((dynamic)f).category == "staged"),
                    modified = files.Count(f => ((dynamic)f).category == "modified"),
                    untracked = files.Count(f => ((dynamic)f).category == "untracked")
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Get all branches (local + remote)
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetBranches(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var localResult = RunGit(normPath, "branch --format=%(refname:short)");
                var remoteResult = RunGit(normPath, "branch -r --format=%(refname:short)");
                var currentResult = RunGit(normPath, "rev-parse --abbrev-ref HEAD");

                var localBranches = localResult.ExitCode == 0
                    ? localResult.Output.Split(new[] { '\n', '\r' }, StringSplitOptions.RemoveEmptyEntries).ToList()
                    : new List<string>();

                var remoteBranches = remoteResult.ExitCode == 0
                    ? remoteResult.Output.Split(new[] { '\n', '\r' }, StringSplitOptions.RemoveEmptyEntries).ToList()
                    : new List<string>();

                string current = currentResult.ExitCode == 0 ? currentResult.Output.Trim() : "";

                return new
                {
                    success = true,
                    current = current,
                    local = localBranches,
                    remote = remoteBranches
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Stage specific files
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitStage(string path, List<string> files)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (files == null || files.Count == 0)
                    return new { success = false, error = "No files specified" };

                // Stage files one at a time for safety
                var errors = new List<string>();
                foreach (var file in files)
                {
                    // Security: validate filename
                    if (file.Contains("..") || file.Contains("&&"))
                    {
                        errors.Add("Skipped unsafe filename: " + file);
                        continue;
                    }

                    var result = RunGit(normPath, "add \"" + file + "\"");
                    if (result.ExitCode != 0)
                        errors.Add(file + ": " + result.Error.Trim());
                }

                return new
                {
                    success = errors.Count == 0,
                    output = errors.Count == 0 ? "Files staged successfully" : "Some files had errors",
                    errors = errors
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Unstage specific files
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitUnstage(string path, List<string> files)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                foreach (var file in files)
                {
                    if (file.Contains("..")) continue;
                    RunGit(normPath, "reset HEAD \"" + file + "\"");
                }

                return new { success = true, output = "Files unstaged" };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Stage all files
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitStageAll(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var result = RunGit(normPath, "add -A");
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.ExitCode == 0 ? "All files staged" : result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Commit staged changes
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitCommit(string path, string message)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(message))
                    return new { success = false, error = "Commit message is required" };

                // Escape double quotes in message
                message = message.Replace("\"", "\\\"");

                var result = RunGit(normPath, "commit -m \"" + message + "\"");
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.ExitCode == 0 ? result.Output : result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Pull from remote
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitPull(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var result = RunGit(normPath, "pull", 120000);
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.Output + (result.ExitCode != 0 ? "\n" + result.Error : "")
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Push to remote
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitPush(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var result = RunGit(normPath, "push", 120000);
                // Git push outputs to stderr even on success
                string output = result.Output;
                if (string.IsNullOrEmpty(output)) output = result.Error;

                return new
                {
                    success = result.ExitCode == 0,
                    output = output
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Fetch from remote
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitFetch(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var result = RunGit(normPath, "fetch --all", 120000);
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.Output + result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Checkout a branch
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitCheckout(string path, string branch)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(branch))
                    return new { success = false, error = "Branch name required" };

                // Sanitize branch name
                branch = branch.Trim();
                if (branch.Contains(" ") || branch.Contains("..") || branch.Contains("~"))
                    return new { success = false, error = "Invalid branch name" };

                var result = RunGit(normPath, "checkout " + branch);
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.ExitCode == 0 ? "Switched to " + branch : result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Create a new branch and switch to it
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitCreateBranch(string path, string branchName)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(branchName))
                    return new { success = false, error = "Branch name required" };

                branchName = branchName.Trim();
                if (branchName.Contains(" ") || branchName.Contains("..") || branchName.Contains("~"))
                    return new { success = false, error = "Invalid branch name" };

                var result = RunGit(normPath, "checkout -b " + branchName);
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.ExitCode == 0 ? "Created and switched to " + branchName : result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Git stash / stash pop
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitStash(string path, string action)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                string args;
                switch (action)
                {
                    case "push": args = "stash push -m \"Stashed from WorkTree\""; break;
                    case "pop": args = "stash pop"; break;
                    case "list": args = "stash list"; break;
                    default: return new { success = false, error = "Invalid stash action" };
                }

                var result = RunGit(normPath, args);
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.Output + (result.ExitCode != 0 ? "\n" + result.Error : "")
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Get recent commit log
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetGitLog(string path, int count = 20)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (count < 1) count = 20;
                if (count > 100) count = 100;

                var result = RunGit(normPath,
                    "log --pretty=format:\"%H|%h|%an|%ae|%ar|%s\" -n " + count);

                if (result.ExitCode != 0)
                    return new { success = false, error = result.Error };

                var commits = new List<object>();
                foreach (string line in result.Output.Split(new[] { '\n' }, StringSplitOptions.RemoveEmptyEntries))
                {
                    var parts = line.Split(new[] { '|' }, 6);
                    if (parts.Length >= 6)
                    {
                        commits.Add(new
                        {
                            hash = parts[0],
                            shortHash = parts[1],
                            author = parts[2],
                            email = parts[3],
                            relativeDate = parts[4],
                            message = parts[5]
                        });
                    }
                }

                return new { success = true, commits = commits };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Get diff for a specific file
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetGitDiff(string path, string file, bool staged)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrEmpty(file) || file.Contains(".."))
                    return new { success = false, error = "Invalid file" };

                string args = staged ? "diff --cached \"" + file + "\"" : "diff \"" + file + "\"";
                var result = RunGit(normPath, args);

                return new
                {
                    success = true,
                    diff = result.Output,
                    error = result.ExitCode != 0 ? result.Error : ""
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Discard changes in a file
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitDiscardFile(string path, string file)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrEmpty(file) || file.Contains(".."))
                    return new { success = false, error = "Invalid file" };

                var result = RunGit(normPath, "checkout -- \"" + file + "\"");
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.ExitCode == 0 ? "Discarded changes in " + file : result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Add a remote
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitAddRemote(string path, string url)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(url))
                    return new { success = false, error = "Remote URL required" };

                var result = RunGit(normPath, "remote add origin \"" + url.Trim() + "\"");
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.ExitCode == 0 ? "Remote 'origin' added" : result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Clone a repository
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GitClone(string parentPath, string url)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(parentPath);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(url))
                    return new { success = false, error = "Repository URL required" };

                var result = RunGit(normPath, "clone \"" + url.Trim() + "\"", 300000);
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.Output + result.Error
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Run a build command (npm, dotnet, etc.)
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object RunBuild(string path, string buildType)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                string fileName;
                string arguments;

                switch (buildType)
                {
                    case "npm-install":
                        fileName = "npm"; arguments = "install"; break;
                    case "npm-build":
                        fileName = "npm"; arguments = "run build"; break;
                    case "dotnet-build":
                        fileName = "dotnet"; arguments = "build"; break;
                    case "dotnet-publish":
                        fileName = "dotnet"; arguments = "publish -c Release"; break;
                    case "react-native-android":
                        fileName = "npx"; arguments = "react-native run-android"; break;
                    case "react-native-ios":
                        fileName = "npx"; arguments = "react-native run-ios"; break;
                    case "expo-build-android":
                        fileName = "npx"; arguments = "expo build:android"; break;
                    case "expo-build-ios":
                        fileName = "npx"; arguments = "expo build:ios"; break;
                    default:
                        return new { success = false, error = "Unknown build type: " + buildType };
                }

                var result = RunProcess(fileName, arguments, normPath, 300000);
                return new
                {
                    success = result.ExitCode == 0,
                    output = result.Output,
                    error = result.ExitCode != 0 ? result.Error : ""
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Opens a CMD or Git Bash window at the given path
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object OpenTerminal(string path, string terminalType)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (terminalType == "gitbash")
                {
                    string gitBash = @"C:\Program Files\Git\git-bash.exe";
                    if (!File.Exists(gitBash))
                        return new { success = false, error = "Git Bash not found" };

                    Process.Start(new ProcessStartInfo
                    {
                        FileName = gitBash,
                        Arguments = "--cd=\"" + normPath + "\"",
                        WorkingDirectory = normPath,
                        UseShellExecute = true
                    });
                }
                else
                {
                    Process.Start(new ProcessStartInfo
                    {
                        FileName = "cmd.exe",
                        Arguments = "/K cd /d \"" + normPath + "\"",
                        WorkingDirectory = normPath,
                        UseShellExecute = true
                    });
                }

                return new { success = true, output = "Terminal opened at " + normPath };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Detects build flavors from an Android/RN project's build.gradle
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetBuildFlavors(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                // Look for build.gradle in common locations
                string[] gradlePaths = new[]
                {
                    Path.Combine(normPath, "android", "app", "build.gradle"),
                    Path.Combine(normPath, "mobile-app", "android", "app", "build.gradle"),
                    Path.Combine(normPath, "app", "build.gradle")
                };

                string gradlePath = null;
                foreach (var gp in gradlePaths)
                {
                    if (File.Exists(gp)) { gradlePath = gp; break; }
                }

                if (gradlePath == null)
                    return new { success = true, flavors = new List<object>(), buildTypes = new List<string>(), message = "No build.gradle found" };

                string content = File.ReadAllText(gradlePath);
                var flavors = new List<object>();
                var buildTypes = new List<string>();

                // Parse productFlavors block
                int flavorStart = content.IndexOf("productFlavors");
                if (flavorStart >= 0)
                {
                    // Find the opening brace of productFlavors
                    int braceStart = content.IndexOf("{", flavorStart);
                    if (braceStart >= 0)
                    {
                        int depth = 1;
                        int pos = braceStart + 1;
                        string currentFlavor = null;
                        string appId = "";

                        while (pos < content.Length && depth > 0)
                        {
                            char c = content[pos];
                            if (c == '{')
                            {
                                depth++;
                                if (depth == 2)
                                {
                                    // Extract flavor name (word before this brace)
                                    string before = content.Substring(braceStart + 1, pos - braceStart - 1);
                                    var lines = before.Split('\n');
                                    string lastLine = lines[lines.Length - 1].Trim();
                                    if (!string.IsNullOrEmpty(lastLine))
                                        currentFlavor = lastLine.TrimEnd('{').Trim();
                                    appId = "";
                                }
                            }
                            else if (c == '}')
                            {
                                if (depth == 2 && currentFlavor != null)
                                {
                                    flavors.Add(new { name = currentFlavor, appId = appId });
                                    currentFlavor = null;
                                }
                                depth--;
                            }

                            // Extract applicationId
                            if (depth == 2 && currentFlavor != null)
                            {
                                string remaining = content.Substring(pos);
                                if (remaining.TrimStart().StartsWith("applicationId"))
                                {
                                    int qStart = remaining.IndexOf("\"");
                                    if (qStart >= 0)
                                    {
                                        int qEnd = remaining.IndexOf("\"", qStart + 1);
                                        if (qEnd > qStart)
                                            appId = remaining.Substring(qStart + 1, qEnd - qStart - 1);
                                    }
                                }
                            }
                            pos++;
                        }
                    }
                }

                // Parse buildTypes
                int btStart = content.IndexOf("buildTypes");
                if (btStart >= 0)
                {
                    int braceStart = content.IndexOf("{", btStart);
                    if (braceStart >= 0)
                    {
                        int depth = 1;
                        int pos = braceStart + 1;
                        while (pos < content.Length && depth > 0)
                        {
                            if (content[pos] == '{')
                            {
                                depth++;
                                if (depth == 2)
                                {
                                    string before = content.Substring(braceStart + 1, pos - braceStart - 1);
                                    var lines = before.Split('\n');
                                    string lastLine = lines[lines.Length - 1].Trim();
                                    if (!string.IsNullOrEmpty(lastLine))
                                        buildTypes.Add(lastLine.TrimEnd('{').Trim());
                                }
                            }
                            else if (content[pos] == '}') depth--;
                            pos++;
                        }
                    }
                }

                if (buildTypes.Count == 0)
                    buildTypes.AddRange(new[] { "debug", "release" });

                return new { success = true, flavors = flavors, buildTypes = buildTypes, gradlePath = gradlePath };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Saves a GitHub token to ~/.gh-token for gh CLI auth from IIS
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object SaveGhToken(string token)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(token))
                    return new { success = false, error = "Token is required" };

                token = token.Trim();
                if (!token.StartsWith("ghp_") && !token.StartsWith("gho_") && !token.StartsWith("github_pat_"))
                    return new { success = false, error = "Invalid token format" };

                string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                if (string.IsNullOrEmpty(userProfile))
                    userProfile = @"C:\Users\" + Environment.UserName;

                string tokenPath = Path.Combine(userProfile, ".gh-token");
                File.WriteAllText(tokenPath, token);

                // Clear cached token so it re-reads
                _ghToken = null;

                return new { success = true, output = "Token saved" };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Reads the workflow YAML if it exists, otherwise returns empty
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetWorkflowFile(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                string workflowPath = Path.Combine(normPath, ".github", "workflows", "release-build.yml");
                bool exists = File.Exists(workflowPath);
                string content = exists ? File.ReadAllText(workflowPath) : "";

                return new { success = true, exists = exists, content = content };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Saves the workflow YAML, commits and pushes it
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object SaveWorkflowFile(string path, string content)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(content))
                    return new { success = false, error = "Workflow content is empty" };

                // Create .github/workflows directory if it doesn't exist
                string workflowDir = Path.Combine(normPath, ".github", "workflows");
                if (!Directory.Exists(workflowDir))
                    Directory.CreateDirectory(workflowDir);

                string workflowPath = Path.Combine(workflowDir, "release-build.yml");
                bool isNew = !File.Exists(workflowPath);

                // Write the file
                File.WriteAllText(workflowPath, content);

                // Stage the file
                var stageResult = RunGit(normPath, "add .github/workflows/release-build.yml");
                if (stageResult.ExitCode != 0)
                    return new { success = false, error = "Failed to stage: " + stageResult.Error };

                // Commit
                string commitMsg = isNew ? "Add CI/CD workflow for release builds" : "Update CI/CD workflow";
                var commitResult = RunGit(normPath, "commit -m \"" + commitMsg + "\"");
                if (commitResult.ExitCode != 0)
                {
                    // Check if nothing to commit (file unchanged)
                    if (commitResult.Output.Contains("nothing to commit") || commitResult.Error.Contains("nothing to commit"))
                        return new { success = true, output = "No changes to commit (file unchanged)" };
                    return new { success = false, error = "Commit failed: " + commitResult.Error + commitResult.Output };
                }

                // Push
                var pushResult = RunGit(normPath, "push", 120000);
                if (pushResult.ExitCode != 0)
                    return new { success = false, error = "Committed but push failed: " + pushResult.Error };

                string output = pushResult.Output;
                if (string.IsNullOrEmpty(output)) output = pushResult.Error;

                return new
                {
                    success = true,
                    output = (isNew ? "Workflow created" : "Workflow updated") + ", committed and pushed successfully"
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets existing git tags (sorted by date descending)
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetTags(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                var result = RunGit(normPath, "tag -l --sort=-creatordate --format=%(refname:short)|%(creatordate:relative)");
                if (result.ExitCode != 0)
                    return new { success = false, error = result.Error };

                var tags = new List<object>();
                foreach (string line in result.Output.Split(new[] { '\n', '\r' }, StringSplitOptions.RemoveEmptyEntries))
                {
                    var parts = line.Split(new[] { '|' }, 2);
                    tags.Add(new
                    {
                        name = parts[0],
                        date = parts.Length > 1 ? parts[1] : ""
                    });
                    if (tags.Count >= 20) break;
                }

                return new { success = true, tags = tags };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Creates a git tag and pushes it to trigger CI/CD workflow
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object TriggerReleaseBuild(string path, string version, string flavor, string buildType)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(version))
                    return new { success = false, error = "Version is required" };

                version = version.Trim();
                // Sanitize version
                if (version.Contains("..") || version.Contains(" ") || version.Contains("~"))
                    return new { success = false, error = "Invalid version format" };

                string tagName = "v" + version;

                // Check if tag already exists
                var checkTag = RunGit(normPath, "tag -l " + tagName);
                if (checkTag.ExitCode == 0 && !string.IsNullOrWhiteSpace(checkTag.Output))
                    return new { success = false, error = "Tag " + tagName + " already exists. Use a different version." };

                // Create annotated tag with flavor/build info in message
                string tagMsg = "Release " + version;
                if (!string.IsNullOrEmpty(flavor))
                    tagMsg += " [" + flavor + "/" + buildType + "]";

                var createResult = RunGit(normPath, "tag -a " + tagName + " -m \"" + tagMsg + "\"");
                if (createResult.ExitCode != 0)
                    return new { success = false, error = "Failed to create tag: " + createResult.Error };

                // Push the tag to remote
                var pushResult = RunGit(normPath, "push origin " + tagName, 120000);
                if (pushResult.ExitCode != 0)
                {
                    // Clean up local tag if push failed
                    RunGit(normPath, "tag -d " + tagName);
                    return new { success = false, error = "Tag created but push failed: " + pushResult.Error };
                }

                return new
                {
                    success = true,
                    output = "Tag " + tagName + " created and pushed. GitHub Actions workflow should trigger automatically.",
                    tag = tagName
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets GitHub Actions workflow run status using gh CLI
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetWorkflowStatus(string path)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                // Use gh CLI to get recent workflow runs
                var result = RunProcess(FindGhExe(), "run list --limit 5 --json databaseId,displayTitle,status,conclusion,event,headBranch,createdAt,updatedAt,url", normPath, 30000);
                if (result.ExitCode != 0)
                    return new { success = false, error = "gh CLI error (is it installed?): " + result.Error };

                return new { success = true, runs = result.Output };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Gets artifacts for a specific workflow run
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetWorkflowArtifacts(string path, int runId)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                // Get artifacts via gh CLI
                var result = RunProcess(FindGhExe(), "run view " + runId + " --json jobs,conclusion,status,url", normPath, 30000);
                if (result.ExitCode != 0)
                    return new { success = false, error = result.Error };

                // Also get artifacts list
                var artifacts = RunProcess(FindGhExe(), "api repos/{owner}/{repo}/actions/runs/" + runId + "/artifacts", normPath, 30000);

                return new
                {
                    success = true,
                    runInfo = result.Output,
                    artifacts = artifacts.ExitCode == 0 ? artifacts.Output : ""
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Downloads a workflow artifact via gh CLI
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object DownloadArtifact(string path, int runId, string artifactName)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(artifactName) || artifactName.Contains(".."))
                    return new { success = false, error = "Invalid artifact name" };

                string downloadDir = Path.Combine(normPath, "build-artifacts");
                if (!Directory.Exists(downloadDir))
                    Directory.CreateDirectory(downloadDir);

                var result = RunProcess(FindGhExe(), "run download " + runId + " -n \"" + artifactName + "\" -D \"" + downloadDir + "\"", normPath, 120000);
                if (result.ExitCode != 0)
                    return new { success = false, error = result.Error };

                return new { success = true, output = "Downloaded to " + downloadDir, downloadPath = downloadDir };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Lists available SSH keys in the user's .ssh directory
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object GetSSHKeys()
        {
            try
            {
                string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                string sshDir = Path.Combine(userProfile, ".ssh");
                var keys = new List<object>();

                if (Directory.Exists(sshDir))
                {
                    foreach (var file in Directory.GetFiles(sshDir))
                    {
                        string name = Path.GetFileName(file);
                        // Only list private keys (no .pub, no known_hosts, no config)
                        if (name.EndsWith(".pub") || name == "known_hosts" || name == "config"
                            || name == "authorized_keys" || name.EndsWith(".old"))
                            continue;
                        // Check if it looks like a key file (has matching .pub or starts with id_)
                        if (name.StartsWith("id_") || File.Exists(file + ".pub"))
                        {
                            keys.Add(new { name = name, path = file.Replace("\\", "/") });
                        }
                    }
                }

                return new { success = true, keys = keys, sshDir = sshDir.Replace("\\", "/") };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Sets the SSH key for the connected repo
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object SetSSHKey(string path, string keyPath)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(keyPath))
                    return new { success = false, error = "Key path is required" };

                string result = ConfigureSshForRepo(normPath, keyPath);
                bool ok = result.StartsWith("SSH configured");
                return new { success = ok, output = result };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        /// <summary>
        /// Executes a shell command in the repo directory (whitelisted executables only)
        /// </summary>
        [WebMethod(EnableSession = true)]
        public static object RunShellCommand(string path, string command)
        {
            try
            {
                string normPath = ValidateAndNormalizePath(path);
                if (normPath == null)
                    return new { success = false, error = "Invalid path" };

                if (string.IsNullOrWhiteSpace(command))
                    return new { success = false, error = "No command provided" };

                command = command.Trim();

                // Parse the executable and arguments
                string exe, args;
                int spaceIdx = command.IndexOf(' ');
                if (spaceIdx > 0)
                {
                    exe = command.Substring(0, spaceIdx).ToLower();
                    args = command.Substring(spaceIdx + 1);
                }
                else
                {
                    exe = command.ToLower();
                    args = "";
                }

                // Whitelist of allowed executables
                var allowed = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
                {
                    "git", "npm", "npx", "node", "dotnet", "yarn", "pnpm",
                    "dir", "ls", "cat", "type", "echo", "pwd", "where", "which",
                    "ping", "curl", "nslookup"
                };

                if (!allowed.Contains(exe))
                    return new { success = false, error = "Command '" + exe + "' is not allowed. Allowed: " + string.Join(", ", allowed) };

                // Use git runner for git commands (has SSH setup)
                if (exe == "git")
                {
                    var result = RunGit(normPath, args, 120000);
                    string output = result.Output;
                    // Git often outputs to stderr even on success (e.g., push, clone)
                    if (string.IsNullOrEmpty(output) && result.ExitCode == 0)
                        output = result.Error;
                    return new
                    {
                        success = result.ExitCode == 0,
                        output = output,
                        error = result.ExitCode != 0 ? result.Error : ""
                    };
                }

                // For dir/ls/type/cat/echo/pwd — use cmd.exe to handle them
                var shellBuiltins = new HashSet<string> { "dir", "type", "echo", "pwd", "where" };
                string fileName, arguments;
                if (shellBuiltins.Contains(exe))
                {
                    fileName = "cmd.exe";
                    arguments = "/C " + command;
                }
                else
                {
                    fileName = exe;
                    arguments = args;
                }

                var proc = RunProcess(fileName, arguments, normPath, 120000);
                return new
                {
                    success = proc.ExitCode == 0,
                    output = proc.Output,
                    error = proc.ExitCode != 0 ? proc.Error : ""
                };
            }
            catch (Exception ex)
            {
                return new { success = false, error = ex.Message };
            }
        }

        #endregion
    }

    #region Models

    public class GitResult
    {
        public int ExitCode { get; set; }
        public string Output { get; set; }
        public string Error { get; set; }
    }

    #endregion
}
