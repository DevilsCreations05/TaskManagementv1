<%@ Page Title="Task Assignment Control" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="TaskAssignmentControl.aspx.cs" Inherits="WorkTree.Pages.TaskAssignmentControl" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/sweetalert2.min.js"></script>
    <link rel="stylesheet" href="../Styles/sweetalert2.min.css" />
    <link rel="stylesheet" href="../Styles/tingle.min.css" />
    <script src="../Scripts/tingle.min.js"></script>

    <style>
        /* =============================================
           TASK ASSIGNMENT CONTROL - COMIC B&W THEME
           ============================================= */

        .tac-container {
            margin-top: 80px;
            max-width: 1200px;
            padding: 30px;
            margin-left: auto;
            margin-right: auto;
            margin-bottom: 30px;
            background: var(--comic-white, #ffffff);
            border: 5px solid #000;
            box-shadow: 6px 6px 0px #000;
        }

        .tac-title {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.8rem;
            text-transform: uppercase;
            letter-spacing: 3px;
            text-align: center;
            padding: 15px;
            border-bottom: 3px solid #000;
            margin-bottom: 25px;
            color: #000;
        }

        .tac-title i {
            font-size: 2rem;
            vertical-align: middle;
            margin-right: 10px;
        }

        /* === TABS === */
        .tac-tabs {
            display: flex;
            gap: 0;
            margin-bottom: 25px;
            border: 3px solid #000;
        }

        .tac-tab {
            flex: 1;
            padding: 14px 20px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.95rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            border: none;
            background: #fff;
            color: #000;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .tac-tab:not(:last-child) {
            border-right: 3px solid #000;
        }

        .tac-tab:hover {
            background: #f5f5f5;
        }

        .tac-tab.active {
            background: #000;
            color: #fff;
        }

        .tac-tab i {
            font-size: 1.2rem;
        }

        /* === FORM ELEMENTS === */
        .tac-form-group {
            margin-bottom: 20px;
        }

        .tac-label {
            display: block;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: #000;
            margin-bottom: 8px;
        }

        .tac-select {
            width: 100%;
            padding: 12px 15px;
            border: 3px solid #000;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1rem;
            background: #fff;
            color: #000;
            box-shadow: 2px 2px 0px #000;
            appearance: none;
            -webkit-appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 12 12'%3E%3Cpath d='M6 8L1 3h10z' fill='%23000'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 15px center;
        }

        .tac-select:focus {
            outline: none;
            transform: translate(-2px, -2px);
            box-shadow: 4px 4px 0px #000;
        }

        /* === BUTTONS === */
        .tac-btn {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            font-size: 0.85rem;
            border: 3px solid #000;
            background: #fff;
            color: #000;
            padding: 10px 20px;
            cursor: pointer;
            box-shadow: 2px 2px 0px #000;
        }

        .tac-btn:hover {
            background: #000;
            color: #fff;
            transform: translate(-2px, -2px);
            box-shadow: 4px 4px 0px #000;
        }

        .tac-btn:active {
            transform: translate(2px, 2px);
            box-shadow: 0px 0px 0px #000;
        }

        .tac-btn:disabled {
            opacity: 0.4;
            cursor: not-allowed;
            transform: none;
            box-shadow: 2px 2px 0px #000;
        }

        .tac-btn:disabled:hover {
            background: #fff;
            color: #000;
        }

        .tac-btn-sm {
            padding: 6px 14px;
            font-size: 0.75rem;
        }

        .tac-btn-dark {
            background: #000;
            color: #fff;
        }

        .tac-btn-dark:hover {
            background: #fff;
            color: #000;
        }

        /* === TASK CARDS GRID === */
        .tac-task-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 15px;
            margin-top: 15px;
        }

        .tac-task-card {
            background: #fff;
            border: 3px solid #000;
            box-shadow: 4px 4px 0px #000;
            padding: 18px;
            position: relative;
        }

        .tac-task-card:hover {
            transform: translate(-2px, -2px);
            box-shadow: 6px 6px 0px #000;
        }

        .tac-task-card-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 12px;
        }

        .tac-task-card-title {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1rem;
            color: #000;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            flex: 1;
            margin-right: 10px;
        }

        .tac-status-badge {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            padding: 3px 10px;
            border: 2px solid #000;
            white-space: nowrap;
        }

        .tac-status-badge.status-not-started { background: #fff; color: #000; }
        .tac-status-badge.status-in-progress { background: #000; color: #fff; }
        .tac-status-badge.status-completed { background: #666; color: #fff; }
        .tac-status-badge.status-on-hold { background: #ccc; color: #000; }

        .tac-task-card-meta {
            display: flex;
            gap: 15px;
            margin-bottom: 12px;
            font-family: 'Comic Neue', cursive;
            font-size: 0.8rem;
            color: #666;
        }

        .tac-task-card-meta span {
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .tac-task-card-meta i {
            font-size: 0.9rem;
            color: #000;
        }

        .tac-task-card-assignee {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-top: 12px;
            border-top: 2px dashed #ccc;
        }

        .tac-assignee-info {
            display: flex;
            align-items: center;
            gap: 8px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            color: #000;
        }

        .tac-assignee-info i {
            font-size: 1.3rem;
            width: 30px;
            height: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 2px solid #000;
            border-radius: 50%;
        }

        .tac-workstatus-warn {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.7rem;
            text-transform: uppercase;
            padding: 2px 8px;
            border: 2px dashed #000;
            color: #000;
            margin-left: 8px;
        }

        /* === EMPTY STATE === */
        .tac-empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            grid-column: 1 / -1;
        }

        .tac-empty-state i {
            font-size: 3.5rem;
            display: block;
            margin-bottom: 15px;
            color: #ccc;
        }

        .tac-empty-state p {
            font-size: 1rem;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        /* === SWAP MODAL STYLES (Tingle override) === */
        .tac-modal .tingle-modal-box {
            border: 5px solid #000 !important;
            box-shadow: 8px 8px 0 #000 !important;
            border-radius: 0 !important;
            max-width: 700px;
        }

        .tac-modal .tingle-modal-box__content {
            padding: 25px !important;
        }

        .tac-modal-title {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.3rem;
            text-transform: uppercase;
            letter-spacing: 2px;
            text-align: center;
            padding-bottom: 15px;
            border-bottom: 3px solid #000;
            margin-bottom: 20px;
            color: #000;
        }

        .tac-swap-layout {
            display: flex;
            align-items: flex-start;
            gap: 20px;
        }

        .tac-swap-current {
            flex: 0 0 180px;
            text-align: center;
            padding: 15px;
            border: 3px solid #000;
            background: #f5f5f5;
        }

        .tac-swap-current i {
            font-size: 2.5rem;
            display: block;
            margin-bottom: 8px;
        }

        .tac-swap-current-name {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            text-transform: uppercase;
        }

        .tac-swap-current-label {
            font-family: 'Comic Neue', cursive;
            font-size: 0.7rem;
            color: #999;
            text-transform: uppercase;
            margin-top: 4px;
        }

        .tac-swap-arrow {
            flex: 0 0 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: #000;
            padding-top: 30px;
        }

        .tac-swap-employees {
            flex: 1;
        }

        .tac-swap-search {
            width: 100%;
            padding: 10px 12px;
            border: 3px solid #000;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            margin-bottom: 10px;
            background: #fff;
        }

        .tac-swap-search:focus {
            outline: none;
            box-shadow: 2px 2px 0px #000;
        }

        .tac-swap-list {
            max-height: 300px;
            overflow-y: auto;
            border: 2px solid #000;
        }

        .tac-swap-list::-webkit-scrollbar {
            width: 8px;
        }

        .tac-swap-list::-webkit-scrollbar-track {
            background: #f5f5f5;
            border-left: 1px solid #000;
        }

        .tac-swap-list::-webkit-scrollbar-thumb {
            background: #000;
        }

        .tac-swap-emp-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 10px 12px;
            cursor: pointer;
            border-bottom: 1px solid #eee;
            font-family: 'Comic Neue', cursive;
        }

        .tac-swap-emp-item:last-child {
            border-bottom: none;
        }

        .tac-swap-emp-item:hover {
            background: #f5f5f5;
        }

        .tac-swap-emp-item.selected {
            background: #000;
            color: #fff;
        }

        .tac-swap-emp-item.selected .tac-emp-dept,
        .tac-swap-emp-item.selected .tac-emp-tasks-badge {
            color: #ccc;
            border-color: #fff;
        }

        .tac-emp-name {
            font-weight: 700;
            font-size: 0.9rem;
        }

        .tac-emp-dept {
            font-size: 0.75rem;
            color: #999;
        }

        .tac-emp-tasks-badge {
            font-weight: 700;
            font-size: 0.75rem;
            padding: 2px 8px;
            border: 2px solid #000;
            white-space: nowrap;
        }

        /* =============================================
           MAPPING UI - WIRE BASED
           ============================================= */

        .tac-mapping-container {
            display: flex;
            align-items: flex-start;
            position: relative;
            min-height: 400px;
            border: 3px solid #000;
            background: #fff;
            padding: 20px;
            gap: 0;
        }

        .tac-mapping-col {
            flex: 1;
            display: flex;
            flex-direction: column;
            gap: 12px;
            z-index: 2;
            min-width: 0;
        }

        .tac-mapping-header {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            padding: 10px 15px;
            border: 3px solid #000;
            background: #000;
            color: #fff;
            text-align: center;
        }

        .tac-mapping-svg {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 1;
        }

        .tac-mapping-center {
            flex: 0 0 120px;
            z-index: 1;
        }

        /* Mapping cards */
        .tac-map-card {
            background: #fff;
            border: 3px solid #000;
            padding: 12px 16px;
            position: relative;
            cursor: pointer;
            font-family: 'Comic Neue', cursive;
        }

        .tac-map-card:hover {
            background: #f5f5f5;
            box-shadow: 2px 2px 0px #000;
        }

        .tac-map-card.selected {
            background: #000;
            color: #fff;
            box-shadow: 4px 4px 0px #333;
        }

        .tac-map-card.selected .tac-map-card-sub {
            color: #ccc;
        }

        .tac-map-card.pending {
            border-style: dashed;
            border-color: #999;
        }

        .tac-map-card-title {
            font-weight: 700;
            font-size: 0.85rem;
            text-transform: uppercase;
            margin-bottom: 4px;
        }

        .tac-map-card-sub {
            font-size: 0.75rem;
            color: #666;
        }

        /* Connector dots */
        .tac-connector {
            width: 14px;
            height: 14px;
            background: #000;
            border: 2px solid #fff;
            border-radius: 50%;
            position: absolute;
            z-index: 3;
        }

        .tac-connector-right {
            right: -9px;
            top: 50%;
            transform: translateY(-50%);
        }

        .tac-connector-left {
            left: -9px;
            top: 50%;
            transform: translateY(-50%);
        }

        .tac-connector.active {
            background: #fff;
            border-color: #000;
            box-shadow: 0 0 0 2px #000;
        }

        /* SVG wire styles */
        .tac-wire {
            stroke: #000;
            stroke-width: 2;
            fill: none;
            stroke-dasharray: 8, 4;
        }

        .tac-wire.active {
            stroke-width: 3;
            stroke-dasharray: none;
        }

        .tac-wire.pending {
            stroke: #999;
            stroke-width: 2;
            stroke-dasharray: 4, 4;
        }

        .tac-wire.removing {
            stroke: #ccc;
            stroke-width: 1;
            stroke-dasharray: 2, 6;
        }

        /* Mapping actions */
        .tac-mapping-actions {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-top: 20px;
            padding-top: 20px;
            border-top: 2px dashed #ccc;
        }

        /* Mapping legend */
        .tac-mapping-legend {
            display: flex;
            gap: 20px;
            justify-content: center;
            margin-top: 15px;
            padding: 10px;
            border: 2px solid #eee;
            font-family: 'Comic Neue', cursive;
            font-size: 0.75rem;
            font-weight: 700;
            color: #666;
        }

        .tac-legend-item {
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .tac-legend-line {
            width: 30px;
            height: 0;
            border-top: 2px solid #000;
        }

        .tac-legend-line.dashed {
            border-top-style: dashed;
        }

        .tac-legend-line.pending {
            border-top-color: #999;
            border-top-style: dashed;
        }

        /* Task count stat */
        .tac-stat {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 8px 15px;
            border: 2px solid #000;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.8rem;
            margin-bottom: 15px;
        }

        .tac-stat-count {
            font-size: 1.1rem;
            color: #000;
        }

        /* === RESPONSIVE === */
        @media (max-width: 768px) {
            .tac-container {
                margin-top: 65px;
                margin-left: 10px;
                margin-right: 10px;
                padding: 15px;
            }

            .tac-title {
                font-size: 1.2rem;
                letter-spacing: 1px;
            }

            .tac-task-grid {
                grid-template-columns: 1fr;
            }

            .tac-swap-layout {
                flex-direction: column;
            }

            .tac-swap-current {
                flex: none;
                width: 100%;
            }

            .tac-swap-arrow {
                padding-top: 0;
                transform: rotate(90deg);
            }

            .tac-mapping-container {
                flex-direction: column;
                gap: 15px;
            }

            .tac-mapping-center {
                display: none;
            }

            .tac-mapping-svg {
                display: none;
            }

            .tac-mapping-col {
                width: 100%;
            }

            .tac-map-card .tac-connector {
                display: none;
            }
        }

        /* === APPROVAL BADGE & EDIT === */
        .tac-approval-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            padding: 2px 8px;
            border: 2px solid #000;
            background: #f5f5f5;
            color: #000;
        }

        .tac-approval-badge.has-approvals {
            background: #000;
            color: #fff;
        }

        .tac-approval-badge i { font-size: 0.85rem; }

        .tac-approval-edit-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 28px;
            height: 28px;
            border: 2px solid #000;
            background: #fff;
            color: #000;
            cursor: pointer;
            font-size: 0.9rem;
            margin-left: 4px;
            padding: 0;
        }

        .tac-approval-edit-btn:hover {
            background: #000;
            color: #fff;
        }

        .tac-card-badges {
            display: flex;
            align-items: center;
            gap: 6px;
            margin-bottom: 10px;
        }

        /* === APPROVAL EDITOR MODAL === */
        .tac-approval-modal .tingle-modal-box {
            border: 5px solid #000 !important;
            box-shadow: 8px 8px 0 #000 !important;
            border-radius: 0 !important;
            max-width: 650px;
        }

        .tac-approval-modal .tingle-modal-box__content {
            padding: 25px !important;
        }

        .tac-approval-level-row {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 10px 12px;
            border: 2px solid #000;
            margin-bottom: 8px;
            background: #fff;
            font-family: 'Comic Neue', cursive;
        }

        .tac-approval-level-num {
            font-weight: 700;
            font-size: 1rem;
            width: 30px;
            height: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 2px solid #000;
            flex-shrink: 0;
        }

        .tac-approval-level-row select {
            flex: 1;
            padding: 8px 10px;
            border: 2px solid #000;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.85rem;
            background: #fff;
            min-width: 0;
        }

        .tac-approval-level-row select:focus { outline: none; box-shadow: 2px 2px 0 #000; }

        .tac-approval-remove-btn {
            width: 30px;
            height: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 2px solid #000;
            background: #fff;
            color: #000;
            cursor: pointer;
            font-size: 1.1rem;
            flex-shrink: 0;
            padding: 0;
        }

        .tac-approval-remove-btn:hover { background: #000; color: #fff; }

        .tac-approval-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 15px;
            padding-top: 15px;
            border-top: 2px dashed #ccc;
        }

        .tac-approval-empty {
            text-align: center;
            padding: 25px;
            color: #999;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            text-transform: uppercase;
            border: 2px dashed #ccc;
        }

        .tac-swap-approval-note {
            margin-top: 12px;
            padding: 8px 12px;
            border: 2px solid #000;
            background: #f5f5f5;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.8rem;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .tac-swap-approval-note i { font-size: 1rem; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <asp:HiddenField ID="hfUserRole" runat="server" />

    <div class="tac-container">
        <div class="tac-title">
            <i class="bx bx-transfer-alt"></i> Task Assignment Control
        </div>

        <!-- Tab Switcher -->
        <div class="tac-tabs">
            <button type="button" class="tac-tab active" data-tab="swap" onclick="switchTab('swap')">
                <i class="bx bx-shuffle"></i> Swap Users
            </button>
            <button type="button" class="tac-tab" data-tab="mapping" onclick="switchTab('mapping')">
                <i class="bx bx-git-branch"></i> Task Mapping
            </button>
        </div>

        <!-- ============ TAB: SWAP USERS ============ -->
        <div class="tac-panel" id="panelSwap">
            <div class="tac-form-group">
                <label class="tac-label">Select Project</label>
                <select id="ddlProject" class="tac-select">
                    <option value="">-- Choose a Project --</option>
                </select>
            </div>

            <div id="taskStats" style="display:none;">
                <div class="tac-stat">
                    <i class="bx bx-task"></i>
                    <span id="taskCount" class="tac-stat-count">0</span> assignments found
                </div>
            </div>

            <div id="taskCardsContainer" class="tac-task-grid">
                <div class="tac-empty-state" id="emptySwap">
                    <i class="bx bx-folder-open"></i>
                    <p>Select a project to view task assignments</p>
                </div>
            </div>
        </div>

        <!-- ============ TAB: TASK MAPPING ============ -->
        <div class="tac-panel" id="panelMapping" style="display:none;">
            <div class="tac-form-group">
                <label class="tac-label">Select Employee to View Tasks</label>
                <select id="ddlMappingEmployee" class="tac-select">
                    <option value="">-- Choose an Employee --</option>
                </select>
            </div>

            <div id="mappingContent" style="display:none;">
                <div class="tac-mapping-container" id="mappingContainer">
                    <!-- Left: Employee's tasks -->
                    <div class="tac-mapping-col" id="mappingTasks">
                        <div class="tac-mapping-header">
                            <i class="bx bx-task"></i> Current Tasks
                        </div>
                    </div>

                    <!-- Center spacer for wires -->
                    <div class="tac-mapping-center"></div>

                    <!-- SVG canvas for wires -->
                    <svg class="tac-mapping-svg" id="mappingSvg"></svg>

                    <!-- Right: Available employees -->
                    <div class="tac-mapping-col" id="mappingEmployees">
                        <div class="tac-mapping-header">
                            <i class="bx bx-user-plus"></i> Reassign To
                        </div>
                    </div>
                </div>

                <div class="tac-mapping-legend">
                    <div class="tac-legend-item">
                        <div class="tac-legend-line"></div> Current Assignment
                    </div>
                    <div class="tac-legend-item">
                        <div class="tac-legend-line pending"></div> Pending Reassignment
                    </div>
                </div>

                <div class="tac-mapping-actions" id="mappingActions" style="display:none;">
                    <button type="button" class="tac-btn tac-btn-dark" id="btnConfirmMapping" onclick="confirmMapping()" disabled>
                        <i class="bx bx-check"></i> Confirm Reassignment
                    </button>
                    <button type="button" class="tac-btn" id="btnCancelMapping" onclick="cancelMapping()">
                        <i class="bx bx-x"></i> Cancel
                    </button>
                </div>
            </div>

            <div class="tac-empty-state" id="emptyMapping">
                <i class="bx bx-network-chart"></i>
                <p>Select an employee to view their task map</p>
            </div>
        </div>
    </div>

    <script>
        // =============================================
        //  STATE
        // =============================================
        var currentProjectId = null;
        var tasksData = [];
        var swapModal = null;
        var swapContext = null; // { taskAssignmentId, currentEmpId, currentEmpName, taskTitle }
        var isAdmin = false;
        var approvalModal = null;
        var approvalRolesCache = null;

        // Mapping state
        var mappingTasks = [];
        var mappingEmployees = [];
        var selectedMappingTask = null;     // { taskAssignmentId, taskTitle }
        var selectedMappingTarget = null;   // { employeeId, employeeName }
        var pendingReassignments = [];      // [ { taskAssignmentId, newEmployeeId, newEmployeeName } ]

        // =============================================
        //  TAB SWITCHING
        // =============================================
        function switchTab(tab) {
            document.querySelectorAll('.tac-tab').forEach(function (t) { t.classList.remove('active'); });
            document.querySelector('.tac-tab[data-tab="' + tab + '"]').classList.add('active');

            document.getElementById('panelSwap').style.display = tab === 'swap' ? 'block' : 'none';
            document.getElementById('panelMapping').style.display = tab === 'mapping' ? 'block' : 'none';

            if (tab === 'mapping') {
                loadMappingEmployees();
            }
        }

        // =============================================
        //  PROJECT LOADING (Swap tab)
        // =============================================
        function loadProjects() {
            $.ajax({
                url: "TaskAssignmentControl.aspx/GetProjects",
                type: "POST",
                data: "{}",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var projects = response.d;
                    var ddl = document.getElementById('ddlProject');
                    ddl.innerHTML = '<option value="">-- Choose a Project --</option>';
                    projects.forEach(function (p) {
                        var opt = document.createElement('option');
                        opt.value = p.ProjectID;
                        opt.textContent = p.ProjectName;
                        ddl.appendChild(opt);
                    });
                },
                error: function () {
                    Swal.fire('Error', 'Failed to load projects.', 'error');
                }
            });
        }

        // =============================================
        //  TASK LOADING (Swap tab)
        // =============================================
        function loadTasks(projectId) {
            if (typeof showLoader === 'function') showLoader();

            $.ajax({
                url: "TaskAssignmentControl.aspx/GetTasksByProject",
                type: "POST",
                data: JSON.stringify({ projectId: projectId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    if (typeof hideLoader === 'function') hideLoader();
                    tasksData = response.d;
                    renderTaskCards(tasksData);
                },
                error: function () {
                    if (typeof hideLoader === 'function') hideLoader();
                    Swal.fire('Error', 'Failed to load tasks.', 'error');
                }
            });
        }

        function renderTaskCards(tasks) {
            var container = document.getElementById('taskCardsContainer');
            var stats = document.getElementById('taskStats');

            if (!tasks || tasks.length === 0) {
                container.innerHTML = '<div class="tac-empty-state"><i class="bx bx-search-alt"></i><p>No task assignments found for this project</p></div>';
                stats.style.display = 'none';
                return;
            }

            stats.style.display = 'block';
            document.getElementById('taskCount').textContent = tasks.length;

            var html = '';
            tasks.forEach(function (t) {
                var statusClass = 'status-' + t.TaskStatus.toLowerCase().replace(/\s+/g, '-');
                var workStatusHtml = t.HasWorkStatus
                    ? '<span class="tac-workstatus-warn"><i class="bx bx-error-circle"></i> Has Logs</span>'
                    : '';

                var approvalBadgeClass = t.ApprovalCount > 0 ? 'tac-approval-badge has-approvals' : 'tac-approval-badge';
                var approvalBadgeText = t.ApprovalCount > 0
                    ? '<i class="bx bx-check-shield"></i> ' + t.ApprovalCount + ' Approver' + (t.ApprovalCount > 1 ? 's' : '')
                    : '<i class="bx bx-shield-x"></i> No Approvals';
                var editBtn = isAdmin
                    ? '<button type="button" class="tac-approval-edit-btn" title="Edit Approvals" onclick="event.stopPropagation(); openApprovalEditor(' + t.TaskID + ', \'' + escapeJs(t.TaskTitle) + '\')"><i class="bx bx-pencil"></i></button>'
                    : '';

                html += '<div class="tac-task-card">' +
                    '<div class="tac-task-card-header">' +
                        '<div class="tac-task-card-title">' + escapeHtml(t.TaskTitle) + '</div>' +
                        '<span class="tac-status-badge ' + statusClass + '">' + escapeHtml(t.TaskStatus) + '</span>' +
                    '</div>' +
                    '<div class="tac-card-badges">' +
                        '<span class="' + approvalBadgeClass + '">' + approvalBadgeText + '</span>' +
                        editBtn +
                    '</div>' +
                    '<div class="tac-task-card-meta">' +
                        '<span><i class="bx bx-star"></i> ' + t.Points + ' pts</span>' +
                        '<span><i class="bx bx-calendar"></i> ' + t.DueDate + '</span>' +
                        '<span><i class="bx bx-calendar-check"></i> Assigned: ' + t.AssignedDate + '</span>' +
                    '</div>' +
                    '<div class="tac-task-card-assignee">' +
                        '<div class="tac-assignee-info">' +
                            '<i class="bx bx-user"></i>' +
                            '<span>' + escapeHtml(t.AssignedEmployeeName) + '</span>' +
                            workStatusHtml +
                        '</div>' +
                        '<button type="button" class="tac-btn tac-btn-sm" onclick="openSwapModal(' +
                            t.TaskAssignmentID + ', ' +
                            t.AssignedEmployeeID + ', \'' +
                            escapeJs(t.AssignedEmployeeName) + '\', \'' +
                            escapeJs(t.TaskTitle) + '\', ' +
                            t.ApprovalCount + ')">' +
                            '<i class="bx bx-transfer-alt"></i> Swap' +
                        '</button>' +
                    '</div>' +
                '</div>';
            });

            container.innerHTML = html;
        }

        // =============================================
        //  SWAP MODAL
        // =============================================
        function openSwapModal(taskAssignmentId, currentEmpId, currentEmpName, taskTitle, approvalCount) {
            swapContext = {
                taskAssignmentId: taskAssignmentId,
                currentEmpId: currentEmpId,
                currentEmpName: currentEmpName,
                taskTitle: taskTitle,
                approvalCount: approvalCount || 0
            };

            if (swapModal) {
                swapModal.destroy();
            }

            swapModal = new tingle.modal({
                footer: false,
                stickyFooter: false,
                closeMethods: ['overlay', 'button', 'escape'],
                closeLabel: "Close",
                cssClass: ['tac-modal']
            });

            swapModal.setContent(
                '<div class="tac-modal-title"><i class="bx bx-transfer-alt"></i> Swap Assignment</div>' +
                '<div style="text-align:center; margin-bottom:15px; font-family:\'Comic Neue\',cursive; font-weight:700; font-size:0.85rem; color:#666; text-transform:uppercase;">' +
                    'Task: ' + escapeHtml(taskTitle) +
                '</div>' +
                '<div class="tac-swap-layout">' +
                    '<div class="tac-swap-current">' +
                        '<i class="bx bx-user-circle"></i>' +
                        '<div class="tac-swap-current-name">' + escapeHtml(currentEmpName) + '</div>' +
                        '<div class="tac-swap-current-label">Current Assignee</div>' +
                    '</div>' +
                    '<div class="tac-swap-arrow"><i class="bx bx-right-arrow-alt"></i></div>' +
                    '<div class="tac-swap-employees">' +
                        '<input type="text" class="tac-swap-search" id="swapSearch" placeholder="Search employees..." />' +
                        '<div class="tac-swap-list" id="swapEmployeeList">' +
                            '<div style="padding:20px; text-align:center; color:#999; font-family:\'Comic Neue\',cursive;">Loading...</div>' +
                        '</div>' +
                    '</div>' +
                '</div>'
            );

            swapModal.open();
            loadSwapEmployees(currentEmpId);

            setTimeout(function () {
                var searchInput = document.getElementById('swapSearch');
                if (searchInput) {
                    searchInput.addEventListener('input', function () {
                        filterSwapEmployees(this.value);
                    });
                }
            }, 100);
        }

        var swapEmployeesCache = [];

        function loadSwapEmployees(excludeEmpId) {
            $.ajax({
                url: "TaskAssignmentControl.aspx/GetAvailableEmployees",
                type: "POST",
                data: JSON.stringify({ excludeEmployeeId: excludeEmpId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    swapEmployeesCache = response.d;
                    renderSwapEmployees(swapEmployeesCache);
                },
                error: function () {
                    document.getElementById('swapEmployeeList').innerHTML =
                        '<div style="padding:20px; text-align:center; color:#999; font-family:\'Comic Neue\',cursive;">Failed to load employees</div>';
                }
            });
        }

        function renderSwapEmployees(employees) {
            var list = document.getElementById('swapEmployeeList');
            if (!employees || employees.length === 0) {
                list.innerHTML = '<div style="padding:20px; text-align:center; color:#999; font-family:\'Comic Neue\',cursive;">No employees available</div>';
                return;
            }

            var html = '';
            employees.forEach(function (emp) {
                html += '<div class="tac-swap-emp-item" data-id="' + emp.EmployeeID + '" data-name="' + escapeHtml(emp.EmployeeName) + '" onclick="selectSwapEmployee(' + emp.EmployeeID + ', \'' + escapeJs(emp.EmployeeName) + '\')">' +
                    '<div>' +
                        '<div class="tac-emp-name">' + escapeHtml(emp.EmployeeName) + '</div>' +
                        '<div class="tac-emp-dept">' + escapeHtml(emp.Department || 'N/A') + '</div>' +
                    '</div>' +
                    '<span class="tac-emp-tasks-badge">' + emp.ActiveTaskCount + ' tasks</span>' +
                '</div>';
            });
            list.innerHTML = html;
        }

        function filterSwapEmployees(query) {
            var q = query.toLowerCase();
            var filtered = swapEmployeesCache.filter(function (e) {
                return e.EmployeeName.toLowerCase().indexOf(q) !== -1 ||
                       (e.Department && e.Department.toLowerCase().indexOf(q) !== -1);
            });
            renderSwapEmployees(filtered);
        }

        function selectSwapEmployee(empId, empName) {
            // Highlight selection
            document.querySelectorAll('.tac-swap-emp-item').forEach(function (el) {
                el.classList.remove('selected');
            });
            document.querySelector('.tac-swap-emp-item[data-id="' + empId + '"]').classList.add('selected');

            // Build approval note for swap confirm
            var approvalNoteHtml = '';
            if (swapContext.approvalCount > 0) {
                approvalNoteHtml = '<div class="tac-swap-approval-note" style="margin-top:12px; padding:8px 12px; border:2px solid #000; background:#f5f5f5; font-size:0.8rem;">' +
                    '<i class="bx bx-info-circle"></i> ' + swapContext.approvalCount + ' approval level' + (swapContext.approvalCount > 1 ? 's' : '') + ' will remain with this task.' +
                '</div>';
            }

            // Confirm via SweetAlert
            Swal.fire({
                title: 'Confirm Swap',
                html: '<div style="font-family:\'Comic Neue\',cursive; font-size:0.95rem;">' +
                    '<p>Reassign <strong>' + escapeHtml(swapContext.taskTitle) + '</strong></p>' +
                    '<p style="margin:10px 0;">' +
                        '<span style="border:2px solid #000; padding:5px 12px; font-weight:700;">' + escapeHtml(swapContext.currentEmpName) + '</span>' +
                        ' <i class="bx bx-right-arrow-alt" style="font-size:1.2rem; vertical-align:middle;"></i> ' +
                        '<span style="background:#000; color:#fff; padding:5px 12px; font-weight:700;">' + escapeHtml(empName) + '</span>' +
                    '</p>' +
                    approvalNoteHtml +
                '</div>',
                icon: 'question',
                showCancelButton: true,
                confirmButtonText: 'Yes, Swap',
                cancelButtonText: 'Cancel',
                confirmButtonColor: '#000000',
                cancelButtonColor: '#666666'
            }).then(function (result) {
                if (result.isConfirmed) {
                    executeSwap(swapContext.taskAssignmentId, empId);
                }
            });
        }

        function executeSwap(taskAssignmentId, newEmployeeId) {
            if (typeof showLoader === 'function') showLoader();

            $.ajax({
                url: "TaskAssignmentControl.aspx/SwapAssignment",
                type: "POST",
                data: JSON.stringify({ taskAssignmentId: taskAssignmentId, newEmployeeId: newEmployeeId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    if (typeof hideLoader === 'function') hideLoader();
                    var data = response.d;

                    if (data.result === 0) {
                        if (swapModal) swapModal.close();
                        Swal.fire({
                            title: 'Swapped!',
                            text: data.message,
                            icon: 'success',
                            confirmButtonColor: '#000000'
                        });
                        loadTasks(currentProjectId);
                    } else if (data.result === 1) {
                        // Work status warning
                        Swal.fire({
                            title: 'Warning',
                            html: '<div style="font-family:\'Comic Neue\',cursive;">' +
                                '<p>' + escapeHtml(data.message) + '</p>' +
                                '<br><strong>Force the swap anyway?</strong></div>',
                            icon: 'warning',
                            showCancelButton: true,
                            confirmButtonText: 'Yes, Force Swap',
                            cancelButtonText: 'Cancel',
                            confirmButtonColor: '#000000',
                            cancelButtonColor: '#666666'
                        }).then(function (result) {
                            if (result.isConfirmed) {
                                executeForceSwap(taskAssignmentId, newEmployeeId);
                            }
                        });
                    } else if (data.result === 2) {
                        Swal.fire({
                            title: 'Unauthorized',
                            text: data.message,
                            icon: 'error',
                            confirmButtonColor: '#000000'
                        });
                    } else {
                        Swal.fire({
                            title: 'Error',
                            text: data.message,
                            icon: 'error',
                            confirmButtonColor: '#000000'
                        });
                    }
                },
                error: function () {
                    if (typeof hideLoader === 'function') hideLoader();
                    Swal.fire('Error', 'Failed to swap assignment.', 'error');
                }
            });
        }

        function executeForceSwap(taskAssignmentId, newEmployeeId) {
            if (typeof showLoader === 'function') showLoader();

            $.ajax({
                url: "TaskAssignmentControl.aspx/ForceSwapAssignment",
                type: "POST",
                data: JSON.stringify({ taskAssignmentId: taskAssignmentId, newEmployeeId: newEmployeeId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    if (typeof hideLoader === 'function') hideLoader();
                    var data = response.d;
                    if (data.success) {
                        if (swapModal) swapModal.close();
                        Swal.fire({
                            title: 'Force Swapped!',
                            text: data.message,
                            icon: 'success',
                            confirmButtonColor: '#000000'
                        });
                        loadTasks(currentProjectId);
                    } else {
                        Swal.fire({
                            title: 'Error',
                            text: data.message,
                            icon: 'error',
                            confirmButtonColor: '#000000'
                        });
                    }
                },
                error: function () {
                    if (typeof hideLoader === 'function') hideLoader();
                    Swal.fire('Error', 'Failed to force swap.', 'error');
                }
            });
        }

        // =============================================
        //  MAPPING TAB
        // =============================================
        function loadMappingEmployees() {
            $.ajax({
                url: "TaskAssignmentControl.aspx/GetAllEmployees",
                type: "POST",
                data: "{}",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var employees = response.d;
                    var ddl = document.getElementById('ddlMappingEmployee');
                    ddl.innerHTML = '<option value="">-- Choose an Employee --</option>';
                    employees.forEach(function (e) {
                        var opt = document.createElement('option');
                        opt.value = e.EmployeeID;
                        opt.textContent = e.EmployeeName + ' (' + e.ActiveTaskCount + ' active tasks)';
                        ddl.appendChild(opt);
                    });
                }
            });
        }

        function loadMappingData(employeeId) {
            if (typeof showLoader === 'function') showLoader();

            // Load both: employee's tasks and available employees
            var tasksLoaded = false, empsLoaded = false;

            $.ajax({
                url: "TaskAssignmentControl.aspx/GetEmployeeActiveTasks",
                type: "POST",
                data: JSON.stringify({ employeeId: employeeId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    mappingTasks = response.d;
                    tasksLoaded = true;
                    if (empsLoaded) finishMappingLoad();
                }
            });

            $.ajax({
                url: "TaskAssignmentControl.aspx/GetAvailableEmployees",
                type: "POST",
                data: JSON.stringify({ excludeEmployeeId: employeeId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    mappingEmployees = response.d;
                    empsLoaded = true;
                    if (tasksLoaded) finishMappingLoad();
                }
            });
        }

        function finishMappingLoad() {
            if (typeof hideLoader === 'function') hideLoader();

            selectedMappingTask = null;
            selectedMappingTarget = null;
            pendingReassignments = [];

            if (!mappingTasks || mappingTasks.length === 0) {
                document.getElementById('mappingContent').style.display = 'none';
                document.getElementById('emptyMapping').style.display = 'block';
                document.getElementById('emptyMapping').innerHTML =
                    '<i class="bx bx-check-circle"></i><p>This employee has no active tasks</p>';
                return;
            }

            document.getElementById('mappingContent').style.display = 'block';
            document.getElementById('emptyMapping').style.display = 'none';

            renderMappingTasks();
            renderMappingEmployees();

            setTimeout(function () {
                drawMappingWires();
            }, 50);
        }

        function renderMappingTasks() {
            var container = document.getElementById('mappingTasks');
            var html = '<div class="tac-mapping-header"><i class="bx bx-task"></i> Current Tasks (' + mappingTasks.length + ')</div>';

            mappingTasks.forEach(function (t) {
                var isPending = pendingReassignments.some(function (p) { return p.taskAssignmentId === t.TaskAssignmentID; });
                var isSelected = selectedMappingTask && selectedMappingTask.taskAssignmentId === t.TaskAssignmentID;
                var cardClass = 'tac-map-card' + (isSelected ? ' selected' : '') + (isPending ? ' pending' : '');

                var mapApprovalHtml = t.ApprovalCount > 0
                    ? '<span class="tac-approval-badge has-approvals" style="margin-top:6px;"><i class="bx bx-check-shield"></i> ' + t.ApprovalCount + ' Approver' + (t.ApprovalCount > 1 ? 's' : '') + '</span>'
                    : '';

                html += '<div class="' + cardClass + '" data-assignment-id="' + t.TaskAssignmentID + '" onclick="selectMappingTask(' + t.TaskAssignmentID + ', \'' + escapeJs(t.TaskTitle) + '\')">' +
                    '<div class="tac-connector tac-connector-right"></div>' +
                    '<div class="tac-map-card-title">' + escapeHtml(t.TaskTitle) + '</div>' +
                    '<div class="tac-map-card-sub">' + escapeHtml(t.ProjectName) + ' &bull; ' + t.Points + ' pts &bull; Due: ' + t.DueDate + '</div>' +
                    (t.HasWorkStatus ? '<div class="tac-map-card-sub" style="color:#000; font-weight:700; margin-top:4px;"><i class="bx bx-error-circle"></i> Has work logs</div>' : '') +
                    mapApprovalHtml +
                '</div>';
            });

            container.innerHTML = html;
        }

        function renderMappingEmployees() {
            var container = document.getElementById('mappingEmployees');
            var html = '<div class="tac-mapping-header"><i class="bx bx-user-plus"></i> Reassign To</div>';

            mappingEmployees.forEach(function (e) {
                var isTarget = selectedMappingTarget && selectedMappingTarget.employeeId === e.EmployeeID;
                var cardClass = 'tac-map-card' + (isTarget ? ' selected' : '');

                html += '<div class="' + cardClass + '" data-emp-id="' + e.EmployeeID + '" onclick="selectMappingTarget(' + e.EmployeeID + ', \'' + escapeJs(e.EmployeeName) + '\')">' +
                    '<div class="tac-connector tac-connector-left"></div>' +
                    '<div class="tac-map-card-title">' + escapeHtml(e.EmployeeName) + '</div>' +
                    '<div class="tac-map-card-sub">' + escapeHtml(e.Department || 'N/A') + ' &bull; ' + e.ActiveTaskCount + ' active tasks</div>' +
                '</div>';
            });

            container.innerHTML = html;
        }

        function selectMappingTask(taskAssignmentId, taskTitle) {
            if (selectedMappingTask && selectedMappingTask.taskAssignmentId === taskAssignmentId) {
                selectedMappingTask = null;
            } else {
                selectedMappingTask = { taskAssignmentId: taskAssignmentId, taskTitle: taskTitle };
            }
            selectedMappingTarget = null;

            renderMappingTasks();
            renderMappingEmployees();
            setTimeout(drawMappingWires, 50);
            updateMappingActions();
        }

        function selectMappingTarget(employeeId, employeeName) {
            if (!selectedMappingTask) {
                Swal.fire({
                    title: 'Select a Task First',
                    text: 'Click a task on the left side before selecting a target employee.',
                    icon: 'info',
                    confirmButtonColor: '#000000'
                });
                return;
            }

            selectedMappingTarget = { employeeId: employeeId, employeeName: employeeName };

            // Check if this reassignment already pending, update or add
            var existingIdx = pendingReassignments.findIndex(function (p) {
                return p.taskAssignmentId === selectedMappingTask.taskAssignmentId;
            });

            if (existingIdx >= 0) {
                pendingReassignments[existingIdx] = {
                    taskAssignmentId: selectedMappingTask.taskAssignmentId,
                    taskTitle: selectedMappingTask.taskTitle,
                    newEmployeeId: employeeId,
                    newEmployeeName: employeeName
                };
            } else {
                pendingReassignments.push({
                    taskAssignmentId: selectedMappingTask.taskAssignmentId,
                    taskTitle: selectedMappingTask.taskTitle,
                    newEmployeeId: employeeId,
                    newEmployeeName: employeeName
                });
            }

            selectedMappingTask = null;
            selectedMappingTarget = null;

            renderMappingTasks();
            renderMappingEmployees();
            setTimeout(drawMappingWires, 50);
            updateMappingActions();
        }

        function updateMappingActions() {
            var actionsDiv = document.getElementById('mappingActions');
            var confirmBtn = document.getElementById('btnConfirmMapping');

            if (pendingReassignments.length > 0) {
                actionsDiv.style.display = 'flex';
                confirmBtn.disabled = false;
                confirmBtn.innerHTML = '<i class="bx bx-check"></i> Confirm ' + pendingReassignments.length + ' Reassignment' + (pendingReassignments.length > 1 ? 's' : '');
            } else {
                actionsDiv.style.display = 'none';
                confirmBtn.disabled = true;
            }
        }

        function confirmMapping() {
            if (pendingReassignments.length === 0) return;

            var detailHtml = '<div style="font-family:\'Comic Neue\',cursive; text-align:left; font-size:0.9rem;">';
            pendingReassignments.forEach(function (p, i) {
                detailHtml += '<div style="padding:8px 0; border-bottom:1px dashed #ccc;">' +
                    '<strong>' + (i + 1) + '.</strong> ' + escapeHtml(p.taskTitle) +
                    ' <i class="bx bx-right-arrow-alt"></i> <strong>' + escapeHtml(p.newEmployeeName) + '</strong>' +
                '</div>';
            });
            detailHtml += '</div>';

            Swal.fire({
                title: 'Confirm Reassignments',
                html: detailHtml,
                icon: 'question',
                showCancelButton: true,
                confirmButtonText: 'Yes, Reassign All',
                cancelButtonText: 'Cancel',
                confirmButtonColor: '#000000',
                cancelButtonColor: '#666666'
            }).then(function (result) {
                if (result.isConfirmed) {
                    executeMappingReassignments();
                }
            });
        }

        function executeMappingReassignments() {
            if (typeof showLoader === 'function') showLoader();

            var completed = 0;
            var errors = [];
            var total = pendingReassignments.length;

            pendingReassignments.forEach(function (p) {
                $.ajax({
                    url: "TaskAssignmentControl.aspx/SwapAssignment",
                    type: "POST",
                    data: JSON.stringify({ taskAssignmentId: p.taskAssignmentId, newEmployeeId: p.newEmployeeId }),
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        var data = response.d;
                        if (data.result !== 0 && data.result !== 1) {
                            errors.push(p.taskTitle + ': ' + data.message);
                        } else if (data.result === 1) {
                            // Force swap for work status entries
                            $.ajax({
                                url: "TaskAssignmentControl.aspx/ForceSwapAssignment",
                                type: "POST",
                                data: JSON.stringify({ taskAssignmentId: p.taskAssignmentId, newEmployeeId: p.newEmployeeId }),
                                contentType: "application/json; charset=utf-8",
                                dataType: "json",
                                success: function () { checkComplete(); },
                                error: function () {
                                    errors.push(p.taskTitle + ': Force swap failed');
                                    checkComplete();
                                }
                            });
                            return;
                        }
                        checkComplete();
                    },
                    error: function () {
                        errors.push(p.taskTitle + ': Request failed');
                        checkComplete();
                    }
                });
            });

            function checkComplete() {
                completed++;
                if (completed >= total) {
                    if (typeof hideLoader === 'function') hideLoader();
                    pendingReassignments = [];

                    if (errors.length > 0) {
                        Swal.fire({
                            title: 'Partially Completed',
                            html: '<div style="font-family:\'Comic Neue\',cursive;">' +
                                '<p>Some reassignments had issues:</p>' +
                                '<ul style="text-align:left;">' +
                                errors.map(function (e) { return '<li>' + escapeHtml(e) + '</li>'; }).join('') +
                                '</ul></div>',
                            icon: 'warning',
                            confirmButtonColor: '#000000'
                        });
                    } else {
                        Swal.fire({
                            title: 'All Reassigned!',
                            text: total + ' task(s) reassigned successfully.',
                            icon: 'success',
                            confirmButtonColor: '#000000'
                        });
                    }

                    // Reload mapping data
                    var empId = document.getElementById('ddlMappingEmployee').value;
                    if (empId) loadMappingData(parseInt(empId));
                }
            }
        }

        function cancelMapping() {
            pendingReassignments = [];
            selectedMappingTask = null;
            selectedMappingTarget = null;

            renderMappingTasks();
            renderMappingEmployees();
            setTimeout(drawMappingWires, 50);
            updateMappingActions();
        }

        // =============================================
        //  SVG WIRE DRAWING
        // =============================================
        function drawMappingWires() {
            var svg = document.getElementById('mappingSvg');
            if (!svg) return;

            // Clear existing
            while (svg.firstChild) {
                svg.removeChild(svg.firstChild);
            }

            var container = document.getElementById('mappingContainer');
            if (!container) return;

            var containerRect = container.getBoundingClientRect();
            svg.setAttribute('width', containerRect.width);
            svg.setAttribute('height', containerRect.height);

            // Draw existing assignment wires (task -> original employee position)
            // For the mapping UI, we draw a line from each task card's right connector
            // to the center of the mapping container to show they're "connected"
            var taskCards = document.querySelectorAll('#mappingTasks .tac-map-card');
            var empCards = document.querySelectorAll('#mappingEmployees .tac-map-card');

            taskCards.forEach(function (taskCard) {
                var assignmentId = parseInt(taskCard.getAttribute('data-assignment-id'));
                var pending = pendingReassignments.find(function (p) { return p.taskAssignmentId === assignmentId; });

                var taskConnector = taskCard.querySelector('.tac-connector-right');
                if (!taskConnector) return;

                var taskRect = taskConnector.getBoundingClientRect();
                var x1 = taskRect.left + taskRect.width / 2 - containerRect.left;
                var y1 = taskRect.top + taskRect.height / 2 - containerRect.top;

                if (pending) {
                    // Draw wire to target employee
                    var targetCard = document.querySelector('#mappingEmployees .tac-map-card[data-emp-id="' + pending.newEmployeeId + '"]');
                    if (targetCard) {
                        var targetConnector = targetCard.querySelector('.tac-connector-left');
                        if (targetConnector) {
                            var targetRect = targetConnector.getBoundingClientRect();
                            var x2 = targetRect.left + targetRect.width / 2 - containerRect.left;
                            var y2 = targetRect.top + targetRect.height / 2 - containerRect.top;
                            drawSvgLine(svg, x1, y1, x2, y2, 'tac-wire pending');
                        }
                    }
                } else {
                    // Draw a default wire to center (showing existing connection)
                    var cx = containerRect.width / 2;
                    var isSelected = selectedMappingTask && selectedMappingTask.taskAssignmentId === assignmentId;
                    drawSvgLine(svg, x1, y1, cx, y1, isSelected ? 'tac-wire active' : 'tac-wire');
                }
            });
        }

        function drawSvgLine(svg, x1, y1, x2, y2, className) {
            var line = document.createElementNS('http://www.w3.org/2000/svg', 'line');
            line.setAttribute('x1', x1);
            line.setAttribute('y1', y1);
            line.setAttribute('x2', x2);
            line.setAttribute('y2', y2);
            line.setAttribute('class', className);
            svg.appendChild(line);
        }

        // =============================================
        //  UTILITY
        // =============================================
        function escapeHtml(str) {
            if (!str) return '';
            var div = document.createElement('div');
            div.textContent = str;
            return div.innerHTML;
        }

        function escapeJs(str) {
            if (!str) return '';
            return str.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/"/g, '\\"');
        }

        // =============================================
        //  APPROVAL EDITOR MODAL
        // =============================================
        var approvalEditorTaskId = null;
        var approvalEditorLevels = []; // [{ level, roleId, employeeId }]

        function openApprovalEditor(taskId, taskTitle) {
            approvalEditorTaskId = taskId;
            approvalEditorLevels = [];

            if (approvalModal) approvalModal.destroy();

            approvalModal = new tingle.modal({
                footer: false,
                stickyFooter: false,
                closeMethods: ['overlay', 'button', 'escape'],
                closeLabel: "Close",
                cssClass: ['tac-approval-modal']
            });

            approvalModal.setContent(
                '<div class="tac-modal-title"><i class="bx bx-check-shield"></i> Manage Approvals</div>' +
                '<div style="text-align:center; margin-bottom:15px; font-family:\'Comic Neue\',cursive; font-weight:700; font-size:0.85rem; color:#666; text-transform:uppercase;">' +
                    'Task: ' + escapeHtml(taskTitle) +
                '</div>' +
                '<div id="approvalLevelsContainer"></div>' +
                '<div class="tac-approval-actions">' +
                    '<button type="button" class="tac-btn tac-btn-sm" onclick="addApprovalLevel()"><i class="bx bx-plus"></i> Add Level</button>' +
                    '<button type="button" class="tac-btn tac-btn-sm tac-btn-dark" onclick="saveApprovals()"><i class="bx bx-save"></i> Save</button>' +
                '</div>'
            );

            approvalModal.open();
            loadApprovalData(taskId);
        }

        function loadApprovalData(taskId) {
            $.ajax({
                url: "TaskAssignmentControl.aspx/GetTaskApprovals",
                type: "POST",
                data: JSON.stringify({ taskId: taskId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var data = response.d;
                    if (data.success) {
                        approvalEditorLevels = data.approvals.map(function (a) {
                            return { level: a.level, roleId: a.roleId, employeeId: a.employeeId };
                        });
                    }
                    ensureRolesLoaded(function () {
                        renderApprovalEditor();
                    });
                }
            });
        }

        function ensureRolesLoaded(callback) {
            if (approvalRolesCache) { callback(); return; }

            $.ajax({
                url: "TaskAssignmentControl.aspx/GetRolesForApproval",
                type: "POST",
                data: "{}",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var data = response.d;
                    if (data.success) approvalRolesCache = data.data;
                    else approvalRolesCache = [];
                    callback();
                },
                error: function () {
                    approvalRolesCache = [];
                    callback();
                }
            });
        }

        function renderApprovalEditor() {
            var container = document.getElementById('approvalLevelsContainer');
            if (!container) return;

            if (approvalEditorLevels.length === 0) {
                container.innerHTML = '<div class="tac-approval-empty"><i class="bx bx-shield-x"></i> No approval levels defined</div>';
                return;
            }

            var html = '';
            approvalEditorLevels.forEach(function (lvl, idx) {
                var roleOptions = '<option value="">Select Role</option>';
                if (approvalRolesCache) {
                    approvalRolesCache.forEach(function (r) {
                        roleOptions += '<option value="' + r.id + '"' + (r.id === lvl.roleId ? ' selected' : '') + '>' + escapeHtml(r.name) + '</option>';
                    });
                }

                html += '<div class="tac-approval-level-row" data-idx="' + idx + '">' +
                    '<div class="tac-approval-level-num">' + (idx + 1) + '</div>' +
                    '<select class="approval-role-select" data-idx="' + idx + '" onchange="onApprovalRoleChange(' + idx + ', this.value)">' + roleOptions + '</select>' +
                    '<select class="approval-emp-select" data-idx="' + idx + '" id="approvalEmp_' + idx + '">' +
                        '<option value="">Select Employee</option>' +
                    '</select>' +
                    '<button type="button" class="tac-approval-remove-btn" onclick="removeApprovalLevel(' + idx + ')"><i class="bx bx-x"></i></button>' +
                '</div>';
            });

            container.innerHTML = html;

            // Load employees for levels that already have a roleId
            approvalEditorLevels.forEach(function (lvl, idx) {
                if (lvl.roleId > 0) {
                    loadApprovalEmployees(idx, lvl.roleId, lvl.employeeId);
                }
            });
        }

        function onApprovalRoleChange(idx, roleId) {
            approvalEditorLevels[idx].roleId = parseInt(roleId) || 0;
            approvalEditorLevels[idx].employeeId = 0;

            var empSelect = document.getElementById('approvalEmp_' + idx);
            empSelect.innerHTML = '<option value="">Loading...</option>';

            if (!roleId) {
                empSelect.innerHTML = '<option value="">Select Employee</option>';
                return;
            }

            loadApprovalEmployees(idx, parseInt(roleId), 0);
        }

        function loadApprovalEmployees(idx, roleId, selectedEmpId) {
            $.ajax({
                url: "TaskAssignmentControl.aspx/GetEmployeesByRoleForApproval",
                type: "POST",
                data: JSON.stringify({ roleId: roleId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var data = response.d;
                    var empSelect = document.getElementById('approvalEmp_' + idx);
                    if (!empSelect) return;

                    var html = '<option value="">Select Employee</option>';
                    if (data.success && data.data) {
                        data.data.forEach(function (e) {
                            html += '<option value="' + e.id + '"' + (e.id === selectedEmpId ? ' selected' : '') + '>' + escapeHtml(e.name) + '</option>';
                        });
                    }
                    empSelect.innerHTML = html;

                    empSelect.onchange = function () {
                        approvalEditorLevels[idx].employeeId = parseInt(this.value) || 0;
                    };
                }
            });
        }

        function addApprovalLevel() {
            approvalEditorLevels.push({ level: approvalEditorLevels.length + 1, roleId: 0, employeeId: 0 });
            renderApprovalEditor();
        }

        function removeApprovalLevel(idx) {
            approvalEditorLevels.splice(idx, 1);
            renderApprovalEditor();
        }

        function saveApprovals() {
            // Build approval string: Level:RoleID:EmployeeID,...
            var parts = [];
            var valid = true;

            approvalEditorLevels.forEach(function (lvl, idx) {
                if (!lvl.roleId || !lvl.employeeId) {
                    valid = false;
                }
                parts.push((idx + 1) + ':' + lvl.roleId + ':' + lvl.employeeId);
            });

            if (approvalEditorLevels.length > 0 && !valid) {
                Swal.fire({
                    title: 'Incomplete',
                    text: 'Please select both Role and Employee for all approval levels, or remove empty rows.',
                    icon: 'warning',
                    confirmButtonColor: '#000000'
                });
                return;
            }

            var approvalString = parts.join(',');

            if (typeof showLoader === 'function') showLoader();

            $.ajax({
                url: "TaskAssignmentControl.aspx/SaveTaskApprovals",
                type: "POST",
                data: JSON.stringify({ taskId: approvalEditorTaskId, approvals: approvalString }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    if (typeof hideLoader === 'function') hideLoader();
                    var data = response.d;

                    if (data.success) {
                        if (approvalModal) approvalModal.close();
                        Swal.fire({
                            title: 'Saved!',
                            text: data.message,
                            icon: 'success',
                            confirmButtonColor: '#000000'
                        });
                        // Reload task cards
                        if (currentProjectId) loadTasks(currentProjectId);
                    } else {
                        Swal.fire({
                            title: 'Error',
                            text: data.message,
                            icon: 'error',
                            confirmButtonColor: '#000000'
                        });
                    }
                },
                error: function () {
                    if (typeof hideLoader === 'function') hideLoader();
                    Swal.fire('Error', 'Failed to save approvals.', 'error');
                }
            });
        }

        // =============================================
        //  INIT
        // =============================================
        $(document).ready(function () {
            // Detect admin status
            var roleVal = $('#<%= hfUserRole.ClientID %>').val();
            isAdmin = (roleVal && roleVal.toLowerCase() === 'admin');

            loadProjects();

            $('#ddlProject').on('change', function () {
                currentProjectId = parseInt($(this).val());
                if (currentProjectId) {
                    loadTasks(currentProjectId);
                } else {
                    document.getElementById('taskCardsContainer').innerHTML =
                        '<div class="tac-empty-state" id="emptySwap"><i class="bx bx-folder-open"></i><p>Select a project to view task assignments</p></div>';
                    document.getElementById('taskStats').style.display = 'none';
                }
            });

            $('#ddlMappingEmployee').on('change', function () {
                var empId = parseInt($(this).val());
                if (empId) {
                    loadMappingData(empId);
                } else {
                    document.getElementById('mappingContent').style.display = 'none';
                    document.getElementById('emptyMapping').style.display = 'block';
                    document.getElementById('emptyMapping').innerHTML =
                        '<i class="bx bx-network-chart"></i><p>Select an employee to view their task map</p>';
                }
            });

            // Redraw wires on resize
            $(window).on('resize', function () {
                drawMappingWires();
            });
        });
    </script>
</asp:Content>
