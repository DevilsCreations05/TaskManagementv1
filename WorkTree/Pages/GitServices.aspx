<%@ Page Title="Git Services" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="GitServices.aspx.cs" Inherits="WorkTree.Pages.GitServices" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
<style>
/* ============================================================
   Git Services — Paper Sketch Theme
   ============================================================ */
.gs-wrap {
    display: flex;
    gap: 16px;
    max-width: 1360px;
    margin: 90px auto 30px;
    padding: 0 16px;
    font-family: 'Comic Neue', cursive;
    min-height: calc(100vh - 120px);
}

/* ---- Left Panel (70%) ---- */
.gs-main {
    flex: 7;
    min-width: 0;
}

/* ---- Right Panel (30%) ---- */
.gs-sidebar {
    flex: 3;
    min-width: 240px;
    max-width: 340px;
}

/* ---- Card ---- */
.gs-card {
    background: #fff;
    border: 1.5px solid #1a1a1a;
    border-radius: 4px;
    box-shadow: 3px 3px 0 rgba(26,26,26,0.08);
    margin-bottom: 14px;
    overflow: hidden;
}

.gs-card-header {
    padding: 10px 14px;
    background: #faf9f6;
    border-bottom: 1.5px solid #e0ddd8;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.gs-card-header h3 {
    margin: 0;
    font-size: 0.85rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.3px;
    display: flex;
    align-items: center;
    gap: 6px;
}

.gs-card-body {
    padding: 14px;
}

/* ---- Connect Bar ---- */
.gs-connect {
    display: flex;
    gap: 8px;
    align-items: center;
    flex-wrap: wrap;
}

.gs-connect input[type="text"] {
    flex: 1;
    min-width: 200px;
    padding: 8px 12px;
    border: 1.5px solid #1a1a1a;
    border-radius: 3px;
    font-family: 'Comic Neue', cursive;
    font-size: 0.88rem;
    background: #faf9f6;
}

.gs-connect input:focus {
    outline: none;
    box-shadow: 2px 2px 0 rgba(26,26,26,0.1);
}

/* ---- Repo Info Strip ---- */
.gs-repo-info {
    display: none;
    padding: 10px 14px;
    background: #f0fdf4;
    border: 1.5px solid #86efac;
    border-radius: 3px;
    margin-bottom: 14px;
    font-size: 0.84rem;
}

.gs-repo-info.error {
    background: #fef2f2;
    border-color: #fca5a5;
}

.gs-repo-info .gs-repo-name {
    font-weight: 700;
    font-size: 0.95rem;
}

.gs-repo-info .gs-repo-meta {
    color: #555;
    margin-top: 4px;
    display: flex;
    gap: 14px;
    flex-wrap: wrap;
    align-items: center;
}

.gs-repo-meta code {
    background: rgba(26,26,26,0.06);
    padding: 1px 5px;
    border-radius: 2px;
    font-size: 0.8rem;
}

/* ---- Branch Bar ---- */
.gs-branch-bar {
    display: flex;
    gap: 8px;
    align-items: center;
    flex-wrap: wrap;
    margin-bottom: 14px;
}

.gs-branch-bar select {
    padding: 6px 10px;
    border: 1.5px solid #1a1a1a;
    border-radius: 3px;
    font-family: 'Comic Neue', cursive;
    font-size: 0.84rem;
    background: #faf9f6;
    min-width: 160px;
}

/* ---- Buttons ---- */
.gs-btn {
    padding: 7px 14px;
    border: 1.5px solid #1a1a1a;
    border-radius: 3px;
    font-family: 'Comic Neue', cursive;
    font-weight: 700;
    font-size: 0.8rem;
    cursor: pointer;
    text-transform: uppercase;
    letter-spacing: 0.2px;
    transition: all 0.15s;
    display: inline-flex;
    align-items: center;
    gap: 5px;
    white-space: nowrap;
}

.gs-btn:hover { box-shadow: 2px 2px 0 rgba(26,26,26,0.12); }
.gs-btn:active { box-shadow: none; transform: translate(1px,1px); }
.gs-btn:disabled { opacity: 0.5; cursor: not-allowed; box-shadow: none; }

.gs-btn-dark { background: #1a1a1a; color: #faf9f6; }
.gs-btn-dark:hover { background: #333; }

.gs-btn-light { background: #fff; color: #1a1a1a; }
.gs-btn-light:hover { background: #f0eeeb; }

.gs-btn-green { background: #059669; color: #fff; border-color: #047857; }
.gs-btn-green:hover { background: #10b981; }

.gs-btn-blue { background: #2563eb; color: #fff; border-color: #1d4ed8; }
.gs-btn-blue:hover { background: #3b82f6; }

.gs-btn-orange { background: #d97706; color: #fff; border-color: #b45309; }
.gs-btn-orange:hover { background: #f59e0b; }

.gs-btn-red { background: #dc2626; color: #fff; border-color: #b91c1c; }
.gs-btn-red:hover { background: #ef4444; }

.gs-btn-sm { padding: 4px 8px; font-size: 0.72rem; }

/* ---- Action Bar ---- */
.gs-actions {
    display: flex;
    gap: 6px;
    flex-wrap: wrap;
    padding: 10px 14px;
    background: #faf9f6;
    border-top: 1.5px solid #e0ddd8;
}

/* ---- Status File List ---- */
.gs-file-list {
    max-height: 280px;
    overflow-y: auto;
}

.gs-file-row {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 5px 10px;
    border-bottom: 1px solid #f0eeeb;
    font-size: 0.84rem;
    cursor: pointer;
    transition: background 0.1s;
}

.gs-file-row:hover { background: rgba(26,26,26,0.02); }
.gs-file-row:last-child { border-bottom: none; }

.gs-file-row input[type="checkbox"] {
    accent-color: #1a1a1a;
    width: 15px; height: 15px;
    cursor: pointer;
}

.gs-file-status {
    font-size: 0.7rem;
    font-weight: 700;
    padding: 1px 6px;
    border-radius: 2px;
    text-transform: uppercase;
    white-space: nowrap;
}

.gs-file-status.staged { background: #dcfce7; color: #166534; }
.gs-file-status.modified { background: #fef3c7; color: #92400e; }
.gs-file-status.untracked { background: #ede9fe; color: #5b21b6; }
.gs-file-status.deleted { background: #fee2e2; color: #991b1b; }

.gs-file-name {
    flex: 1;
    font-family: 'Courier New', monospace;
    font-size: 0.82rem;
    word-break: break-all;
}

.gs-file-actions {
    display: flex;
    gap: 4px;
}

.gs-file-btn {
    background: transparent;
    border: 1px solid #ddd;
    border-radius: 2px;
    font-size: 0.7rem;
    padding: 2px 6px;
    cursor: pointer;
    color: #666;
    transition: all 0.15s;
}

.gs-file-btn:hover { background: #1a1a1a; color: #fff; border-color: #1a1a1a; }
.gs-file-btn.danger:hover { background: #dc2626; border-color: #dc2626; }

.gs-empty {
    text-align: center;
    padding: 20px;
    color: #999;
    font-size: 0.85rem;
}

/* ---- Commit Box ---- */
.gs-commit-box {
    padding: 14px;
}

.gs-commit-box textarea {
    width: 100%;
    padding: 8px 10px;
    border: 1.5px solid #d0cdc8;
    border-radius: 3px;
    font-family: 'Comic Neue', cursive;
    font-size: 0.88rem;
    background: #faf9f6;
    resize: vertical;
    box-sizing: border-box;
    min-height: 60px;
}

.gs-commit-box textarea:focus {
    outline: none;
    border-color: #1a1a1a;
    box-shadow: 1px 1px 0 rgba(26,26,26,0.08);
}

.gs-commit-actions {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 8px;
}

.gs-commit-count {
    font-size: 0.78rem;
    color: #888;
}

/* ---- Log ---- */
.gs-log-list {
    max-height: 320px;
    overflow-y: auto;
}

.gs-log-item {
    padding: 8px 12px;
    border-bottom: 1px solid #f0eeeb;
    font-size: 0.84rem;
}

.gs-log-item:last-child { border-bottom: none; }

.gs-log-hash {
    font-family: 'Courier New', monospace;
    font-size: 0.76rem;
    color: #2563eb;
    font-weight: 700;
    cursor: pointer;
}

.gs-log-hash:hover { text-decoration: underline; }

.gs-log-msg { font-weight: 700; margin: 2px 0; }

.gs-log-meta {
    font-size: 0.76rem;
    color: #888;
}

/* ---- Console Output ---- */
.gs-console {
    background: #1a1a1a;
    color: #4ade80;
    font-family: 'Courier New', monospace;
    font-size: 0.78rem;
    padding: 12px;
    max-height: 300px;
    overflow-y: auto;
    white-space: pre-wrap;
    word-break: break-all;
    line-height: 1.5;
}

.gs-console .gs-cmd { color: #60a5fa; }
.gs-console .gs-err { color: #f87171; }
.gs-console .gs-info { color: #fbbf24; }
.gs-console .gs-ok { color: #4ade80; }

/* ---- Terminal Input ---- */
.gs-terminal-input {
    display: flex;
    align-items: center;
    background: #111;
    border-top: 1px solid #333;
    padding: 0;
    border-radius: 0 0 4px 4px;
}

.gs-terminal-input .gs-prompt {
    color: #4ade80;
    font-family: 'Courier New', monospace;
    font-size: 0.78rem;
    padding: 8px 0 8px 12px;
    white-space: nowrap;
    user-select: none;
}

.gs-terminal-input input {
    flex: 1;
    background: transparent;
    border: none;
    outline: none;
    color: #e2e8f0;
    font-family: 'Courier New', monospace;
    font-size: 0.78rem;
    padding: 8px 12px 8px 6px;
    caret-color: #4ade80;
}

.gs-terminal-input input::placeholder { color: #555; }

/* ---- Diff Viewer ---- */
.gs-diff-overlay {
    display: none;
    position: fixed;
    top: 0; left: 0;
    width: 100%; height: 100%;
    background: rgba(0,0,0,0.5);
    z-index: 1999;
}

.gs-diff-popup {
    display: none;
    position: fixed;
    top: 50%; left: 50%;
    transform: translate(-50%, -50%);
    width: 90%;
    max-width: 800px;
    max-height: 80vh;
    background: #faf9f6;
    border: 2px solid #1a1a1a;
    border-radius: 4px;
    box-shadow: 4px 4px 0 rgba(26,26,26,0.12);
    z-index: 2000;
    display: none;
    flex-direction: column;
    overflow: hidden;
}

.gs-diff-popup.show { display: flex; }

.gs-diff-header {
    padding: 10px 14px;
    background: #1a1a1a;
    color: #faf9f6;
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-shrink: 0;
}

.gs-diff-header h4 {
    margin: 0;
    font-size: 0.88rem;
    font-family: 'Courier New', monospace;
}

.gs-diff-body {
    overflow: auto;
    flex: 1;
    padding: 0;
}

.gs-diff-body pre {
    margin: 0;
    padding: 12px;
    font-size: 0.78rem;
    line-height: 1.5;
    font-family: 'Courier New', monospace;
    white-space: pre-wrap;
    word-break: break-all;
}

.gs-diff-body .diff-add { background: #dcfce7; color: #166534; }
.gs-diff-body .diff-del { background: #fee2e2; color: #991b1b; }
.gs-diff-body .diff-hdr { background: #ede9fe; color: #5b21b6; font-weight: 700; }

/* ---- Build Section ---- */
.gs-build-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
    gap: 8px;
}

.gs-build-card {
    padding: 12px;
    border: 1.5px solid #e0ddd8;
    border-radius: 3px;
    text-align: center;
    cursor: pointer;
    transition: all 0.15s;
}

.gs-build-card:hover {
    border-color: #1a1a1a;
    box-shadow: 2px 2px 0 rgba(26,26,26,0.08);
}

.gs-build-card i {
    font-size: 1.6rem;
    display: block;
    margin-bottom: 6px;
}

.gs-build-card .gs-build-name {
    font-weight: 700;
    font-size: 0.82rem;
}

.gs-build-card .gs-build-desc {
    font-size: 0.72rem;
    color: #888;
    margin-top: 2px;
}

/* ---- Release Build ---- */
.gs-release-row {
    display: flex;
    gap: 8px;
    align-items: center;
    flex-wrap: wrap;
    margin-bottom: 10px;
}

.gs-release-row input[type="text"] {
    flex: 1;
    min-width: 120px;
    padding: 7px 10px;
    border: 1.5px solid #1a1a1a;
    border-radius: 3px;
    font-family: 'Comic Neue', cursive;
    font-size: 0.85rem;
    background: #faf9f6;
}

.gs-release-row input:focus {
    outline: none;
    box-shadow: 2px 2px 0 rgba(26,26,26,0.1);
}

.gs-tag-list {
    max-height: 140px;
    overflow-y: auto;
    font-size: 0.8rem;
    margin-top: 8px;
}

.gs-tag-item {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 5px 8px;
    border-bottom: 1px solid #eee;
}

.gs-tag-item:last-child { border-bottom: none; }

.gs-tag-item code {
    background: rgba(26,26,26,0.06);
    padding: 1px 6px;
    border-radius: 2px;
    font-weight: 700;
}

.gs-tag-item .gs-tag-date {
    color: #888;
    font-size: 0.75rem;
}

.gs-workflow-status {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    padding: 3px 8px;
    border-radius: 3px;
    font-size: 0.75rem;
    font-weight: 700;
}

.gs-workflow-status.queued { background: #fef3c7; color: #92400e; }
.gs-workflow-status.in_progress { background: #dbeafe; color: #1e40af; }
.gs-workflow-status.completed { background: #d1fae5; color: #065f46; }
.gs-workflow-status.failure { background: #fee2e2; color: #991b1b; }

/* ---- Sidebar: Git Reference ---- */
.gs-ref-list {
    padding: 10px 14px;
}

.gs-ref-group {
    margin-bottom: 12px;
}

.gs-ref-group h4 {
    margin: 0 0 6px;
    font-size: 0.76rem;
    font-weight: 700;
    text-transform: uppercase;
    color: #888;
    border-bottom: 1px solid #eee;
    padding-bottom: 4px;
}

.gs-ref-item {
    padding: 4px 0;
    font-size: 0.8rem;
    display: flex;
    gap: 6px;
    align-items: baseline;
}

.gs-ref-cmd {
    font-family: 'Courier New', monospace;
    font-weight: 700;
    font-size: 0.76rem;
    color: #1a1a1a;
    white-space: nowrap;
    cursor: pointer;
}

.gs-ref-cmd:hover { color: #2563eb; }

.gs-ref-desc {
    color: #777;
    font-size: 0.74rem;
}

.gs-ref-search {
    padding: 6px 10px;
    border: 1.5px solid #d0cdc8;
    border-radius: 3px;
    font-family: 'Comic Neue', cursive;
    font-size: 0.82rem;
    width: 100%;
    box-sizing: border-box;
    background: #faf9f6;
}

.gs-ref-search:focus {
    outline: none;
    border-color: #1a1a1a;
}

/* ---- Loading ---- */
.gs-loading {
    display: none;
    align-items: center;
    gap: 8px;
    padding: 8px 14px;
    font-size: 0.82rem;
    color: #555;
}

.gs-loading.show { display: flex; }

.gs-spinner-sm {
    width: 16px; height: 16px;
    border: 2px solid #e0ddd8;
    border-top-color: #1a1a1a;
    border-radius: 50%;
    animation: gs-spin 0.6s linear infinite;
}

@keyframes gs-spin { to { transform: rotate(360deg); } }

/* ---- Collapsible ---- */
.gs-collapse-toggle {
    cursor: pointer;
    user-select: none;
}

.gs-collapse-body {
    display: none;
}

.gs-collapse-body.show { display: block; }

.gs-collapse-icon {
    transition: transform 0.2s;
    display: inline-block;
}

.gs-collapse-icon.open { transform: rotate(90deg); }

/* ============================================================
   Responsive
   ============================================================ */
@media (max-width: 900px) {
    .gs-wrap {
        flex-direction: column;
        margin-top: 80px;
    }

    .gs-sidebar {
        max-width: none;
        order: -1;
    }

    .gs-ref-list {
        max-height: 200px;
        overflow-y: auto;
    }
}

@media (max-width: 600px) {
    .gs-wrap { padding: 0 8px; }

    .gs-connect {
        flex-direction: column;
    }

    .gs-connect input[type="text"] {
        min-width: unset;
        width: 100%;
    }

    .gs-actions {
        flex-direction: column;
    }

    .gs-actions .gs-btn {
        width: 100%;
        justify-content: center;
    }

    .gs-branch-bar {
        flex-direction: column;
        align-items: stretch;
    }

    .gs-build-grid {
        grid-template-columns: 1fr 1fr;
    }
}

/* SweetAlert above this page */
.swal2-container { z-index: 2500 !important; }
</style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

<!-- Diff Overlay -->
<div class="gs-diff-overlay" id="gsDiffOverlay" onclick="closeDiff()"></div>
<div class="gs-diff-popup" id="gsDiffPopup">
    <div class="gs-diff-header">
        <h4 id="gsDiffTitle">Diff</h4>
        <button type="button" class="gs-btn gs-btn-sm" style="background:transparent;color:#faf9f6;border-color:rgba(250,249,246,0.4);" onclick="closeDiff()">&times;</button>
    </div>
    <div class="gs-diff-body" id="gsDiffBody">
        <pre></pre>
    </div>
</div>

<div class="gs-wrap">
    <!-- ==================== LEFT PANEL ==================== -->
    <div class="gs-main">

        <!-- Connect -->
        <div class="gs-card">
            <div class="gs-card-header">
                <h3><i class='bx bx-git-repo-forked'></i> Repository</h3>
                <div id="gsRepoActions" style="display:none;gap:6px;">
                    <button type="button" class="gs-btn gs-btn-sm gs-btn-dark" onclick="focusTerminal()" title="Open Terminal"><i class='bx bx-terminal'></i> Terminal</button>
                    <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="showSSHKeyDialog()" title="Configure SSH Key"><i class='bx bx-key'></i> SSH Key</button>
                    <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="disconnectRepo()"><i class='bx bx-x'></i> Disconnect</button>
                </div>
            </div>
            <div class="gs-card-body">
                <div class="gs-connect">
                    <input type="text" id="gsPathInput" placeholder="Enter local path... (e.g. C:\Projects\MyApp)" />
                    <button type="button" class="gs-btn gs-btn-dark" onclick="connectRepo()"><i class='bx bx-plug'></i> Connect</button>
                    <button type="button" class="gs-btn gs-btn-light" onclick="initRepo()" title="Initialize new repo"><i class='bx bx-plus'></i> Init</button>
                    <button type="button" class="gs-btn gs-btn-light" onclick="showCloneDialog()" title="Clone repository"><i class='bx bx-cloud-download'></i> Clone</button>
                </div>
            </div>
            <div class="gs-repo-info" id="gsRepoInfo">
                <div class="gs-repo-name" id="gsRepoName"></div>
                <div class="gs-repo-meta">
                    <span><i class='bx bx-git-branch'></i> <span id="gsCurrentBranch">-</span></span>
                    <span><i class='bx bx-link'></i> <code id="gsRemoteUrl">none</code></span>
                    <span id="gsAheadBehind"></span>
                </div>
            </div>
        </div>

        <!-- Branch Bar -->
        <div class="gs-branch-bar" id="gsBranchBar" style="display:none;">
            <select id="gsBranchSelect" onchange="checkoutBranch()">
                <option value="">Switch branch...</option>
            </select>
            <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="showCreateBranch()"><i class='bx bx-git-branch'></i> New Branch</button>
            <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="gitFetch()"><i class='bx bx-cloud-download'></i> Fetch</button>
            <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="gitStash('list')"><i class='bx bx-box'></i> Stash List</button>
        </div>

        <!-- Status -->
        <div class="gs-card" id="gsStatusCard" style="display:none;">
            <div class="gs-card-header">
                <h3><i class='bx bx-list-check'></i> Changes</h3>
                <div style="display:flex;gap:6px;align-items:center;">
                    <span id="gsStatusCounts" style="font-size:0.75rem;color:#888;"></span>
                    <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="refreshStatus()"><i class='bx bx-refresh'></i></button>
                </div>
            </div>
            <div class="gs-loading" id="gsStatusLoading"><div class="gs-spinner-sm"></div> Loading status...</div>
            <div class="gs-file-list" id="gsFileList"></div>
            <div class="gs-empty" id="gsNoChanges" style="display:none;">
                <i class='bx bx-check-circle' style="font-size:1.5rem;color:#059669;"></i><br>
                Working tree clean — nothing to commit
            </div>
            <div class="gs-actions" id="gsStageActions" style="display:none;">
                <button type="button" class="gs-btn gs-btn-sm gs-btn-dark" onclick="stageSelected()"><i class='bx bx-plus'></i> Stage Selected</button>
                <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="stageAll()"><i class='bx bx-check-double'></i> Stage All</button>
                <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="unstageSelected()"><i class='bx bx-minus'></i> Unstage Selected</button>
            </div>
        </div>

        <!-- Commit -->
        <div class="gs-card" id="gsCommitCard" style="display:none;">
            <div class="gs-card-header">
                <h3><i class='bx bx-git-commit'></i> Commit</h3>
            </div>
            <div class="gs-commit-box">
                <textarea id="gsCommitMsg" placeholder="Commit message..." rows="2"></textarea>
                <div class="gs-commit-actions">
                    <span class="gs-commit-count" id="gsCommitCount">0 files staged</span>
                    <div style="display:flex;gap:6px;">
                        <button type="button" class="gs-btn gs-btn-green" onclick="gitCommit()"><i class='bx bx-check'></i> Commit</button>
                        <button type="button" class="gs-btn gs-btn-blue" onclick="gitPull()"><i class='bx bx-download'></i> Pull</button>
                        <button type="button" class="gs-btn gs-btn-orange" onclick="gitPush()"><i class='bx bx-upload'></i> Push</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Log -->
        <div class="gs-card" id="gsLogCard" style="display:none;">
            <div class="gs-card-header gs-collapse-toggle" onclick="toggleCollapse('gsLogBody', this)">
                <h3><span class="gs-collapse-icon">&#9654;</span> <i class='bx bx-history'></i> Recent Commits</h3>
            </div>
            <div class="gs-collapse-body" id="gsLogBody">
                <div class="gs-loading" id="gsLogLoading"><div class="gs-spinner-sm"></div> Loading log...</div>
                <div class="gs-log-list" id="gsLogList"></div>
            </div>
        </div>

        <!-- Build -->
        <div class="gs-card" id="gsBuildCard" style="display:none;">
            <div class="gs-card-header gs-collapse-toggle" onclick="toggleCollapse('gsBuildBody', this)">
                <h3><span class="gs-collapse-icon">&#9654;</span> <i class='bx bx-wrench'></i> Build &amp; Deploy</h3>
            </div>
            <div class="gs-collapse-body" id="gsBuildBody">
                <div class="gs-card-body">
                    <div class="gs-build-grid">
                        <div class="gs-build-card" onclick="runBuild('npm-install')">
                            <i class='bx bxl-nodejs' style="color:#68a063;"></i>
                            <div class="gs-build-name">npm install</div>
                            <div class="gs-build-desc">Install dependencies</div>
                        </div>
                        <div class="gs-build-card" onclick="runBuild('npm-build')">
                            <i class='bx bxl-nodejs' style="color:#68a063;"></i>
                            <div class="gs-build-name">npm build</div>
                            <div class="gs-build-desc">Production build</div>
                        </div>
                        <div class="gs-build-card" onclick="runBuild('dotnet-build')">
                            <i class='bx bxl-microsoft' style="color:#512bd4;"></i>
                            <div class="gs-build-name">.NET Build</div>
                            <div class="gs-build-desc">dotnet build</div>
                        </div>
                        <div class="gs-build-card" onclick="runBuild('dotnet-publish')">
                            <i class='bx bxl-microsoft' style="color:#512bd4;"></i>
                            <div class="gs-build-name">.NET Publish</div>
                            <div class="gs-build-desc">Release publish</div>
                        </div>
                        <div class="gs-build-card" onclick="runBuild('react-native-android')">
                            <i class='bx bxl-android' style="color:#3ddc84;"></i>
                            <div class="gs-build-name">RN Android</div>
                            <div class="gs-build-desc">React Native run-android</div>
                        </div>
                        <div class="gs-build-card" onclick="runBuild('react-native-ios')">
                            <i class='bx bxl-apple' style="color:#555;"></i>
                            <div class="gs-build-name">RN iOS</div>
                            <div class="gs-build-desc">React Native run-ios</div>
                        </div>
                        <div class="gs-build-card" onclick="runBuild('expo-build-android')">
                            <i class='bx bxl-android' style="color:#3ddc84;"></i>
                            <div class="gs-build-name">Expo Android</div>
                            <div class="gs-build-desc">expo build:android</div>
                        </div>
                        <div class="gs-build-card" onclick="runBuild('expo-build-ios')">
                            <i class='bx bxl-apple' style="color:#555;"></i>
                            <div class="gs-build-name">Expo iOS</div>
                            <div class="gs-build-desc">expo build:ios</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Release Build (CI/CD) -->
        <div class="gs-card" id="gsReleaseCard" style="display:none;">
            <div class="gs-card-header gs-collapse-toggle" onclick="toggleCollapse('gsReleaseBody', this)">
                <h3><span class="gs-collapse-icon">&#9654;</span> <i class='bx bx-rocket'></i> Release Build (CI/CD)</h3>
                <span id="gsLatestTag" style="font-size:0.75rem;color:#666;"></span>
            </div>
            <div class="gs-collapse-body" id="gsReleaseBody">
                <div class="gs-card-body">
                    <!-- Flavor & Build Type -->
                    <div class="gs-release-row">
                        <select id="gsFlavorSelect" style="padding:7px 10px;border:1.5px solid #1a1a1a;border-radius:3px;font-family:'Comic Neue',cursive;font-size:0.85rem;background:#faf9f6;min-width:120px;">
                            <option value="">Flavor...</option>
                        </select>
                        <select id="gsBuildTypeSelect" style="padding:7px 10px;border:1.5px solid #1a1a1a;border-radius:3px;font-family:'Comic Neue',cursive;font-size:0.85rem;background:#faf9f6;min-width:100px;">
                            <option value="release">release</option>
                            <option value="debug">debug</option>
                        </select>
                        <select id="gsOutputFormat" style="padding:7px 10px;border:1.5px solid #1a1a1a;border-radius:3px;font-family:'Comic Neue',cursive;font-size:0.85rem;background:#faf9f6;min-width:90px;">
                            <option value="apk">APK</option>
                            <option value="bundle">AAB (Bundle)</option>
                            <option value="both">Both</option>
                        </select>
                        <input type="text" id="gsReleaseVersion" placeholder="Version (e.g. 1.2.3)" style="max-width:140px;" />
                        <button type="button" class="gs-btn gs-btn-green" onclick="triggerReleaseBuild()"><i class='bx bx-rocket'></i> Release</button>
                    </div>
                    <div style="display:flex;align-items:center;gap:8px;margin-bottom:10px;">
                        <p style="font-size:0.75rem;color:#888;margin:0;">Creates tag <code>v{version}</code> and pushes to trigger GitHub Actions workflow.</p>
                        <button type="button" class="gs-btn gs-btn-sm gs-btn-blue" onclick="setupWorkflow()" id="gsSetupWorkflowBtn"><i class='bx bx-cog'></i> Setup Workflow</button>
                    </div>

                    <!-- Workflow Runs -->
                    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">
                        <strong style="font-size:0.8rem;">Workflow Runs</strong>
                        <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="loadWorkflowStatus()" title="Refresh"><i class='bx bx-refresh'></i> Check Status</button>
                    </div>
                    <div id="gsWorkflowRuns" style="font-size:0.8rem;color:#666;margin-bottom:10px;">Click "Check Status" to load...</div>

                    <!-- Tags -->
                    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:4px;">
                        <strong style="font-size:0.8rem;">Recent Tags</strong>
                        <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="loadTags()"><i class='bx bx-refresh'></i></button>
                    </div>
                    <div id="gsTagList" class="gs-tag-list"></div>
                </div>
            </div>
        </div>

        <!-- Console -->
        <div class="gs-card" id="gsConsoleCard" style="display:none;">
            <div class="gs-card-header">
                <h3><i class='bx bx-terminal'></i> Output</h3>
                <button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="clearConsole()"><i class='bx bx-trash'></i> Clear</button>
            </div>
            <div class="gs-console" id="gsConsole"></div>
            <div class="gs-terminal-input">
                <span class="gs-prompt" id="gsTermPrompt">$</span>
                <input type="text" id="gsTermInput" placeholder="Type a command... (git, npm, node, dotnet)" onkeydown="if(event.key==='Enter')runTermCmd()" autocomplete="off" spellcheck="false" />
            </div>
        </div>

    </div>

    <!-- ==================== RIGHT PANEL ==================== -->
    <div class="gs-sidebar">
        <div class="gs-card" style="position:sticky;top:90px;">
            <div class="gs-card-header">
                <h3><i class='bx bx-book-open'></i> Git Reference</h3>
            </div>
            <div class="gs-card-body" style="padding:8px 14px;">
                <input type="text" class="gs-ref-search" id="gsRefSearch" placeholder="Search commands..." oninput="filterRef()" />
            </div>
            <div class="gs-ref-list" id="gsRefList" style="max-height:calc(100vh - 230px);overflow-y:auto;">

                <div class="gs-ref-group" data-group="setup">
                    <h4>Setup & Init</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git init</span><span class="gs-ref-desc">Create empty repo</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git clone &lt;url&gt;</span><span class="gs-ref-desc">Clone a repository</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git remote add origin &lt;url&gt;</span><span class="gs-ref-desc">Add remote</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git remote -v</span><span class="gs-ref-desc">List remotes</span></div>
                </div>

                <div class="gs-ref-group" data-group="basics">
                    <h4>Basic Workflow</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git status</span><span class="gs-ref-desc">Show working tree status</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git add &lt;file&gt;</span><span class="gs-ref-desc">Stage file for commit</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git add .</span><span class="gs-ref-desc">Stage all changes</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git commit -m "msg"</span><span class="gs-ref-desc">Commit staged changes</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git push</span><span class="gs-ref-desc">Push to remote</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git pull</span><span class="gs-ref-desc">Fetch and merge remote</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git fetch</span><span class="gs-ref-desc">Download remote objects</span></div>
                </div>

                <div class="gs-ref-group" data-group="branching">
                    <h4>Branching</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git branch</span><span class="gs-ref-desc">List branches</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git branch &lt;name&gt;</span><span class="gs-ref-desc">Create new branch</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git checkout &lt;branch&gt;</span><span class="gs-ref-desc">Switch to branch</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git checkout -b &lt;name&gt;</span><span class="gs-ref-desc">Create & switch branch</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git merge &lt;branch&gt;</span><span class="gs-ref-desc">Merge branch into current</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git branch -d &lt;name&gt;</span><span class="gs-ref-desc">Delete branch</span></div>
                </div>

                <div class="gs-ref-group" data-group="inspect">
                    <h4>Inspect & Compare</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git log</span><span class="gs-ref-desc">Show commit history</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git log --oneline</span><span class="gs-ref-desc">Compact commit history</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git diff</span><span class="gs-ref-desc">Show unstaged changes</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git diff --cached</span><span class="gs-ref-desc">Show staged changes</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git show &lt;hash&gt;</span><span class="gs-ref-desc">Show commit details</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git blame &lt;file&gt;</span><span class="gs-ref-desc">Who changed each line</span></div>
                </div>

                <div class="gs-ref-group" data-group="undo">
                    <h4>Undo & Reset</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git reset HEAD &lt;file&gt;</span><span class="gs-ref-desc">Unstage a file</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git checkout -- &lt;file&gt;</span><span class="gs-ref-desc">Discard file changes</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git revert &lt;hash&gt;</span><span class="gs-ref-desc">Undo commit (new commit)</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git reset --soft HEAD~1</span><span class="gs-ref-desc">Undo last commit, keep staged</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git reset --hard HEAD~1</span><span class="gs-ref-desc">Undo last commit, discard</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git clean -fd</span><span class="gs-ref-desc">Remove untracked files</span></div>
                </div>

                <div class="gs-ref-group" data-group="stash">
                    <h4>Stash</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git stash</span><span class="gs-ref-desc">Stash working changes</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git stash pop</span><span class="gs-ref-desc">Apply and remove stash</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git stash list</span><span class="gs-ref-desc">List stashed changes</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git stash drop</span><span class="gs-ref-desc">Delete latest stash</span></div>
                </div>

                <div class="gs-ref-group" data-group="tags">
                    <h4>Tags</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git tag</span><span class="gs-ref-desc">List tags</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git tag &lt;name&gt;</span><span class="gs-ref-desc">Create lightweight tag</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git tag -a v1.0 -m "msg"</span><span class="gs-ref-desc">Create annotated tag</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git push --tags</span><span class="gs-ref-desc">Push tags to remote</span></div>
                </div>

                <div class="gs-ref-group" data-group="config">
                    <h4>Config</h4>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git config --list</span><span class="gs-ref-desc">Show all config</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git config user.name "Name"</span><span class="gs-ref-desc">Set your name</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git config user.email "e@x"</span><span class="gs-ref-desc">Set your email</span></div>
                    <div class="gs-ref-item"><span class="gs-ref-cmd">git config --global core.editor "code"</span><span class="gs-ref-desc">Set default editor</span></div>
                </div>

            </div>
        </div>
    </div>
</div>

<script>
// ============================================================
// Git Services — Client-Side Logic
// ============================================================
var gsPageUrl = '<%= ResolveUrl("~/Pages/GitServices.aspx") %>';
var gsCurrentPath = '';
var gsIsConnected = false;

// ---- AJAX helper ----
function gsAjax(method, data, callback, opts) {
    opts = opts || {};
    var loadingEl = opts.loading ? document.getElementById(opts.loading) : null;
    if (loadingEl) loadingEl.classList.add('show');

    $.ajax({
        type: "POST",
        url: gsPageUrl + "/" + method,
        data: JSON.stringify(data),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        timeout: opts.timeout || 120000,
        success: function(response) {
            if (loadingEl) loadingEl.classList.remove('show');
            var d = response.d || response;
            callback(d);
        },
        error: function(xhr, status, error) {
            if (loadingEl) loadingEl.classList.remove('show');
            logConsole('AJAX error: ' + error, 'err');
            if (opts.onError) opts.onError(error);
        }
    });
}

// ---- Connect / Disconnect ----
function connectRepo() {
    var path = document.getElementById('gsPathInput').value.trim();
    if (!path) { toast('Enter a path first', 'warning'); return; }

    gsAjax('ConnectRepository', { path: path }, function(d) {
        if (!d.success) { toast(d.error, 'error'); return; }

        gsCurrentPath = d.path;
        document.getElementById('gsPathInput').value = d.path;

        var info = document.getElementById('gsRepoInfo');
        if (d.isRepo) {
            gsIsConnected = true;
            document.getElementById('gsRepoName').textContent = d.repoName;
            document.getElementById('gsCurrentBranch').textContent = d.currentBranch || '-';
            var remoteDisplay = d.remoteUrl || 'no remote';
            if (d.remoteName && d.remoteName !== 'origin' && d.remoteUrl) {
                remoteDisplay = '[' + d.remoteName + '] ' + d.remoteUrl;
            }
            document.getElementById('gsRemoteUrl').textContent = remoteDisplay;
            info.className = 'gs-repo-info';
            info.style.display = 'block';
            document.getElementById('gsRepoActions').style.display = 'flex';

            showConnectedUI();
            refreshStatus();
            loadBranches();
            loadLog();
            loadBuildFlavors();
            loadTags();
            checkWorkflowExists();
            logConsole('Connected to ' + d.path, 'ok');
            updateTermPrompt();
            toast('Connected to ' + d.repoName, 'success');

            // Save to localStorage
            localStorage.setItem('gs_last_path', d.path);
        } else {
            info.className = 'gs-repo-info error';
            info.innerHTML = '<div class="gs-repo-name">' + escapeH(d.repoName) + '</div>' +
                '<div class="gs-repo-meta">Not a git repository. Use <strong>Init</strong> to create one, or <strong>Clone</strong> to clone from remote.</div>';
            info.style.display = 'block';
            gsIsConnected = false;
            hideConnectedUI();
        }
    });
}

// ---- Terminal Input ----
var gsCmdHistory = [];
var gsCmdHistoryIdx = -1;

function runTermCmd() {
    var input = document.getElementById('gsTermInput');
    var cmd = input.value.trim();
    if (!cmd) return;
    if (!gsCurrentPath) { toast('Connect a repo first', 'warning'); return; }

    // Add to history
    gsCmdHistory.unshift(cmd);
    if (gsCmdHistory.length > 50) gsCmdHistory.pop();
    gsCmdHistoryIdx = -1;
    input.value = '';

    logConsole('$ ' + cmd, 'cmd');

    gsAjax('RunShellCommand', { path: gsCurrentPath, command: cmd }, function(d) {
        if (d.output) logConsole(d.output, 'ok');
        if (d.error) logConsole(d.error, 'err');
        if (!d.output && !d.error && d.success) logConsole('(no output)', 'info');
        // Refresh status after git commands
        if (cmd.match(/^git\s+(add|commit|checkout|pull|push|fetch|merge|reset|stash|rebase|rm|mv)/i)) {
            refreshStatus();
            loadBranches();
        }
    }, { timeout: 120000 });
}

// Arrow key history navigation
document.addEventListener('DOMContentLoaded', function() {
    var input = document.getElementById('gsTermInput');
    if (input) {
        input.addEventListener('keydown', function(e) {
            if (e.key === 'ArrowUp') {
                e.preventDefault();
                if (gsCmdHistoryIdx < gsCmdHistory.length - 1) {
                    gsCmdHistoryIdx++;
                    input.value = gsCmdHistory[gsCmdHistoryIdx];
                }
            } else if (e.key === 'ArrowDown') {
                e.preventDefault();
                if (gsCmdHistoryIdx > 0) {
                    gsCmdHistoryIdx--;
                    input.value = gsCmdHistory[gsCmdHistoryIdx];
                } else {
                    gsCmdHistoryIdx = -1;
                    input.value = '';
                }
            }
        });
    }
});

function disconnectRepo() {
    gsCurrentPath = '';
    gsIsConnected = false;
    document.getElementById('gsPathInput').value = '';
    document.getElementById('gsRepoInfo').style.display = 'none';
    document.getElementById('gsRepoActions').style.display = 'none';
    hideConnectedUI();
    clearConsole();
    updateTermPrompt();
    localStorage.removeItem('gs_last_path');
}

function showConnectedUI() {
    ['gsBranchBar', 'gsStatusCard', 'gsCommitCard', 'gsLogCard', 'gsBuildCard', 'gsReleaseCard', 'gsConsoleCard'].forEach(function(id) {
        document.getElementById(id).style.display = '';
    });
}

function hideConnectedUI() {
    ['gsBranchBar', 'gsStatusCard', 'gsCommitCard', 'gsLogCard', 'gsBuildCard', 'gsReleaseCard', 'gsConsoleCard'].forEach(function(id) {
        document.getElementById(id).style.display = 'none';
    });
}

function initRepo() {
    var path = document.getElementById('gsPathInput').value.trim();
    if (!path) { toast('Enter a path first', 'warning'); return; }

    Swal.fire({
        title: 'Initialize Repository?',
        text: 'This will run git init in: ' + path,
        icon: 'question',
        showCancelButton: true,
        confirmButtonText: 'Initialize'
    }).then(function(r) {
        if (!r.isConfirmed) return;
        gsAjax('GitInit', { path: path }, function(d) {
            if (d.success) {
                logConsole(d.output, 'ok');
                toast('Repository initialized!', 'success');
                connectRepo();
            } else {
                logConsole(d.error, 'err');
                toast(d.error, 'error');
            }
        });
    });
}

function showCloneDialog() {
    Swal.fire({
        title: 'Clone Repository',
        html: '<input id="swalCloneUrl" class="swal2-input" placeholder="Repository URL" style="font-size:0.88rem;">' +
              '<input id="swalClonePath" class="swal2-input" placeholder="Parent directory path" value="' +
              escapeH(document.getElementById('gsPathInput').value) + '" style="font-size:0.88rem;">',
        showCancelButton: true,
        confirmButtonText: 'Clone',
        preConfirm: function() {
            return {
                url: document.getElementById('swalCloneUrl').value,
                path: document.getElementById('swalClonePath').value
            };
        }
    }).then(function(r) {
        if (!r.isConfirmed) return;
        var v = r.value;
        if (!v.url || !v.path) { toast('URL and path required', 'warning'); return; }

        logConsole('$ git clone ' + v.url, 'cmd');
        toast('Cloning... this may take a moment', 'info');

        gsAjax('GitClone', { parentPath: v.path, url: v.url }, function(d) {
            logConsole(d.output || d.error, d.success ? 'ok' : 'err');
            toast(d.success ? 'Cloned successfully!' : d.error, d.success ? 'success' : 'error');
        }, { timeout: 300000 });
    });
}

// ---- Status ----
function refreshStatus() {
    if (!gsIsConnected) return;

    gsAjax('GetGitStatus', { path: gsCurrentPath }, function(d) {
        if (!d.success) { logConsole(d.error, 'err'); return; }

        document.getElementById('gsCurrentBranch').textContent = d.branch;
        var ab = document.getElementById('gsAheadBehind');
        var abParts = [];
        if (d.ahead > 0) abParts.push('<span style="color:#059669;">' + d.ahead + ' ahead</span>');
        if (d.behind > 0) abParts.push('<span style="color:#dc2626;">' + d.behind + ' behind</span>');
        ab.innerHTML = abParts.length ? abParts.join(' / ') : '';

        var countEl = document.getElementById('gsStatusCounts');
        countEl.textContent = d.staged + ' staged, ' + d.modified + ' modified, ' + d.untracked + ' untracked';

        var list = document.getElementById('gsFileList');
        var noChanges = document.getElementById('gsNoChanges');
        var stageActions = document.getElementById('gsStageActions');
        var commitCount = document.getElementById('gsCommitCount');

        commitCount.textContent = d.staged + ' file(s) staged';

        if (!d.files || d.files.length === 0) {
            list.innerHTML = '';
            noChanges.style.display = 'block';
            stageActions.style.display = 'none';
            return;
        }

        noChanges.style.display = 'none';
        stageActions.style.display = 'flex';

        // Sort: staged first, then modified, then untracked
        var order = { staged: 0, modified: 1, untracked: 2 };
        d.files.sort(function(a, b) { return (order[a.category] || 9) - (order[b.category] || 9); });

        var html = '';
        d.files.forEach(function(f) {
            var statusClass = f.category;
            if (f.statusText.toLowerCase().indexOf('deleted') >= 0) statusClass = 'deleted';

            html += '<div class="gs-file-row">' +
                '<input type="checkbox" data-file="' + escapeH(f.file) + '" data-cat="' + f.category + '" ' +
                    (f.category === 'staged' ? 'checked' : '') + ' />' +
                '<span class="gs-file-status ' + statusClass + '">' + escapeH(f.statusText) + '</span>' +
                '<span class="gs-file-name">' + escapeH(f.file) + '</span>' +
                '<div class="gs-file-actions">' +
                    '<button type="button" class="gs-file-btn" onclick="viewDiff(\'' + escapeJ(f.file) + '\', ' + (f.category === 'staged') + ')" title="View diff">diff</button>' +
                    (f.category !== 'untracked' && f.category !== 'staged' ?
                        '<button type="button" class="gs-file-btn danger" onclick="discardFile(\'' + escapeJ(f.file) + '\')" title="Discard changes">&times;</button>' : '') +
                '</div></div>';
        });

        list.innerHTML = html;
    }, { loading: 'gsStatusLoading' });
}

// ---- Stage / Unstage ----
function getSelectedFiles(category) {
    var files = [];
    document.querySelectorAll('#gsFileList input[type="checkbox"]:checked').forEach(function(cb) {
        if (!category || cb.dataset.cat === category || (category === 'not-staged' && cb.dataset.cat !== 'staged'))
            files.push(cb.dataset.file);
    });
    return files;
}

function stageSelected() {
    var files = [];
    document.querySelectorAll('#gsFileList input[type="checkbox"]:checked').forEach(function(cb) {
        if (cb.dataset.cat !== 'staged') files.push(cb.dataset.file);
    });
    if (files.length === 0) { toast('Select files to stage', 'warning'); return; }

    logConsole('$ git add ' + files.join(' '), 'cmd');
    gsAjax('GitStage', { path: gsCurrentPath, files: files }, function(d) {
        logConsole(d.output || d.error, d.success ? 'ok' : 'err');
        refreshStatus();
    });
}

function stageAll() {
    logConsole('$ git add -A', 'cmd');
    gsAjax('GitStageAll', { path: gsCurrentPath }, function(d) {
        logConsole(d.output, d.success ? 'ok' : 'err');
        refreshStatus();
    });
}

function unstageSelected() {
    var files = [];
    document.querySelectorAll('#gsFileList input[type="checkbox"]:checked').forEach(function(cb) {
        if (cb.dataset.cat === 'staged') files.push(cb.dataset.file);
    });
    if (files.length === 0) { toast('Select staged files to unstage', 'warning'); return; }

    logConsole('$ git reset HEAD ' + files.join(' '), 'cmd');
    gsAjax('GitUnstage', { path: gsCurrentPath, files: files }, function(d) {
        logConsole(d.output, 'ok');
        refreshStatus();
    });
}

// ---- Commit / Pull / Push ----
function gitCommit() {
    var msg = document.getElementById('gsCommitMsg').value.trim();
    if (!msg) { toast('Enter a commit message', 'warning'); return; }

    logConsole('$ git commit -m "' + msg + '"', 'cmd');
    gsAjax('GitCommit', { path: gsCurrentPath, message: msg }, function(d) {
        logConsole(d.output || d.error, d.success ? 'ok' : 'err');
        if (d.success) {
            document.getElementById('gsCommitMsg').value = '';
            toast('Committed!', 'success');
            refreshStatus();
            loadLog();
        } else {
            toast(d.output || d.error, 'error');
        }
    });
}

function gitPull() {
    logConsole('$ git pull', 'cmd');
    toast('Pulling...', 'info');
    gsAjax('GitPull', { path: gsCurrentPath }, function(d) {
        logConsole(d.output || d.error, d.success ? 'ok' : 'err');
        toast(d.success ? 'Pull complete!' : 'Pull failed', d.success ? 'success' : 'error');
        if (d.success) { refreshStatus(); loadLog(); }
    }, { timeout: 120000 });
}

function gitPush() {
    Swal.fire({
        title: 'Push to Remote?',
        text: 'This will push your commits to the remote repository.',
        icon: 'question',
        showCancelButton: true,
        confirmButtonText: 'Push'
    }).then(function(r) {
        if (!r.isConfirmed) return;
        logConsole('$ git push', 'cmd');
        toast('Pushing...', 'info');
        gsAjax('GitPush', { path: gsCurrentPath }, function(d) {
            logConsole(d.output || d.error, d.success ? 'ok' : 'err');
            toast(d.success ? 'Pushed!' : 'Push failed', d.success ? 'success' : 'error');
            if (d.success) refreshStatus();
        }, { timeout: 120000 });
    });
}

function gitFetch() {
    logConsole('$ git fetch --all', 'cmd');
    gsAjax('GitFetch', { path: gsCurrentPath }, function(d) {
        logConsole(d.output, d.success ? 'ok' : 'err');
        toast(d.success ? 'Fetch complete!' : d.error, d.success ? 'success' : 'error');
        if (d.success) { loadBranches(); refreshStatus(); }
    });
}

// ---- Branches ----
function loadBranches() {
    gsAjax('GetBranches', { path: gsCurrentPath }, function(d) {
        if (!d.success) return;

        var sel = document.getElementById('gsBranchSelect');
        sel.innerHTML = '<option value="">Switch branch...</option>';

        // Local branches
        if (d.local && d.local.length) {
            var grp = document.createElement('optgroup');
            grp.label = 'Local';
            d.local.forEach(function(b) {
                var opt = document.createElement('option');
                opt.value = b;
                opt.textContent = b + (b === d.current ? ' (current)' : '');
                if (b === d.current) opt.disabled = true;
                grp.appendChild(opt);
            });
            sel.appendChild(grp);
        }

        // Remote branches
        if (d.remote && d.remote.length) {
            var grp2 = document.createElement('optgroup');
            grp2.label = 'Remote';
            d.remote.forEach(function(b) {
                var opt = document.createElement('option');
                opt.value = b;
                opt.textContent = b;
                grp2.appendChild(opt);
            });
            sel.appendChild(grp2);
        }
    });
}

function checkoutBranch() {
    var branch = document.getElementById('gsBranchSelect').value;
    if (!branch) return;

    // For remote branches, strip origin/ prefix
    var localName = branch.replace(/^origin\//, '');

    logConsole('$ git checkout ' + localName, 'cmd');
    gsAjax('GitCheckout', { path: gsCurrentPath, branch: localName }, function(d) {
        logConsole(d.output || d.error, d.success ? 'ok' : 'err');
        toast(d.success ? d.output : d.error, d.success ? 'success' : 'error');
        if (d.success) { refreshStatus(); loadBranches(); loadLog(); }
        document.getElementById('gsBranchSelect').value = '';
    });
}

function showCreateBranch() {
    Swal.fire({
        title: 'Create New Branch',
        input: 'text',
        inputPlaceholder: 'Branch name (e.g. feature/my-feature)',
        showCancelButton: true,
        confirmButtonText: 'Create & Switch'
    }).then(function(r) {
        if (!r.isConfirmed || !r.value) return;
        logConsole('$ git checkout -b ' + r.value, 'cmd');
        gsAjax('GitCreateBranch', { path: gsCurrentPath, branchName: r.value }, function(d) {
            logConsole(d.output || d.error, d.success ? 'ok' : 'err');
            toast(d.success ? d.output : d.error, d.success ? 'success' : 'error');
            if (d.success) { refreshStatus(); loadBranches(); }
        });
    });
}

// ---- Stash ----
function gitStash(action) {
    logConsole('$ git stash ' + action, 'cmd');
    gsAjax('GitStash', { path: gsCurrentPath, action: action }, function(d) {
        logConsole(d.output || d.error, d.success ? 'ok' : 'err');
        toast(d.success ? (d.output || 'Done') : d.error, d.success ? 'success' : 'error');
        if (d.success && action !== 'list') refreshStatus();
    });
}

// ---- Log ----
function loadLog() {
    gsAjax('GetGitLog', { path: gsCurrentPath, count: 25 }, function(d) {
        var list = document.getElementById('gsLogList');
        if (!d.success || !d.commits || d.commits.length === 0) {
            list.innerHTML = '<div class="gs-empty">No commits yet</div>';
            return;
        }

        var html = '';
        d.commits.forEach(function(c) {
            html += '<div class="gs-log-item">' +
                '<span class="gs-log-hash" title="' + escapeH(c.hash) + '" onclick="copyText(\'' + c.hash + '\')">' + escapeH(c.shortHash) + '</span>' +
                '<div class="gs-log-msg">' + escapeH(c.message) + '</div>' +
                '<div class="gs-log-meta">' + escapeH(c.author) + ' &middot; ' + escapeH(c.relativeDate) + '</div>' +
                '</div>';
        });
        list.innerHTML = html;
    }, { loading: 'gsLogLoading' });
}

// ---- Diff ----
function viewDiff(file, staged) {
    gsAjax('GetGitDiff', { path: gsCurrentPath, file: file, staged: staged }, function(d) {
        if (!d.success) { toast(d.error, 'error'); return; }

        document.getElementById('gsDiffTitle').textContent = (staged ? '[staged] ' : '') + file;
        var body = document.getElementById('gsDiffBody').querySelector('pre');

        if (!d.diff || !d.diff.trim()) {
            body.innerHTML = '<span style="color:#888;">No diff available (new or binary file)</span>';
        } else {
            // Colorize diff
            var lines = d.diff.split('\n');
            var html = '';
            lines.forEach(function(line) {
                var cls = '';
                if (line.startsWith('+++') || line.startsWith('---') || line.startsWith('diff ')) cls = 'diff-hdr';
                else if (line.startsWith('+')) cls = 'diff-add';
                else if (line.startsWith('-')) cls = 'diff-del';
                else if (line.startsWith('@@')) cls = 'diff-hdr';
                html += cls ? '<span class="' + cls + '">' + escapeH(line) + '</span>\n' : escapeH(line) + '\n';
            });
            body.innerHTML = html;
        }

        document.getElementById('gsDiffOverlay').style.display = 'block';
        document.getElementById('gsDiffPopup').classList.add('show');
    });
}

function closeDiff() {
    document.getElementById('gsDiffOverlay').style.display = 'none';
    document.getElementById('gsDiffPopup').classList.remove('show');
}

function discardFile(file) {
    Swal.fire({
        title: 'Discard Changes?',
        text: 'This will permanently discard changes in: ' + file,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Discard',
        confirmButtonColor: '#dc2626'
    }).then(function(r) {
        if (!r.isConfirmed) return;
        logConsole('$ git checkout -- ' + file, 'cmd');
        gsAjax('GitDiscardFile', { path: gsCurrentPath, file: file }, function(d) {
            logConsole(d.output || d.error, d.success ? 'ok' : 'err');
            toast(d.success ? 'Changes discarded' : d.error, d.success ? 'success' : 'error');
            if (d.success) refreshStatus();
        });
    });
}

// ---- Build ----
function runBuild(buildType) {
    if (!gsIsConnected) { toast('Connect a repo first', 'warning'); return; }

    Swal.fire({
        title: 'Run Build?',
        text: 'Build type: ' + buildType + '\nPath: ' + gsCurrentPath,
        icon: 'question',
        showCancelButton: true,
        confirmButtonText: 'Run'
    }).then(function(r) {
        if (!r.isConfirmed) return;

        logConsole('$ ' + buildType + ' (running...)', 'cmd');
        toast('Build started... this may take several minutes', 'info');

        // Show console
        document.getElementById('gsConsoleCard').style.display = '';

        gsAjax('RunBuild', { path: gsCurrentPath, buildType: buildType }, function(d) {
            logConsole(d.output || '', d.success ? 'ok' : 'info');
            if (d.error) logConsole(d.error, 'err');
            toast(d.success ? 'Build completed!' : 'Build failed', d.success ? 'success' : 'error');
        }, { timeout: 300000 });
    });
}

// ---- Release Build (CI/CD) ----
function loadBuildFlavors() {
    gsAjax('GetBuildFlavors', { path: gsCurrentPath }, function(d) {
        if (!d.success) return;
        var sel = document.getElementById('gsFlavorSelect');
        sel.innerHTML = '<option value="">All (no flavor)</option>';
        if (d.flavors && d.flavors.length > 0) {
            for (var i = 0; i < d.flavors.length; i++) {
                var f = d.flavors[i];
                sel.innerHTML += '<option value="' + escapeH(f.name) + '">' + escapeH(f.name) + (f.appId ? ' (' + escapeH(f.appId) + ')' : '') + '</option>';
            }
        }
        if (d.buildTypes && d.buildTypes.length > 0) {
            var btSel = document.getElementById('gsBuildTypeSelect');
            btSel.innerHTML = '';
            for (var j = 0; j < d.buildTypes.length; j++) {
                btSel.innerHTML += '<option value="' + escapeH(d.buildTypes[j]) + '"' + (d.buildTypes[j] === 'release' ? ' selected' : '') + '>' + escapeH(d.buildTypes[j]) + '</option>';
            }
        }
    });
}

function loadTags() {
    gsAjax('GetTags', { path: gsCurrentPath }, function(d) {
        if (!d.success) { toast(d.error, 'error'); return; }
        var el = document.getElementById('gsTagList');
        if (!d.tags || d.tags.length === 0) {
            el.innerHTML = '<div style="padding:6px;color:#999;">No tags found</div>';
            document.getElementById('gsLatestTag').textContent = '';
            return;
        }
        var html = '';
        for (var i = 0; i < d.tags.length; i++) {
            var t = d.tags[i];
            html += '<div class="gs-tag-item"><code>' + escapeH(t.name) + '</code><span class="gs-tag-date">' + escapeH(t.date) + '</span></div>';
        }
        el.innerHTML = html;
        document.getElementById('gsLatestTag').textContent = 'Latest: ' + d.tags[0].name;
    });
}

function triggerReleaseBuild() {
    if (!gsIsConnected) { toast('Connect a repo first', 'warning'); return; }
    var version = document.getElementById('gsReleaseVersion').value.trim();
    if (!version) { toast('Enter a version number', 'warning'); document.getElementById('gsReleaseVersion').focus(); return; }
    var flavor = document.getElementById('gsFlavorSelect').value;
    var buildType = document.getElementById('gsBuildTypeSelect').value;

    var tagName = 'v' + version;
    var desc = 'Tag: ' + tagName;
    if (flavor) desc += ' | Flavor: ' + flavor + '/' + buildType;

    Swal.fire({
        title: 'Trigger Release Build?',
        html: '<div style="text-align:left;font-size:0.88rem;">' +
            '<p><strong>Tag:</strong> <code>' + escapeH(tagName) + '</code></p>' +
            (flavor ? '<p><strong>Flavor:</strong> ' + escapeH(flavor) + ' / ' + escapeH(buildType) + '</p>' : '') +
            '<p style="color:#888;margin-top:8px;">This will create and push a git tag, triggering the GitHub Actions workflow.</p>' +
            '</div>',
        icon: 'question',
        showCancelButton: true,
        confirmButtonText: 'Trigger Build'
    }).then(function(r) {
        if (!r.isConfirmed) return;

        logConsole('Creating tag ' + tagName + '...', 'cmd');
        toast('Creating release tag...', 'info');

        gsAjax('TriggerReleaseBuild', {
            path: gsCurrentPath,
            version: version,
            flavor: flavor,
            buildType: buildType
        }, function(d) {
            if (d.success) {
                logConsole(d.output, 'ok');
                toast('Release triggered!', 'success');
                document.getElementById('gsReleaseVersion').value = '';
                loadTags();
                // Auto-check status after a short delay
                setTimeout(function() { loadWorkflowStatus(); }, 5000);
            } else {
                logConsole(d.error, 'err');
                toast(d.error, 'error');
            }
        }, { timeout: 120000 });
    });
}

var gsWorkflowPollTimer = null;

function checkWorkflowExists() {
    gsAjax('GetWorkflowFile', { path: gsCurrentPath }, function(d) {
        var btn = document.getElementById('gsSetupWorkflowBtn');
        if (d && d.exists) {
            btn.innerHTML = '<i class="bx bx-edit"></i> Edit Workflow';
            btn.classList.remove('gs-btn-blue');
            btn.classList.add('gs-btn-light');
        } else {
            btn.innerHTML = '<i class="bx bx-cog"></i> Setup Workflow';
            btn.classList.remove('gs-btn-light');
            btn.classList.add('gs-btn-blue');
        }
    });
}

function setupWorkflow() {
    if (!gsIsConnected) { toast('Connect a repo first', 'warning'); return; }

    toast('Loading workflow config...', 'info');

    // Load existing file + flavors in parallel
    var workflowData = null, flavorData = null;
    var done = 0;

    function checkReady() {
        done++;
        if (done < 2) return;
        showWorkflowEditor(workflowData, flavorData);
    }

    gsAjax('GetWorkflowFile', { path: gsCurrentPath }, function(d) { workflowData = d; checkReady(); });
    gsAjax('GetBuildFlavors', { path: gsCurrentPath }, function(d) { flavorData = d; checkReady(); });
}

function generateWorkflowYaml(appName, flavors) {
    var flavorOptions = '          - all\n';
    var flavorsCsv = '';
    if (flavors && flavors.length > 0) {
        for (var i = 0; i < flavors.length; i++) {
            flavorOptions += '          - ' + flavors[i].name + '\n';
        }
        flavorsCsv = flavors.map(function(f) { return f.name; }).join(',');
    }

    return '# ' + appName + ' — Release Build\n' +
        '# Calls the shared workflow from KalyansDomain/winitgit-build-workflows\n' +
        '\n' +
        'name: Release Build\n' +
        '\n' +
        'on:\n' +
        '  push:\n' +
        '    tags:\n' +
        '      - \'v*\'\n' +
        '\n' +
        '  workflow_dispatch:\n' +
        '    inputs:\n' +
        '      flavor:\n' +
        '        description: \'Build flavor\'\n' +
        '        type: choice\n' +
        '        options:\n' +
        flavorOptions +
        '        default: \'all\'\n' +
        '      build_type:\n' +
        '        description: \'Build type\'\n' +
        '        type: choice\n' +
        '        options:\n' +
        '          - release\n' +
        '          - debug\n' +
        '        default: \'release\'\n' +
        '      output_format:\n' +
        '        description: \'Output format\'\n' +
        '        type: choice\n' +
        '        options:\n' +
        '          - apk\n' +
        '          - bundle\n' +
        '          - both\n' +
        '        default: \'apk\'\n' +
        '\n' +
        'permissions:\n' +
        '  contents: write\n' +
        '\n' +
        'jobs:\n' +
        '  build:\n' +
        '    uses: KalyansDomain/winitgit-build-workflows/.github/workflows/react-native-build.yml@main\n' +
        '    with:\n' +
        '      app_name: \'' + appName + '\'\n' +
        '      app_dir: \'.\'\n' +
        '      flavor: ${{ inputs.flavor || \'all\' }}\n' +
        '      build_type: ${{ inputs.build_type || \'release\' }}\n' +
        '      output_format: ${{ inputs.output_format || \'apk\' }}\n' +
        (flavorsCsv ? '      flavors_csv: \'' + flavorsCsv + '\'\n' : '');
}

function showWorkflowEditor(wfData, flavorData) {
    var existing = (wfData && wfData.exists) ? wfData.content : '';
    var flavors = (flavorData && flavorData.success) ? (flavorData.flavors || []) : [];
    var repoName = gsCurrentPath.split('\\').pop();

    // Generate default YAML if no existing file
    var yamlContent = existing || generateWorkflowYaml(repoName, flavors);

    var isNew = !existing;
    var instructionsHtml = '<div style="text-align:left;font-size:0.8rem;background:#f8f7f4;border:1.5px solid #e0ddd8;border-radius:4px;padding:10px 12px;margin-bottom:10px;">' +
        '<strong style="font-size:0.82rem;">Instructions</strong>' +
        '<ol style="margin:6px 0 0;padding-left:18px;line-height:1.6;color:#444;">' +
        '<li>Update <code>app_name</code> — your app\'s display name</li>' +
        '<li>Update <code>app_dir</code> — <code>.</code> if android/ is at root, or <code>mobile-app</code> if nested</li>' +
        '<li>Update <code>flavors_csv</code> — comma-separated list matching your <code>productFlavors</code> in build.gradle</li>' +
        '<li>Update flavor <code>options</code> list under <code>workflow_dispatch</code> to match</li>' +
        '<li>Click <strong>Save & Push</strong> — the file will be committed and pushed automatically</li>' +
        '</ol>' +
        '<p style="margin:6px 0 0;color:#888;font-size:0.75rem;">Requires: <code>android/keystore.properties</code> + <code>.keystore</code> file committed in your repo.</p>' +
        '</div>';

    Swal.fire({
        title: isNew ? 'Setup CI/CD Workflow' : 'Edit Workflow',
        html: '<div style="text-align:left;">' +
            instructionsHtml +
            '<textarea id="swalWorkflowEditor" style="width:100%;height:340px;font-family:Courier New,monospace;font-size:0.78rem;' +
                'background:#1a1a1a;color:#4ade80;padding:12px;border:1.5px solid #333;border-radius:4px;' +
                'resize:vertical;line-height:1.5;tab-size:2;" spellcheck="false">' +
                escapeH(yamlContent) +
            '</textarea>' +
            '<div style="display:flex;justify-content:space-between;align-items:center;margin-top:6px;">' +
                (flavors.length > 0
                    ? '<span style="font-size:0.75rem;color:#059669;">Detected flavors: <strong>' + flavors.map(function(f){return f.name;}).join(', ') + '</strong></span>'
                    : '<span style="font-size:0.75rem;color:#d97706;">No build flavors detected in build.gradle</span>') +
                (isNew ? '<span style="font-size:0.75rem;color:#2563eb;">New file — will create .github/workflows/</span>' : '<span style="font-size:0.75rem;color:#666;">Editing existing workflow</span>') +
            '</div>' +
            '<div id="swalWorkflowErrors" style="display:none;color:#dc2626;font-size:0.78rem;margin-top:6px;padding:6px 8px;background:#fef2f2;border-radius:3px;border:1px solid #fca5a5;"></div>' +
            '</div>',
        width: 700,
        showCancelButton: true,
        confirmButtonText: isNew ? 'Create & Push' : 'Save & Push',
        cancelButtonText: 'Cancel',
        didOpen: function() {
            var ta = document.getElementById('swalWorkflowEditor');
            // Tab key support
            ta.addEventListener('keydown', function(e) {
                if (e.key === 'Tab') {
                    e.preventDefault();
                    var start = this.selectionStart;
                    var end = this.selectionEnd;
                    this.value = this.value.substring(0, start) + '  ' + this.value.substring(end);
                    this.selectionStart = this.selectionEnd = start + 2;
                }
            });
        },
        preConfirm: function() {
            var content = document.getElementById('swalWorkflowEditor').value;
            var errDiv = document.getElementById('swalWorkflowErrors');
            var errors = [];

            // Validations
            if (!content.trim()) {
                errors.push('Workflow content cannot be empty');
            }
            if (content.indexOf('workflow_call') === -1 && content.indexOf('uses:') === -1 && content.indexOf('workflow_dispatch') === -1) {
                errors.push('Missing trigger: needs "on:" section with workflow_dispatch or push trigger');
            }
            if (content.indexOf('uses:') !== -1 && content.indexOf('KalyansDomain/winitgit-build-workflows') === -1) {
                errors.push('Warning: "uses:" does not reference KalyansDomain/winitgit-build-workflows — is this intentional?');
            }
            if (content.indexOf('app_name') === -1) {
                errors.push('Missing "app_name" — the shared workflow requires this input');
            }
            // Check YAML basics — no tabs allowed
            if (content.indexOf('\t') !== -1) {
                errors.push('YAML does not allow tabs for indentation — use spaces only');
            }
            // Check for common YAML mistakes
            var lines = content.split('\n');
            for (var i = 0; i < lines.length; i++) {
                var line = lines[i];
                if (line.match(/^\s+\S/) && !line.match(/^\s{2}/) && line.trim().length > 0 && !line.startsWith('#')) {
                    if (line.match(/^\s{1}\S/) || line.match(/^\s{3}\S/) || line.match(/^\s{5}\S/)) {
                        errors.push('Line ' + (i+1) + ': odd indentation — YAML requires consistent 2-space indentation');
                        break;
                    }
                }
            }

            if (errors.length > 0) {
                // Show warnings but allow save for non-critical ones
                var critical = errors.filter(function(e) { return e.indexOf('Warning') === -1; });
                if (critical.length > 0) {
                    errDiv.style.display = 'block';
                    errDiv.innerHTML = critical.map(function(e) { return '• ' + e; }).join('<br>');
                    Swal.showValidationMessage(critical[0]);
                    return false;
                }
            }
            return content;
        }
    }).then(function(r) {
        if (!r.isConfirmed) return;

        toast('Saving workflow...', 'info');
        logConsole('Saving .github/workflows/release-build.yml...', 'cmd');

        gsAjax('SaveWorkflowFile', { path: gsCurrentPath, content: r.value }, function(d) {
            if (d.success) {
                logConsole(d.output, 'ok');
                toast(d.output, 'success');
                // Update button to show "Edit" state
                document.getElementById('gsSetupWorkflowBtn').innerHTML = '<i class="bx bx-edit"></i> Edit Workflow';
            } else {
                logConsole(d.error, 'err');
                toast(d.error, 'error');
            }
        }, { timeout: 120000 });
    });
}

function saveGhToken() {
    var input = document.getElementById('gsGhTokenInput');
    var token = input ? input.value.trim() : '';
    if (!token) { toast('Enter a token', 'warning'); return; }
    if (!token.startsWith('ghp_') && !token.startsWith('gho_') && !token.startsWith('github_pat_')) {
        toast('Invalid token format. Should start with ghp_, gho_, or github_pat_', 'error');
        return;
    }
    gsAjax('SaveGhToken', { token: token }, function(d) {
        if (d.success) {
            toast('Token saved! Checking status...', 'success');
            loadWorkflowStatus();
        } else {
            toast(d.error, 'error');
        }
    });
}

function loadWorkflowStatus() {
    gsAjax('GetWorkflowStatus', { path: gsCurrentPath }, function(d) {
        var el = document.getElementById('gsWorkflowRuns');
        if (!d.success) {
            var isNotInstalled = d.error && (d.error.indexOf('cannot find the file') !== -1 || d.error.indexOf('not found') !== -1);
            var isAuthError = d.error && (d.error.indexOf('auth login') !== -1 || d.error.indexOf('GH_TOKEN') !== -1 || d.error.indexOf('not installed') !== -1);

            if (isNotInstalled) {
                el.innerHTML = '<div style="padding:10px;background:#fef3c7;border:1.5px solid #fbbf24;border-radius:4px;">' +
                    '<strong style="color:#92400e;font-size:0.85rem;">GitHub CLI (gh) not installed</strong>' +
                    '<p style="margin:6px 0 0;color:#78350f;font-size:0.78rem;">Required to check build status and download artifacts. Install using any method:</p>' +
                    '<div style="margin-top:8px;display:flex;flex-direction:column;gap:4px;">' +
                        '<code style="padding:4px 8px;background:#1a1a1a;color:#4ade80;border-radius:3px;font-size:0.76rem;">choco install gh -y</code>' +
                        '<code style="padding:4px 8px;background:#1a1a1a;color:#4ade80;border-radius:3px;font-size:0.76rem;">winget install GitHub.cli</code>' +
                        '<span style="font-size:0.75rem;color:#92400e;padding:2px 0;">Or download directly:</span>' +
                        '<a href="https://github.com/cli/cli/releases/latest" target="_blank" style="padding:4px 8px;background:#2563eb;color:#fff;border-radius:3px;font-size:0.76rem;text-decoration:none;text-align:center;font-weight:700;">Download GitHub CLI (gh)</a>' +
                    '</div>' +
                    '<p style="margin:8px 0 0;color:#78350f;font-size:0.75rem;">After installing, run in terminal: <code style="background:#1a1a1a;color:#4ade80;padding:1px 6px;border-radius:2px;">gh auth login</code></p>' +
                    '</div>';
            } else if (isAuthError) {
                el.innerHTML = '<div style="padding:10px;background:#fef3c7;border:1.5px solid #fbbf24;border-radius:4px;">' +
                    '<strong style="color:#92400e;font-size:0.85rem;">GitHub authentication required</strong>' +
                    '<p style="margin:6px 0 0;color:#78350f;font-size:0.78rem;">Set up your GitHub token using one of these methods:</p>' +
                    '<div style="margin-top:8px;display:flex;flex-direction:column;gap:6px;">' +
                        '<div style="background:#fff;border:1px solid #e0ddd8;border-radius:3px;padding:8px;">' +
                            '<strong style="font-size:0.78rem;color:#1a1a1a;">Option 1: Paste your token</strong>' +
                            '<div style="display:flex;gap:6px;margin-top:4px;">' +
                                '<input type="text" id="gsGhTokenInput" placeholder="ghp_xxxxx or gho_xxxxx" style="flex:1;padding:5px 8px;border:1.5px solid #1a1a1a;border-radius:3px;font-family:monospace;font-size:0.76rem;" />' +
                                '<button type="button" class="gs-btn gs-btn-sm gs-btn-green" onclick="saveGhToken()">Save</button>' +
                            '</div>' +
                            '<p style="margin:4px 0 0;font-size:0.72rem;color:#888;">Get a token from <a href="https://github.com/settings/tokens" target="_blank" style="color:#2563eb;">github.com/settings/tokens</a> (select <code>repo</code> + <code>workflow</code> scopes)</p>' +
                        '</div>' +
                        '<div style="background:#fff;border:1px solid #e0ddd8;border-radius:3px;padding:8px;">' +
                            '<strong style="font-size:0.78rem;color:#1a1a1a;">Option 2: Use terminal</strong>' +
                            '<p style="margin:4px 0 0;font-size:0.75rem;color:#555;">Run these commands in terminal, then click Check Status again:</p>' +
                            '<code style="display:block;margin-top:4px;padding:4px 8px;background:#1a1a1a;color:#4ade80;border-radius:3px;font-size:0.74rem;">gh auth login</code>' +
                            '<code style="display:block;margin-top:2px;padding:4px 8px;background:#1a1a1a;color:#4ade80;border-radius:3px;font-size:0.74rem;">gh auth token > %USERPROFILE%\\.gh-token</code>' +
                        '</div>' +
                    '</div>' +
                    '</div>';
            } else {
                el.innerHTML = '<div style="color:#dc2626;">' + escapeH(d.error) + '</div>';
            }
            return;
        }

        var runs;
        try { runs = JSON.parse(d.runs); } catch(e) { el.innerHTML = '<div style="color:#dc2626;">Failed to parse workflow data</div>'; return; }

        if (!runs || runs.length === 0) {
            el.innerHTML = '<div style="color:#999;">No workflow runs found. Make sure the repo has a .github/workflows directory.</div>';
            return;
        }

        var html = '';
        var hasInProgress = false;
        for (var i = 0; i < runs.length; i++) {
            var run = runs[i];
            var statusClass = run.status;
            if (run.conclusion === 'failure') statusClass = 'failure';
            else if (run.conclusion === 'success') statusClass = 'completed';
            else if (run.status === 'in_progress' || run.status === 'queued') hasInProgress = true;

            var statusText = run.conclusion || run.status;

            html += '<div style="display:flex;align-items:center;justify-content:space-between;padding:6px 0;border-bottom:1px solid #eee;">' +
                '<div>' +
                    '<span class="gs-workflow-status ' + escapeH(statusClass) + '">' + escapeH(statusText) + '</span> ' +
                    '<strong style="margin-left:4px;">' + escapeH(run.displayTitle || '') + '</strong>' +
                '</div>' +
                '<div style="display:flex;align-items:center;gap:6px;">' +
                    '<span style="color:#888;font-size:0.72rem;">' + escapeH(run.createdAt ? new Date(run.createdAt).toLocaleString() : '') + '</span>';

            if (run.conclusion === 'success') {
                html += '<button type="button" class="gs-btn gs-btn-sm gs-btn-green" onclick="viewRunArtifacts(' + run.databaseId + ')" title="Download artifacts"><i class="bx bx-download"></i></button>';
            }

            if (run.url) {
                html += '<button type="button" class="gs-btn gs-btn-sm gs-btn-light" onclick="window.open(\'' + escapeH(run.url) + '\',\'_blank\')" title="View on GitHub"><i class="bx bx-link-external"></i></button>';
            }

            html += '</div></div>';
        }
        el.innerHTML = html;

        // Auto-poll if there are in-progress runs
        if (hasInProgress) {
            clearTimeout(gsWorkflowPollTimer);
            gsWorkflowPollTimer = setTimeout(function() { loadWorkflowStatus(); }, 15000);
            toast('Build in progress... auto-refreshing every 15s', 'info');
        } else {
            clearTimeout(gsWorkflowPollTimer);
        }
    });
}

function viewRunArtifacts(runId) {
    toast('Fetching artifacts...', 'info');
    gsAjax('GetWorkflowArtifacts', { path: gsCurrentPath, runId: runId }, function(d) {
        if (!d.success) { toast(d.error, 'error'); return; }

        var artifacts = [];
        try {
            var parsed = JSON.parse(d.artifacts);
            artifacts = parsed.artifacts || [];
        } catch(e) {}

        if (artifacts.length === 0) {
            // If no artifacts via API, the build may use releases instead
            Swal.fire({
                title: 'Artifacts',
                html: '<p style="font-size:0.88rem;">No downloadable artifacts found for this run.</p>' +
                    '<p style="font-size:0.82rem;color:#888;">The build may publish to GitHub Releases instead. Check the "Releases" section on GitHub.</p>',
                confirmButtonText: 'OK'
            });
            return;
        }

        var html = '<div style="text-align:left;">';
        for (var i = 0; i < artifacts.length; i++) {
            var a = artifacts[i];
            html += '<div style="display:flex;align-items:center;justify-content:space-between;padding:8px 0;border-bottom:1px solid #eee;">' +
                '<div><strong>' + escapeH(a.name) + '</strong><br><span style="color:#888;font-size:0.8rem;">' + (a.size_in_bytes ? (a.size_in_bytes / 1024 / 1024).toFixed(1) + ' MB' : '') + '</span></div>' +
                '<button type="button" class="gs-btn gs-btn-sm gs-btn-green" onclick="downloadArtifact(' + runId + ',\'' + escapeH(a.name) + '\')"><i class="bx bx-download"></i> Download</button>' +
                '</div>';
        }
        html += '</div>';

        Swal.fire({
            title: 'Build Artifacts',
            html: html,
            width: 500,
            showConfirmButton: true,
            confirmButtonText: 'Close'
        });
    });
}

function downloadArtifact(runId, name) {
    toast('Downloading ' + name + '...', 'info');
    logConsole('Downloading artifact: ' + name, 'cmd');
    gsAjax('DownloadArtifact', { path: gsCurrentPath, runId: runId, artifactName: name }, function(d) {
        if (d.success) {
            logConsole(d.output, 'ok');
            toast('Downloaded to build-artifacts/', 'success');
            Swal.fire({
                title: 'Downloaded!',
                html: '<p>Artifact saved to:</p><code style="font-size:0.85rem;">' + escapeH(d.downloadPath) + '</code>',
                icon: 'success'
            });
        } else {
            logConsole(d.error, 'err');
            toast('Download failed: ' + d.error, 'error');
        }
    }, { timeout: 120000 });
}

// ---- Console ----
function logConsole(text, type) {
    if (!text) return;
    var el = document.getElementById('gsConsole');
    var card = document.getElementById('gsConsoleCard');
    if (card.style.display === 'none') card.style.display = '';

    var cls = 'gs-' + (type || 'info');
    var time = new Date().toLocaleTimeString();
    el.innerHTML += '<span style="color:#666;">[' + time + ']</span> <span class="' + cls + '">' + escapeH(text) + '</span>\n';
    el.scrollTop = el.scrollHeight;
}

function clearConsole() {
    document.getElementById('gsConsole').innerHTML = '';
}

function focusTerminal() {
    var card = document.getElementById('gsConsoleCard');
    if (card.style.display === 'none') card.style.display = '';
    var input = document.getElementById('gsTermInput');
    input.focus();
    card.scrollIntoView({ behavior: 'smooth', block: 'end' });
}

function updateTermPrompt() {
    var el = document.getElementById('gsTermPrompt');
    if (gsCurrentPath) {
        var name = gsCurrentPath.split('\\').pop();
        el.textContent = name + ' $';
    } else {
        el.textContent = '$';
    }
}

// ---- SSH Key Dialog ----
function showSSHKeyDialog() {
    if (!gsCurrentPath) { toast('Connect a repo first', 'warning'); return; }

    gsAjax('GetSSHKeys', {}, function(d) {
        if (!d.success) { toast(d.error, 'error'); return; }

        var optionsHtml = '';
        if (d.keys && d.keys.length > 0) {
            for (var i = 0; i < d.keys.length; i++) {
                optionsHtml += '<option value="' + escapeH(d.keys[i].path) + '">' + escapeH(d.keys[i].name) + '</option>';
            }
        }

        Swal.fire({
            title: 'Configure SSH Key',
            html: '<div style="text-align:left;font-size:0.88rem;">' +
                '<p style="margin-bottom:10px;color:#666;">Select an SSH key for push/pull/fetch operations:</p>' +
                (optionsHtml
                    ? '<select id="swalSSHKeySelect" class="swal2-select" style="width:100%;padding:8px;border:1.5px solid #1a1a1a;border-radius:3px;font-family:Comic Neue,cursive;font-size:0.88rem;margin-bottom:10px;">' + optionsHtml + '</select>'
                    : '<p style="color:#dc2626;">No SSH keys found in ' + escapeH(d.sshDir) + '</p>') +
                '<p style="margin-top:8px;font-size:0.8rem;color:#888;">Or enter a custom path:</p>' +
                '<input id="swalSSHKeyPath" type="text" class="swal2-input" placeholder="C:\\Users\\you\\.ssh\\id_ed25519" style="font-size:0.85rem;margin-top:4px;" />' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: 'Set Key',
            preConfirm: function() {
                var custom = document.getElementById('swalSSHKeyPath').value.trim();
                var sel = document.getElementById('swalSSHKeySelect');
                return custom || (sel ? sel.value : '');
            }
        }).then(function(r) {
            if (!r.isConfirmed || !r.value) return;

            gsAjax('SetSSHKey', { path: gsCurrentPath, keyPath: r.value }, function(d2) {
                if (d2.success) {
                    toast('SSH key configured!', 'success');
                    logConsole(d2.output, 'ok');
                } else {
                    toast(d2.error || d2.output, 'error');
                    logConsole(d2.error || d2.output, 'err');
                }
            });
        });
    });
}

// ---- Reference Search ----
function filterRef() {
    var q = document.getElementById('gsRefSearch').value.toLowerCase();
    document.querySelectorAll('#gsRefList .gs-ref-item').forEach(function(item) {
        var text = item.textContent.toLowerCase();
        item.style.display = text.indexOf(q) >= 0 ? '' : 'none';
    });
    // Show/hide group headers
    document.querySelectorAll('#gsRefList .gs-ref-group').forEach(function(grp) {
        var visible = grp.querySelectorAll('.gs-ref-item[style=""], .gs-ref-item:not([style])').length;
        grp.style.display = visible > 0 || !q ? '' : 'none';
    });
}

// ---- Collapse ----
function toggleCollapse(bodyId, toggleEl) {
    var body = document.getElementById(bodyId);
    var icon = toggleEl.querySelector('.gs-collapse-icon');
    body.classList.toggle('show');
    if (icon) icon.classList.toggle('open');
}

// ---- Utilities ----
function escapeH(s) {
    if (!s) return '';
    var d = document.createElement('div');
    d.textContent = s;
    return d.innerHTML;
}

function escapeJ(s) {
    return s.replace(/'/g, "\\'").replace(/\\/g, "\\\\");
}

function copyText(text) {
    if (navigator.clipboard) {
        navigator.clipboard.writeText(text).then(function() {
            toast('Copied: ' + text.substring(0, 10) + '...', 'success');
        });
    }
}

function toast(msg, type) {
    type = type || 'info';
    var iconMap = { success: 'success', error: 'error', warning: 'warning', info: 'info' };
    Swal.fire({
        toast: true,
        position: 'top-end',
        icon: iconMap[type] || 'info',
        title: msg,
        showConfirmButton: false,
        timer: 3000,
        timerProgressBar: true
    });
}

// ---- Init on page load ----
$(document).ready(function() {
    // Restore last path and auto-connect
    var lastPath = localStorage.getItem('gs_last_path');
    if (lastPath) {
        document.getElementById('gsPathInput').value = lastPath;
        // Auto-connect on page load
        connectRepo();
    }

    // Keyboard shortcut: Enter in path input
    document.getElementById('gsPathInput').addEventListener('keypress', function(e) {
        if (e.key === 'Enter') { e.preventDefault(); connectRepo(); }
    });

    // Stash buttons via delegation
    $(document).on('click', '.gs-stash-push', function() { gitStash('push'); });
    $(document).on('click', '.gs-stash-pop', function() { gitStash('pop'); });
});
</script>
</asp:Content>
