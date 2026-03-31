<%@ Page Title="Admin Dashboard" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="AdminDashBoard.aspx.cs" Inherits="WorkTree.Pages.AdminDashBoard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/chart.umd.min.js"></script>
    <style>
        /* ========== Base ========== */
        .ad-wrap { max-width: 1260px; margin: 0 auto; padding: 20px; font-family: 'Comic Neue', cursive; }

        /* ========== Header ========== */
        .ad-header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 28px; padding-bottom: 12px; border-bottom: 2px solid #1a1a1a;
        }
        .ad-header h1 {
            font-family: 'Comic Neue', cursive; font-weight: 700; font-size: 1.5rem;
            color: #1a1a1a; text-transform: uppercase; letter-spacing: 2px; margin: 0;
        }
        .ad-welcome {
            font-family: 'Comic Neue', cursive; font-size: 0.85rem; color: #666;
            font-weight: 700; text-transform: uppercase; letter-spacing: 1px;
        }

        /* ========== Stat Cards ========== */
        .ad-stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 28px; }
        .ad-stat {
            background: #fff; border: 2px solid #1a1a1a; padding: 18px 14px;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12); transition: all 0.15s ease;
        }
        .ad-stat:hover { transform: translate(-2px,-2px); box-shadow: 5px 5px 0 rgba(26,26,26,0.18); }
        .ad-stat-num { font-size: 2rem; font-weight: 700; color: #1a1a1a; line-height: 1; margin-bottom: 4px; }
        .ad-stat-label { font-size: 0.7rem; font-weight: 700; text-transform: uppercase; letter-spacing: 1.5px; color: #888; margin-bottom: 10px; }
        .ad-stat-detail { font-size: 0.75rem; color: #555; }
        .ad-stat-detail span { display: flex; justify-content: space-between; padding: 2px 0; }
        .ad-stat-detail strong { font-weight: 700; color: #1a1a1a; }

        /* ========== Charts ========== */
        .ad-charts { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 24px; }
        .ad-chart-box {
            background: #fff; border: 2px solid #1a1a1a; padding: 20px;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
        }
        .ad-chart-title {
            font-weight: 700; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 1.5px;
            color: #1a1a1a; margin-bottom: 14px; padding-bottom: 8px; border-bottom: 1.5px solid #1a1a1a;
        }
        .ad-chart-canvas { width: 100% !important; max-height: 250px; }

        /* ========== Section Title ========== */
        .ad-section-title {
            font-weight: 700; font-size: 0.9rem; text-transform: uppercase; letter-spacing: 2px;
            color: #1a1a1a; margin-bottom: 16px; padding-bottom: 8px; border-bottom: 2px solid #1a1a1a;
        }

        /* ========== Project Cards ========== */
        .ad-projects { display: grid; grid-template-columns: repeat(auto-fill, minmax(270px, 1fr)); gap: 16px; margin-bottom: 20px; }
        .ad-proj-card {
            background: #fff; border: 2px solid #1a1a1a; padding: 16px; cursor: pointer;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12); transition: all 0.15s ease;
        }
        .ad-proj-card:hover { transform: translate(-2px,-2px); box-shadow: 5px 5px 0 rgba(26,26,26,0.18); }
        .ad-proj-name { font-weight: 700; font-size: 0.95rem; color: #1a1a1a; margin-bottom: 3px; }
        .ad-proj-client { font-size: 0.75rem; color: #888; margin-bottom: 10px; }
        .ad-proj-badges { display: flex; flex-wrap: wrap; gap: 6px; }
        .ad-badge {
            font-weight: 700; font-size: 0.65rem; text-transform: uppercase; letter-spacing: 0.5px;
            padding: 2px 7px; border: 1.5px solid #1a1a1a;
        }
        .ad-badge.pending { background: #f5f5f5; }
        .ad-badge.wip { background: #e8e8e8; }
        .ad-badge.done { background: #d0d0d0; }
        .ad-badge.overdue { background: #1a1a1a; color: #faf9f6; }
        .ad-proj-due { font-size: 0.7rem; color: #aaa; margin-top: 8px; }

        /* ========== Lists (side by side) ========== */
        .ad-lists { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 24px; }
        .ad-list-box {
            background: #fff; border: 2px solid #1a1a1a; box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
            max-height: 380px; overflow-y: auto;
        }
        .ad-list-box::-webkit-scrollbar { width: 6px; }
        .ad-list-box::-webkit-scrollbar-track { background: #faf9f6; }
        .ad-list-box::-webkit-scrollbar-thumb { background: #1a1a1a; }
        .ad-list-header {
            font-weight: 700; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 1.5px;
            color: #1a1a1a; padding: 14px 16px 10px; border-bottom: 2px solid #1a1a1a;
            position: sticky; top: 0; background: #fff; z-index: 1;
        }
        .ad-list-item {
            padding: 12px 16px; border-bottom: 1px solid #eee; transition: background 0.1s;
            font-size: 0.8rem;
        }
        .ad-list-item:hover { background: #f5f5f5; }
        .ad-list-item:last-child { border-bottom: none; }
        .ad-item-title { font-weight: 700; color: #1a1a1a; margin-bottom: 2px; }
        .ad-item-sub { color: #888; font-size: 0.75rem; }
        .ad-item-row { display: flex; justify-content: space-between; align-items: center; }
        .ad-status-badge {
            display: inline-block; padding: 2px 8px; border: 1.5px solid #1a1a1a;
            font-size: 0.65rem; font-weight: 700; text-transform: uppercase;
        }
        .ad-status-badge.not-started { background: #f5f5f5; }
        .ad-status-badge.in-progress { background: #e0e0e0; }
        .ad-status-badge.completed { background: #c0c0c0; }
        .ad-status-badge.on-hold { background: #1a1a1a; color: #faf9f6; }
        .ad-status-badge.active { background: #e0e0e0; }

        /* ========== Top Performers ========== */
        .ad-performer { display: flex; justify-content: space-between; align-items: center; }
        .ad-performer-rank {
            font-weight: 700; font-size: 1.1rem; color: #1a1a1a;
            width: 28px; text-align: center; margin-right: 10px;
        }
        .ad-performer-info { flex: 1; }
        .ad-performer-pts { font-weight: 700; font-size: 0.85rem; color: #1a1a1a; }

        /* ========== Pagination ========== */
        .ad-pagination { display: flex; justify-content: center; gap: 6px; margin: 16px 0; }
        .ad-pg-btn {
            padding: 5px 11px; border: 1.5px solid #1a1a1a; background: #fff;
            font-family: 'Comic Neue', cursive; font-weight: 700; font-size: 0.75rem;
            cursor: pointer; transition: all 0.1s;
        }
        .ad-pg-btn:hover { background: #eee; }
        .ad-pg-btn.active { background: #1a1a1a; color: #faf9f6; }
        .ad-pg-btn:disabled { opacity: 0.4; cursor: not-allowed; }

        /* ========== Drill-Down Modal ========== */
        .ad-modal-overlay {
            display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(26,26,26,0.5); z-index: 2000; justify-content: center; align-items: center;
        }
        .ad-modal-overlay.show { display: flex; }
        .ad-modal {
            background: #faf9f6; border: 2px solid #1a1a1a; box-shadow: 6px 6px 0 rgba(26,26,26,0.2);
            width: 90%; max-width: 820px; max-height: 80vh; overflow-y: auto; padding: 24px;
        }
        .ad-modal-head {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 14px; padding-bottom: 10px; border-bottom: 2px solid #1a1a1a;
        }
        .ad-modal-title { font-weight: 700; font-size: 1rem; text-transform: uppercase; letter-spacing: 1px; color: #1a1a1a; margin: 0; }
        .ad-modal-close {
            background: none; border: 2px solid #1a1a1a; font-size: 1.2rem; cursor: pointer;
            padding: 3px 10px; font-weight: 700; transition: all 0.1s;
        }
        .ad-modal-close:hover { background: #1a1a1a; color: #faf9f6; }

        /* ========== Modal Table ========== */
        .ad-tbl { width: 100%; border-collapse: collapse; font-size: 0.8rem; }
        .ad-tbl th {
            background: #1a1a1a; color: #faf9f6; padding: 9px 12px; text-align: left;
            font-weight: 700; text-transform: uppercase; letter-spacing: 1px; font-size: 0.7rem;
        }
        .ad-tbl td { padding: 9px 12px; border-bottom: 1.5px solid #ddd; color: #1a1a1a; }
        .ad-tbl tr:hover td { background: #f0f0f0; }

        /* ========== Empty ========== */
        .ad-empty {
            text-align: center; padding: 30px 20px; font-weight: 700; color: #aaa;
            font-size: 0.85rem; text-transform: uppercase; letter-spacing: 1px;
        }

        /* ========== Responsive ========== */
        @media (max-width: 900px) {
            .ad-stats { grid-template-columns: repeat(2, 1fr); }
            .ad-charts { grid-template-columns: 1fr; }
            .ad-lists { grid-template-columns: 1fr; }
        }
        @media (max-width: 600px) {
            .ad-stats { grid-template-columns: 1fr; }
            .ad-projects { grid-template-columns: 1fr; }
            .ad-modal { width: 95%; padding: 16px; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
<div class="ad-wrap">
    <!-- Header -->
    <div class="ad-header">
        <h1>Admin Dashboard</h1>
        <div class="ad-welcome" id="welcomeText"></div>
    </div>

    <!-- Stat Cards -->
    <div class="ad-stats" id="statCards">
        <div class="ad-stat">
            <div class="ad-stat-num" id="sActiveTasks">-</div>
            <div class="ad-stat-label">Active Tasks</div>
            <div class="ad-stat-detail" id="sTaskDetail"></div>
        </div>
        <div class="ad-stat">
            <div class="ad-stat-num" id="sEmployees">-</div>
            <div class="ad-stat-label">Employees</div>
            <div class="ad-stat-detail" id="sEmpDetail"></div>
        </div>
        <div class="ad-stat">
            <div class="ad-stat-num" id="sProjects">-</div>
            <div class="ad-stat-label">Projects</div>
            <div class="ad-stat-detail" id="sProjDetail"></div>
        </div>
        <div class="ad-stat">
            <div class="ad-stat-num" id="sBudget">-</div>
            <div class="ad-stat-label">Budget</div>
            <div class="ad-stat-detail" id="sFinDetail"></div>
        </div>
    </div>

    <!-- Charts Row 1: Trend + Status -->
    <div class="ad-charts">
        <div class="ad-chart-box">
            <div class="ad-chart-title">Task Completion Trend (30 Days)</div>
            <canvas id="trendChart" class="ad-chart-canvas"></canvas>
        </div>
        <div class="ad-chart-box">
            <div class="ad-chart-title">Task Status Distribution</div>
            <canvas id="statusChart" class="ad-chart-canvas"></canvas>
        </div>
    </div>

    <!-- Charts Row 2: Workload + Department -->
    <div class="ad-charts">
        <div class="ad-chart-box">
            <div class="ad-chart-title">Workload by Employee</div>
            <canvas id="workloadChart" class="ad-chart-canvas"></canvas>
        </div>
        <div class="ad-chart-box">
            <div class="ad-chart-title">Department Performance</div>
            <canvas id="deptChart" class="ad-chart-canvas"></canvas>
        </div>
    </div>

    <!-- Charts Row 3: Work Hours + Project Progress -->
    <div class="ad-charts">
        <div class="ad-chart-box">
            <div class="ad-chart-title">Work Hours (Last 14 Days)</div>
            <canvas id="workHoursChart" class="ad-chart-canvas"></canvas>
        </div>
        <div class="ad-chart-box">
            <div class="ad-chart-title">Project Progress</div>
            <canvas id="progressChart" class="ad-chart-canvas"></canvas>
        </div>
    </div>

    <!-- Project Cards Section -->
    <div class="ad-section-title">Projects with Remaining Tasks</div>
    <div class="ad-projects" id="projectCards"></div>
    <div class="ad-pagination" id="projPagination"></div>

    <!-- Lists: Top Performers + Recent Tasks -->
    <div class="ad-lists">
        <div class="ad-list-box">
            <div class="ad-list-header">Top Performers</div>
            <div id="topPerformers"></div>
        </div>
        <div class="ad-list-box">
            <div class="ad-list-header">Recent Tasks</div>
            <div id="recentTasks"></div>
        </div>
    </div>

    <!-- Current Projects List -->
    <div class="ad-section-title">Current Active Projects</div>
    <div class="ad-list-box" style="max-height:360px; margin-bottom:24px;">
        <div id="currentProjects"></div>
    </div>
</div>

<!-- Drill-Down Modal -->
<div class="ad-modal-overlay" id="drillModal">
    <div class="ad-modal">
        <div class="ad-modal-head">
            <h3 class="ad-modal-title" id="drillTitle">Project Tasks</h3>
            <button type="button" class="ad-modal-close" onclick="closeDrill()">&times;</button>
        </div>
        <table class="ad-tbl">
            <thead><tr><th>Task</th><th>Status</th><th>Assigned To</th><th>Due Date</th><th>Pts</th></tr></thead>
            <tbody id="drillBody"></tbody>
        </table>
        <div class="ad-pagination" id="drillPag"></div>
    </div>
</div>

<script>
    // ==================== CHART.JS DEFAULTS ====================
    Chart.defaults.font.family = "'Comic Neue', cursive";
    Chart.defaults.font.weight = '700';
    Chart.defaults.color = '#1a1a1a';

    let charts = {};
    let projPage = 1, projSize = 6;
    let drillProjId = null, drillPg = 1, drillSz = 10;

    // ==================== INIT ====================
    $(document).ready(function () { loadDashboard(); loadProjectCards(1); });

    // ==================== MAIN LOAD ====================
    function loadDashboard() {
        $.ajax({
            type: "POST", url: "AdminDashBoard.aspx/GetAdminDashboard",
            contentType: "application/json; charset=utf-8", data: '{}', dataType: "json",
            success: function (r) {
                var d = r.d;
                if (!d.success) { console.error(d.error); return; }
                $('#welcomeText').text('Welcome, ' + d.userName);
                renderStats(d);
                renderCharts(d);
                renderLists(d);
            },
            error: function (x, s, e) { console.error("Admin dashboard error:", e); }
        });
    }

    // ==================== STAT CARDS ====================
    function renderStats(d) {
        animNum('sActiveTasks', d.taskStats.TotalActiveTasks);
        animNum('sEmployees', d.empStats.Total);
        animNum('sProjects', d.projStats.Total);
        $('#sBudget').text('$' + d.projStats.Budget);

        $('#sTaskDetail').html(
            '<span>Not Started: <strong>' + d.taskStats.NotStarted + '</strong></span>' +
            '<span>In Progress: <strong>' + d.taskStats.InProgress + '</strong></span>' +
            '<span>On Hold: <strong>' + d.taskStats.OnHold + '</strong></span>'
        );
        $('#sEmpDetail').html(
            '<span>Active: <strong>' + d.empStats.Active + '</strong></span>' +
            '<span>Inactive: <strong>' + d.empStats.Inactive + '</strong></span>' +
            '<span>Avg Points: <strong>' + d.empStats.AvgPoints + '</strong></span>'
        );
        $('#sProjDetail').html(
            '<span>Active: <strong>' + d.projStats.Active + '</strong></span>' +
            '<span>Completed: <strong>' + d.projStats.Completed + '</strong></span>' +
            '<span>On Hold: <strong>' + d.projStats.OnHold + '</strong></span>'
        );
        $('#sFinDetail').html(
            '<span>Income: <strong>$' + d.projStats.Income + '</strong></span>' +
            '<span>Balance: <strong>$' + d.projStats.Balance + '</strong></span>'
        );

        if (typeof gsap !== 'undefined') {
            gsap.from('.ad-stat', { y: 20, duration: 0.5, stagger: 0.1, ease: 'power2.out', clearProps: 'all' });
        }
    }

    function animNum(id, val) {
        var el = document.getElementById(id);
        if (!el || typeof gsap === 'undefined') { el.textContent = val; return; }
        var o = { v: 0 };
        gsap.to(o, { v: val, duration: 1.2, ease: 'power2.out', onUpdate: function () { el.textContent = Math.round(o.v); } });
    }

    // ==================== CHARTS ====================
    function renderCharts(d) {
        // Trend
        var ctx1 = document.getElementById('trendChart').getContext('2d');
        charts.trend = new Chart(ctx1, {
            type: 'line',
            data: {
                labels: d.trend.map(t => fmtDate(t.Date)),
                datasets: [
                    { label: 'Completed', data: d.trend.map(t => t.Completed), borderColor: '#59a14f', backgroundColor: 'rgba(89,161,79,0.12)', fill: true, tension: 0.3, borderWidth: 2.5, pointRadius: 3, pointBackgroundColor: '#59a14f' },
                    { label: 'Assigned', data: d.trend.map(t => t.Assigned), borderColor: '#4e79a7', backgroundColor: 'rgba(78,121,167,0.08)', fill: true, tension: 0.3, borderWidth: 2.5, borderDash: [5,3], pointRadius: 3, pointBackgroundColor: '#4e79a7' }
                ]
            },
            options: chartOpts({ legend: true })
        });

        // Status Doughnut
        var statusColors = { 'Not Started': '#e15759', 'In Progress': '#f28e2b', 'Completed': '#59a14f', 'On Hold': '#4e79a7' };
        charts.status = new Chart(document.getElementById('statusChart').getContext('2d'), {
            type: 'doughnut',
            data: {
                labels: d.statusDist.map(s => s.Status),
                datasets: [{ data: d.statusDist.map(s => s.Count), backgroundColor: d.statusDist.map(s => statusColors[s.Status] || '#aaa'), borderColor: '#faf9f6', borderWidth: 3 }]
            },
            options: { responsive: true, maintainAspectRatio: false, cutout: '55%', plugins: { legend: { position: 'bottom', labels: { boxWidth: 12, padding: 10 } }, tooltip: { backgroundColor: '#2d3436' } } }
        });

        // Workload
        if (d.workload.length > 0) {
            charts.workload = new Chart(document.getElementById('workloadChart').getContext('2d'), {
                type: 'bar',
                data: {
                    labels: d.workload.map(w => w.Name),
                    datasets: [
                        { label: 'Active', data: d.workload.map(w => w.Active), backgroundColor: '#f28e2b', borderRadius: 3 },
                        { label: 'Completed', data: d.workload.map(w => w.Completed), backgroundColor: '#59a14f', borderRadius: 3 }
                    ]
                },
                options: chartOpts({ indexAxis: 'y', stacked: true, legend: true })
            });
        }

        // Department
        if (d.deptStats.length > 0) {
            charts.dept = new Chart(document.getElementById('deptChart').getContext('2d'), {
                type: 'bar',
                data: {
                    labels: d.deptStats.map(ds => ds.Department),
                    datasets: [
                        { label: 'Total', data: d.deptStats.map(ds => ds.TotalTasks), backgroundColor: '#4e79a7', borderRadius: 3 },
                        { label: 'Completed', data: d.deptStats.map(ds => ds.CompletedTasks), backgroundColor: '#76b7b2', borderRadius: 3 }
                    ]
                },
                options: chartOpts({ legend: true })
            });
        }

        // Work Hours
        charts.hours = new Chart(document.getElementById('workHoursChart').getContext('2d'), {
            type: 'bar',
            data: {
                labels: d.workHours.map(w => fmtDate(w.Date)),
                datasets: [{ label: 'Hours', data: d.workHours.map(w => (w.Minutes / 60).toFixed(1)), backgroundColor: '#76b7b2', borderColor: '#5a9e99', borderWidth: 1, borderRadius: 3 }]
            },
            options: chartOpts({ noLegend: true, yCallback: function (v) { return v + 'h'; } })
        });

        // Project Progress
        if (d.projectProgress.length > 0) {
            charts.progress = new Chart(document.getElementById('progressChart').getContext('2d'), {
                type: 'bar',
                data: {
                    labels: d.projectProgress.map(p => p.Name),
                    datasets: [
                        { label: 'Completed', data: d.projectProgress.map(p => p.Completed), backgroundColor: '#59a14f', borderRadius: 3 },
                        { label: 'Pending', data: d.projectProgress.map(p => p.Pending), backgroundColor: '#e15759', borderRadius: 3 }
                    ]
                },
                options: chartOpts({ indexAxis: 'y', stacked: true, legend: true })
            });
        }

        if (typeof gsap !== 'undefined') {
            gsap.from('.ad-chart-box', { y: 15, duration: 0.5, stagger: 0.1, ease: 'power2.out', delay: 0.3, clearProps: 'all' });
        }
    }

    function chartOpts(cfg) {
        cfg = cfg || {};
        return {
            indexAxis: cfg.indexAxis || 'x',
            responsive: true, maintainAspectRatio: false,
            plugins: {
                legend: cfg.noLegend ? { display: false } : { position: 'bottom', labels: { boxWidth: 12, padding: 10 } },
                tooltip: { backgroundColor: '#2d3436', titleColor: '#faf9f6', bodyColor: '#faf9f6' }
            },
            scales: {
                x: { stacked: !!cfg.stacked, beginAtZero: true, grid: { color: 'rgba(26,26,26,0.06)' }, ticks: Object.assign({ maxRotation: 0, autoSkip: true }, cfg.yCallback && cfg.indexAxis !== 'y' ? { callback: cfg.yCallback } : {}) },
                y: { stacked: !!cfg.stacked, beginAtZero: true, grid: { display: cfg.indexAxis === 'y' ? false : true, color: 'rgba(26,26,26,0.06)' }, ticks: cfg.yCallback && cfg.indexAxis !== 'y' ? {} : (cfg.yCallback ? { callback: cfg.yCallback } : {}) }
            }
        };
    }

    // ==================== LISTS ====================
    function renderLists(d) {
        // Top Performers
        var tp = $('#topPerformers');
        tp.empty();
        if (!d.topPerformers.length) { tp.html('<div class="ad-empty">No data</div>'); }
        else {
            d.topPerformers.forEach(function (p, i) {
                tp.append(
                    '<div class="ad-list-item ad-performer">' +
                    '<div class="ad-performer-rank">#' + (i + 1) + '</div>' +
                    '<div class="ad-performer-info"><div class="ad-item-title">' + esc(p.Name) + '</div><div class="ad-item-sub">' + esc(p.Department) + ' &middot; ' + p.CompletedTasks + ' done</div></div>' +
                    '<div class="ad-performer-pts">' + p.Points + ' pts</div>' +
                    '</div>'
                );
            });
        }

        // Recent Tasks
        var rt = $('#recentTasks');
        rt.empty();
        if (!d.recentTasks.length) { rt.html('<div class="ad-empty">No recent tasks</div>'); }
        else {
            d.recentTasks.forEach(function (t) {
                var sc = t.Status.toLowerCase().replace(/\s+/g, '-');
                rt.append(
                    '<div class="ad-list-item"><div class="ad-item-row"><div><div class="ad-item-title">' + esc(t.TaskTitle) + '</div>' +
                    '<div class="ad-item-sub">' + esc(t.ProjectName) + ' &middot; ' + esc(t.AssignedTo) + '</div></div>' +
                    '<span class="ad-status-badge ' + sc + '">' + t.Status + '</span></div>' +
                    '<div class="ad-item-sub" style="margin-top:4px;">Due: ' + t.DueDate + '</div></div>'
                );
            });
        }

        // Current Projects
        var cp = $('#currentProjects');
        cp.empty();
        if (!d.currentProjects.length) { cp.html('<div class="ad-empty">No active projects</div>'); }
        else {
            d.currentProjects.forEach(function (p) {
                var sc = p.Status.toLowerCase().replace(/\s+/g, '-');
                cp.append(
                    '<div class="ad-list-item"><div class="ad-item-row"><div><div class="ad-item-title">' + esc(p.ProjectName) + '</div>' +
                    '<div class="ad-item-sub">' + esc(p.ClientName) + '</div></div>' +
                    '<span class="ad-status-badge ' + sc + '">' + p.Status + '</span></div>' +
                    '<div class="ad-item-sub" style="margin-top:4px;">Active Tasks: <strong>' + p.ActiveTaskCount + '</strong> &middot; Due: ' + p.EndDate + '</div></div>'
                );
            });
        }

        if (typeof gsap !== 'undefined') {
            gsap.from('.ad-list-box', { y: 10, duration: 0.4, stagger: 0.1, ease: 'power2.out', delay: 0.6, clearProps: 'all' });
        }
    }

    // ==================== PROJECT CARDS ====================
    function loadProjectCards(page) {
        projPage = page;
        $.ajax({
            type: "POST", url: "AdminDashBoard.aspx/GetAdminProjectCards",
            contentType: "application/json; charset=utf-8",
            data: JSON.stringify({ page: page, pageSize: projSize }), dataType: "json",
            success: function (r) {
                var d = r.d;
                if (!d.success) return;
                var c = $('#projectCards');
                c.empty();
                if (!d.projects.length) { c.html('<div class="ad-empty">No projects with remaining tasks</div>'); return; }
                d.projects.forEach(function (p) {
                    var h = '<div class="ad-proj-card" onclick="openDrill(' + p.ProjectID + ',\'' + esc(p.ProjectName) + '\')">';
                    h += '<div class="ad-proj-name">' + esc(p.ProjectName) + '</div>';
                    h += '<div class="ad-proj-client">' + esc(p.ClientName) + '</div>';
                    h += '<div class="ad-proj-badges">';
                    h += '<span class="ad-badge pending">Pending: ' + p.PendingTasks + '</span>';
                    h += '<span class="ad-badge wip">WIP: ' + p.InProgressTasks + '</span>';
                    h += '<span class="ad-badge done">Done: ' + p.CompletedTasks + '</span>';
                    if (p.OverdueTasks > 0) h += '<span class="ad-badge overdue">Overdue: ' + p.OverdueTasks + '</span>';
                    h += '</div>';
                    if (p.LatestDueDate) h += '<div class="ad-proj-due">Latest due: ' + p.LatestDueDate + '</div>';
                    h += '</div>';
                    c.append(h);
                });
                renderPag('projPagination', page, d.totalPages, loadProjectCards);
                if (typeof gsap !== 'undefined') gsap.from('.ad-proj-card', { y: 12, duration: 0.4, stagger: 0.06, ease: 'power2.out', clearProps: 'all' });
            }
        });
    }

    // ==================== DRILL-DOWN MODAL ====================
    function openDrill(pid, pname) {
        drillProjId = pid; drillPg = 1;
        $('#drillTitle').text(pname + ' — Tasks');
        $('#drillModal').addClass('show');
        document.body.style.overflow = 'hidden';
        loadDrill();
    }
    function closeDrill() { $('#drillModal').removeClass('show'); document.body.style.overflow = ''; }

    function loadDrill() {
        $.ajax({
            type: "POST", url: "AdminDashBoard.aspx/GetAdminProjectTasks",
            contentType: "application/json; charset=utf-8",
            data: JSON.stringify({ projectId: drillProjId, page: drillPg, pageSize: drillSz }), dataType: "json",
            success: function (r) {
                var d = r.d;
                if (!d.success) return;
                var tb = $('#drillBody'); tb.empty();
                d.tasks.forEach(function (t) {
                    var sc = t.Status.toLowerCase().replace(/\s+/g, '-');
                    tb.append('<tr><td>' + esc(t.TaskTitle) + '</td><td><span class="ad-status-badge ' + sc + '">' + t.Status + '</span></td><td>' + esc(t.AssignedTo) + '</td><td>' + t.DueDate + '</td><td>' + t.Points + '</td></tr>');
                });
                if (!d.tasks.length) tb.append('<tr><td colspan="5" class="ad-empty">No tasks</td></tr>');
                renderPag('drillPag', drillPg, d.totalPages, function (p) { drillPg = p; loadDrill(); });
            }
        });
    }

    $('#drillModal').on('click', function (e) { if (e.target === this) closeDrill(); });
    $(document).on('keydown', function (e) { if (e.key === 'Escape') closeDrill(); });

    // ==================== PAGINATION ====================
    function renderPag(cid, cur, total, cb) {
        var c = $('#' + cid); c.empty();
        if (total <= 1) return;
        c.append('<button type="button" class="ad-pg-btn" ' + (cur <= 1 ? 'disabled' : '') + '>&laquo;</button>');
        c.children().last().on('click', function () { if (cur > 1) cb(cur - 1); });
        var s = Math.max(1, cur - 2), e = Math.min(total, s + 4);
        if (e - s < 4) s = Math.max(1, e - 4);
        for (var i = s; i <= e; i++) {
            (function (pg) {
                c.append('<button type="button" class="ad-pg-btn' + (pg === cur ? ' active' : '') + '">' + pg + '</button>');
                c.children().last().on('click', function () { cb(pg); });
            })(i);
        }
        c.append('<button type="button" class="ad-pg-btn" ' + (cur >= total ? 'disabled' : '') + '>&raquo;</button>');
        c.children().last().on('click', function () { if (cur < total) cb(cur + 1); });
    }

    // ==================== UTILS ====================
    function fmtDate(s) { var d = new Date(s); return (d.getMonth() + 1) + '/' + d.getDate(); }
    function esc(s) { if (!s) return ''; var d = document.createElement('div'); d.appendChild(document.createTextNode(s)); return d.innerHTML; }
</script>
</asp:Content>
