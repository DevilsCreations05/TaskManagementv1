<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DailyWorkStatusPopup.ascx.cs" Inherits="WorkTree.Modules.DailyWorkStatusPopup" %>

<!-- Select2 CSS -->
<link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

<style type="text/css">
    /* ============================================================
       Daily Work Status Popup — Paper Sketch Theme
       ============================================================ */
    #workStatusOverlay {
        display: none;
        position: fixed;
        top: 0; left: 0;
        width: 100%; height: 100%;
        background: rgba(0,0,0,0.45);
        backdrop-filter: blur(2px);
        z-index: 1999;
    }

    #workStatusPopupWrapper {
        display: none;
        position: fixed;
        top: 50%; left: 50%;
        transform: translate(-50%, -50%);
        width: 92%;
        max-width: 900px;
        max-height: 92vh;
        background: #faf9f6;
        border: 2px solid #1a1a1a;
        border-radius: 4px;
        box-shadow: 4px 4px 0 rgba(26,26,26,0.12);
        z-index: 2000;
        font-family: 'Comic Neue', cursive;
        overflow: hidden;
        flex-direction: column;
    }

    #workStatusPopupWrapper.show {
        display: flex;
    }

    /* ---- Header ---- */
    .ws-popup-header {
        background: #1a1a1a;
        color: #faf9f6;
        padding: 12px 18px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-shrink: 0;
    }

    .ws-popup-header h3 {
        margin: 0;
        font-weight: 700;
        font-size: 1.05rem;
        letter-spacing: 0.5px;
    }

    .ws-header-left {
        display: flex;
        align-items: center;
        gap: 10px;
        flex-wrap: wrap;
    }

    .ws-header-right {
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .ws-badge {
        padding: 3px 8px;
        font-size: 0.7rem;
        font-weight: 700;
        border: 1.5px solid #faf9f6;
        border-radius: 3px;
        text-transform: uppercase;
        letter-spacing: 0.3px;
    }

    .ws-badge.editable { background: #2ecc71; color: #fff; }
    .ws-badge.readonly { background: #e74c3c; color: #fff; }
    .ws-badge.draft { background: #f39c12; color: #fff; }
    .ws-badge.submitted { background: #27ae60; color: #fff; }

    .ws-close-btn {
        background: transparent;
        color: #faf9f6;
        border: 1.5px solid rgba(250,249,246,0.4);
        border-radius: 3px;
        font-size: 1.3rem;
        cursor: pointer;
        width: 30px; height: 30px;
        display: flex;
        align-items: center;
        justify-content: center;
        transition: all 0.15s;
    }

    .ws-close-btn:hover {
        background: #faf9f6;
        color: #1a1a1a;
    }

    #wsDatePicker {
        padding: 5px 8px;
        border: 1.5px solid rgba(250,249,246,0.4);
        border-radius: 3px;
        background: transparent;
        color: #faf9f6;
        font-family: 'Comic Neue', cursive;
        font-size: 0.85rem;
    }

    /* ---- Body ---- */
    .ws-popup-body {
        padding: 16px 18px;
        overflow-y: auto;
        flex: 1;
    }

    /* ---- Time Bar ---- */
    .ws-time-bar {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 10px 14px;
        background: #fff;
        border: 1.5px solid #1a1a1a;
        border-radius: 3px;
        margin-bottom: 14px;
        flex-wrap: wrap;
    }

    .ws-time-bar label {
        font-weight: 700;
        font-size: 0.78rem;
        text-transform: uppercase;
        color: #555;
        margin-bottom: 0;
        white-space: nowrap;
    }

    .ws-time-bar input[type="time"],
    .ws-time-bar input[type="number"] {
        padding: 6px 8px;
        border: 1.5px solid #1a1a1a;
        border-radius: 3px;
        font-family: 'Comic Neue', cursive;
        font-size: 0.9rem;
        background: #faf9f6;
        width: 110px;
    }

    .ws-time-bar input:focus {
        outline: none;
        box-shadow: 2px 2px 0 rgba(26,26,26,0.1);
    }

    .ws-time-bar input:disabled {
        background: #eee;
        cursor: not-allowed;
    }

    .ws-time-group {
        display: flex;
        align-items: center;
        gap: 5px;
    }

    .ws-time-sep {
        color: #999;
        font-size: 0.9rem;
    }

    .ws-time-bar .ws-btn {
        margin-left: auto;
    }

    /* ---- Buttons ---- */
    .ws-btn {
        padding: 7px 14px;
        border: 1.5px solid #1a1a1a;
        border-radius: 3px;
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        font-size: 0.82rem;
        cursor: pointer;
        text-transform: uppercase;
        letter-spacing: 0.3px;
        transition: all 0.15s;
        display: inline-flex;
        align-items: center;
        gap: 5px;
    }

    .ws-btn:hover { box-shadow: 2px 2px 0 rgba(26,26,26,0.12); }
    .ws-btn:active { box-shadow: none; transform: translate(1px, 1px); }

    .ws-btn-primary { background: #1a1a1a; color: #faf9f6; }
    .ws-btn-primary:hover { background: #333; }

    .ws-btn-secondary { background: #fff; color: #1a1a1a; }
    .ws-btn-secondary:hover { background: #f0eeeb; }

    .ws-btn-success { background: #27ae60; color: #fff; border-color: #219a52; }
    .ws-btn-success:hover { background: #2ecc71; }

    .ws-btn-danger { background: #e74c3c; color: #fff; border-color: #c0392b; }

    .ws-btn-sm {
        padding: 4px 8px;
        font-size: 0.75rem;
    }

    /* ---- Entries Table ---- */
    .ws-table-wrap {
        background: #fff;
        border: 1.5px solid #1a1a1a;
        border-radius: 3px;
        margin-bottom: 14px;
        overflow: hidden;
    }

    .ws-table-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 10px 14px;
        border-bottom: 1.5px solid #1a1a1a;
        background: #faf9f6;
    }

    .ws-table-header h4 {
        margin: 0;
        font-size: 0.9rem;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 0.3px;
    }

    .ws-table {
        width: 100%;
        border-collapse: collapse;
    }

    .ws-table thead th {
        padding: 8px 10px;
        font-size: 0.72rem;
        font-weight: 700;
        text-transform: uppercase;
        color: #777;
        border-bottom: 1.5px solid #e0ddd8;
        text-align: left;
        background: #faf9f6;
        white-space: nowrap;
    }

    .ws-table tbody tr {
        border-bottom: 1px solid #eae7e2;
        transition: background 0.1s;
    }

    .ws-table tbody tr:hover {
        background: rgba(26,26,26,0.02);
    }

    .ws-table tbody tr.ws-auto-filled {
        border-left: 3px solid #3498db;
    }

    .ws-table tbody tr.ws-pending {
        border-left: 3px solid #e67e22;
    }

    .ws-table tbody td {
        padding: 6px 10px;
        vertical-align: middle;
        font-size: 0.88rem;
    }

    .ws-table .ws-col-num { width: 36px; text-align: center; }
    .ws-table .ws-col-project { width: 22%; }
    .ws-table .ws-col-task { width: 22%; }
    .ws-table .ws-col-desc { }
    .ws-table .ws-col-min { width: 75px; }
    .ws-table .ws-col-act { width: 36px; text-align: center; }

    .ws-table td .ws-row-num {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 22px; height: 22px;
        background: #1a1a1a;
        color: #faf9f6;
        font-size: 0.7rem;
        font-weight: 700;
        border-radius: 2px;
    }

    .ws-table td input[type="text"],
    .ws-table td input[type="number"] {
        width: 100%;
        padding: 5px 7px;
        border: 1.5px solid #d0cdc8;
        border-radius: 3px;
        font-family: 'Comic Neue', cursive;
        font-size: 0.88rem;
        background: #faf9f6;
        box-sizing: border-box;
    }

    .ws-table td input:focus {
        outline: none;
        border-color: #1a1a1a;
        box-shadow: 1px 1px 0 rgba(26,26,26,0.08);
    }

    .ws-table td input:disabled {
        background: #eee;
        cursor: not-allowed;
    }

    .ws-table td input[type="number"] {
        text-align: center;
    }

    .ws-btn-remove-row {
        background: transparent;
        border: 1.5px solid #ccc;
        border-radius: 3px;
        color: #999;
        width: 24px; height: 24px;
        font-size: 1rem;
        cursor: pointer;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        transition: all 0.15s;
        padding: 0;
    }

    .ws-btn-remove-row:hover {
        background: #e74c3c;
        border-color: #e74c3c;
        color: #fff;
    }

    .ws-no-entries {
        padding: 24px;
        text-align: center;
        color: #999;
        font-size: 0.88rem;
    }

    /* Read-only text (admin view) */
    .ws-readonly-val {
        font-size: 0.88rem;
        color: #333;
    }

    /* ---- Select2 inside table ---- */
    .ws-table td .select2-container { width: 100% !important; }

    .ws-table td .select2-selection--single {
        border: 1.5px solid #d0cdc8 !important;
        border-radius: 3px !important;
        height: 32px !important;
        padding: 2px 4px !important;
        background-color: #faf9f6 !important;
        font-size: 0.84rem !important;
    }

    .ws-table td .select2-selection__rendered {
        line-height: 26px !important;
        color: #1a1a1a !important;
        font-size: 0.84rem !important;
        padding-left: 4px !important;
    }

    .ws-table td .select2-selection__arrow {
        height: 30px !important;
    }

    /* Select2 dropdown global overrides */
    .select2-container--default .select2-results__option {
        color: #1a1a1a !important;
        background-color: #fff !important;
        padding: 6px 10px !important;
        font-size: 0.85rem !important;
    }

    .select2-container--default .select2-results__option--highlighted[aria-selected] {
        background-color: #1a1a1a !important;
        color: #faf9f6 !important;
    }

    .select2-container--default .select2-results__option[aria-selected=true] {
        background-color: #f0eeeb !important;
        color: #1a1a1a !important;
    }

    .select2-dropdown {
        border: 1.5px solid #1a1a1a !important;
        border-radius: 3px !important;
        background-color: #fff !important;
    }

    .select2-search--dropdown .select2-search__field {
        border: 1.5px solid #d0cdc8 !important;
        border-radius: 3px !important;
        color: #1a1a1a !important;
        background-color: #faf9f6 !important;
    }

    /* ---- Summary Bar ---- */
    .ws-summary-bar {
        display: flex;
        align-items: center;
        gap: 20px;
        padding: 10px 14px;
        background: #fff;
        border: 1.5px solid #1a1a1a;
        border-radius: 3px;
        margin-bottom: 14px;
        flex-wrap: wrap;
    }

    .ws-summary-item {
        display: flex;
        align-items: center;
        gap: 6px;
    }

    .ws-summary-label {
        font-size: 0.75rem;
        font-weight: 700;
        text-transform: uppercase;
        color: #888;
    }

    .ws-summary-value {
        font-size: 1rem;
        font-weight: 700;
        color: #1a1a1a;
    }

    .ws-summary-value.over { color: #e74c3c; }
    .ws-summary-value.done { color: #27ae60; }
    .ws-summary-value.left { color: #e67e22; }

    /* ---- Suggestions ---- */
    .ws-suggestions {
        background: #fffbf0;
        border: 1.5px solid #e8d9a8;
        border-radius: 3px;
        padding: 10px 14px;
        margin-bottom: 14px;
    }

    .ws-suggestions h4 {
        margin: 0 0 8px;
        font-size: 0.82rem;
        font-weight: 700;
        color: #856404;
        text-transform: uppercase;
    }

    .ws-suggestion-row {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 6px 0;
        border-bottom: 1px solid #f0e6c4;
    }

    .ws-suggestion-row:last-child { border-bottom: none; }

    .ws-suggestion-title { font-weight: 700; font-size: 0.85rem; }

    .ws-suggestion-meta {
        font-size: 0.75rem;
        color: #888;
    }

    .ws-overdue { color: #e74c3c; font-weight: 700; }

    /* ---- Remarks ---- */
    .ws-remarks-wrap {
        margin-bottom: 14px;
    }

    .ws-remarks-wrap label {
        display: block;
        font-size: 0.78rem;
        font-weight: 700;
        text-transform: uppercase;
        color: #555;
        margin-bottom: 4px;
    }

    .ws-remarks-wrap textarea {
        width: 100%;
        padding: 8px 10px;
        border: 1.5px solid #d0cdc8;
        border-radius: 3px;
        font-family: 'Comic Neue', cursive;
        font-size: 0.88rem;
        background: #fff;
        resize: vertical;
        box-sizing: border-box;
    }

    .ws-remarks-wrap textarea:focus {
        outline: none;
        border-color: #1a1a1a;
        box-shadow: 1px 1px 0 rgba(26,26,26,0.08);
    }

    .ws-remarks-wrap textarea:disabled {
        background: #eee;
        cursor: not-allowed;
    }

    /* ---- Footer ---- */
    .ws-popup-footer {
        padding: 10px 18px;
        display: flex;
        justify-content: flex-end;
        gap: 8px;
        border-top: 1.5px solid #e0ddd8;
        background: #faf9f6;
        flex-shrink: 0;
    }

    /* ---- Loading ---- */
    .ws-loading {
        display: none;
        position: absolute;
        top: 0; left: 0;
        width: 100%; height: 100%;
        background: rgba(250,249,246,0.92);
        z-index: 10;
        justify-content: center;
        align-items: center;
    }

    .ws-spinner {
        width: 32px; height: 32px;
        border: 3px solid #e0ddd8;
        border-top-color: #1a1a1a;
        border-radius: 50%;
        animation: ws-spin 0.7s linear infinite;
    }

    @keyframes ws-spin { to { transform: rotate(360deg); } }

    /* ---- Alert ---- */
    .ws-alert {
        display: none;
        position: fixed;
        top: 20px; right: 20px;
        padding: 12px 20px;
        border: 1.5px solid #1a1a1a;
        border-radius: 3px;
        background: #fff;
        box-shadow: 3px 3px 0 rgba(26,26,26,0.1);
        z-index: 2100;
        max-width: 340px;
        font-family: 'Comic Neue', cursive;
    }

    .ws-alert.success { border-left: 4px solid #27ae60; }
    .ws-alert.error { border-left: 4px solid #e74c3c; }

    .ws-alert-content {
        display: flex;
        align-items: center;
        gap: 8px;
    }

    .ws-alert-icon { font-size: 1.1rem; }
    .ws-alert.success .ws-alert-icon { color: #27ae60; }
    .ws-alert.error .ws-alert-icon { color: #e74c3c; }

    /* ============================================================
       Mobile Responsive
       ============================================================ */
    @media (max-width: 768px) {
        #workStatusPopupWrapper {
            width: 98%;
            max-height: 96vh;
            border-radius: 0;
        }

        .ws-popup-header {
            flex-direction: column;
            gap: 8px;
            align-items: flex-start;
            padding: 10px 14px;
        }

        .ws-header-right {
            width: 100%;
            justify-content: space-between;
        }

        .ws-popup-body {
            padding: 10px 12px;
        }

        /* Time bar stacks */
        .ws-time-bar {
            flex-direction: column;
            align-items: stretch;
            gap: 8px;
        }

        .ws-time-group {
            justify-content: space-between;
        }

        .ws-time-bar input[type="time"],
        .ws-time-bar input[type="number"] {
            flex: 1;
        }

        .ws-time-bar .ws-btn {
            margin-left: 0;
            width: 100%;
            justify-content: center;
        }

        /* Table becomes card layout on mobile */
        .ws-table thead { display: none; }

        .ws-table tbody tr {
            display: block;
            padding: 10px 12px;
            margin-bottom: 8px;
            border: 1px solid #e0ddd8;
            border-radius: 3px;
            position: relative;
        }

        .ws-table tbody tr.ws-auto-filled {
            border-left: 3px solid #3498db;
        }

        .ws-table tbody tr.ws-pending {
            border-left: 3px solid #e67e22;
        }

        .ws-table tbody td {
            display: block;
            padding: 3px 0;
        }

        .ws-table td::before {
            content: attr(data-label);
            display: inline-block;
            font-size: 0.7rem;
            font-weight: 700;
            text-transform: uppercase;
            color: #888;
            width: 70px;
            flex-shrink: 0;
        }

        .ws-table .ws-col-num {
            position: absolute;
            top: 10px; left: 12px;
            width: auto;
        }

        .ws-table .ws-col-act {
            position: absolute;
            top: 10px; right: 12px;
            width: auto;
        }

        .ws-table .ws-col-project,
        .ws-table .ws-col-task,
        .ws-table .ws-col-desc,
        .ws-table .ws-col-min {
            width: 100%;
            padding-left: 0;
        }

        .ws-table .ws-col-project { margin-top: 4px; }

        .ws-table td .select2-container {
            display: block !important;
        }

        /* Summary stacks */
        .ws-summary-bar {
            flex-direction: column;
            gap: 6px;
        }

        .ws-summary-item {
            justify-content: space-between;
            width: 100%;
        }

        .ws-popup-footer {
            flex-wrap: wrap;
        }

        .ws-popup-footer .ws-btn {
            flex: 1;
            justify-content: center;
            min-width: 100px;
        }
    }

    @media (max-width: 480px) {
        .ws-popup-header h3 { font-size: 0.9rem; }
    }

    /* SweetAlert2 must sit above the popup (z-index: 2000) */
    .swal2-container { z-index: 2500 !important; }
</style>

<!-- Overlay -->
<div id="workStatusOverlay" onclick="closeWorkStatusPopup()"></div>

<!-- Alert -->
<div id="wsAlert" class="ws-alert">
    <div class="ws-alert-content">
        <span class="ws-alert-icon"><i class="bx bx-check-circle"></i></span>
        <span class="ws-alert-message"></span>
    </div>
</div>

<!-- Main Popup -->
<div id="workStatusPopupWrapper">
    <div class="ws-loading" id="wsLoading">
        <div class="ws-spinner"></div>
    </div>

    <!-- Header -->
    <div class="ws-popup-header">
        <div class="ws-header-left">
            <h3 class="ws-popup-title"><i class="bx bx-calendar-check"></i> Daily Work Status</h3>
            <span id="wsEditableBadge" class="ws-badge editable">Editable</span>
            <span id="wsStatusBadge" class="ws-badge" style="display:none;"></span>
        </div>
        <div class="ws-header-right">
            <input type="date" id="wsDatePicker" onchange="onDateChange()" />
            <button type="button" class="ws-close-btn" onclick="closeWorkStatusPopup()">&times;</button>
        </div>
    </div>

    <div class="ws-popup-body">
        <!-- Time Bar -->
        <div class="ws-time-bar">
            <div class="ws-time-group">
                <label>From</label>
                <input type="time" id="wsFromTime" onchange="calculateTotalMinutes()" />
            </div>
            <span class="ws-time-sep">—</span>
            <div class="ws-time-group">
                <label>To</label>
                <input type="time" id="wsToTime" onchange="calculateTotalMinutes()" />
            </div>
            <div class="ws-time-group">
                <label>Total</label>
                <input type="number" id="wsTotalMinutes" readonly style="width:80px;" />
                <span style="font-size:0.78rem;color:#888;">min</span>
            </div>
            <button type="button" class="ws-btn ws-btn-primary" onclick="autoFillTasks()" id="wsAutoFillBtn">
                <i class="bx bx-magic-wand"></i> Auto-Fill
            </button>
        </div>

        <!-- Entries Table -->
        <div class="ws-table-wrap">
            <div class="ws-table-header">
                <h4><i class="bx bx-list-ul"></i> Task Entries</h4>
                <button type="button" class="ws-btn ws-btn-secondary ws-btn-sm" onclick="addTaskEntry()" id="wsAddEntryBtn">
                    <i class="bx bx-plus"></i> Add Row
                </button>
            </div>
            <table class="ws-table">
                <thead>
                    <tr>
                        <th class="ws-col-num">#</th>
                        <th class="ws-col-project">Project</th>
                        <th class="ws-col-task">Task</th>
                        <th class="ws-col-desc">Description</th>
                        <th class="ws-col-min">Min</th>
                        <th class="ws-col-act"></th>
                    </tr>
                </thead>
                <tbody id="wsEntriesContainer">
                </tbody>
            </table>
            <div id="wsNoEntries" class="ws-no-entries" style="display:none;">
                No entries yet. Click <strong>Add Row</strong> or <strong>Auto-Fill</strong> to begin.
            </div>
        </div>

        <!-- Summary Bar -->
        <div class="ws-summary-bar">
            <div class="ws-summary-item">
                <span class="ws-summary-label">Total Working</span>
                <span class="ws-summary-value" id="wsSummaryTotal">0 min</span>
            </div>
            <div class="ws-summary-item">
                <span class="ws-summary-label">Allocated</span>
                <span class="ws-summary-value done" id="wsSummaryAllocated">0 min</span>
            </div>
            <div class="ws-summary-item">
                <span class="ws-summary-label">Remaining</span>
                <span class="ws-summary-value left" id="wsSummaryRemaining">0 min</span>
            </div>
        </div>

        <!-- Pending Suggestions -->
        <div class="ws-suggestions" id="wsSuggestionsSection" style="display:none;">
            <h4><i class="bx bx-time-five"></i> Pending from Previous Days</h4>
            <div id="wsSuggestionsContainer"></div>
        </div>

        <!-- Remarks -->
        <div class="ws-remarks-wrap">
            <label>Remarks (optional)</label>
            <textarea id="wsRemarks" rows="2" placeholder="Any additional notes..."></textarea>
        </div>
    </div>

    <!-- Footer -->
    <div class="ws-popup-footer">
        <button type="button" class="ws-btn ws-btn-secondary" onclick="closeWorkStatusPopup()">Cancel</button>
        <button type="button" class="ws-btn ws-btn-primary" onclick="saveWorkStatus('Draft')" id="wsSaveBtn">
            <i class="bx bx-save"></i> Save Draft
        </button>
        <button type="button" class="ws-btn ws-btn-success" onclick="saveWorkStatus('Submitted')" id="wsSubmitBtn">
            <i class="bx bx-check-circle"></i> Submit
        </button>
    </div>
</div>

<script>
    // Set base URL from server-side resolution
    (function() {
        var appPath = '<%=ResolveUrl("~/")%>';
        window.wsBaseUrl = appPath + 'Pages/DailyWorkStatus.aspx';
        window.wsBaseUrl = window.wsBaseUrl.replace(/\/\//g, '/');
    })();
</script>
<script src="<%=ResolveUrl("~/Scripts/DailyWorkStatus.js")%>"></script>
