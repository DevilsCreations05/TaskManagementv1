<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DailyWorkStatusPopup.ascx.cs" Inherits="WorkTree.Modules.DailyWorkStatusPopup" %>

<!-- Select2 CSS -->
<link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

<style type="text/css">
    /* Daily Work Status Popup - Comic Book Theme */
    #workStatusOverlay {
        display: none;
        position: fixed;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background: rgba(0,0,0,0.6);
        z-index: 1999;
    }

    #workStatusPopupWrapper {
        display: none;
        position: fixed;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        width: 90%;
        max-width: 800px;
        max-height: 90vh;
        background: #fff;
        border: 4px solid #000;
        box-shadow: 8px 8px 0 #000;
        z-index: 2000;
        font-family: 'Comic Neue', cursive;
        overflow: hidden;
        flex-direction: column;
    }

    #workStatusPopupWrapper.show {
        display: flex;
    }

    .ws-popup-header {
        background: #000;
        color: #fff;
        padding: 15px 20px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        border-bottom: 3px solid #000;
    }

    .ws-popup-header h3 {
        margin: 0;
        font-weight: 700;
        font-size: 1.2rem;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    .ws-popup-header .date-display {
        font-size: 1rem;
        font-weight: 400;
    }

    .ws-editable-badge {
        padding: 4px 10px;
        font-size: 0.75rem;
        font-weight: 700;
        border: 2px solid #fff;
        margin-left: 10px;
    }

    .ws-editable-badge.editable {
        background: #2ecc71;
        color: #fff;
    }

    .ws-editable-badge.readonly {
        background: #e74c3c;
        color: #fff;
    }

    .ws-status-badge {
        padding: 4px 10px;
        font-size: 0.75rem;
        font-weight: 700;
        border: 2px solid #fff;
        margin-left: 10px;
        text-transform: uppercase;
    }

    .ws-status-badge.draft {
        background: #f39c12;
        color: #fff;
    }

    .ws-status-badge.submitted {
        background: #27ae60;
        color: #fff;
    }

    .ws-close-btn {
        background: #fff;
        color: #000;
        border: 2px solid #fff;
        font-size: 1.5rem;
        cursor: pointer;
        width: 35px;
        height: 35px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: 700;
    }

    .ws-close-btn:hover {
        background: #000;
        color: #fff;
        border-color: #fff;
    }

    .ws-popup-body {
        padding: 20px;
        overflow-y: auto;
        flex: 1;
        background: #f5f5f5;
    }

    /* Time Section */
    .ws-time-section {
        background: #fff;
        border: 3px solid #000;
        padding: 15px;
        margin-bottom: 20px;
        box-shadow: 4px 4px 0 #000;
    }

    .ws-time-section h4 {
        margin: 0 0 15px 0;
        font-weight: 700;
        text-transform: uppercase;
        border-bottom: 2px solid #000;
        padding-bottom: 8px;
    }

    .ws-time-row {
        display: flex;
        flex-wrap: wrap;
        gap: 15px;
        align-items: flex-end;
    }

    .ws-form-group {
        flex: 1;
        min-width: 120px;
    }

    .ws-form-group label {
        display: block;
        font-weight: 700;
        margin-bottom: 5px;
        font-size: 0.85rem;
        text-transform: uppercase;
    }

    .ws-form-group input,
    .ws-form-group select,
    .ws-form-group textarea {
        width: 100%;
        padding: 10px;
        border: 2px solid #000;
        font-family: 'Comic Neue', cursive;
        font-size: 0.95rem;
        background: #fff;
    }

    .ws-form-group input:focus,
    .ws-form-group select:focus,
    .ws-form-group textarea:focus {
        outline: none;
        box-shadow: 3px 3px 0 #000;
    }

    .ws-form-group input:disabled,
    .ws-form-group select:disabled,
    .ws-form-group textarea:disabled {
        background: #eee;
        cursor: not-allowed;
    }

    /* Read-only text display for admin view */
    .ws-readonly-text {
        padding: 10px;
        background: #f8f9fa;
        border: 2px solid #dee2e6;
        font-family: 'Comic Neue', cursive;
        font-size: 0.95rem;
        color: #333;
        min-height: 40px;
        display: flex;
        align-items: center;
    }

    .ws-btn {
        padding: 10px 20px;
        border: 3px solid #000;
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        font-size: 0.9rem;
        cursor: pointer;
        text-transform: uppercase;
        box-shadow: 3px 3px 0 #000;
    }

    .ws-btn:hover {
        box-shadow: 4px 4px 0 #000;
    }

    .ws-btn:active {
        box-shadow: 1px 1px 0 #000;
    }

    .ws-btn-primary {
        background: #000;
        color: #fff;
    }

    .ws-btn-primary:hover {
        background: #333;
    }

    .ws-btn-secondary {
        background: #fff;
        color: #000;
    }

    .ws-btn-secondary:hover {
        background: #f5f5f5;
    }

    .ws-btn-success {
        background: #2ecc71;
        color: #fff;
        border-color: #27ae60;
    }

    .ws-btn-danger {
        background: #e74c3c;
        color: #fff;
        border-color: #c0392b;
    }

    /* Task Entries Section */
    .ws-entries-section {
        background: #fff;
        border: 3px solid #000;
        padding: 15px;
        margin-bottom: 20px;
        box-shadow: 4px 4px 0 #000;
    }

    .ws-entries-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 15px;
        border-bottom: 2px solid #000;
        padding-bottom: 10px;
    }

    .ws-entries-header h4 {
        margin: 0;
        font-weight: 700;
        text-transform: uppercase;
    }

    .ws-entry-row {
        background: #f9f9f9;
        border: 2px solid #000;
        padding: 15px;
        margin-bottom: 10px;
        position: relative;
    }

    .ws-entry-row.auto-filled {
        border-left: 5px solid #3498db;
    }

    .ws-entry-row.pending-task {
        border-left: 5px solid #e67e22;
    }

    .ws-entry-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 10px;
    }

    .ws-entry-number {
        font-weight: 700;
        font-size: 0.85rem;
        background: #000;
        color: #fff;
        padding: 2px 8px;
    }

    .ws-entry-badges span {
        font-size: 0.7rem;
        padding: 2px 6px;
        margin-left: 5px;
        font-weight: 700;
    }

    .ws-entry-badges .auto-badge {
        background: #3498db;
        color: #fff;
    }

    .ws-entry-badges .pending-badge {
        background: #e67e22;
        color: #fff;
    }

    .ws-btn-remove {
        background: #e74c3c;
        color: #fff;
        border: 2px solid #c0392b;
        width: 28px;
        height: 28px;
        font-size: 1rem;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
    }

    .ws-entry-body {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
        gap: 10px;
    }

    .ws-entry-body .ws-form-group {
        min-width: auto;
    }

    /* Suggestions Section */
    .ws-suggestions-section {
        background: #fff3cd;
        border: 3px solid #000;
        padding: 15px;
        margin-bottom: 20px;
        box-shadow: 4px 4px 0 #000;
    }

    .ws-suggestions-section h4 {
        margin: 0 0 10px 0;
        font-weight: 700;
        color: #856404;
    }

    .ws-suggestion-item {
        background: #fff;
        border: 2px solid #000;
        padding: 10px;
        margin-bottom: 8px;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    .ws-suggestion-info {
        flex: 1;
    }

    .ws-suggestion-title {
        font-weight: 700;
    }

    .ws-suggestion-meta {
        font-size: 0.8rem;
        color: #666;
    }

    .ws-overdue-days {
        color: #e74c3c;
        font-weight: 700;
    }

    /* Summary Section */
    .ws-summary-section {
        background: #fff;
        border: 3px solid #000;
        padding: 15px;
        margin-bottom: 20px;
        box-shadow: 4px 4px 0 #000;
        display: flex;
        justify-content: space-around;
        text-align: center;
    }

    .ws-summary-item {
        padding: 10px;
    }

    .ws-summary-label {
        font-size: 0.85rem;
        font-weight: 700;
        text-transform: uppercase;
        color: #666;
    }

    .ws-summary-value {
        font-size: 1.5rem;
        font-weight: 700;
    }

    .ws-summary-value.remaining {
        color: #e74c3c;
    }

    .ws-summary-value.allocated {
        color: #2ecc71;
    }

    /* Remarks Section */
    .ws-remarks-section {
        background: #fff;
        border: 3px solid #000;
        padding: 15px;
        margin-bottom: 20px;
        box-shadow: 4px 4px 0 #000;
    }

    .ws-remarks-section h4 {
        margin: 0 0 10px 0;
        font-weight: 700;
        text-transform: uppercase;
    }

    /* Footer */
    .ws-popup-footer {
        background: #f5f5f5;
        padding: 15px 20px;
        display: flex;
        justify-content: flex-end;
        gap: 10px;
        border-top: 3px solid #000;
    }

    /* Select2 Custom Styling */
    .ws-form-group .select2-container {
        width: 100% !important;
    }

    .ws-form-group .select2-selection--single {
        border: 2px solid #000 !important;
        border-radius: 0 !important;
        height: 40px !important;
        padding: 5px !important;
        background-color: #fff !important;
    }

    .ws-form-group .select2-selection__rendered {
        line-height: 28px !important;
        color: #000 !important;
    }

    .ws-form-group .select2-selection__arrow {
        height: 38px !important;
    }

    /* Select2 Dropdown Styling */
    .select2-container--default .select2-results__option {
        color: #000 !important;
        background-color: #fff !important;
        padding: 8px 12px !important;
    }

    .select2-container--default .select2-results__option--highlighted[aria-selected] {
        background-color: #000 !important;
        color: #fff !important;
    }

    .select2-container--default .select2-results__option[aria-selected=true] {
        background-color: #f0f0f0 !important;
        color: #000 !important;
    }

    .select2-dropdown {
        border: 2px solid #000 !important;
        border-radius: 0 !important;
        background-color: #fff !important;
    }

    .select2-search--dropdown .select2-search__field {
        border: 2px solid #000 !important;
        color: #000 !important;
        background-color: #fff !important;
    }

    /* Alert */
    .ws-alert {
        display: none;
        position: fixed;
        top: 20px;
        right: 20px;
        padding: 15px 25px;
        border: 3px solid #000;
        background: #fff;
        box-shadow: 4px 4px 0 #000;
        z-index: 2100;
        max-width: 350px;
        font-family: 'Comic Neue', cursive;
    }

    .ws-alert.success {
        border-left: 6px solid #2ecc71;
    }

    .ws-alert.error {
        border-left: 6px solid #e74c3c;
    }

    .ws-alert-content {
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .ws-alert-icon {
        font-size: 1.2rem;
    }

    .ws-alert.success .ws-alert-icon {
        color: #2ecc71;
    }

    .ws-alert.error .ws-alert-icon {
        color: #e74c3c;
    }

    /* Loading Spinner */
    .ws-loading {
        display: none;
        position: absolute;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background: rgba(255,255,255,0.9);
        z-index: 10;
        justify-content: center;
        align-items: center;
    }

    .ws-spinner {
        width: 40px;
        height: 40px;
        border: 4px solid #ccc;
        border-top-color: #000;
        border-radius: 50%;
        animation: ws-spin 1s linear infinite;
    }

    @keyframes ws-spin {
        to { transform: rotate(360deg); }
    }

    /* Responsive */
    @media (max-width: 600px) {
        #workStatusPopupWrapper {
            width: 95%;
            max-height: 95vh;
        }

        .ws-time-row {
            flex-direction: column;
        }

        .ws-entry-body {
            grid-template-columns: 1fr;
        }

        .ws-summary-section {
            flex-direction: column;
        }
    }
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

    <div class="ws-popup-header">
        <div style="display: flex; align-items: center;">
            <h3 class="ws-popup-title"><i class="bx bx-calendar-check"></i> Daily Work Status</h3>
            <span id="wsEditableBadge" class="ws-editable-badge editable">Editable</span>
            <span id="wsStatusBadge" class="ws-status-badge" style="display: none;"></span>
        </div>
        <div style="display: flex; align-items: center; gap: 15px;">
            <input type="date" id="wsDatePicker" class="ws-form-group" style="padding: 8px; border: 2px solid #fff; background: #fff; color: #000;" onchange="onDateChange()" />
            <button type="button" class="ws-close-btn" onclick="closeWorkStatusPopup()">&times;</button>
        </div>
    </div>

    <div class="ws-popup-body">
        <!-- Time Section -->
        <div class="ws-time-section">
            <h4>Working Hours</h4>
            <div class="ws-time-row">
                <div class="ws-form-group">
                    <label>From Time</label>
                    <input type="time" id="wsFromTime" onchange="calculateTotalMinutes()" />
                </div>
                <div class="ws-form-group">
                    <label>To Time</label>
                    <input type="time" id="wsToTime" onchange="calculateTotalMinutes()" />
                </div>
                <div class="ws-form-group">
                    <label>Total Minutes</label>
                    <input type="number" id="wsTotalMinutes" readonly />
                </div>
                <div class="ws-form-group" style="flex: 0;">
                    <label>&nbsp;</label>
                    <button type="button" class="ws-btn ws-btn-primary" onclick="autoFillTasks()" id="wsAutoFillBtn">
                        <i class="bx bx-magic-wand"></i> Auto-Fill
                    </button>
                </div>
            </div>
        </div>

        <!-- Task Entries -->
        <div class="ws-entries-section">
            <div class="ws-entries-header">
                <h4>Task Entries</h4>
                <button type="button" class="ws-btn ws-btn-secondary" onclick="addTaskEntry()" id="wsAddEntryBtn">
                    <i class="bx bx-plus"></i> Add Entry
                </button>
            </div>
            <div id="wsEntriesContainer">
                <!-- Entries will be added here dynamically -->
            </div>
            <div id="wsNoEntries" style="text-align: center; padding: 20px; color: #666; display: none;">
                No entries yet. Click "Add Entry" or "Auto-Fill" to add tasks.
            </div>
        </div>

        <!-- Pending Suggestions -->
        <div class="ws-suggestions-section" id="wsSuggestionsSection" style="display: none;">
            <h4><i class="bx bx-time-five"></i> Pending Tasks from Previous Days</h4>
            <div id="wsSuggestionsContainer">
                <!-- Suggestions will be loaded here -->
            </div>
        </div>

        <!-- Summary -->
        <div class="ws-summary-section">
            <div class="ws-summary-item">
                <div class="ws-summary-label">Total Working</div>
                <div class="ws-summary-value" id="wsSummaryTotal">0 min</div>
            </div>
            <div class="ws-summary-item">
                <div class="ws-summary-label">Time Allocated</div>
                <div class="ws-summary-value allocated" id="wsSummaryAllocated">0 min</div>
            </div>
            <div class="ws-summary-item">
                <div class="ws-summary-label">Remaining</div>
                <div class="ws-summary-value remaining" id="wsSummaryRemaining">0 min</div>
            </div>
        </div>

        <!-- Remarks -->
        <div class="ws-remarks-section">
            <h4>Remarks (Optional)</h4>
            <textarea id="wsRemarks" rows="2" placeholder="Any additional notes for this day..."></textarea>
        </div>
    </div>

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
    // Set base URL from server-side resolution - use absolute path
    (function() {
        var appPath = '<%=ResolveUrl("~/")%>';
        window.wsBaseUrl = appPath + 'Pages/DailyWorkStatus.aspx';
        // Remove double slashes if any
        window.wsBaseUrl = window.wsBaseUrl.replace(/\/\//g, '/');
        console.log('wsBaseUrl set from server:', window.wsBaseUrl);
    })();
</script>
<script src="<%=ResolveUrl("~/Scripts/DailyWorkStatus.js")%>"></script>
