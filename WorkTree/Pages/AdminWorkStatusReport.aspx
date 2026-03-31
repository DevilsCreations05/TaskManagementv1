<%@ Page Title="Admin Work Status Report" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="AdminWorkStatusReport.aspx.cs" Inherits="WorkTree.Pages.AdminWorkStatusReport" %>

<%@ Register Src="~/Modules/DailyWorkStatusPopup.ascx" TagPrefix="uc" TagName="DailyWorkStatusPopup" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <!-- jQuery -->
    <script src="../Scripts/jquery-3.6.4.min.js"></script>

    <!-- Tailwind CSS (CDN only - JIT compiler) -->
    <script src="https://cdn.tailwindcss.com"></script>

    <!-- Select2 -->
    <link href="../Styles/select2.min.css" rel="stylesheet" />
    <script src="../Scripts/select2.min.js"></script>

    <!-- Flatpickr -->
    <link rel="stylesheet" href="../Styles/flatpickr.min.css" />
    <script src="../Scripts/flatpickr.min.js"></script>

    <style>
        /* Comic Book Theme for Admin Report Page */
        .report-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
            font-family: 'Comic Neue', cursive;
        }

        .report-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .report-header h1 {
            font-size: 2rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 2px;
            border-bottom: 4px solid #000;
            display: inline-block;
            padding-bottom: 10px;
        }

        .admin-badge {
            background: #e74c3c;
            color: #fff;
            padding: 4px 12px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            border: 2px solid #c0392b;
            margin-left: 10px;
            vertical-align: middle;
        }

        /* Filter Section */
        .filter-section {
            background: #fff;
            border: 3px solid #000;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 5px 5px 0 #000;
        }

        .filter-row {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            align-items: flex-end;
        }

        .filter-group {
            flex: 1;
            min-width: 150px;
        }

        .filter-group.wide {
            min-width: 250px;
        }

        .filter-group label {
            display: block;
            font-weight: 700;
            margin-bottom: 5px;
            text-transform: uppercase;
            font-size: 0.85rem;
        }

        .filter-group input,
        .filter-group select {
            width: 100%;
            padding: 10px;
            border: 2px solid #000;
            font-family: 'Comic Neue', cursive;
        }

        .filter-btn {
            background: #000;
            color: #fff;
            border: 3px solid #000;
            padding: 10px 25px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            cursor: pointer;
            text-transform: uppercase;
            box-shadow: 3px 3px 0 #333;
        }

        .filter-btn:hover {
            background: #333;
        }

        .filter-btn.secondary {
            background: #fff;
            color: #000;
        }

        .filter-btn.export {
            background: #27ae60;
            border-color: #27ae60;
        }

        .filter-btn.export:hover {
            background: #219a52;
        }

        /* Summary Cards */
        .summary-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }

        .summary-card {
            background: #fff;
            border: 3px solid #000;
            padding: 20px;
            text-align: center;
            box-shadow: 4px 4px 0 #000;
        }

        .summary-card .value {
            font-size: 2rem;
            font-weight: 700;
        }

        .summary-card .label {
            font-size: 0.85rem;
            text-transform: uppercase;
            color: #666;
            margin-top: 5px;
        }

        .summary-card.highlight {
            background: #f0f0f0;
        }

        .summary-card.employees {
            border-color: #3498db;
        }

        .summary-card.employees .value {
            color: #3498db;
        }

        /* Table Section */
        .table-section {
            background: #fff;
            border: 3px solid #000;
            box-shadow: 5px 5px 0 #000;
            overflow: hidden;
        }

        .table-header {
            background: #000;
            color: #fff;
            padding: 15px 20px;
            font-weight: 700;
            text-transform: uppercase;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .report-table {
            width: 100%;
            border-collapse: collapse;
        }

        .report-table th {
            background: #f5f5f5;
            padding: 12px 15px;
            text-align: left;
            font-weight: 700;
            text-transform: uppercase;
            font-size: 0.85rem;
            border-bottom: 2px solid #000;
        }

        .report-table td {
            padding: 12px 15px;
            border-bottom: 1px solid #ddd;
        }

        .report-table tr:hover {
            background: #f9f9f9;
            cursor: pointer;
        }

        .report-table tr:last-child td {
            border-bottom: none;
        }

        .employee-info {
            display: flex;
            flex-direction: column;
        }

        .employee-name {
            font-weight: 700;
        }

        .employee-dept {
            font-size: 0.8rem;
            color: #666;
        }

        .status-badge {
            display: inline-block;
            padding: 4px 10px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            border: 2px solid #000;
        }

        .status-badge.draft {
            background: #fff3cd;
            color: #856404;
        }

        .status-badge.submitted {
            background: #d4edda;
            color: #155724;
        }

        /* Pagination */
        .pagination-section {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 15px 20px;
            background: #f5f5f5;
            border-top: 2px solid #000;
        }

        .pagination-info {
            font-size: 0.9rem;
        }

        .pagination-buttons {
            display: flex;
            gap: 5px;
        }

        .page-btn {
            background: #fff;
            border: 2px solid #000;
            padding: 8px 15px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            cursor: pointer;
        }

        .page-btn:hover {
            background: #000;
            color: #fff;
        }

        .page-btn.active {
            background: #000;
            color: #fff;
        }

        .page-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        /* Loading Overlay */
        .loading-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(255,255,255,0.9);
            z-index: 1000;
            justify-content: center;
            align-items: center;
        }

        .loading-spinner {
            width: 50px;
            height: 50px;
            border: 4px solid #ccc;
            border-top-color: #000;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* No Data */
        .no-data {
            text-align: center;
            padding: 40px;
            color: #666;
        }

        .no-data i {
            font-size: 3rem;
            margin-bottom: 15px;
            display: block;
        }

        /* Select2 Custom Styling */
        .select2-container--default .select2-selection--single {
            border: 2px solid #000 !important;
            border-radius: 0 !important;
            height: 42px !important;
            padding: 5px !important;
        }

        .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 30px !important;
        }

        .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 40px !important;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .filter-row {
                flex-direction: column;
            }

            .filter-group {
                width: 100%;
            }

            .report-table {
                font-size: 0.85rem;
            }

            .report-table th,
            .report-table td {
                padding: 8px 10px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <uc:DailyWorkStatusPopup runat="server" ID="DailyWorkStatusPopup" />

    <!-- Loading Overlay -->
    <div class="loading-overlay" id="loadingOverlay">
        <div class="loading-spinner"></div>
    </div>

    <div class="report-container">
        <!-- Header -->
        <div class="report-header">
            <h1>
                <i class="bx bx-group"></i> Work Status Report
                <span class="admin-badge">Admin</span>
            </h1>
        </div>

        <!-- Filter Section -->
        <div class="filter-section">
            <div class="filter-row">
                <div class="filter-group wide">
                    <label>Employee</label>
                    <select id="employeeFilter">
                        <option value="">All Employees</option>
                    </select>
                </div>
                <div class="filter-group">
                    <label>From Date</label>
                    <input type="text" id="fromDate" placeholder="Select date" />
                </div>
                <div class="filter-group">
                    <label>To Date</label>
                    <input type="text" id="toDate" placeholder="Select date" />
                </div>
                <div class="filter-group">
                    <label>Status</label>
                    <select id="statusFilter">
                        <option value="">All Status</option>
                        <option value="Draft">Draft</option>
                        <option value="Submitted">Submitted</option>
                    </select>
                </div>
                <div class="filter-group" style="flex: 0;">
                    <label>&nbsp;</label>
                    <button type="button" class="filter-btn" onclick="loadReport()">
                        <i class="bx bx-search"></i> Search
                    </button>
                </div>
                <div class="filter-group" style="flex: 0;">
                    <label>&nbsp;</label>
                    <button type="button" class="filter-btn secondary" onclick="resetFilters()">
                        <i class="bx bx-reset"></i> Reset
                    </button>
                </div>
            </div>
        </div>

        <!-- Summary Section -->
        <div class="summary-section" id="summarySection">
            <div class="summary-card employees">
                <div class="value" id="summaryEmployees">0</div>
                <div class="label">Employees</div>
            </div>
            <div class="summary-card highlight">
                <div class="value" id="summaryTotalEntries">0</div>
                <div class="label">Total Entries</div>
            </div>
            <div class="summary-card">
                <div class="value" id="summaryTotalHours">0h</div>
                <div class="label">Total Hours</div>
            </div>
            <div class="summary-card">
                <div class="value" id="summaryAvgHours">0h</div>
                <div class="label">Avg Hours/Entry</div>
            </div>
            <div class="summary-card">
                <div class="value" id="summarySubmitted">0</div>
                <div class="label">Submitted</div>
            </div>
            <div class="summary-card">
                <div class="value" id="summaryDraft">0</div>
                <div class="label">Draft</div>
            </div>
        </div>

        <!-- Table Section -->
        <div class="table-section">
            <div class="table-header">
                <span><i class="bx bx-list-ul"></i> Work Status Records</span>
                <span id="recordCount">0 records</span>
            </div>

            <div style="overflow-x: auto;">
                <table class="report-table">
                    <thead>
                        <tr>
                            <th>Employee</th>
                            <th>Date</th>
                            <th>From</th>
                            <th>To</th>
                            <th>Total Hours</th>
                            <th>Tasks</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody id="reportTableBody">
                        <tr>
                            <td colspan="7" class="no-data">
                                <i class="bx bx-loader-circle"></i>
                                Loading...
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- Pagination -->
            <div class="pagination-section">
                <div class="pagination-info">
                    Showing <span id="showingFrom">0</span> to <span id="showingTo">0</span> of <span id="totalRecords">0</span> records
                </div>
                <div class="pagination-buttons" id="paginationButtons">
                    <!-- Pagination buttons will be added dynamically -->
                </div>
            </div>
        </div>
    </div>

    <script>
        // Report state
        let currentPage = 1;
        let pageSize = 20;
        let totalCount = 0;

        $(document).ready(function() {
            // Initialize date pickers
            flatpickr("#fromDate", {
                dateFormat: "Y-m-d",
                defaultDate: new Date().fp_incr(-30)
            });

            flatpickr("#toDate", {
                dateFormat: "Y-m-d",
                defaultDate: new Date()
            });

            // Initialize Select2
            $('#statusFilter').select2({
                width: '100%',
                minimumResultsForSearch: Infinity
            });

            // Load employees for filter
            loadEmployees();

            // Load initial report
            loadReport();
        });

        function showLoading(show) {
            document.getElementById('loadingOverlay').style.display = show ? 'flex' : 'none';
        }

        function loadEmployees() {
            $.ajax({
                type: "POST",
                url: "AdminWorkStatusReport.aspx/GetAllEmployees",
                data: "{}",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function(response) {
                    console.log('Employees response:', response);
                    if (response.d && response.d.success) {
                        const select = $('#employeeFilter');
                        select.empty();
                        select.append('<option value="">All Employees</option>');

                        response.d.data.forEach(function(emp) {
                            select.append(`<option value="${emp.EmployeeID}">${emp.EmployeeName} (${emp.Department || 'N/A'})</option>`);
                        });

                        // Initialize Select2 for employee filter
                        select.select2({
                            width: '100%',
                            placeholder: 'Select Employee'
                        });
                    } else {
                        console.error('Error loading employees:', response.d ? response.d.error : 'Unknown error');
                    }
                },
                error: function(xhr, status, error) {
                    console.error('Error loading employees:', error, xhr.responseText);
                }
            });
        }

        function loadReport(page = 1) {
            currentPage = page;
            const employeeId = document.getElementById('employeeFilter').value;
            const fromDate = document.getElementById('fromDate').value;
            const toDate = document.getElementById('toDate').value;
            const status = document.getElementById('statusFilter').value;

            console.log('Loading report with filters:', { employeeId, fromDate, toDate, status, page });
            showLoading(true);

            $.ajax({
                type: "POST",
                url: "AdminWorkStatusReport.aspx/GetAdminWorkStatusReport",
                data: JSON.stringify({
                    employeeId: employeeId ? parseInt(employeeId) : null,
                    fromDate: fromDate || null,
                    toDate: toDate || null,
                    status: status || null,
                    pageNumber: page,
                    pageSize: pageSize
                }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function(response) {
                    showLoading(false);
                    console.log('Report response:', response);
                    if (response.d && response.d.success) {
                        renderReport(response.d);
                    } else {
                        showError(response.d ? response.d.error : 'Unknown error');
                    }
                },
                error: function(xhr, status, error) {
                    showLoading(false);
                    console.error('Report error:', error, xhr.responseText);
                    showError('Error loading report: ' + error);
                }
            });
        }

        function renderReport(data) {
            console.log('Rendering report data:', data);
            totalCount = data.totalCount || 0;

            // Update summary (with null checks)
            const summary = data.summary || {};
            document.getElementById('summaryEmployees').textContent = summary.TotalEmployees || 0;
            document.getElementById('summaryTotalEntries').textContent = summary.TotalEntries || 0;
            document.getElementById('summaryTotalHours').textContent = formatHours(summary.TotalMinutes || 0);
            document.getElementById('summaryAvgHours').textContent = formatHours(summary.AvgMinutesPerEntry || 0);
            document.getElementById('summarySubmitted').textContent = summary.SubmittedCount || 0;
            document.getElementById('summaryDraft').textContent = summary.DraftCount || 0;

            // Update record count
            document.getElementById('recordCount').textContent = totalCount + ' records';

            // Update table
            const tbody = document.getElementById('reportTableBody');
            const records = data.records || [];
            console.log('Records to render:', records.length, records);

            if (records.length === 0) {
                tbody.innerHTML = `
                    <tr>
                        <td colspan="7" class="no-data">
                            <i class="bx bx-calendar-x"></i>
                            No work status records found for the selected criteria.
                        </td>
                    </tr>
                `;
            } else {
                tbody.innerHTML = records.map(record => `
                    <tr onclick="viewWorkStatus('${record.WorkDate}', ${record.EmployeeID})">
                        <td>
                            <div class="employee-info">
                                <span class="employee-name">${escapeHtml(record.EmployeeName)}</span>
                                <span class="employee-dept">${escapeHtml(record.Department || 'N/A')}</span>
                            </div>
                        </td>
                        <td><strong>${formatDate(record.WorkDate)}</strong></td>
                        <td>${record.FromTime}</td>
                        <td>${record.ToTime}</td>
                        <td>${formatHours(record.TotalMinutes)}</td>
                        <td>${record.TaskCount} tasks</td>
                        <td><span class="status-badge ${record.Status.toLowerCase()}">${record.Status}</span></td>
                    </tr>
                `).join('');
            }

            // Update pagination
            updatePagination();
        }

        function viewWorkStatus(date, employeeId) {
            // Open popup in read-only mode with the employee's data
            openWorkStatusPopup(date, employeeId);
        }

        function formatDate(dateStr) {
            const date = new Date(dateStr);
            const options = { weekday: 'short', year: 'numeric', month: 'short', day: 'numeric' };
            return date.toLocaleDateString('en-US', options);
        }

        function formatHours(minutes) {
            if (!minutes) return '0h';
            const hours = Math.floor(minutes / 60);
            const mins = minutes % 60;
            if (mins === 0) return hours + 'h';
            return hours + 'h ' + mins + 'm';
        }

        function escapeHtml(str) {
            if (!str) return '';
            const div = document.createElement('div');
            div.textContent = str;
            return div.innerHTML;
        }

        function updatePagination() {
            const totalPages = Math.ceil(totalCount / pageSize);
            const from = totalCount === 0 ? 0 : (currentPage - 1) * pageSize + 1;
            const to = Math.min(currentPage * pageSize, totalCount);

            document.getElementById('showingFrom').textContent = from;
            document.getElementById('showingTo').textContent = to;
            document.getElementById('totalRecords').textContent = totalCount;

            const paginationDiv = document.getElementById('paginationButtons');
            let html = '';

            // Previous button
            html += `<button class="page-btn" onclick="loadReport(${currentPage - 1})" ${currentPage === 1 ? 'disabled' : ''}>
                <i class="bx bx-chevron-left"></i>
            </button>`;

            // Page numbers
            const maxPages = 5;
            let startPage = Math.max(1, currentPage - Math.floor(maxPages / 2));
            let endPage = Math.min(totalPages, startPage + maxPages - 1);

            if (endPage - startPage < maxPages - 1) {
                startPage = Math.max(1, endPage - maxPages + 1);
            }

            for (let i = startPage; i <= endPage; i++) {
                html += `<button class="page-btn ${i === currentPage ? 'active' : ''}" onclick="loadReport(${i})">${i}</button>`;
            }

            // Next button
            html += `<button class="page-btn" onclick="loadReport(${currentPage + 1})" ${currentPage >= totalPages ? 'disabled' : ''}>
                <i class="bx bx-chevron-right"></i>
            </button>`;

            paginationDiv.innerHTML = html;
        }

        function resetFilters() {
            // Reset employee
            $('#employeeFilter').val('').trigger('change');

            // Reset dates to last 30 days
            const fromPicker = document.getElementById('fromDate')._flatpickr;
            const toPicker = document.getElementById('toDate')._flatpickr;

            fromPicker.setDate(new Date().fp_incr(-30));
            toPicker.setDate(new Date());

            // Reset status
            $('#statusFilter').val('').trigger('change');

            // Reload report
            loadReport();
        }

        function showError(message) {
            Swal.fire({
                icon: 'error',
                title: 'Error',
                text: message,
                confirmButtonColor: '#000'
            });
        }
    </script>
</asp:Content>
