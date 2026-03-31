<%@ Page Title="Project Details" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="ProjectDetails.aspx.cs" Inherits="WorkTree.Pages.ProjectDetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- FontAwesome for the filter icon -->
    <link href="../Libs/fontawesome/css/all.min.css" rel="stylesheet" />

    <!-- Select2 Styles -->
    <link href="../Styles/select2.min.css" rel="stylesheet" />

    <!-- jQuery and Select2 -->
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/select2.min.js"></script>
    <script src="../Modals.js/DynnamicFilters.js"></script>
    <link href="../Styles/FilterStyles.css" rel="stylesheet" />
    <link href="../Libs/bootstrap-icons/bootstrap-icons.min.css" rel="stylesheet">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <style>
        :root {
            --primary-color: #4070f4;
            --secondary-color: #12457c;
            --success-color: #27ae60;
            --warning-color: #f39c12;
            --danger-color: #e74c3c;
            --background-light: #f8f9fa;
            --border-color: #dee2e6;
            --text-muted: #6c757d;
            --shadow-card: 0 10px 30px rgba(0, 0, 0, 0.1);
            --shadow-hover: 0 15px 40px rgba(0, 0, 0, 0.15);
        }

        .main-container {
            padding-top: 100px;
            min-height: 100vh;
        }

        .page-title {
            font-size: 2.2rem;
            font-weight: 700;
            color: var(--secondary-color);
            margin-bottom: 2rem;
            text-align: center;
            position: relative;
        }

        .page-title::after {
            content: '';
            position: absolute;
            bottom: -10px;
            left: 50%;
            transform: translateX(-50%);
            width: 80px;
            height: 4px;
            background: linear-gradient(90deg, var(--primary-color), var(--secondary-color));
            border-radius: 2px;
        }

        /* Cards Container with Fixed Height and Scroll */
        .cards-viewport {
            height: calc(100vh - 300px);
            overflow-y: auto;
            padding-right: 10px;
            margin-top: 20px;
        }

        .cards-viewport::-webkit-scrollbar {
            width: 8px;
        }

        .cards-viewport::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 4px;
        }

        .cards-viewport::-webkit-scrollbar-thumb {
            background: var(--primary-color);
            border-radius: 4px;
        }

        .cards-viewport::-webkit-scrollbar-thumb:hover {
            background: var(--secondary-color);
        }

        .projects-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 2rem;
            padding: 1rem;
        }

        @media (max-width: 1600px) {
            .projects-grid {
                grid-template-columns: repeat(3, 1fr);
            }
        }

        @media (max-width: 1200px) {
            .projects-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .projects-grid {
                grid-template-columns: 1fr;
            }
            .main-container {
                padding-top: 80px;
            }
        }

        /* Premium Project Card Design */
        .project-card {
            background: #ffffff;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: var(--shadow-card);
            transition: all 0.4s cubic-bezier(0.25, 0.8, 0.25, 1);
            position: relative;
            border: 1px solid rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(10px);
        }

        .project-card:hover {
            transform: translateY(-10px);
            box-shadow: var(--shadow-hover);
        }

        .project-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary-color), var(--secondary-color));
        }

        .project-card-header {
            background: linear-gradient(135deg, var(--primary-color) 0%, var(--secondary-color) 100%);
            color: white;
            padding: 1.5rem;
            position: relative;
            overflow: hidden;
        }

        .project-card-header::before {
            content: '';
            position: absolute;
            top: 0;
            right: 0;
            width: 100px;
            height: 100px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 50%;
            transform: translate(30px, -30px);
        }

        .project-name {
            font-size: 1.3rem;
            font-weight: 700;
            margin: 0;
            position: relative;
            z-index: 2;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .project-id {
            font-size: 0.9rem;
            opacity: 0.9;
            margin-top: 0.5rem;
            position: relative;
            z-index: 2;
        }

        /* Tab Navigation */
        .card-tabs {
            display: flex;
            background: #f8f9fa;
            border-bottom: 1px solid #e9ecef;
        }

        .tab-button {
            flex: 1;
            padding: 1rem;
            background: none;
            border: none;
            font-weight: 600;
            color: var(--text-muted);
            cursor: pointer;
            transition: all 0.3s ease;
            position: relative;
            font-size: 0.9rem;
        }

        .tab-button.active {
            color: var(--primary-color);
            background: white;
        }

        .tab-button.active::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            height: 3px;
            background: var(--primary-color);
        }

        .tab-button:hover:not(.active) {
            background: #e9ecef;
            color: var(--secondary-color);
        }

        .tab-button i {
            margin-right: 0.5rem;
            font-size: 1rem;
        }

        /* Tab Content */
        .tab-content {
            padding: 1.5rem;
            min-height: 200px;
        }

        .tab-pane {
            display: none;
        }

        .tab-pane.active {
            display: block;
            animation: fadeIn 0.3s ease-in-out;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .detail-item {
            margin-bottom: 1rem;
        }

        .detail-label {
            font-weight: 600;
            color: var(--secondary-color);
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .detail-value {
            background: #f8f9fa;
            padding: 0.8rem 1rem;
            border-radius: 12px;
            border: 2px solid transparent;
            position: relative;
            cursor: pointer;
            transition: all 0.3s ease;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            font-size: 0.9rem;
            word-break: break-all;
            min-height: 45px;
            display: flex;
            align-items: center;
        }

        .detail-value:hover {
            background: #e3f2fd;
            border-color: var(--primary-color);
            transform: scale(1.02);
        }

        .detail-value.password {
            letter-spacing: 2px;
            font-weight: bold;
        }

        .detail-value a {
            color: var(--primary-color);
            text-decoration: none;
            font-weight: 600;
        }

        .detail-value a:hover {
            text-decoration: underline;
        }

        .copy-icon {
            position: absolute;
            top: 50%;
            right: 1rem;
            transform: translateY(-50%);
            color: var(--primary-color);
            opacity: 0;
            transition: all 0.3s ease;
            font-size: 1.1rem;
        }

        .detail-value:hover .copy-icon {
            opacity: 1;
        }

        /* Copy Success Animation */
        .detail-value.copied {
            background: #d4edda !important;
            border-color: var(--success-color) !important;
            animation: copySuccess 0.6s ease;
        }

        @keyframes copySuccess {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }

        /* Toast Notification */
        .copy-toast {
            position: fixed;
            top: 120px;
            right: 20px;
            background: var(--success-color);
            color: white;
            padding: 1rem 1.5rem;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
            z-index: 1000;
            transform: translateX(100%);
            transition: transform 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-weight: 600;
        }

        .copy-toast.show {
            transform: translateX(0);
        }

        .loading-state {
            display: none;
            text-align: center;
            padding: 3rem;
            color: var(--text-muted);
        }

        .loading-spinner {
            width: 50px;
            height: 50px;
            border: 4px solid #f3f3f3;
            border-top: 4px solid var(--primary-color);
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 1rem;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            color: var(--text-muted);
            grid-column: 1 / -1;
        }

        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }

        /* Enhanced No Data State */
        .no-data {
            color: var(--text-muted);
            font-style: italic;
            text-align: center;
            padding: 1rem;
        }
    </style>

    <div class="main-container">
        <div style="margin-left: 5%; text-align: left;">
            <button type="button" id="toggleFilter" class="filter-toggle-btn">
                <i class="fas fa-filter"></i> Filters <span class="filter-arrow">&#9660;</span>
            </button>
        </div>

        <!-- Filter Container -->
        <div id="filterPanel" class="classic-filter-box">
            <div class="classic-filter-header">Filter Projects</div>
            <div class="classic-filter-body">
                <div id="dynamicFiltersContainer" class="classic-filter-fields"></div>
                <div class="classic-filter-actions">
                    <button type="button" id="btnClear" class="classic-filter-btn btn-clear">Clear</button>
                    <button type="button" id="btnApply" class="classic-filter-btn">Apply</button>
                </div>
            </div>
        </div>

        <h1 class="page-title">
            <i class="bi bi-server"></i>
            Project Details & FTP Management
        </h1>

        <!-- Loading State -->
        <div class="loading-state" id="loadingState">
            <div class="loading-spinner"></div>
            <p>Loading project details...</p>
        </div>

        <!-- Cards Viewport with Fixed Height -->
        <div class="cards-viewport" id="cardsViewport">
            <div class="projects-grid" id="projectsGrid">
                <!-- Project cards will be populated here -->
            </div>
            
            <!-- Empty State -->
            <div class="empty-state" id="emptyState" style="display: none;">
                <i class="bi bi-inbox"></i>
                <h4>No Projects Found</h4>
                <p>Try adjusting your filter criteria or check if you have access to view projects.</p>
            </div>
        </div>
    </div>

    <!-- Copy Toast Notification -->
    <div class="copy-toast" id="copyToast">
        <i class="fas fa-check-circle"></i>
        <span>Copied to clipboard!</span>
    </div>

    <script>
        // Load project filter dropdown
        loadDynamicFilter({
            filterName: "Projects",
            webMethod: "GetActiveProjects",
            textField: "ProjectName",
            valueField: "ProjectID",
            isMulti: true
        });

        $(document).ready(function() {
            setupFilterToggle();
            loadProjectDetails(null);
            setupEventHandlers();
        });

        function setupFilterToggle() {
            $('#toggleFilter').off('click').on('click', function() {
                toggleFilterPanel();
            });

            $('#btnApply').off('click').on('click', function () {
                applyFilters();
                closeFilterPanel();
            });

            $('#btnClear').on('click', function () {
                $('#dynamicFiltersContainer .select2-filter').val(null).trigger('change');
                applyFilters();
                closeFilterPanel();
            });
        }

        function setupEventHandlers() {
            // Global click handler for copying values
            $(document).on('click', '.detail-value[data-copy]', function() {
                copyToClipboard($(this).attr('data-copy'), this);
            });

            // Tab switching
            $(document).on('click', '.tab-button', function() {
                const cardId = $(this).closest('.project-card').attr('data-project-id');
                const tabName = $(this).attr('data-tab');
                switchTab(cardId, tabName, this);
            });
        }

        function applyFilters() {
            const selectedProjects = $('#Projects').val();
            loadProjectDetails(selectedProjects);
        }

        function buildDetailItem(label, value, icon = '', isPassword = false, isLink = false) {
            if (!value || value === 'Not available' || value === '') {
                return `
                    <div class="detail-item">
                        <div class="detail-label">
                            ${icon ? `<i class="${icon}"></i>` : ''}
                            ${label}
                        </div>
                        <div class="detail-value no-data">
                            <i class="fas fa-minus-circle"></i> Not available
                        </div>
                    </div>`;
            }

            const plainText = $('<div>').html(value).text();
            let displayValue = value;
            let copyValue = plainText;

            if (isPassword) {
                displayValue = '••••••••';
                copyValue = value;
            } else if (isLink && value) {
                displayValue = `<a href='${value}' target='_blank'>${value}</a>`;
            }
            
            return `
                <div class="detail-item">
                    <div class="detail-label">
                        ${icon ? `<i class="${icon}"></i>` : ''}
                        ${label}
                    </div>
                    <div class="detail-value ${isPassword ? 'password' : ''}" data-copy="${copyValue}">
                        ${displayValue}
                        <i class="fas fa-copy copy-icon"></i>
                    </div>
                </div>`;
        }

        function createProjectCard(project) {
            const cardId = `card-${project.ProjectID || Math.random()}`;
            
            return `
                <div class="project-card" data-project-id="${cardId}">
                    <div class="project-card-header">
                        <h3 class="project-name">${project.ProjectName || 'Unnamed Project'}</h3>
                        <div class="project-id">ID: ${project.ProjectID || 'N/A'}</div>
                    </div>
                    
                    <div class="card-tabs">
                        <button class="tab-button active" data-tab="ftp">
                            <i class="fas fa-server"></i>
                            FTP Details
                        </button>
                        <button class="tab-button" data-tab="database">
                            <i class="fas fa-database"></i>
                            Database
                        </button>
                    </div>
                    
                    <div class="tab-content">
                        <!-- FTP Tab -->
                        <div class="tab-pane active" id="${cardId}-ftp">
                            ${buildDetailItem('SVN Repository', project.SVNLink, 'fas fa-code-branch', false, true)}
                            ${buildDetailItem('FTPS Server', project.FTPSLink, 'fas fa-server', false, true)}
                            ${buildDetailItem('FTPS Username', project.FTPSUserID, 'fas fa-user')}
                            ${buildDetailItem('FTPS Password', project.FTPSPwd, 'fas fa-key', true)}
                        </div>
                        
                        <!-- Database Tab -->
                        <div class="tab-pane" id="${cardId}-database">
                            ${buildDetailItem('Database Server', project.DBServer, 'fas fa-hdd')}
                            ${buildDetailItem('Database Name', project.DBName, 'fas fa-database')}
                            ${buildDetailItem('DB Username', project.DBUserID, 'fas fa-user-shield')}
                            ${buildDetailItem('DB Password', project.DBPwd, 'fas fa-lock', true)}
                        </div>
                    </div>
                </div>`;
        }

        function switchTab(cardId, tabName, buttonElement) {
            const card = $(`.project-card[data-project-id="${cardId}"]`);
            
            // Update tab buttons
            card.find('.tab-button').removeClass('active');
            $(buttonElement).addClass('active');
            
            // Update tab content
            card.find('.tab-pane').removeClass('active');
            card.find(`#${cardId}-${tabName}`).addClass('active');
        }

        function loadProjectDetails(projectIDs) {
            showLoading(true);
            hideEmptyState();

            $.ajax({
                type: "POST",
                url: "ProjectDetails.aspx/GetProjectDetails",
                data: JSON.stringify({ projectIDs: projectIDs && projectIDs.length > 0 ? projectIDs : null }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function(response) {
                    showLoading(false);
                    const projects = response.d;
                    
                    if (projects && projects.length > 0) {
                        displayProjects(projects);
                    } else {
                        showEmptyState();
                    }
                },
                error: function(xhr, status, error) {
                    showLoading(false);
                    console.error('Error loading project details:', error);
                    showErrorMessage('Failed to load project details. Please try again.');
                }
            });
        }

        function displayProjects(projects) {
            const container = $('#projectsGrid');
            container.empty();

            projects.forEach((project, index) => {
                const cardHtml = createProjectCard(project);
                const $card = $(cardHtml);
                
                // Add staggered animation delay
                $card.css({
                    opacity: 0,
                    transform: 'translateY(30px) scale(0.95)'
                });
                
                container.append($card);
                
                // Animate card in
                setTimeout(() => {
                    $card.css({
                        opacity: 1,
                        transform: 'translateY(0px) scale(1)',
                        transition: 'all 0.6s cubic-bezier(0.25, 0.8, 0.25, 1)'
                    });
                }, index * 100);
            });
        }

        function copyToClipboard(text, element) {
            if (!text || text === 'Not available') {
                showToast('No data to copy', 'warning');
                return;
            }

            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(text).then(function() {
                    showCopySuccess(element);
                    showToast('Copied to clipboard!');
                }).catch(function(err) {
                    console.error('Could not copy text: ', err);
                    fallbackCopyTextToClipboard(text, element);
                });
            } else {
                fallbackCopyTextToClipboard(text, element);
            }
        }

        function fallbackCopyTextToClipboard(text, element) {
            const textArea = document.createElement("textarea");
            textArea.value = text;
            textArea.style.position = "fixed";
            textArea.style.left = "-999999px";
            textArea.style.top = "-999999px";
            document.body.appendChild(textArea);
            textArea.focus();
            textArea.select();
            
            try {
                document.execCommand('copy');
                showCopySuccess(element);
                showToast('Copied to clipboard!');
            } catch (err) {
                console.error('Fallback: Oops, unable to copy', err);
                showToast('Failed to copy', 'error');
            }
            
            document.body.removeChild(textArea);
        }

        function showCopySuccess(element) {
            const $element = $(element);
            $element.addClass('copied');
            
            setTimeout(function() {
                $element.removeClass('copied');
            }, 1000);
        }

        function showToast(message, type = 'success') {
            const toast = $('#copyToast');
            const icon = type === 'success' ? 'fas fa-check-circle' : 'fas fa-exclamation-triangle';
            const bgColor = type === 'success' ? '#27ae60' : '#f39c12';
            
            toast.find('i').attr('class', icon);
            toast.find('span').text(message);
            toast.css('background', bgColor);
            
            toast.addClass('show');
            
            setTimeout(() => {
                toast.removeClass('show');
            }, 3000);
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

        function showEmptyState() {
            $('#emptyState').show();
        }

        function hideEmptyState() {
            $('#emptyState').hide();
        }

        function showErrorMessage(message) {
            showToast(message, 'error');
        }
    </script>
</asp:Content>