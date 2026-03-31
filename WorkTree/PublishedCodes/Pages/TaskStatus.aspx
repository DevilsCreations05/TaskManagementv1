<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="TaskStatus.aspx.cs" Inherits="WorkTree.Pages.TaskStatus" %>

<%@ Register Src="~/Modules/NotesPopup.ascx" TagPrefix="uc" TagName="NotesPopup" %>
<%@ Register Src="~/Modules/DailyWorkStatusPopup.ascx" TagPrefix="uc" TagName="DailyWorkStatusPopup" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <!-- jQuery -->
    <script src="../Scripts/jquery-3.6.4.min.js"></script>

    <!-- Chart.js -->
    <script src="../Scripts/chart.umd.min.js"></script>

    <!-- Select2 -->
    <link href="../Styles/select2.min.css" rel="stylesheet" />
    <script src="../Scripts/select2.min.js"></script>

    <!-- Flatpickr -->
    <link rel="stylesheet" href="../Styles/flatpickr.min.css">
    <script src="../Scripts/flatpickr.min.js"></script>

    <style>
        /* ========== Base ========== */
        .ts-wrap {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
            font-family: 'Comic Neue', cursive;
        }

        /* ========== Top Bar ========== */
        .ts-topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        .ts-topbar h2 {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.4rem;
            color: #1a1a1a;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin: 0;
        }
        .ts-daily-btn {
            background: #1a1a1a;
            color: #faf9f6;
            border: 2px solid #1a1a1a;
            padding: 10px 20px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.85rem;
            cursor: pointer;
            text-transform: uppercase;
            letter-spacing: 1px;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.15);
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.15s ease;
        }
        .ts-daily-btn:hover {
            background: #faf9f6;
            color: #1a1a1a;
            transform: translate(-1px, -1px);
            box-shadow: 4px 4px 0 rgba(26,26,26,0.2);
        }

        /* ========== Main Tabs ========== */
        .ts-tabs {
            display: flex;
            gap: 0;
            margin-bottom: 24px;
            border: 2px solid #1a1a1a;
            width: fit-content;
        }
        .ts-tab {
            padding: 10px 28px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            cursor: pointer;
            background: #faf9f6;
            color: #1a1a1a;
            border: none;
            border-right: 2px solid #1a1a1a;
            transition: all 0.15s ease;
        }
        .ts-tab:last-child { border-right: none; }
        .ts-tab.active {
            background: #1a1a1a;
            color: #faf9f6;
        }
        .ts-tab:hover:not(.active) {
            background: #eee;
        }

        /* ========== Stat Cards ========== */
        .ts-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 16px;
            margin-bottom: 28px;
        }
        .ts-stat-card {
            background: #fff;
            border: 2px solid #1a1a1a;
            padding: 20px 16px;
            text-align: center;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
            transition: all 0.15s ease;
        }
        .ts-stat-card:hover {
            transform: translate(-2px, -2px);
            box-shadow: 5px 5px 0 rgba(26,26,26,0.18);
        }
        .ts-stat-num {
            font-size: 2.2rem;
            font-weight: 700;
            color: #1a1a1a;
            line-height: 1;
            margin-bottom: 6px;
            font-family: 'Comic Neue', cursive;
        }
        .ts-stat-label {
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            color: #666;
            font-family: 'Comic Neue', cursive;
        }

        /* ========== Charts ========== */
        .ts-charts-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 24px;
        }
        .ts-chart-box {
            background: #fff;
            border: 2px solid #1a1a1a;
            padding: 20px;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
        }
        .ts-chart-title {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            color: #1a1a1a;
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 1.5px solid #1a1a1a;
        }
        .ts-chart-canvas {
            width: 100% !important;
            max-height: 260px;
        }

        /* ========== Project Cards ========== */
        .ts-projects-header {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1rem;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            color: #1a1a1a;
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 2px solid #1a1a1a;
        }
        .ts-projects-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 16px;
            margin-bottom: 20px;
        }
        .ts-project-card {
            background: #fff;
            border: 2px solid #1a1a1a;
            padding: 18px;
            cursor: pointer;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
            transition: all 0.15s ease;
        }
        .ts-project-card:hover {
            transform: translate(-2px, -2px);
            box-shadow: 5px 5px 0 rgba(26,26,26,0.18);
        }
        .ts-project-name {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1rem;
            color: #1a1a1a;
            margin-bottom: 4px;
        }
        .ts-project-client {
            font-size: 0.8rem;
            color: #777;
            margin-bottom: 12px;
            font-family: 'Comic Neue', cursive;
        }
        .ts-project-counts {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        .ts-count-badge {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            padding: 3px 8px;
            border: 1.5px solid #1a1a1a;
        }
        .ts-count-badge.pending { background: #f5f5f5; }
        .ts-count-badge.progress { background: #e8e8e8; }
        .ts-count-badge.done { background: #d0d0d0; }
        .ts-count-badge.overdue { background: #1a1a1a; color: #faf9f6; }
        .ts-project-due {
            font-size: 0.75rem;
            color: #999;
            margin-top: 10px;
            font-family: 'Comic Neue', cursive;
        }

        /* ========== Pagination (shared) ========== */
        .ts-pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 6px;
            margin: 16px 0;
            font-family: 'Comic Neue', cursive;
        }
        .ts-page-btn {
            padding: 6px 12px;
            border: 1.5px solid #1a1a1a;
            background: #fff;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.8rem;
            cursor: pointer;
            transition: all 0.1s ease;
        }
        .ts-page-btn:hover { background: #eee; }
        .ts-page-btn.active {
            background: #1a1a1a;
            color: #faf9f6;
        }
        .ts-page-btn:disabled {
            opacity: 0.4;
            cursor: not-allowed;
        }

        /* ========== Drill-Down Modal ========== */
        .ts-modal-overlay {
            display: none;
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            background: rgba(26,26,26,0.5);
            z-index: 2000;
            justify-content: center;
            align-items: center;
        }
        .ts-modal-overlay.show { display: flex; }
        .ts-modal {
            background: #faf9f6;
            border: 2px solid #1a1a1a;
            box-shadow: 6px 6px 0 rgba(26,26,26,0.2);
            width: 90%;
            max-width: 800px;
            max-height: 80vh;
            overflow-y: auto;
            padding: 24px;
        }
        .ts-modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 16px;
            padding-bottom: 10px;
            border-bottom: 2px solid #1a1a1a;
        }
        .ts-modal-title {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.1rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: #1a1a1a;
            margin: 0;
        }
        .ts-modal-close {
            background: none;
            border: 2px solid #1a1a1a;
            font-size: 1.2rem;
            cursor: pointer;
            padding: 4px 10px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            transition: all 0.1s ease;
        }
        .ts-modal-close:hover {
            background: #1a1a1a;
            color: #faf9f6;
        }

        /* ========== Modal Table ========== */
        .ts-task-table {
            width: 100%;
            border-collapse: collapse;
            font-family: 'Comic Neue', cursive;
            font-size: 0.85rem;
        }
        .ts-task-table th {
            background: #1a1a1a;
            color: #faf9f6;
            padding: 10px 12px;
            text-align: left;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            font-size: 0.75rem;
        }
        .ts-task-table td {
            padding: 10px 12px;
            border-bottom: 1.5px solid #ddd;
            color: #1a1a1a;
        }
        .ts-task-table tr:hover td {
            background: #f0f0f0;
        }
        .ts-status-badge {
            display: inline-block;
            padding: 2px 8px;
            border: 1.5px solid #1a1a1a;
            font-size: 0.7rem;
            font-weight: 700;
            text-transform: uppercase;
        }
        .ts-status-badge.not-started { background: #f5f5f5; }
        .ts-status-badge.in-progress { background: #e0e0e0; }
        .ts-status-badge.completed { background: #c0c0c0; }
        .ts-status-badge.on-hold { background: #1a1a1a; color: #faf9f6; }

        /* ========== My Tasks Tab ========== */
        .ts-mytasks { display: none; }
        .ts-mytasks.active { display: block; }
        .ts-dashboard { display: none; }
        .ts-dashboard.active { display: block; }

        .ts-sub-tabs {
            display: flex;
            gap: 0;
            margin-bottom: 16px;
            border: 1.5px solid #1a1a1a;
            width: fit-content;
        }
        .ts-sub-tab {
            padding: 8px 20px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.8rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            cursor: pointer;
            background: #faf9f6;
            color: #1a1a1a;
            border: none;
            border-right: 1.5px solid #1a1a1a;
            transition: all 0.15s ease;
        }
        .ts-sub-tab:last-child { border-right: none; }
        .ts-sub-tab.active {
            background: #1a1a1a;
            color: #faf9f6;
        }

        /* ========== Filter Row ========== */
        .ts-filters {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 16px;
            align-items: center;
        }
        .ts-filters select,
        .ts-filters input {
            border: 1.5px solid #1a1a1a;
            padding: 8px 12px;
            font-family: 'Comic Neue', cursive;
            font-size: 0.85rem;
            background: #fff;
            color: #1a1a1a;
            min-width: 180px;
        }
        .ts-filters select:focus,
        .ts-filters input:focus {
            outline: none;
            box-shadow: 2px 2px 0 rgba(26,26,26,0.15);
        }
        .ts-filter-btn {
            padding: 8px 18px;
            background: #1a1a1a;
            color: #faf9f6;
            border: 2px solid #1a1a1a;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.8rem;
            text-transform: uppercase;
            cursor: pointer;
            transition: all 0.1s ease;
        }
        .ts-filter-btn:hover {
            background: #faf9f6;
            color: #1a1a1a;
        }

        /* ========== Task Cards (My Tasks) ========== */
        .ts-task-cards {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 16px;
            margin-bottom: 16px;
        }
        .ts-task-card {
            background: #fff;
            border: 2px solid #1a1a1a;
            padding: 16px;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
            transition: all 0.15s ease;
            position: relative;
            z-index: 1;
        }
        .ts-task-card.dd-open { z-index: 50; }
        .ts-task-card:hover {
            transform: translate(-2px, -2px);
            box-shadow: 5px 5px 0 rgba(26,26,26,0.18);
        }
        .ts-task-card.overdue {
            border-left: 5px solid #1a1a1a;
        }
        .ts-task-card h4 {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.95rem;
            color: #1a1a1a;
            margin: 0 0 8px 0;
        }
        .ts-task-card p {
            font-family: 'Comic Neue', cursive;
            font-size: 0.8rem;
            color: #555;
            margin: 4px 0;
        }
        .ts-task-card .task-desc {
            display: -webkit-box;
            -webkit-line-clamp: 3;
            -webkit-box-orient: vertical;
            overflow: hidden;
            cursor: pointer;
            color: #555;
            font-size: 0.8rem;
            line-height: 1.4;
            margin: 6px 0;
        }
        .ts-task-card .task-desc:hover { color: #1a1a1a; }

        /* Status dropdown in cards */
        .ts-status-wrap { position: relative; display: inline-block; }
        .ts-status-trigger {
            cursor: pointer !important;
            padding: 4px 10px;
            border: 2px solid #1a1a1a;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.75rem;
            text-transform: uppercase;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            background: #f5f5f0;
            transition: all 0.1s ease;
            box-shadow: 2px 2px 0 rgba(26,26,26,0.1);
        }
        .ts-status-trigger:hover { background: #e8e8e3; box-shadow: 2px 2px 0 rgba(26,26,26,0.18); }
        .ts-status-dd {
            display: none;
            position: absolute;
            top: calc(100% + 3px);
            left: 0;
            background: #faf9f6;
            border: 2px solid #1a1a1a;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.2);
            z-index: 200;
            min-width: 150px;
        }
        .ts-status-dd.open { display: block; }
        .ts-status-opt {
            padding: 8px 12px;
            cursor: pointer !important;
            font-family: 'Comic Neue', cursive;
            font-size: 0.8rem;
            font-weight: 700;
            transition: background 0.1s;
            border-bottom: 1px solid #eee;
            color: #1a1a1a;
        }
        .ts-status-opt:last-child { border-bottom: none; }
        .ts-status-opt:hover { background: #e8e8e8; }
        .ts-status-opt.active { background: #1a1a1a; color: #faf9f6; }

        .ts-notes-btn {
            padding: 6px 12px;
            background: #fff;
            color: #1a1a1a;
            border: 1.5px solid #1a1a1a;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.75rem;
            text-transform: uppercase;
            cursor: pointer;
            margin-top: 10px;
            transition: all 0.1s ease;
        }
        .ts-notes-btn:hover {
            background: #1a1a1a;
            color: #faf9f6;
        }

        /* ========== Description Modal ========== */
        .ts-desc-overlay {
            display: none;
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            background: rgba(26,26,26,0.5);
            z-index: 2000;
            justify-content: center;
            align-items: center;
        }
        .ts-desc-overlay.show { display: flex; }
        .ts-desc-box {
            background: #faf9f6;
            border: 2px solid #1a1a1a;
            box-shadow: 6px 6px 0 rgba(26,26,26,0.2);
            width: 90%;
            max-width: 500px;
            max-height: 80vh;
            overflow-y: auto;
            padding: 20px;
        }

        /* ========== My Tasks Pagination Info ========== */
        .ts-pag-info {
            font-family: 'Comic Neue', cursive;
            font-size: 0.8rem;
            color: #666;
            text-align: center;
            margin-bottom: 8px;
        }

        /* ========== Select2 Override ========== */
        .select2-container--default .select2-selection--single {
            border: 1.5px solid #1a1a1a !important;
            border-radius: 0 !important;
            height: 36px !important;
            font-family: 'Comic Neue', cursive !important;
        }
        .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 34px !important;
            font-family: 'Comic Neue', cursive !important;
        }
        .select2-dropdown {
            border: 1.5px solid #1a1a1a !important;
            border-radius: 0 !important;
            font-family: 'Comic Neue', cursive !important;
        }

        /* ========== Responsive ========== */
        @media (max-width: 768px) {
            .ts-charts-row { grid-template-columns: 1fr; }
            .ts-stats { grid-template-columns: repeat(2, 1fr); }
            .ts-topbar { flex-direction: column; gap: 12px; align-items: flex-start; }
            .ts-task-cards { grid-template-columns: 1fr; }
            .ts-projects-grid { grid-template-columns: 1fr; }
            .ts-modal { width: 95%; padding: 16px; }
            .ts-task-table { font-size: 0.75rem; }
            .ts-task-table th, .ts-task-table td { padding: 6px 8px; }
        }

        /* ========== Approver Badge ========== */
        .ts-approver-badge {
            display: inline-block;
            padding: 2px 8px;
            border: 1.5px solid #4e79a7;
            background: #4e79a7;
            color: #fff;
            font-size: 0.6rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            vertical-align: middle;
            margin-left: 6px;
        }

        /* ========== Empty State ========== */
        .ts-empty {
            text-align: center;
            padding: 40px 20px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            color: #999;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        /* ========== Approval Chain Styles ========== */
        .ts-approval-status {
            background: #f5f0e6;
            border: 2px solid #1a1a1a;
            padding: 10px 14px;
            margin: 8px 0;
            box-shadow: 2px 2px 0 rgba(26,26,26,0.10);
        }
        .ts-approval-current {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.82rem;
            color: #4e79a7;
            margin-bottom: 6px;
        }
        .ts-approval-dots {
            display: flex;
            gap: 6px;
            align-items: center;
            margin-top: 6px;
        }
        .ts-approval-dot {
            width: 14px;
            height: 14px;
            border-radius: 50%;
            border: 2px solid #1a1a1a;
            background: #faf9f6;
            transition: all 0.2s ease;
            position: relative;
        }
        .ts-approval-dot.approved {
            background: #59a14f;
            border-color: #3d7a36;
        }
        .ts-approval-dot.rejected {
            background: #e15759;
            border-color: #c03a3c;
        }
        .ts-approval-dot.current {
            box-shadow: 0 0 0 3px rgba(237,201,72,0.5);
            border-color: #edc948;
        }
        .ts-approval-dot-label {
            font-family: 'Comic Neue', cursive;
            font-size: 0.7rem;
            font-weight: 700;
            color: #666;
            margin-left: 2px;
        }
        .ts-approval-actions {
            display: flex;
            gap: 8px;
            margin-top: 8px;
        }
        .ts-approve-btn, .ts-reject-btn {
            padding: 6px 16px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.8rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            cursor: pointer;
            border: 2px solid #1a1a1a;
            box-shadow: 2px 2px 0 rgba(26,26,26,0.12);
            transition: all 0.15s ease;
        }
        .ts-approve-btn {
            background: #59a14f;
            color: #fff;
        }
        .ts-approve-btn:hover {
            background: #4a8a42;
            transform: translate(-1px, -1px);
            box-shadow: 3px 3px 0 rgba(26,26,26,0.18);
        }
        .ts-reject-btn {
            background: #e15759;
            color: #fff;
        }
        .ts-reject-btn:hover {
            background: #c94648;
            transform: translate(-1px, -1px);
            box-shadow: 3px 3px 0 rgba(26,26,26,0.18);
        }
        .ts-send-approval-opt {
            color: #4e79a7 !important;
            font-weight: 700 !important;
            border-left: 3px solid #4e79a7;
        }
        .ts-admin-override {
            margin-top: 6px;
            padding-top: 6px;
            border-top: 1px dashed #ccc;
        }
        .ts-admin-override-label {
            font-family: 'Comic Neue', cursive;
            font-size: 0.7rem;
            font-weight: 700;
            color: #999;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 4px;
        }
        .ts-approval-chain-info {
            font-family: 'Comic Neue', cursive;
            font-size: 0.78rem;
            font-weight: 700;
            color: #555;
            margin-top: 6px;
            padding: 5px 8px;
            background: #f5f0e6;
            border: 1.5px solid #ddd;
        }
        .ts-approval-chain-label {
            color: #4e79a7;
            text-transform: uppercase;
            font-size: 0.7rem;
            letter-spacing: 0.5px;
        }
        .ts-approval-chain-level {
            color: #999;
            font-size: 0.7rem;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <uc:NotesPopup runat="server" ID="NotesPopup" />
    <uc:DailyWorkStatusPopup runat="server" ID="DailyWorkStatusPopup" />

    <div class="ts-wrap">
        <!-- Top Bar -->
        <div class="ts-topbar">
            <h2>Dashboard</h2>
            <button type="button" class="ts-daily-btn" onclick="openWorkStatusPopup()">
                <i class="bx bx-calendar-check"></i> Daily Work Status
            </button>
        </div>

        <!-- Main Tabs -->
        <div class="ts-tabs">
            <button type="button" class="ts-tab active" data-tab="dashboard">Dashboard</button>
            <button type="button" class="ts-tab" data-tab="mytasks">My Tasks</button>
        </div>

        <!-- ==================== DASHBOARD TAB ==================== -->
        <div id="dashboardPanel" class="ts-dashboard active">
            <!-- Stat Cards -->
            <div class="ts-stats" id="statCards">
                <div class="ts-stat-card">
                    <div class="ts-stat-num" id="statTotal">0</div>
                    <div class="ts-stat-label">Total Tasks</div>
                </div>
                <div class="ts-stat-card">
                    <div class="ts-stat-num" id="statPending">0</div>
                    <div class="ts-stat-label">Pending</div>
                </div>
                <div class="ts-stat-card">
                    <div class="ts-stat-num" id="statProgress">0</div>
                    <div class="ts-stat-label">In Progress</div>
                </div>
                <div class="ts-stat-card">
                    <div class="ts-stat-num" id="statCompleted">0</div>
                    <div class="ts-stat-label">Completed</div>
                </div>
                <div class="ts-stat-card">
                    <div class="ts-stat-num" id="statOverdue">0</div>
                    <div class="ts-stat-label">Overdue</div>
                </div>
            </div>

            <!-- Charts Row 1 -->
            <div class="ts-charts-row">
                <div class="ts-chart-box">
                    <div class="ts-chart-title">Task Completion Trend (30 Days)</div>
                    <canvas id="trendChart" class="ts-chart-canvas"></canvas>
                </div>
                <div class="ts-chart-box">
                    <div class="ts-chart-title">Task Status Distribution</div>
                    <canvas id="statusChart" class="ts-chart-canvas"></canvas>
                </div>
            </div>

            <!-- Charts Row 2 -->
            <div class="ts-charts-row">
                <div class="ts-chart-box">
                    <div class="ts-chart-title">Work Hours (Last 14 Days)</div>
                    <canvas id="workHoursChart" class="ts-chart-canvas"></canvas>
                </div>
                <div class="ts-chart-box" id="chart4Box">
                    <div class="ts-chart-title" id="chart4Title">Project Progress</div>
                    <canvas id="chart4Canvas" class="ts-chart-canvas"></canvas>
                </div>
            </div>

            <!-- Project Cards -->
            <div class="ts-projects-header">Projects with Remaining Tasks</div>
            <div class="ts-projects-grid" id="projectCards"></div>
            <div class="ts-pagination" id="projectPagination"></div>
        </div>

        <!-- ==================== MY TASKS TAB ==================== -->
        <div id="mytasksPanel" class="ts-mytasks">
            <!-- Sub Tabs -->
            <div class="ts-sub-tabs">
                <button type="button" class="ts-sub-tab" data-subtab="all">All Tasks</button>
                <button type="button" class="ts-sub-tab active" data-subtab="today">Today</button>
                <button type="button" class="ts-sub-tab" data-subtab="yesterday">Yesterday</button>
            </div>

            <!-- Filters (All Tasks only) -->
            <div class="ts-filters" id="taskFilters" style="display:none;">
                <select id="projectFilter" class="select2" data-placeholder="Select Project"></select>
                <select id="statusFilter" class="select2" data-placeholder="Select Status">
                    <option value="">Select Status</option>
                </select>
                <input type="text" id="dateFilter" placeholder="Select Date" />
                <button type="button" class="ts-filter-btn" onclick="loadMyTasks()">Apply</button>
            </div>

            <!-- Task Cards -->
            <div class="ts-task-cards" id="taskContainer"></div>

            <!-- Pagination Info + Controls -->
            <div class="ts-pag-info" id="taskPagInfo"></div>
            <div class="ts-pagination" id="taskPagination" style="display:none;"></div>
        </div>
    </div>

    <!-- Drill-Down Modal -->
    <div class="ts-modal-overlay" id="drillModal">
        <div class="ts-modal">
            <div class="ts-modal-header">
                <h3 class="ts-modal-title" id="drillTitle">Project Tasks</h3>
                <button type="button" class="ts-modal-close" onclick="closeDrillModal()">&times;</button>
            </div>
            <div id="drillBody">
                <table class="ts-task-table">
                    <thead>
                        <tr>
                            <th>Task</th>
                            <th>Status</th>
                            <th>Assigned To</th>
                            <th>Due Date</th>
                            <th>Points</th>
                        </tr>
                    </thead>
                    <tbody id="drillTableBody"></tbody>
                </table>
            </div>
            <div class="ts-pagination" id="drillPagination"></div>
        </div>
    </div>

    <!-- Description Modal -->
    <div class="ts-desc-overlay" id="descModal">
        <div class="ts-desc-box">
            <div class="ts-modal-header">
                <h3 class="ts-modal-title" id="descTitle">Description</h3>
                <button type="button" class="ts-modal-close" onclick="closeDescModal()">&times;</button>
            </div>
            <div id="descBody" style="font-family:'Comic Neue',cursive; font-size:0.9rem; line-height:1.6; color:#333; white-space:pre-wrap;"></div>
        </div>
    </div>

    <script>
        // ==================== CHART.JS DEFAULTS ====================
        Chart.defaults.font.family = "'Comic Neue', cursive";
        Chart.defaults.font.weight = '700';
        Chart.defaults.color = '#1a1a1a';

        const chartColors = ['#4e79a7', '#f28e2b', '#e15759', '#76b7b2', '#59a14f', '#edc948', '#b07aa1', '#ff9da7'];
        let trendChart, statusChart, workHoursChart, chart4;
        let projectCardPage = 1;
        const projectCardSize = 6;
        let drillProjectId = null;
        let drillPage = 1;
        const drillSize = 10;

        // My Tasks state
        let myTaskPage = 1;
        let myTaskSize = 10;
        let myTaskTotal = 0;
        let myTaskTotalPages = 0;
        let currentSubTab = 'today';

        // Status context (loaded once)
        let statusCtx = { statuses: [], approverTaskIds: [], tasksWithApprovals: [], isAdmin: false, employeeId: 0, approvalProgress: {} };

        // ==================== INIT ====================
        $(document).ready(function () {
            initMainTabs();
            initSubTabs();

            // Load status context first, then everything else
            loadStatusContext(function () {
                loadDashboard();
                loadProjectFilter();
                populateStatusFilter();
            });

            // Init Select2
            $('#projectFilter').select2({ placeholder: "Select Project", allowClear: true, width: '180px' });
            $('#statusFilter').select2({ placeholder: "Select Status", allowClear: true, width: '180px' });

            // Init Flatpickr
            flatpickr("#dateFilter", { dateFormat: "Y-m-d", allowInput: true });
        });

        // ==================== STATUS CONTEXT ====================
        function loadStatusContext(callback) {
            $.ajax({
                type: "POST",
                url: "TaskStatus.aspx/GetStatusContext",
                contentType: "application/json; charset=utf-8",
                data: '{}',
                dataType: "json",
                success: function (r) {
                    if (r.d.success) {
                        statusCtx = r.d;
                    }
                    if (callback) callback();
                },
                error: function () { if (callback) callback(); }
            });
        }

        function populateStatusFilter() {
            var $sel = $('#statusFilter');
            $sel.find('option:not(:first)').remove();
            statusCtx.statuses.forEach(function (s) {
                $sel.append('<option value="' + escHtml(s.name) + '">' + escHtml(s.name) + '</option>');
            });
        }

        function getAllowedStatuses(taskId, currentStatus) {
            // Admin: all statuses always
            if (statusCtx.isAdmin) return statusCtx.statuses;

            var hasApprovals = statusCtx.tasksWithApprovals.indexOf(taskId) !== -1;

            // No approvals: all statuses minus "Sent for Approval"
            if (!hasApprovals) return statusCtx.statuses.filter(function (s) { return s.name !== 'Sent for Approval'; });

            // Has approvals + in "Sent for Approval": return empty (dropdown locked, Approve/Reject buttons handle it)
            if (currentStatus === 'Sent for Approval') return [];

            // Has approvals + user IS an approver for this task: all statuses (can set Completed directly)
            var isApprover = statusCtx.approverTaskIds.indexOf(taskId) !== -1;
            if (isApprover) return statusCtx.statuses;

            // Has approvals + not approver: non-closing only (includes "Sent for Approval", excludes "Completed")
            return statusCtx.statuses.filter(function (s) { return !s.isClosing; });
        }

        // ==================== MAIN TABS ====================
        function initMainTabs() {
            $('.ts-tab').on('click', function () {
                $('.ts-tab').removeClass('active');
                $(this).addClass('active');
                var tab = $(this).data('tab');
                if (tab === 'dashboard') {
                    $('#dashboardPanel').addClass('active');
                    $('#mytasksPanel').removeClass('active');
                } else {
                    $('#dashboardPanel').removeClass('active');
                    $('#mytasksPanel').addClass('active');
                    // Load tasks on first switch
                    if ($('#taskContainer').children().length === 0) {
                        loadTodayTasks();
                    }
                }
            });
        }

        // ==================== SUB TABS (My Tasks) ====================
        function initSubTabs() {
            $('.ts-sub-tab').on('click', function () {
                $('.ts-sub-tab').removeClass('active');
                $(this).addClass('active');
                currentSubTab = $(this).data('subtab');
                myTaskPage = 1;

                if (currentSubTab === 'all') {
                    $('#taskFilters').slideDown(200);
                    $('#taskPagination').show();
                } else {
                    $('#taskFilters').slideUp(200);
                    $('#taskPagination').hide();
                }

                if (currentSubTab === 'today') loadTodayTasks();
                else if (currentSubTab === 'yesterday') loadYesterdayTasks();
                else loadMyTasks();
            });
        }

        // ==================== DASHBOARD DATA ====================
        function loadDashboard() {
            $.ajax({
                type: "POST",
                url: "TaskStatus.aspx/GetDashboardData",
                contentType: "application/json; charset=utf-8",
                data: '{}',
                dataType: "json",
                success: function (r) {
                    var d = r.d;
                    if (!d.success) { console.error(d.error); return; }
                    renderStatCards(d.stats);
                    renderTrendChart(d.trend);
                    renderStatusChart(d.statusDist);
                    renderWorkHoursChart(d.workHours);
                    renderChart4(d, d.isAdmin);
                    loadProjectCards(1);
                },
                error: function (x, s, e) { console.error("Dashboard error:", e); }
            });
        }

        // ==================== STAT CARDS + GSAP ====================
        function renderStatCards(s) {
            animateCounter('statTotal', s.TotalAssignedTasks);
            animateCounter('statPending', s.PendingTasks);
            animateCounter('statProgress', s.InProgressTasks);
            animateCounter('statCompleted', s.CompletedTasks);
            animateCounter('statOverdue', s.OverdueTasks);

            // GSAP stagger
            if (typeof gsap !== 'undefined') {
                gsap.from('.ts-stat-card', {
                    y: 20, duration: 0.5,
                    stagger: 0.08, ease: 'power2.out', clearProps: 'all'
                });
            }
        }

        function animateCounter(id, target) {
            var el = document.getElementById(id);
            if (!el || typeof gsap === 'undefined') { el.textContent = target; return; }
            var obj = { val: 0 };
            gsap.to(obj, {
                val: target, duration: 1.2, ease: 'power2.out',
                onUpdate: function () { el.textContent = Math.round(obj.val); }
            });
        }

        // ==================== CHARTS ====================
        function renderTrendChart(data) {
            var ctx = document.getElementById('trendChart').getContext('2d');
            if (trendChart) trendChart.destroy();
            trendChart = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: data.map(d => { var dt = new Date(d.Date); return (dt.getMonth()+1) + '/' + dt.getDate(); }),
                    datasets: [
                        {
                            label: 'Completed',
                            data: data.map(d => d.Completed),
                            borderColor: '#59a14f',
                            backgroundColor: 'rgba(89,161,79,0.12)',
                            fill: true,
                            tension: 0.3,
                            borderWidth: 2.5,
                            pointRadius: 3,
                            pointBackgroundColor: '#59a14f'
                        },
                        {
                            label: 'Assigned',
                            data: data.map(d => d.Assigned),
                            borderColor: '#4e79a7',
                            backgroundColor: 'rgba(78,121,167,0.08)',
                            fill: true,
                            tension: 0.3,
                            borderWidth: 2.5,
                            borderDash: [5, 3],
                            pointRadius: 3,
                            pointBackgroundColor: '#4e79a7'
                        }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { position: 'bottom', labels: { boxWidth: 12, padding: 16 } },
                        tooltip: { backgroundColor: '#2d3436', titleColor: '#faf9f6', bodyColor: '#faf9f6', borderColor: '#1a1a1a', borderWidth: 1 }
                    },
                    scales: {
                        x: { grid: { display: false }, ticks: { maxRotation: 0, autoSkip: true, maxTicksLimit: 10 } },
                        y: { beginAtZero: true, grid: { color: 'rgba(26,26,26,0.06)' }, ticks: { stepSize: 1 } }
                    }
                }
            });
        }

        function renderStatusChart(data) {
            var ctx = document.getElementById('statusChart').getContext('2d');
            if (statusChart) statusChart.destroy();
            var colors = { 'Not Started': '#e15759', 'In Progress': '#f28e2b', 'Completed': '#59a14f', 'On Hold': '#4e79a7', 'QA Review': '#b07aa1' };
            statusChart = new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: data.map(d => d.Status),
                    datasets: [{
                        data: data.map(d => d.Count),
                        backgroundColor: data.map(d => colors[d.Status] || '#aaa'),
                        borderColor: '#faf9f6',
                        borderWidth: 3
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { position: 'bottom', labels: { boxWidth: 12, padding: 12 } },
                        tooltip: { backgroundColor: '#2d3436', titleColor: '#faf9f6', bodyColor: '#faf9f6' }
                    },
                    cutout: '55%'
                }
            });
        }

        function renderWorkHoursChart(data) {
            var ctx = document.getElementById('workHoursChart').getContext('2d');
            if (workHoursChart) workHoursChart.destroy();
            workHoursChart = new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: data.map(d => { var dt = new Date(d.Date); return (dt.getMonth()+1) + '/' + dt.getDate(); }),
                    datasets: [{
                        label: 'Hours',
                        data: data.map(d => (d.Minutes / 60).toFixed(1)),
                        backgroundColor: '#76b7b2',
                        borderColor: '#5a9e99',
                        borderWidth: 1,
                        borderRadius: 3
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            backgroundColor: '#1a1a1a',
                            callbacks: { label: function(c) { return c.parsed.y + ' hrs'; } }
                        }
                    },
                    scales: {
                        x: { grid: { display: false } },
                        y: { beginAtZero: true, grid: { color: 'rgba(26,26,26,0.06)' }, ticks: { callback: function(v) { return v + 'h'; } } }
                    }
                }
            });
        }

        function renderChart4(d, isAdmin) {
            var ctx = document.getElementById('chart4Canvas').getContext('2d');
            if (chart4) chart4.destroy();

            if (isAdmin && d.workload.length > 0) {
                document.getElementById('chart4Title').textContent = 'Workload by Employee';
                chart4 = new Chart(ctx, {
                    type: 'bar',
                    data: {
                        labels: d.workload.map(w => w.Name),
                        datasets: [
                            { label: 'Active', data: d.workload.map(w => w.Active), backgroundColor: '#f28e2b', borderRadius: 3 },
                            { label: 'Completed', data: d.workload.map(w => w.Completed), backgroundColor: '#59a14f', borderRadius: 3 }
                        ]
                    },
                    options: {
                        indexAxis: 'y',
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: { position: 'bottom', labels: { boxWidth: 12, padding: 12 } },
                            tooltip: { backgroundColor: '#2d3436' }
                        },
                        scales: {
                            x: { stacked: true, beginAtZero: true, grid: { color: 'rgba(26,26,26,0.06)' }, ticks: { stepSize: 1 } },
                            y: { stacked: true, grid: { display: false } }
                        }
                    }
                });
            } else {
                document.getElementById('chart4Title').textContent = 'Project Progress';
                chart4 = new Chart(ctx, {
                    type: 'bar',
                    data: {
                        labels: d.projectProgress.map(p => p.Name),
                        datasets: [
                            { label: 'Completed', data: d.projectProgress.map(p => p.Completed), backgroundColor: '#59a14f', borderRadius: 3 },
                            { label: 'Pending', data: d.projectProgress.map(p => p.Pending), backgroundColor: '#e15759', borderRadius: 3 }
                        ]
                    },
                    options: {
                        indexAxis: 'y',
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: { position: 'bottom', labels: { boxWidth: 12, padding: 12 } },
                            tooltip: { backgroundColor: '#2d3436' }
                        },
                        scales: {
                            x: { stacked: true, beginAtZero: true, grid: { color: 'rgba(26,26,26,0.06)' }, ticks: { stepSize: 1 } },
                            y: { stacked: true, grid: { display: false } }
                        }
                    }
                });
            }

            // GSAP animate charts
            if (typeof gsap !== 'undefined') {
                gsap.from('.ts-chart-box', { y: 15, duration: 0.5, stagger: 0.12, ease: 'power2.out', delay: 0.3, clearProps: 'all' });
            }
        }

        // ==================== PROJECT CARDS ====================
        function loadProjectCards(page) {
            projectCardPage = page;
            $.ajax({
                type: "POST",
                url: "TaskStatus.aspx/GetProjectCards",
                contentType: "application/json; charset=utf-8",
                data: JSON.stringify({ page: page, pageSize: projectCardSize }),
                dataType: "json",
                success: function (r) {
                    var d = r.d;
                    if (!d.success) return;
                    renderProjectCards(d.projects);
                    renderPagination('projectPagination', page, d.totalPages, loadProjectCards);
                }
            });
        }

        function renderProjectCards(projects) {
            var c = $('#projectCards');
            c.empty();
            if (!projects.length) { c.html('<div class="ts-empty">No projects with remaining tasks</div>'); return; }
            projects.forEach(function (p) {
                var html = '<div class="ts-project-card" onclick="openDrillModal(' + p.ProjectID + ', \'' + escHtml(p.ProjectName) + '\')">';
                html += '<div class="ts-project-name">' + escHtml(p.ProjectName) + '</div>';
                html += '<div class="ts-project-client">' + escHtml(p.ClientName) + '</div>';
                html += '<div class="ts-project-counts">';
                html += '<span class="ts-count-badge pending">Pending: ' + p.PendingTasks + '</span>';
                html += '<span class="ts-count-badge progress">In Progress: ' + p.InProgressTasks + '</span>';
                html += '<span class="ts-count-badge done">Done: ' + p.CompletedTasks + '</span>';
                if (p.OverdueTasks > 0) html += '<span class="ts-count-badge overdue">Overdue: ' + p.OverdueTasks + '</span>';
                html += '</div>';
                if (p.LatestDueDate) html += '<div class="ts-project-due">Latest due: ' + p.LatestDueDate + '</div>';
                html += '</div>';
                c.append(html);
            });

            if (typeof gsap !== 'undefined') {
                gsap.from('.ts-project-card', { y: 12, duration: 0.4, stagger: 0.06, ease: 'power2.out', clearProps: 'all' });
            }
        }

        // ==================== DRILL-DOWN MODAL ====================
        function openDrillModal(projectId, projectName) {
            drillProjectId = projectId;
            drillPage = 1;
            $('#drillTitle').text(projectName + ' — Tasks');
            $('#drillModal').addClass('show');
            document.body.style.overflow = 'hidden';
            loadDrillTasks();
        }

        function closeDrillModal() {
            $('#drillModal').removeClass('show');
            document.body.style.overflow = '';
        }

        function loadDrillTasks() {
            $.ajax({
                type: "POST",
                url: "TaskStatus.aspx/GetProjectTasksPaged",
                contentType: "application/json; charset=utf-8",
                data: JSON.stringify({ projectId: drillProjectId, page: drillPage, pageSize: drillSize }),
                dataType: "json",
                success: function (r) {
                    var d = r.d;
                    if (!d.success) return;
                    var tbody = $('#drillTableBody');
                    tbody.empty();
                    d.tasks.forEach(function (t) {
                        var statusClass = t.Status.toLowerCase().replace(/\s+/g, '-');
                        tbody.append(
                            '<tr>' +
                            '<td>' + escHtml(t.TaskTitle) + '</td>' +
                            '<td><span class="ts-status-badge ' + statusClass + '">' + t.Status + '</span></td>' +
                            '<td>' + escHtml(t.AssignedTo) + '</td>' +
                            '<td>' + t.DueDate + '</td>' +
                            '<td>' + t.Points + '</td>' +
                            '</tr>'
                        );
                    });
                    if (!d.tasks.length) {
                        tbody.append('<tr><td colspan="5" class="ts-empty">No tasks found</td></tr>');
                    }
                    renderPagination('drillPagination', drillPage, d.totalPages, function (p) { drillPage = p; loadDrillTasks(); });
                }
            });
        }

        // Close modal on overlay click or ESC
        $('#drillModal').on('click', function (e) { if (e.target === this) closeDrillModal(); });
        $(document).on('keydown', function (e) {
            if (e.key === 'Escape') { closeDrillModal(); closeDescModal(); }
        });

        // ==================== MY TASKS ====================
        function loadTodayTasks() {
            var today = formatDate(new Date());
            loadMyTasks(1, myTaskSize, '', '', today);
        }

        function loadYesterdayTasks() {
            var d = new Date();
            d.setDate(d.getDate() - 1);
            loadMyTasks(1, myTaskSize, '', '', formatDate(d));
        }

        function loadMyTasks(page, pageSize, projectId, status, date) {
            page = page || myTaskPage;
            pageSize = pageSize || myTaskSize;

            if (currentSubTab === 'all') {
                projectId = projectId || ($('#projectFilter').val() || '');
                status = status || ($('#statusFilter').val() || '');
                date = date || ($('#dateFilter').val() || '');
            } else {
                projectId = ''; status = '';
                // date already set from caller
            }

            myTaskPage = page;

            $.ajax({
                type: "POST",
                url: "TaskStatus.aspx/GetAssignedTasks",
                contentType: "application/json; charset=utf-8",
                data: JSON.stringify({ pageNumber: page, pageSize: pageSize, projectId: projectId, status: status, date: date }),
                dataType: "json",
                success: function (r) {
                    var d = r.d;
                    var tasks, totalCount;
                    if (Array.isArray(d)) {
                        tasks = d; totalCount = d.length;
                    } else {
                        tasks = d.tasks; totalCount = d.totalCount;
                        myTaskTotalPages = d.totalPages;
                    }
                    renderMyTasks(tasks);
                    myTaskTotal = totalCount;

                    if (currentSubTab === 'all' && myTaskTotalPages > 1) {
                        $('#taskPagInfo').text('Showing ' + ((page - 1) * pageSize + 1) + '-' + Math.min(page * pageSize, totalCount) + ' of ' + totalCount);
                        renderPagination('taskPagination', page, myTaskTotalPages, function (p) { loadMyTasks(p, pageSize, projectId, status, date); });
                        $('#taskPagination').show();
                    } else {
                        $('#taskPagInfo').text(totalCount + ' task' + (totalCount !== 1 ? 's' : ''));
                        $('#taskPagination').hide();
                    }
                },
                error: function (x, s, e) { console.error("Tasks error:", e); }
            });
        }

        function renderMyTasks(tasks) {
            var c = $('#taskContainer');
            c.empty();
            if (!tasks.length) { c.html('<div class="ts-empty">No tasks found</div>'); return; }

            tasks.forEach(function (t) {
                var dueDate = new Date(t.DueDate);
                var today = new Date();
                var diffDays = Math.ceil((dueDate - today) / (1000 * 60 * 60 * 24));
                var isOverdue = diffDays <= 1 && diffDays >= 0 && t.Status !== 'Completed';
                var overdueClass = isOverdue ? ' overdue' : '';
                var safeTitle = encodeURIComponent(t.TaskTitle || '');
                var safeDesc = encodeURIComponent(t.Description || '');

                var hasApprovals = statusCtx.tasksWithApprovals.indexOf(t.TaskID) !== -1;
                var isSentForApproval = t.Status === 'Sent for Approval';
                var progress = (statusCtx.approvalProgress && statusCtx.approvalProgress[t.TaskID]) || null;
                var isCurrentApprover = progress && progress.currentApproverEmployeeId === statusCtx.employeeId;

                var html = '<div class="ts-task-card' + overdueClass + '">';
                html += '<h4>' + escHtml(t.TaskTitle);
                if (t.IsApproverTask) html += ' <span class="ts-approver-badge">APPROVER</span>';
                html += '</h4>';
                html += '<p><strong>Project:</strong> ' + escHtml(t.ProjectName) + '</p>';
                html += '<p class="task-desc" onclick="openDescModal(\'' + safeTitle + '\', \'' + safeDesc + '\')">' + escHtml(t.Description || '') + '</p>';
                html += '<p><strong>Due:</strong> ' + t.DueDate + '</p>';

                if (isSentForApproval && progress) {
                    // ===== BRANCH 2 & 3: Task is "Sent for Approval" =====
                    html += '<div class="ts-approval-status">';
                    html += '<div style="font-family:Comic Neue,cursive;font-weight:700;font-size:0.82rem;margin-bottom:4px;"><strong>Status:</strong> Sent for Approval</div>';

                    // Progress dots
                    html += renderApprovalDots(progress);

                    if (isCurrentApprover) {
                        // BRANCH 2: User IS the current approver → show Approve/Reject buttons
                        html += '<div class="ts-approval-current">Your turn to review (Level ' + progress.currentLevel + ')</div>';
                        html += '<div class="ts-approval-actions">';
                        html += '<button type="button" class="ts-approve-btn" onclick="approveTask(' + t.TaskID + ')"><i class="bx bx-check"></i> Approve</button>';
                        html += '<button type="button" class="ts-reject-btn" onclick="rejectTask(' + t.TaskID + ')"><i class="bx bx-x"></i> Reject</button>';
                        html += '</div>';
                    } else {
                        // BRANCH 3: User is NOT the current approver → read-only
                        html += '<div class="ts-approval-current">Awaiting ' + escHtml(progress.currentApproverName || '?') + '\'s approval (Level ' + (progress.currentLevel || '?') + '/' + progress.totalLevels + ')</div>';
                    }
                    html += '</div>';

                    // Admin override dropdown
                    if (statusCtx.isAdmin) {
                        html += '<div class="ts-admin-override">';
                        html += '<div class="ts-admin-override-label">Admin Override</div>';
                        html += renderStatusDropdown(t, statusCtx.statuses);
                        html += '</div>';
                    }
                } else {
                    // ===== BRANCH 1: Normal (no approvals, or not yet sent) =====
                    var allowed = getAllowedStatuses(t.TaskID, t.Status);
                    html += renderStatusDropdown(t, allowed);

                    // Show approval chain info if task has approvals
                    if (hasApprovals && progress && progress.levels) {
                        html += '<div class="ts-approval-chain-info">';
                        html += '<span class="ts-approval-chain-label">Approvers:</span> ';
                        html += progress.levels.map(function (lv) {
                            return escHtml(lv.approverName) + ' <span class="ts-approval-chain-level">(L' + lv.level + ')</span>';
                        }).join(' &rarr; ');
                        html += '</div>';
                    }
                }

                html += '<button type="button" class="ts-notes-btn" onclick="showNotesPopup(' + t.TaskID + ', ' + t.EmployeeID + ', { allowEdit: true, bgColor: \'#faf9f6\', buttonColor: \'#1a1a1a\' })"><i class="bx bx-note"></i> Notes</button>';
                html += '</div>';
                c.append(html);
            });

            if (typeof gsap !== 'undefined') {
                gsap.from('.ts-task-card', { y: 10, duration: 0.3, stagger: 0.04, ease: 'power2.out', clearProps: 'all' });
            }
        }

        function renderApprovalDots(progress) {
            var html = '<div class="ts-approval-dots">';
            if (progress.levels) {
                progress.levels.forEach(function (lv) {
                    var dotClass = 'ts-approval-dot';
                    if (lv.status === 'Approved') dotClass += ' approved';
                    else if (lv.status === 'Rejected') dotClass += ' rejected';
                    if (lv.level === progress.currentLevel) dotClass += ' current';
                    html += '<div class="' + dotClass + '" title="Level ' + lv.level + ': ' + escHtml(lv.approverName) + ' — ' + lv.status + '"></div>';
                });
            }
            html += '<span class="ts-approval-dot-label">Level ' + (progress.currentLevel || '?') + '/' + progress.totalLevels + '</span>';
            html += '</div>';
            return html;
        }

        function renderStatusDropdown(t, allowed) {
            var html = '<div class="ts-status-wrap">';
            html += '<div class="ts-status-trigger" onclick="toggleStatusDD(this)">';
            html += '<strong>Status:</strong> ' + escHtml(t.Status) + ' <i class="bx bx-chevron-down"></i>';
            html += '</div>';
            html += '<div class="ts-status-dd">';
            allowed.forEach(function (s) {
                var extraClass = s.name === t.Status ? ' active' : '';
                if (s.name === 'Sent for Approval') extraClass += ' ts-send-approval-opt';
                if (s.name === 'Sent for Approval') {
                    html += '<div class="ts-status-opt' + extraClass + '" onclick="submitForApproval(' + t.TaskID + ', this)">' + escHtml(s.name) + '</div>';
                } else {
                    html += '<div class="ts-status-opt' + extraClass + '" onclick="changeStatus(' + t.TaskID + ', \'' + escHtml(s.name) + '\', this)">' + escHtml(s.name) + '</div>';
                }
            });
            html += '</div></div>';
            return html;
        }

        // ==================== STATUS DROPDOWN ====================
        function toggleStatusDD(el) {
            var dd = $(el).next('.ts-status-dd');
            var card = $(el).closest('.ts-task-card');

            // Close all other dropdowns and reset z-index
            $('.ts-status-dd').not(dd).removeClass('open');
            $('.ts-task-card').not(card).removeClass('dd-open');

            dd.toggleClass('open');
            card.toggleClass('dd-open', dd.hasClass('open'));
        }

        $(document).on('click', function (e) {
            if (!$(e.target).closest('.ts-status-wrap').length) {
                $('.ts-status-dd').removeClass('open');
                $('.ts-task-card').removeClass('dd-open');
            }
        });

        function changeStatus(taskId, newStatus, el) {
            $.ajax({
                type: "POST",
                url: "TaskStatus.aspx/UpdateTaskStatus",
                contentType: "application/json; charset=utf-8",
                data: JSON.stringify({ taskId: taskId, status: newStatus }),
                dataType: "json",
                success: function (r) {
                    if (r.d === "success") {
                        var wrap = $(el).closest('.ts-status-wrap');
                        wrap.find('.ts-status-trigger').html('<strong>Status:</strong> ' + newStatus + ' <i class="bx bx-chevron-down"></i>');
                        wrap.find('.ts-status-opt').removeClass('active');
                        $(el).addClass('active');
                        wrap.find('.ts-status-dd').removeClass('open');
                        $(el).closest('.ts-task-card').removeClass('dd-open');

                        Swal.fire({ icon: 'success', title: 'Updated', text: 'Status changed to ' + newStatus, timer: 1500, showConfirmButton: false });
                    } else {
                        var errMsg = r.d.replace('error: ', '');
                        Swal.fire({ icon: 'error', title: 'Not Allowed', text: errMsg });
                        // Close dropdown
                        $(el).closest('.ts-status-dd').removeClass('open');
                        $(el).closest('.ts-task-card').removeClass('dd-open');
                    }
                },
                error: function (xhr) {
                    console.error('Status update failed:', xhr.responseText);
                    Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to update status.' });
                }
            });
        }

        // ==================== APPROVAL ACTIONS ====================
        function submitForApproval(taskId, el) {
            // Close the dropdown
            $(el).closest('.ts-status-dd').removeClass('open');
            $(el).closest('.ts-task-card').removeClass('dd-open');

            Swal.fire({
                title: 'Submit for Approval?',
                text: 'This will send the task to the approval chain. Level 1 approver will be notified.',
                icon: 'question',
                showCancelButton: true,
                confirmButtonText: 'Submit',
                cancelButtonText: 'Cancel',
                confirmButtonColor: '#4e79a7'
            }).then(function (result) {
                if (result.isConfirmed) {
                    $.ajax({
                        type: "POST",
                        url: "TaskStatus.aspx/SubmitForApproval",
                        contentType: "application/json; charset=utf-8",
                        data: JSON.stringify({ taskId: taskId }),
                        dataType: "json",
                        success: function (r) {
                            var d = r.d;
                            if (d.success) {
                                Swal.fire({ icon: 'success', title: 'Submitted', text: d.message + (d.approverName ? ' Awaiting: ' + d.approverName : ''), timer: 2000, showConfirmButton: false });
                                // Reload context and tasks
                                loadStatusContext(function () {
                                    if (currentSubTab === 'today') loadTodayTasks();
                                    else if (currentSubTab === 'yesterday') loadYesterdayTasks();
                                    else loadMyTasks();
                                });
                            } else {
                                Swal.fire({ icon: 'error', title: 'Error', text: d.message });
                            }
                        },
                        error: function () { Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to submit for approval.' }); }
                    });
                }
            });
        }

        function approveTask(taskId) {
            processApprovalAction(taskId, 'Approve');
        }

        function rejectTask(taskId) {
            processApprovalAction(taskId, 'Reject');
        }

        function processApprovalAction(taskId, action) {
            var isReject = action === 'Reject';
            Swal.fire({
                title: action + ' this task?',
                input: 'textarea',
                inputLabel: 'Comments' + (isReject ? ' (recommended)' : ' (optional)'),
                inputPlaceholder: isReject ? 'Reason for rejection...' : 'Any comments...',
                icon: isReject ? 'warning' : 'question',
                showCancelButton: true,
                confirmButtonText: action,
                cancelButtonText: 'Cancel',
                confirmButtonColor: isReject ? '#e15759' : '#59a14f'
            }).then(function (result) {
                if (result.isConfirmed) {
                    $.ajax({
                        type: "POST",
                        url: "TaskStatus.aspx/ProcessApproval",
                        contentType: "application/json; charset=utf-8",
                        data: JSON.stringify({ taskId: taskId, action: action, comments: result.value || '' }),
                        dataType: "json",
                        success: function (r) {
                            var d = r.d;
                            if (d.success) {
                                var msg = d.message;
                                if (d.nextApproverName) msg += ' Next: ' + d.nextApproverName;
                                Swal.fire({ icon: 'success', title: action + 'd', text: msg, timer: 2500, showConfirmButton: false });
                                // Reload context and tasks
                                loadStatusContext(function () {
                                    if (currentSubTab === 'today') loadTodayTasks();
                                    else if (currentSubTab === 'yesterday') loadYesterdayTasks();
                                    else loadMyTasks();
                                });
                            } else {
                                Swal.fire({ icon: 'error', title: 'Error', text: d.message });
                            }
                        },
                        error: function () { Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to process approval.' }); }
                    });
                }
            });
        }

        // ==================== DESCRIPTION MODAL ====================
        function openDescModal(title, desc) {
            $('#descTitle').text(decodeURIComponent(title || ''));
            $('#descBody').text(decodeURIComponent(desc || ''));
            $('#descModal').addClass('show');
            document.body.style.overflow = 'hidden';
        }
        function closeDescModal() {
            $('#descModal').removeClass('show');
            document.body.style.overflow = '';
        }
        $('#descModal').on('click', function (e) { if (e.target === this) closeDescModal(); });

        // ==================== PROJECT FILTER ====================
        function loadProjectFilter() {
            $.ajax({
                type: "POST",
                url: "TaskStatus.aspx/GetActiveProjects",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (r) {
                    if (r.d.success) {
                        var $sel = $('#projectFilter');
                        $sel.empty().append('<option value="">Select Project</option>');
                        r.d.data.forEach(function (p) {
                            $sel.append('<option value="' + p.ProjectID + '">' + escHtml(p.ProjectName) + '</option>');
                        });
                    }
                }
            });
        }

        // ==================== PAGINATION HELPER ====================
        function renderPagination(containerId, current, total, callback) {
            var c = $('#' + containerId);
            c.empty();
            if (total <= 1) return;

            c.append('<button type="button" class="ts-page-btn" ' + (current <= 1 ? 'disabled' : '') + ' onclick="void(0)">&laquo;</button>');
            c.children().last().on('click', function () { if (current > 1) callback(current - 1); });

            var start = Math.max(1, current - 2);
            var end = Math.min(total, start + 4);
            if (end - start < 4) start = Math.max(1, end - 4);

            for (var i = start; i <= end; i++) {
                (function (pg) {
                    c.append('<button type="button" class="ts-page-btn' + (pg === current ? ' active' : '') + '">' + pg + '</button>');
                    c.children().last().on('click', function () { callback(pg); });
                })(i);
            }

            c.append('<button type="button" class="ts-page-btn" ' + (current >= total ? 'disabled' : '') + '>&raquo;</button>');
            c.children().last().on('click', function () { if (current < total) callback(current + 1); });
        }

        // ==================== UTILS ====================
        function formatDate(d) {
            return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
        }

        function escHtml(s) {
            if (!s) return '';
            var d = document.createElement('div');
            d.appendChild(document.createTextNode(s));
            return d.innerHTML;
        }
    </script>
</asp:Content>
