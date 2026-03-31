<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ActivityReceiver.aspx.cs" Inherits="WorkTree.Pages.ActivityReceiver" %>

<!DOCTYPE html>
<html>
<head>
    <title>Activity Tracker Dashboard</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background: #f0f2f5; color: #333; }

        .header { background: #1a1a2e; color: #fff; padding: 15px 30px; display: flex; align-items: center; justify-content: space-between; }
        .header h2 { font-weight: 500; font-size: 18px; }
        .header .status { background: #28a745; color: #fff; padding: 4px 12px; border-radius: 12px; font-size: 12px; }

        .filters { background: #fff; padding: 15px 30px; border-bottom: 1px solid #e0e0e0; display: flex; gap: 15px; align-items: center; flex-wrap: wrap; }
        .filters label { font-size: 13px; color: #666; margin-right: 4px; }
        .filters select, .filters input[type="date"] { padding: 6px 10px; border: 1px solid #ccc; border-radius: 4px; font-size: 13px; }
        .filters select { min-width: 160px; }
        .filters input[type="date"] { width: 140px; }
        .btn { padding: 6px 16px; border: none; border-radius: 4px; cursor: pointer; font-size: 13px; font-weight: 500; }
        .btn-primary { background: #007bff; color: #fff; }
        .btn-primary:hover { background: #0056b3; }
        .btn-secondary { background: #6c757d; color: #fff; }
        .btn-secondary:hover { background: #545b62; }

        .summary-cards { display: flex; gap: 15px; padding: 20px 30px; flex-wrap: wrap; }
        .card { background: #fff; border-radius: 8px; padding: 15px 20px; min-width: 180px; box-shadow: 0 1px 3px rgba(0,0,0,0.08); flex: 1; }
        .card .card-label { font-size: 12px; color: #888; text-transform: uppercase; letter-spacing: 0.5px; }
        .card .card-value { font-size: 24px; font-weight: 600; color: #1a1a2e; margin-top: 4px; }
        .card .card-sub { font-size: 12px; color: #999; margin-top: 2px; }

        .table-container { padding: 0 30px 30px; }
        .table-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; }
        .table-header h3 { font-size: 16px; font-weight: 500; }
        table { width: 100%; border-collapse: collapse; background: #fff; border-radius: 8px; overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
        thead th { background: #f8f9fa; padding: 10px 12px; text-align: left; font-size: 12px; text-transform: uppercase; color: #666; letter-spacing: 0.5px; border-bottom: 2px solid #e9ecef; }
        tbody td { padding: 8px 12px; font-size: 13px; border-bottom: 1px solid #f0f0f0; max-width: 300px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        tbody tr:hover { background: #f8f9ff; }

        .app-badge { display: inline-block; padding: 2px 8px; border-radius: 3px; font-size: 11px; font-weight: 600; }
        .app-devenv { background: #e8d5f5; color: #6b21a8; }
        .app-code { background: #dbeafe; color: #1d4ed8; }
        .app-chrome { background: #fef3c7; color: #92400e; }
        .app-default { background: #e5e7eb; color: #374151; }

        .duration { font-family: 'Consolas', monospace; font-size: 12px; color: #555; }

        .pagination { display: flex; gap: 5px; align-items: center; justify-content: center; padding: 15px; }
        .pagination button { padding: 5px 12px; border: 1px solid #ddd; background: #fff; border-radius: 4px; cursor: pointer; font-size: 12px; }
        .pagination button.active { background: #007bff; color: #fff; border-color: #007bff; }
        .pagination button:disabled { opacity: 0.5; cursor: not-allowed; }
        .pagination .page-info { font-size: 13px; color: #666; margin: 0 10px; }

        .loading { text-align: center; padding: 40px; color: #888; }
        .no-data { text-align: center; padding: 40px; color: #999; font-size: 14px; }
        .auto-refresh { display: flex; align-items: center; gap: 6px; font-size: 12px; color: #666; }
        .auto-refresh input { cursor: pointer; }
    </style>
</head>
<body>
    <div class="header">
        <h2>Activity Tracker Dashboard</h2>
        <div style="display:flex; align-items:center; gap:15px;">
            <div class="auto-refresh">
                <input type="checkbox" id="chkAutoRefresh" checked />
                <label for="chkAutoRefresh">Auto-refresh (30s)</label>
            </div>
            <span class="status">API Online</span>
        </div>
    </div>

    <div class="filters">
        <div>
            <label>Employee:</label>
            <select id="ddlEmployee"><option value="0">All Employees</option></select>
        </div>
        <div>
            <label>From:</label>
            <input type="date" id="txtFromDate" />
        </div>
        <div>
            <label>To:</label>
            <input type="date" id="txtToDate" />
        </div>
        <button class="btn btn-primary" onclick="loadData(1)">Search</button>
        <button class="btn btn-secondary" onclick="resetFilters()">Reset</button>
    </div>

    <div class="summary-cards">
        <div class="card">
            <div class="card-label">Total Events</div>
            <div class="card-value" id="statTotal">-</div>
        </div>
        <div class="card">
            <div class="card-label">Total Time Tracked</div>
            <div class="card-value" id="statTime">-</div>
            <div class="card-sub" id="statTimeSub"></div>
        </div>
        <div class="card">
            <div class="card-label">Unique Apps</div>
            <div class="card-value" id="statApps">-</div>
        </div>
        <div class="card">
            <div class="card-label">Unique Projects</div>
            <div class="card-value" id="statProjects">-</div>
        </div>
    </div>

    <div class="table-container">
        <div class="table-header">
            <h3>Activity Log</h3>
            <span id="lastUpdated" style="font-size:12px; color:#999;"></span>
        </div>
        <table>
            <thead>
                <tr>
                    <th>Employee</th>
                    <th>Application</th>
                    <th>Window Title</th>
                    <th>Project</th>
                    <th>Start Time</th>
                    <th>Duration</th>
                    <th>Machine</th>
                </tr>
            </thead>
            <tbody id="tblBody">
                <tr><td colspan="7" class="loading">Loading...</td></tr>
            </tbody>
        </table>
        <div class="pagination" id="pagination"></div>
    </div>

    <script>
        var currentPage = 1;
        var pageSize = 50;
        var autoRefreshTimer = null;

        function init() {
            var today = new Date().toISOString().split('T')[0];
            document.getElementById('txtFromDate').value = today;
            document.getElementById('txtToDate').value = today;
            loadEmployees();
            loadData(1);
            startAutoRefresh();
        }

        function callWebMethod(method, params, callback) {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', window.location.pathname + '/' + method, true);
            xhr.setRequestHeader('Content-Type', 'application/json');
            xhr.onreadystatechange = function () {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        var resp = JSON.parse(xhr.responseText);
                        callback(resp.d);
                    } else {
                        callback({ success: false, message: 'Request failed: ' + xhr.status });
                    }
                }
            };
            xhr.send(JSON.stringify(params));
        }

        function loadEmployees() {
            callWebMethod('GetTrackedEmployees', {}, function (data) {
                if (data.success && data.employees) {
                    var ddl = document.getElementById('ddlEmployee');
                    data.employees.forEach(function (emp) {
                        var opt = document.createElement('option');
                        opt.value = emp.employeeId;
                        opt.textContent = emp.employeeName;
                        ddl.appendChild(opt);
                    });
                }
            });
        }

        function loadData(page) {
            currentPage = page;
            var empId = document.getElementById('ddlEmployee').value;
            var fromDate = document.getElementById('txtFromDate').value;
            var toDate = document.getElementById('txtToDate').value;

            callWebMethod('GetActivityLogs', {
                employeeId: empId,
                fromDate: fromDate,
                toDate: toDate,
                pageNumber: page,
                pageSize: pageSize
            }, function (data) {
                if (data.success) {
                    renderTable(data.logs);
                    renderPagination(data.totalCount);
                    updateSummary(data.logs, data.totalCount);
                    document.getElementById('lastUpdated').textContent = 'Last updated: ' + new Date().toLocaleTimeString();
                } else {
                    document.getElementById('tblBody').innerHTML = '<tr><td colspan="7" class="no-data">Error: ' + (data.message || 'Unknown') + '</td></tr>';
                }
            });
        }

        function renderTable(logs) {
            var tbody = document.getElementById('tblBody');
            if (!logs || logs.length === 0) {
                tbody.innerHTML = '<tr><td colspan="7" class="no-data">No activity data found</td></tr>';
                return;
            }

            var html = '';
            logs.forEach(function (log) {
                var appClass = getAppClass(log.appName);
                var duration = formatDuration(log.durationSeconds);
                var title = log.windowTitle.length > 60 ? log.windowTitle.substring(0, 60) + '...' : log.windowTitle;

                html += '<tr>';
                html += '<td>' + escapeHtml(log.employeeName) + '</td>';
                html += '<td><span class="app-badge ' + appClass + '">' + escapeHtml(log.appName) + '</span></td>';
                html += '<td title="' + escapeHtml(log.windowTitle) + '">' + escapeHtml(title) + '</td>';
                html += '<td>' + escapeHtml(log.projectName || '-') + '</td>';
                html += '<td>' + log.startTime + '</td>';
                html += '<td><span class="duration">' + duration + '</span></td>';
                html += '<td>' + escapeHtml(log.machineName || '-') + '</td>';
                html += '</tr>';
            });
            tbody.innerHTML = html;
        }

        function renderPagination(totalCount) {
            var totalPages = Math.ceil(totalCount / pageSize);
            var div = document.getElementById('pagination');
            if (totalPages <= 1) { div.innerHTML = ''; return; }

            var html = '';
            html += '<button ' + (currentPage <= 1 ? 'disabled' : '') + ' onclick="loadData(' + (currentPage - 1) + ')">Prev</button>';

            var startPage = Math.max(1, currentPage - 2);
            var endPage = Math.min(totalPages, currentPage + 2);

            for (var i = startPage; i <= endPage; i++) {
                html += '<button class="' + (i === currentPage ? 'active' : '') + '" onclick="loadData(' + i + ')">' + i + '</button>';
            }

            html += '<button ' + (currentPage >= totalPages ? 'disabled' : '') + ' onclick="loadData(' + (currentPage + 1) + ')">Next</button>';
            html += '<span class="page-info">' + totalCount + ' total records</span>';
            div.innerHTML = html;
        }

        function updateSummary(logs, totalCount) {
            document.getElementById('statTotal').textContent = totalCount;

            var totalSeconds = 0;
            var apps = {};
            var projects = {};
            logs.forEach(function (log) {
                totalSeconds += log.durationSeconds;
                apps[log.appName] = true;
                if (log.projectName) projects[log.projectName] = true;
            });

            document.getElementById('statTime').textContent = formatDuration(totalSeconds);
            document.getElementById('statTimeSub').textContent = '(this page)';
            document.getElementById('statApps').textContent = Object.keys(apps).length;
            document.getElementById('statProjects').textContent = Object.keys(projects).length;
        }

        function formatDuration(seconds) {
            if (seconds < 60) return seconds + 's';
            var h = Math.floor(seconds / 3600);
            var m = Math.floor((seconds % 3600) / 60);
            var s = seconds % 60;
            if (h > 0) return h + 'h ' + m + 'm';
            return m + 'm ' + s + 's';
        }

        function getAppClass(appName) {
            var name = (appName || '').toLowerCase();
            if (name === 'devenv') return 'app-devenv';
            if (name === 'code') return 'app-code';
            if (name === 'chrome' || name === 'msedge') return 'app-chrome';
            return 'app-default';
        }

        function escapeHtml(str) {
            if (!str) return '';
            var div = document.createElement('div');
            div.textContent = str;
            return div.innerHTML;
        }

        function resetFilters() {
            document.getElementById('ddlEmployee').value = '0';
            var today = new Date().toISOString().split('T')[0];
            document.getElementById('txtFromDate').value = today;
            document.getElementById('txtToDate').value = today;
            loadData(1);
        }

        function startAutoRefresh() {
            if (autoRefreshTimer) clearInterval(autoRefreshTimer);
            autoRefreshTimer = setInterval(function () {
                if (document.getElementById('chkAutoRefresh').checked) {
                    loadData(currentPage);
                }
            }, 30000);
        }

        document.getElementById('chkAutoRefresh').addEventListener('change', function () {
            if (this.checked) startAutoRefresh();
            else if (autoRefreshTimer) clearInterval(autoRefreshTimer);
        });

        init();
    </script>
</body>
</html>
