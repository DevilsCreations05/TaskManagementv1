<%@ Page Title="Project Details" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="Services.aspx.cs" Inherits="WorkTree.Pages.Services" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="../Styles/select2.min.css" rel="stylesheet" />
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/select2.min.js"></script>
    <script src="../Modals.js/DynnamicFilters.js"></script>
    <link href="../Styles/FilterStyles.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <style>
        /* =============================================
           SERVICES PAGE - COMIC B&W THEME
           ============================================= */

        .svc-container {
            margin-top: 80px;
            padding: 20px 3%;
            min-height: 100vh;
        }

        .svc-title {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.8rem;
            text-transform: uppercase;
            letter-spacing: 3px;
            text-align: center;
            padding: 15px;
            margin-bottom: 25px;
            color: #1a1a1a;
            border: 2px solid #1a1a1a;
            background: var(--comic-white, #faf9f6);
            box-shadow: 3px 3px 0px rgba(26,26,26,0.7);
        }

        /* Cards Grid */
        .svc-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 1.5rem;
        }

        @media (max-width: 1400px) {
            .svc-grid { grid-template-columns: repeat(2, 1fr); }
        }

        @media (max-width: 768px) {
            .svc-grid { grid-template-columns: 1fr; }
            .svc-container { padding: 10px 2%; margin-top: 75px; }
        }

        /* Project Card */
        .svc-card {
            background: var(--comic-white, #faf9f6);
            border: 2px solid #1a1a1a;
            box-shadow: 3px 3px 0px rgba(26,26,26,0.7);
            transition: all 0.15s ease;
            overflow: hidden;
        }

        .svc-card:hover {
            transform: translate(-2px, -2px);
            box-shadow: 5px 5px 0px rgba(26,26,26,0.75);
        }

        .svc-card-header {
            background: #1a1a1a;
            color: #faf9f6;
            padding: 12px 16px;
            font-family: 'Comic Neue', cursive;
        }

        .svc-card-header h3 {
            font-size: 1.05rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin: 0;
        }

        .svc-card-header .svc-pid {
            font-size: 0.75rem;
            opacity: 0.7;
            margin-top: 3px;
        }

        /* Tab Navigation */
        .svc-tabs {
            display: flex;
            border-bottom: 3px solid #000;
            background: #f3f1ec;
        }

        .svc-tab-btn {
            flex: 1;
            padding: 10px 8px;
            background: none;
            border: none;
            border-right: 2px solid #000;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            cursor: pointer;
            color: #666;
            transition: all 0.1s ease;
        }

        .svc-tab-btn:last-child {
            border-right: none;
        }

        .svc-tab-btn.active {
            background: #1a1a1a;
            color: #faf9f6;
        }

        .svc-tab-btn:hover:not(.active) {
            background: #e0e0e0;
            color: #1a1a1a;
        }

        /* Tab Content */
        .svc-tab-content {
            padding: 14px;
            min-height: 170px;
        }

        .svc-tab-pane {
            display: none;
        }

        .svc-tab-pane.active {
            display: block;
            animation: svcFadeIn 0.2s ease;
        }

        @keyframes svcFadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        /* Detail Items */
        .svc-detail {
            margin-bottom: 10px;
        }

        .svc-detail-label {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: #333;
            margin-bottom: 4px;
        }

        .svc-detail-value {
            background: #f3f1ec;
            border: 1.5px solid #1a1a1a;
            padding: 8px 10px;
            font-family: 'Comic Neue', cursive;
            font-size: 0.85rem;
            cursor: pointer;
            transition: all 0.1s ease;
            position: relative;
            word-break: break-all;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .svc-detail-value:hover {
            background: #e8e8e8;
            transform: translate(-1px, -1px);
            box-shadow: 2px 2px 0px rgba(26,26,26,0.5);
        }

        .svc-detail-value.copied {
            background: #d0d0d0;
            box-shadow: inset 2px 2px 0px rgba(26,26,26,0.5);
            transform: none;
        }

        .svc-detail-value .copy-hint {
            font-size: 0.7rem;
            color: #999;
            opacity: 0;
            transition: opacity 0.15s;
        }

        .svc-detail-value:hover .copy-hint {
            opacity: 1;
        }

        .svc-detail-value.password-field {
            letter-spacing: 3px;
            font-weight: 700;
        }

        .svc-detail-value a {
            color: #1a1a1a;
            text-decoration: none;
            border-bottom: 2px solid #000;
        }

        .svc-detail-value a:hover {
            background: #1a1a1a;
            color: #faf9f6;
        }

        .svc-no-data {
            color: #999;
            font-style: italic;
            font-size: 0.85rem;
        }

        /* Repo Section */
        .svc-repo {
            margin-bottom: 14px;
            padding: 12px;
            background: #f3f1ec;
            border: 1.5px solid #1a1a1a;
            border-left: 5px solid #000;
        }

        .svc-repo-header {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 8px;
            color: #1a1a1a;
        }

        .svc-repo-url {
            background: var(--comic-white, #faf9f6);
            border: 1.5px solid #1a1a1a;
            padding: 8px 10px;
            font-family: monospace;
            font-size: 0.8rem;
            word-break: break-all;
            margin-bottom: 8px;
            cursor: pointer;
            transition: all 0.1s ease;
        }

        .svc-repo-url:hover {
            background: #e8e8e8;
            transform: translate(-1px, -1px);
            box-shadow: 2px 2px 0px rgba(26,26,26,0.5);
        }

        .svc-repo-url a {
            color: #1a1a1a;
            text-decoration: none;
            border-bottom: 1px dashed #000;
        }

        .svc-copy-btn {
            background: var(--comic-white, #faf9f6);
            border: 1.5px solid #1a1a1a;
            padding: 5px 12px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.75rem;
            text-transform: uppercase;
            cursor: pointer;
            box-shadow: 2px 2px 0px rgba(26,26,26,0.5);
            transition: all 0.1s ease;
        }

        .svc-copy-btn:hover {
            background: #1a1a1a;
            color: #faf9f6;
            transform: translate(-1px, -1px);
            box-shadow: 3px 3px 0px #000;
        }

        .svc-no-repo {
            text-align: center;
            color: #999;
            font-style: italic;
            padding: 20px;
            border: 2px dashed #ccc;
        }

        /* Notes Tab */
        .svc-notes-input-area {
            display: flex;
            gap: 8px;
            margin-bottom: 14px;
        }

        .svc-notes-textarea {
            flex: 1;
            border: 1.5px solid #1a1a1a;
            padding: 8px 10px;
            font-family: 'Comic Neue', cursive;
            font-size: 0.85rem;
            resize: none;
            min-height: 40px;
            max-height: 80px;
            transition: all 0.1s ease;
        }

        .svc-notes-textarea:focus {
            outline: none;
            box-shadow: 2px 2px 0px rgba(26,26,26,0.5);
            transform: translate(-1px, -1px);
        }

        .svc-notes-add-btn {
            background: #1a1a1a;
            color: #faf9f6;
            border: 1.5px solid #1a1a1a;
            padding: 8px 16px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.8rem;
            text-transform: uppercase;
            cursor: pointer;
            box-shadow: 2px 2px 0px #333;
            transition: all 0.1s ease;
            white-space: nowrap;
        }

        .svc-notes-add-btn:hover {
            background: var(--comic-white, #faf9f6);
            color: #1a1a1a;
            transform: translate(-1px, -1px);
            box-shadow: 3px 3px 0px #000;
        }

        .svc-note-item {
            border: 1.5px solid #1a1a1a;
            padding: 10px 12px;
            margin-bottom: 8px;
            background: var(--comic-white, #faf9f6);
            position: relative;
            transition: all 0.1s ease;
        }

        .svc-note-item:hover {
            background: #f3f1ec;
        }

        .svc-note-text {
            font-family: 'Comic Neue', cursive;
            font-size: 0.85rem;
            color: #1a1a1a;
            margin-bottom: 6px;
            white-space: pre-wrap;
            word-break: break-word;
        }

        .svc-note-meta {
            font-family: 'Comic Neue', cursive;
            font-size: 0.7rem;
            color: #666;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .svc-note-delete {
            background: none;
            border: 1px solid #2d2d2d;
            padding: 2px 8px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.65rem;
            cursor: pointer;
            text-transform: uppercase;
            transition: all 0.1s ease;
        }

        .svc-note-delete:hover {
            background: #1a1a1a;
            color: #faf9f6;
        }

        .svc-notes-empty {
            text-align: center;
            color: #999;
            font-style: italic;
            padding: 20px 10px;
            font-size: 0.85rem;
        }

        .svc-notes-loading {
            text-align: center;
            padding: 15px;
            color: #666;
            font-size: 0.85rem;
        }

        /* Loading / Empty States */
        .svc-loading {
            display: none;
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }

        .svc-spinner {
            width: 40px;
            height: 40px;
            border: 4px solid #ccc;
            border-top: 4px solid #000;
            border-radius: 50%;
            animation: svcSpin 0.8s linear infinite;
            margin: 0 auto 15px;
        }

        @keyframes svcSpin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .svc-empty {
            text-align: center;
            padding: 60px 20px;
            color: #999;
            font-family: 'Comic Neue', cursive;
            font-size: 1.1rem;
            display: none;
        }

        /* Toast */
        .svc-toast {
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) scale(0.8);
            background: #1a1a1a;
            color: #faf9f6;
            padding: 12px 24px;
            border: 2px solid #1a1a1a;
            box-shadow: 4px 4px 0px #333;
            z-index: 1000;
            opacity: 0;
            transition: all 0.2s ease;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .svc-toast.show {
            opacity: 1;
            transform: translate(-50%, -50%) scale(1);
        }
    </style>

    <div class="svc-container">
        <div style="margin-bottom: 15px;">
            <button type="button" id="toggleFilter" class="filter-toggle-btn">
                <i class='bx bx-filter-alt'></i> Filters
            </button>
        </div>

        <!-- Filter Container -->
        <div id="filterPanel" class="classic-filter-box hidden">
            <div class="classic-filter-header">Filter Projects</div>
            <div class="classic-filter-body">
                <div id="dynamicFiltersContainer" class="classic-filter-fields"></div>
                <div class="classic-filter-actions">
                    <button type="button" id="btnApply" class="classic-filter-btn">Apply</button>
                </div>
            </div>
        </div>

        <h1 class="svc-title">
            <i class='bx bx-server'></i>
            Project Details & Services
        </h1>

        <!-- Loading State -->
        <div class="svc-loading" id="loadingState">
            <div class="svc-spinner"></div>
            <p>Loading projects...</p>
        </div>

        <!-- Cards Grid -->
        <div id="cardsViewport">
            <div class="svc-grid" id="projectInfoContainer"></div>
            <div class="svc-empty" id="emptyState">
                No Projects Found. Try adjusting your filters.
            </div>
        </div>
    </div>

    <!-- Toast -->
    <div class="svc-toast" id="svcToast"></div>

    <script>
        loadDynamicFilter({
            filterName: "Projects",
            webMethod: "GetActiveProjects",
            textField: "ProjectName",
            valueField: "ProjectID",
            isMulti: true
        });

        $(document).ready(function () {
            setupEventHandlers();
            setupFilterHandlers();
            loadProjectDetails(null);
        });

        function setupEventHandlers() {
            $(document).on('click', '.svc-detail-value[data-copy]', function () {
                copyToClipboard($(this).attr('data-copy'), this);
            });

            $(document).on('click', '.svc-tab-btn', function () {
                var cardId = $(this).closest('.svc-card').attr('data-card-id');
                var tabName = $(this).attr('data-tab');
                switchTab(cardId, tabName, this);
            });

            $(document).on('click', '.svc-repo-url[data-copy]', function () {
                copyToClipboard($(this).attr('data-copy'), this);
            });
        }

        function setupFilterHandlers() {
            $('#btnApply').off('click').on('click', function () {
                applyFilters();
                $('#filterPanel').removeClass('visible').addClass('hidden');
                $('#toggleFilter').removeClass('active');
            });

            $('#toggleFilter').off('click').on('click', function () {
                var fp = $('#filterPanel');
                var btn = $(this);
                if (fp.hasClass('hidden')) {
                    fp.removeClass('hidden').addClass('visible');
                    btn.addClass('active');
                } else {
                    fp.removeClass('visible').addClass('hidden');
                    btn.removeClass('active');
                }
            });
        }

        function getFilterValue(elementId) {
            var el = document.getElementById(elementId);
            if (!el) return null;
            if ($(el).hasClass("select2-filter")) {
                var val = $(el).val();
                return Array.isArray(val) ? val : (val ? [val] : null);
            }
            return el.value ? [el.value] : null;
        }

        function applyFilters() {
            loadProjectDetails(getFilterValue('Projects'));
        }

        function loadProjectDetails(projectIDs) {
            showLoading(true);
            $('#emptyState').hide();

            $.ajax({
                type: "POST",
                url: "Services.aspx/GetProjectDetails",
                data: JSON.stringify({ projectIDs: projectIDs && projectIDs.length > 0 ? projectIDs : null }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    showLoading(false);
                    var projects = response.d;
                    if (projects && projects.length > 0) {
                        displayProjects(projects);
                    } else {
                        $('#projectInfoContainer').empty();
                        $('#emptyState').show();
                    }
                },
                error: function () {
                    showLoading(false);
                    showToast('Failed to load projects');
                }
            });
        }

        function displayProjects(projects) {
            var container = $('#projectInfoContainer');
            container.empty();

            projects.forEach(function (project, index) {
                var cardHtml = createProjectCard(project);
                var $card = $(cardHtml);
                $card.css({ opacity: 0, transform: 'translateY(20px)' });
                container.append($card);
                setTimeout(function () {
                    $card.css({
                        opacity: 1,
                        transform: 'translateY(0)',
                        transition: 'all 0.3s ease'
                    });
                }, index * 80);
            });
        }

        function buildDetailItem(label, value, isPassword, isLink) {
            if (!value || value === 'Not available' || value === '') {
                return '<div class="svc-detail">' +
                    '<div class="svc-detail-label">' + label + '</div>' +
                    '<div class="svc-no-data">Not available</div></div>';
            }

            var displayValue = value;
            var copyValue = value;

            if (isPassword) {
                displayValue = '&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;';
                copyValue = value;
            } else if (isLink) {
                displayValue = '<a href="' + value + '" target="_blank">' + value + '</a>';
            }

            return '<div class="svc-detail">' +
                '<div class="svc-detail-label">' + label + '</div>' +
                '<div class="svc-detail-value' + (isPassword ? ' password-field' : '') + '" data-copy="' + copyValue.replace(/"/g, '&quot;') + '">' +
                '<span>' + displayValue + '</span>' +
                '<span class="copy-hint">COPY</span></div></div>';
        }

        function buildRepositoryTab(project) {
            var svnUrl = project.SVNLink;
            var gitUrl = project.GitLink || project.GitRepository || '';

            if (!svnUrl && !gitUrl) {
                return '<div class="svc-no-repo">No repositories configured</div>';
            }

            var html = '';
            if (svnUrl) {
                html += '<div class="svc-repo">' +
                    '<div class="svc-repo-header">SVN Repository</div>' +
                    '<div class="svc-repo-url" data-copy="' + svnUrl.replace(/"/g, '&quot;') + '">' +
                    '<a href="' + svnUrl + '" target="_blank">' + svnUrl + '</a></div>' +
                    '<button type="button" class="svc-copy-btn" onclick="event.stopPropagation();copyToClipboard(\'' + svnUrl.replace(/'/g, "\\'") + '\', this)">Copy URL</button></div>';
            }
            if (gitUrl) {
                html += '<div class="svc-repo">' +
                    '<div class="svc-repo-header">Git Repository</div>' +
                    '<div class="svc-repo-url" data-copy="' + gitUrl.replace(/"/g, '&quot;') + '">' +
                    '<a href="' + gitUrl + '" target="_blank">' + gitUrl + '</a></div>' +
                    '<button type="button" class="svc-copy-btn" onclick="event.stopPropagation();copyToClipboard(\'' + gitUrl.replace(/'/g, "\\'") + '\', this)">Copy URL</button></div>';
            }
            return html;
        }

        function createProjectCard(project) {
            var cardId = 'card-' + (project.ProjectID || Math.random().toString(36).substr(2, 6));

            return '<div class="svc-card" data-card-id="' + cardId + '" data-project-id="' + (project.ProjectID || '') + '">' +
                '<div class="svc-card-header">' +
                '<h3>' + (project.ProjectName || 'Unnamed Project') + '</h3>' +
                '<div class="svc-pid">ID: ' + (project.ProjectID || 'N/A') + '</div></div>' +

                '<div class="svc-tabs">' +
                '<button type="button" class="svc-tab-btn active" data-tab="repo">Repo</button>' +
                '<button type="button" class="svc-tab-btn" data-tab="ftp">FTP</button>' +
                '<button type="button" class="svc-tab-btn" data-tab="db">Database</button>' +
                '<button type="button" class="svc-tab-btn" data-tab="notes">Notes</button></div>' +

                '<div class="svc-tab-content">' +

                '<div class="svc-tab-pane active" id="' + cardId + '-repo">' +
                buildRepositoryTab(project) + '</div>' +

                '<div class="svc-tab-pane" id="' + cardId + '-ftp">' +
                buildDetailItem('FTPS Server', project.FTPSLink, false, true) +
                buildDetailItem('FTPS Username', project.FTPSUserID, false, false) +
                buildDetailItem('FTPS Password', project.FTPSPwd, true, false) + '</div>' +

                '<div class="svc-tab-pane" id="' + cardId + '-db">' +
                buildDetailItem('DB Server', project.DBServer, false, false) +
                buildDetailItem('DB Name', project.DBName, false, false) +
                buildDetailItem('DB Username', project.DBUserID, false, false) +
                buildDetailItem('DB Password', project.DBPwd, true, false) + '</div>' +

                '<div class="svc-tab-pane" id="' + cardId + '-notes">' +
                '<div class="svc-notes-loading">Loading notes...</div></div>' +

                '</div></div>';
        }

        function switchTab(cardId, tabName, buttonElement) {
            var card = $('.svc-card[data-card-id="' + cardId + '"]');
            card.find('.svc-tab-btn').removeClass('active');
            $(buttonElement).addClass('active');
            card.find('.svc-tab-pane').removeClass('active');
            card.find('#' + cardId + '-' + tabName).addClass('active');

            // Load notes on first click
            if (tabName === 'notes') {
                var pane = card.find('#' + cardId + '-notes');
                if (pane.find('.svc-notes-loading').length > 0) {
                    var projectId = card.attr('data-project-id');
                    loadNotes(cardId, projectId);
                }
            }
        }

        // ====== NOTES FUNCTIONS ======

        function loadNotes(cardId, projectId) {
            var pane = $('#' + cardId + '-notes');

            $.ajax({
                type: "POST",
                url: "Services.aspx/GetProjectNotes",
                data: JSON.stringify({ projectId: parseInt(projectId) }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var notes = response.d;
                    renderNotesPane(cardId, projectId, notes);
                },
                error: function () {
                    pane.html('<div class="svc-notes-empty">Failed to load notes</div>');
                }
            });
        }

        function renderNotesPane(cardId, projectId, notes) {
            var pane = $('#' + cardId + '-notes');
            var html = '<div class="svc-notes-input-area">' +
                '<textarea class="svc-notes-textarea" id="noteInput-' + cardId + '" placeholder="Add a note..." maxlength="2000"></textarea>' +
                '<button type="button" class="svc-notes-add-btn" onclick="addNote(\'' + cardId + '\', ' + projectId + ')">Add</button></div>';

            html += '<div class="svc-notes-list" id="notesList-' + cardId + '">';

            if (!notes || notes.length === 0) {
                html += '<div class="svc-notes-empty">No notes yet</div>';
            } else {
                for (var i = 0; i < notes.length; i++) {
                    html += buildNoteItem(cardId, projectId, notes[i]);
                }
            }

            html += '</div>';
            pane.html(html);
        }

        function buildNoteItem(cardId, projectId, note) {
            return '<div class="svc-note-item" data-note-id="' + note.NoteID + '">' +
                '<div class="svc-note-text">' + escapeHtml(note.NoteText) + '</div>' +
                '<div class="svc-note-meta">' +
                '<span>' + note.CreatedByName + ' - ' + note.CreatedDate + '</span>' +
                '<button type="button" class="svc-note-delete" onclick="deleteNote(\'' + cardId + '\', ' + projectId + ', ' + note.NoteID + ')">Delete</button>' +
                '</div></div>';
        }

        function addNote(cardId, projectId) {
            var input = $('#noteInput-' + cardId);
            var text = input.val().trim();
            if (!text) return;

            $.ajax({
                type: "POST",
                url: "Services.aspx/SaveProjectNote",
                data: JSON.stringify({ projectId: projectId, noteText: text }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    if (response.d.success) {
                        input.val('');
                        loadNotes(cardId, projectId);
                        showToast('Note added');
                    } else {
                        showToast('Error: ' + response.d.message);
                    }
                },
                error: function () {
                    showToast('Failed to save note');
                }
            });
        }

        function deleteNote(cardId, projectId, noteId) {
            Swal.fire({
                title: 'Delete Note?',
                text: 'This cannot be undone.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: 'DELETE',
                cancelButtonText: 'CANCEL'
            }).then(function (result) {
                if (result.isConfirmed) {
                    $.ajax({
                        type: "POST",
                        url: "Services.aspx/DeleteProjectNote",
                        data: JSON.stringify({ noteId: noteId }),
                        contentType: "application/json; charset=utf-8",
                        dataType: "json",
                        success: function (response) {
                            if (response.d.success) {
                                loadNotes(cardId, projectId);
                                showToast('Note deleted');
                            } else {
                                showToast(response.d.message);
                            }
                        },
                        error: function () {
                            showToast('Failed to delete note');
                        }
                    });
                }
            });
        }

        function escapeHtml(text) {
            var div = document.createElement('div');
            div.appendChild(document.createTextNode(text));
            return div.innerHTML;
        }

        // ====== UTILITY FUNCTIONS ======

        function copyToClipboard(text, element) {
            if (!text) { showToast('Nothing to copy'); return; }

            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(text).then(function () {
                    showCopySuccess(element);
                    showToast('Copied!');
                }).catch(function () {
                    fallbackCopy(text, element);
                });
            } else {
                fallbackCopy(text, element);
            }
        }

        function fallbackCopy(text, element) {
            var ta = document.createElement("textarea");
            ta.value = text;
            ta.style.position = "fixed";
            ta.style.left = "-9999px";
            document.body.appendChild(ta);
            ta.focus();
            ta.select();
            try {
                document.execCommand('copy');
                showCopySuccess(element);
                showToast('Copied!');
            } catch (e) {
                showToast('Copy failed');
            }
            document.body.removeChild(ta);
        }

        function showCopySuccess(element) {
            var $el = $(element);
            $el.addClass('copied');
            setTimeout(function () { $el.removeClass('copied'); }, 600);
        }

        function showToast(message) {
            var toast = $('#svcToast');
            toast.text(message).addClass('show');
            setTimeout(function () { toast.removeClass('show'); }, 2000);
        }

        function showLoading(show) {
            if (show) {
                $('#loadingState').show();
                $('#cardsViewport').hide();
            } else {
                $('#loadingState').hide();
                $('#cardsViewport').show();
            }
        }
    </script>
</asp:Content>
