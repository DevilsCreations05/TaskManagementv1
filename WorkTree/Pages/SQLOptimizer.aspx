<%@ Page Title="SQL Procedure Optimizer" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="SQLOptimizer.aspx.cs" Inherits="WorkTree.Pages.SQLOptimizer" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>SQL Procedure Optimizer</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <link href="https://fonts.googleapis.com/css2?family=Georgia:wght@400;600;700&family=Courier+New:wght@400;600&display=swap" rel="stylesheet">
    <style>
        /* Classic Design Variables */
        :root {
            --classic-primary: #2c3e50;
            --classic-secondary: #34495e;
            --classic-accent: #3498db;
            --classic-success: #27ae60;
            --classic-warning: #f39c12;
            --classic-danger: #e74c3c;
            --classic-light: #ecf0f1;
            --classic-dark: #2c3e50;
            --classic-border: #bdc3c7;
            --classic-shadow: rgba(44, 62, 80, 0.1);
        }

        .sql-optimizer-container {
            padding: 20px;
            max-width: 1600px;
            margin: 0 auto;
            min-height: calc(100vh - 40px);
            background: #f8f9fa;
            font-family: 'Georgia', serif;
        }

        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding: 30px 40px;
            background: white;
            border: 2px solid var(--classic-border);
            border-radius: 8px;
            box-shadow: 0 4px 8px var(--classic-shadow);
        }

        .header-left {
            flex: 1;
        }

        .page-title {
            font-size: 3.5rem;
            font-weight: 700;
            color: var(--classic-primary);
            margin: 0 0 10px 0;
            font-family: 'Georgia', serif;
            letter-spacing: -1px;
        }

        .page-subtitle {
            font-size: 1.2rem;
            color: var(--classic-secondary);
            margin: 0;
            font-weight: 400;
            font-style: italic;
        }

        .header-right {
            display: flex;
            flex-direction: column;
            align-items: flex-end;
            gap: 15px;
        }

        .file-upload-section {
            background: var(--classic-light);
            border: 2px dashed var(--classic-border);
            border-radius: 8px;
            padding: 20px;
            text-align: center;
            transition: all 0.3s ease;
            min-width: 300px;
        }

        .file-upload-section:hover {
            border-color: var(--classic-accent);
            background: #e8f4fd;
        }

        .upload-title {
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--classic-primary);
            margin-bottom: 10px;
        }

        .upload-subtitle {
            font-size: 0.9rem;
            color: var(--classic-secondary);
            margin-bottom: 15px;
        }


        .file-input-wrapper {
            position: relative;
            display: inline-block;
        }

        .file-input {
            position: absolute;
            opacity: 0;
            width: 100%;
            height: 100%;
            cursor: pointer;
        }

        .classic-btn {
            font-family: 'Georgia', serif;
            font-weight: 600;
            padding: 12px 24px;
            border: 2px solid;
            border-radius: 6px;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
            font-size: 0.95rem;
        }

        .btn-primary {
            background: var(--classic-primary);
            color: white;
            border-color: var(--classic-primary);
        }

        .btn-primary:hover {
            background: var(--classic-secondary);
            border-color: var(--classic-secondary);
            transform: translateY(-1px);
        }

        .btn-secondary {
            background: var(--classic-danger);
            color: white;
            border-color: var(--classic-danger);
            margin-left: 10px;
        }

        .btn-secondary:hover {
            background: #c0392b;
            border-color: #c0392b;
            transform: translateY(-1px);
        }

        .main-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
            margin-bottom: 30px;
        }

        .editor-panel {
            background: white;
            border: 2px solid var(--classic-border);
            border-radius: 8px;
            box-shadow: 0 4px 8px var(--classic-shadow);
            overflow: hidden;
        }

        .editor-header {
            background: var(--classic-primary);
            color: white;
            padding: 20px 25px;
            font-weight: 600;
            font-size: 1.3rem;
            font-family: 'Georgia', serif;
            display: flex;
            align-items: center;
            gap: 12px;
            border-bottom: 2px solid var(--classic-secondary);
        }

        .editor-content {
            position: relative;
            height: 450px;
            display: flex;
            flex-direction: column;
        }

        .sql-textarea {
            width: 100%;
            height: 100%;
            border: none;
            padding: 25px;
            font-family: 'Courier New', monospace;
            font-size: 15px;
            line-height: 1.6;
            resize: none;
            outline: none;
            background: #fafafa;
            color: var(--classic-dark);
            border-radius: 0;
        }

        .sql-textarea:focus {
            background: white;
            box-shadow: inset 0 0 8px var(--classic-shadow);
        }

        .sql-textarea[readonly] {
            background: #f8f9fa;
            color: var(--classic-secondary);
        }

        .control-panel {
            background: white;
            border: 2px solid var(--classic-border);
            border-radius: 8px;
            padding: 25px;
            box-shadow: 0 4px 8px var(--classic-shadow);
            text-align: center;
            margin-bottom: 30px;
        }

        .control-title {
            font-size: 1.4rem;
            font-weight: 600;
            color: var(--classic-primary);
            margin-bottom: 20px;
            font-family: 'Georgia', serif;
        }

        .btn-large {
            padding: 18px 40px;
            font-size: 1.2rem;
            font-weight: 600;
            margin: 0 15px 15px 0;
            min-width: 200px;
        }

        .btn-success {
            background: var(--classic-success);
            color: white;
            border-color: var(--classic-success);
        }

        .btn-success:hover {
            background: #229954;
            border-color: #229954;
        }

        .btn-success:disabled {
            background: #95a5a6;
            border-color: #95a5a6;
            cursor: not-allowed;
            transform: none;
        }

        .btn-warning {
            background: var(--classic-warning);
            color: white;
            border-color: var(--classic-warning);
        }

        .btn-warning:hover {
            background: #d68910;
            border-color: #d68910;
        }

        /* Progress Popup Modal */
        .progress-modal {
            display: none;
            position: fixed;
            z-index: 9999;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(44, 62, 80, 0.8);
            backdrop-filter: blur(5px);
        }

        .progress-content {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: white;
            border: 3px solid var(--classic-primary);
            border-radius: 12px;
            padding: 40px;
            min-width: 500px;
            max-width: 600px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
        }

        .progress-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .progress-title {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--classic-primary);
            margin: 0 0 10px 0;
            font-family: 'Georgia', serif;
        }

        .progress-subtitle {
            font-size: 1rem;
            color: var(--classic-secondary);
            margin: 0;
        }

        .progress-steps {
            margin-bottom: 25px;
        }

        .progress-step {
            display: flex;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px solid var(--classic-light);
            transition: all 0.3s ease;
        }

        .progress-step:last-child {
            border-bottom: none;
        }

        .step-icon {
            width: 30px;
            height: 30px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .step-icon.pending {
            background: var(--classic-light);
            color: var(--classic-secondary);
            border: 2px solid var(--classic-border);
        }

        .step-icon.active {
            background: var(--classic-accent);
            color: white;
            border: 2px solid var(--classic-accent);
            animation: pulse 2s infinite;
        }

        .step-icon.completed {
            background: var(--classic-success);
            color: white;
            border: 2px solid var(--classic-success);
        }

        .step-text {
            flex: 1;
            font-size: 1rem;
            color: var(--classic-dark);
            font-weight: 500;
        }

        .step-text.active {
            color: var(--classic-accent);
            font-weight: 600;
        }

        .step-text.completed {
            color: var(--classic-success);
        }

        .progress-bar-container {
            background: var(--classic-light);
            border-radius: 8px;
            height: 12px;
            overflow: hidden;
            margin: 20px 0;
        }

        .progress-bar {
            background: linear-gradient(90deg, var(--classic-accent), var(--classic-success));
            height: 100%;
            border-radius: 8px;
            transition: width 0.5s ease;
            width: 0%;
        }

        .progress-percentage {
            text-align: center;
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--classic-primary);
            margin-top: 10px;
        }

        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.1); }
            100% { transform: scale(1); }
        }

        .optimization-stats {
            background: white;
            border: 2px solid var(--classic-border);
            border-radius: 8px;
            padding: 30px;
            box-shadow: 0 4px 8px var(--classic-shadow);
            display: none;
        }

        .stats-title {
            font-size: 1.6rem;
            font-weight: 600;
            color: var(--classic-primary);
            margin-bottom: 25px;
            text-align: center;
            font-family: 'Georgia', serif;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
        }

        .stat-card {
            background: var(--classic-light);
            padding: 20px;
            border-radius: 8px;
            text-align: center;
            border: 2px solid var(--classic-border);
            transition: all 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px var(--classic-shadow);
        }

        .stat-number {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--classic-primary);
            margin-bottom: 8px;
            font-family: 'Georgia', serif;
        }

        .stat-label {
            font-size: 1rem;
            color: var(--classic-secondary);
            font-weight: 500;
        }

        .file-info {
            background: #e8f5e8;
            border: 2px solid #c3e6c3;
            border-radius: 6px;
            padding: 12px;
            margin-top: 15px;
            display: none;
        }

        .file-info-text {
            color: #2d5016;
            font-weight: 500;
            font-size: 0.95rem;
        }

        .file-info-icon {
            color: var(--classic-success);
            margin-right: 8px;
        }

        /* Mobile Responsive */
        @media (max-width: 768px) {
            .sql-optimizer-container {
                padding: 15px;
            }

            .page-header {
                flex-direction: column;
                gap: 20px;
                padding: 20px;
            }

            .page-title {
                font-size: 2.5rem;
                text-align: center;
            }

            .page-subtitle {
                text-align: center;
            }

            .header-right {
                align-items: center;
                width: 100%;
            }

            .file-upload-section {
                min-width: 100%;
            }

            .main-content {
                grid-template-columns: 1fr;
                gap: 20px;
            }

            .editor-content {
                height: 300px;
            }

            .control-panel {
                padding: 20px;
            }

            .btn-large {
                width: 100%;
                margin: 10px 0;
                min-width: auto;
            }

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 15px;
            }

            .progress-content {
                min-width: 90%;
                padding: 30px 20px;
            }
        }

        @media (max-width: 480px) {
            .sql-optimizer-container {
                padding: 10px;
            }

            .page-title {
                font-size: 2rem;
            }

            .editor-content {
                height: 250px;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .progress-content {
                padding: 20px 15px;
            }
        }

        /* Dark mode support */
        body.dark {
            --classic-primary: #ecf0f1;
            --classic-secondary: #bdc3c7;
            --classic-accent: #5dade2;
            --classic-light: #34495e;
            --classic-dark: #ecf0f1;
            --classic-border: #5d6d7e;
            --classic-shadow: rgba(0, 0, 0, 0.3);
        }

        body.dark .sql-optimizer-container {
            background: #2c3e50;
            color: var(--classic-dark);
        }

        body.dark .page-header,
        body.dark .editor-panel,
        body.dark .control-panel,
        body.dark .optimization-stats,
        body.dark .progress-content {
            background: #34495e;
            border-color: var(--classic-border);
            color: var(--classic-dark);
        }

        body.dark .sql-textarea {
            background: #2c3e50;
            color: var(--classic-dark);
        }

        body.dark .sql-textarea:focus {
            background: #34495e;
        }

        body.dark .stat-card {
            background: #2c3e50;
            color: var(--classic-dark);
        }

        body.dark .file-upload-section {
            background: #2c3e50;
            border-color: var(--classic-border);
        }

        /* Loading animation */
        .loading-spinner {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 2px solid var(--classic-light);
            border-radius: 50%;
            border-top-color: var(--classic-accent);
            animation: spin 1s ease-in-out infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* Classic Utilities */
        .text-center { text-align: center; }
        .mb-0 { margin-bottom: 0; }
        .mt-10 { margin-top: 10px; }
        .fw-bold { font-weight: 600; }
        .text-muted { color: var(--classic-secondary); }
        
        /* Icon styles */
        .bx {
            font-size: 1.2em;
            vertical-align: middle;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="sql-optimizer-container">
        <!-- Classic Header Section -->
        <div class="page-header">
            <div class="header-left">
                <h1 class="page-title">SQL Optimizer</h1>
                <p class="page-subtitle">Professional SQL Script Optimization & Performance Enhancement</p>
            </div>
            <div class="header-right">
                <div class="file-upload-section">
                    <div class="upload-title">
                        <i class="bx bx-cloud-upload"></i> Import SQL File
                    </div>
                    <div class="upload-subtitle">
                        Drag & drop your .sql files here
                    </div>
                    <div class="file-input-wrapper">
                        <asp:FileUpload ID="fileUpload" runat="server" CssClass="file-input" 
                                       accept=".sql,.txt" onchange="handleFileSelect(this)" />
                        <button type="button" class="classic-btn btn-primary" onclick="document.getElementById('<%=fileUpload.ClientID%>').click();">
                            <i class="bx bx-upload"></i> Browse Files
                        </button>
                        <button type="button" class="classic-btn btn-secondary" onclick="clearFileInput();">
                            <i class="bx bx-x"></i> Clear
                        </button>
                    </div>
                    <div class="file-info" id="fileInfo">
                        <div class="file-info-text" id="fileInfoText">
                            <i class="bx bx-check-circle file-info-icon"></i>
                            <span id="fileInfoContent"></span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Progress Modal -->
        <div class="progress-modal" id="progressModal">
            <div class="progress-content">
                <div class="progress-header">
                    <h2 class="progress-title">Optimizing SQL Script</h2>
                    <p class="progress-subtitle">Please wait while we enhance your SQL performance...</p>
                </div>
                
                <div class="progress-steps" id="progressSteps">
                    <div class="progress-step">
                        <div class="step-icon pending" id="step1Icon">1</div>
                        <div class="step-text" id="step1Text">Parsing SQL Structure</div>
                    </div>
                    <div class="progress-step">
                        <div class="step-icon pending" id="step2Icon">2</div>
                        <div class="step-text" id="step2Text">Analyzing Query Patterns</div>
                    </div>
                    <div class="progress-step">
                        <div class="step-icon pending" id="step3Icon">3</div>
                        <div class="step-text" id="step3Text">Applying Optimizations</div>
                    </div>
                    <div class="progress-step">
                        <div class="step-icon pending" id="step4Icon">4</div>
                        <div class="step-text" id="step4Text">Validating Results</div>
                    </div>
                    <div class="progress-step">
                        <div class="step-icon pending" id="step5Icon">5</div>
                        <div class="step-text" id="step5Text">Generating Statistics</div>
                    </div>
                </div>
                
                <div class="progress-bar-container">
                    <div class="progress-bar" id="progressBar"></div>
                </div>
                <div class="progress-percentage" id="progressPercentage">0%</div>
            </div>
        </div>

        <!-- SQL Editor Section -->
        <div class="main-content">
            <!-- Original SQL Panel -->
            <div class="editor-panel">
                <div class="editor-header">
                    <i class="bx bx-edit"></i>
                    <span>Original SQL Script</span>
                </div>
                <div class="editor-content">
                    <asp:TextBox ID="txtOriginalSQL" runat="server" TextMode="MultiLine" 
                               CssClass="sql-textarea" placeholder="Enter your SQL script here or import from file...

Example:
SELECT * FROM Orders 
WHERE DATEDIFF(day, OrderDate, '2024-01-01') = 0;"></asp:TextBox>
                </div>
            </div>

            <!-- Optimized SQL Panel -->
            <div class="editor-panel">
                <div class="editor-header">
                    <i class="bx bx-code-alt"></i>
                    <span>Optimized SQL Script</span>
                </div>
                <div class="editor-content">
                    <asp:TextBox ID="txtOptimizedSQL" runat="server" TextMode="MultiLine" 
                               CssClass="sql-textarea" ReadOnly="true" placeholder="Your optimized SQL script will appear here after processing...

The optimizer will:
• Convert DATEDIFF functions to efficient date comparisons
• Optimize ISNULL and COALESCE usage
• Convert implicit JOINs to explicit ones
• Remove unnecessary functions from WHERE clauses
• And much more..."></asp:TextBox>
                </div>
            </div>
        </div>

        <!-- Control Panel -->
        <div class="control-panel">
            <h3 class="control-title">SQL Optimization Controls</h3>
            <asp:Button ID="btnOptimize" runat="server" CssClass="classic-btn btn-success btn-large" Text="🚀 Optimize SQL Script" 
                       OnClick="btnOptimize_Click" OnClientClick="return startOptimization();" />
            <button type="button" class="classic-btn btn-warning btn-large" onclick="copyOptimizedSQL();">
                <i class="bx bx-copy"></i> Copy Optimized SQL
            </button>
        </div>

        <!-- Optimization Statistics -->
        <div class="optimization-stats" id="optimizationStats">
            <h3 class="stats-title">
                <i class="bx bx-bar-chart-alt-2"></i> Optimization Results & Statistics
            </h3>
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-number" id="statBlocks">0</div>
                    <div class="stat-label">SQL Blocks Processed</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number" id="statOptimizations">0</div>
                    <div class="stat-label">Total Optimizations</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number" id="statDateDiff">0</div>
                    <div class="stat-label">DATEDIFF Optimizations</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number" id="statIsNull">0</div>
                    <div class="stat-label">ISNULL Optimizations</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number" id="statJoin">0</div>
                    <div class="stat-label">JOIN Optimizations</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number" id="statWhere">0</div>
                    <div class="stat-label">WHERE Optimizations</div>
                </div>
            </div>
        </div>
    </div>

    <script>
        let optimizationInProgress = false;
        
        // File upload handling
        function handleFileSelect(input) {
            const file = input.files[0];
            if (file) {
                const fileInfo = document.getElementById('fileInfo');
                const fileInfoContent = document.getElementById('fileInfoContent');
                
                fileInfoContent.textContent = `${file.name} (${formatFileSize(file.size)})`;
                fileInfo.style.display = 'block';
                
                // Read file content
                const reader = new FileReader();
                reader.onload = function(e) {
                    document.getElementById('<%=txtOriginalSQL.ClientID%>').value = e.target.result;
                    
                    // Show success message
                    Swal.fire({
                        title: 'File Loaded Successfully!',
                        text: `${file.name} has been imported into the editor.`,
                        icon: 'success',
                        timer: 2000,
                        showConfirmButton: false
                    });
                };
                reader.readAsText(file);
            }
        }
        
        function clearFileInput() {
            document.getElementById('<%=fileUpload.ClientID%>').value = '';
            document.getElementById('<%=txtOriginalSQL.ClientID%>').value = '';
            document.getElementById('<%=txtOptimizedSQL.ClientID%>').value = '';
            document.getElementById('fileInfo').style.display = 'none';
            hideOptimizationStats();
            localStorage.removeItem('sqlOptimizer_originalSQL');
        }
        
        function formatFileSize(bytes) {
            if (bytes === 0) return '0 Bytes';
            const k = 1024;
            const sizes = ['Bytes', 'KB', 'MB', 'GB'];
            const i = Math.floor(Math.log(bytes) / Math.log(k));
            return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
        }
        
        // Drag and drop functionality
        const uploadSection = document.querySelector('.file-upload-section');
        
        if (uploadSection) {
            uploadSection.addEventListener('dragover', function(e) {
                e.preventDefault();
                this.style.borderColor = 'var(--classic-accent)';
                this.style.background = '#e8f4fd';
            });
            
            uploadSection.addEventListener('dragleave', function(e) {
                e.preventDefault();
                this.style.borderColor = 'var(--classic-border)';
                this.style.background = 'var(--classic-light)';
            });
            
            uploadSection.addEventListener('drop', function(e) {
                e.preventDefault();
                this.style.borderColor = 'var(--classic-border)';
                this.style.background = 'var(--classic-light)';
                
                const files = e.dataTransfer.files;
                if (files.length > 0) {
                    const fileInput = document.getElementById('<%=fileUpload.ClientID%>');
                    fileInput.files = files;
                    handleFileSelect(fileInput);
                }
            });
        }
        
        // Optimization process
        function startOptimization() {
            const originalSQL = document.getElementById('<%=txtOriginalSQL.ClientID%>').value.trim();
            
            if (!originalSQL) {
                Swal.fire({
                    title: 'No SQL Script Provided',
                    text: 'Please enter a SQL script in the editor or import a file to optimize.',
                    icon: 'warning',
                    confirmButtonColor: 'var(--classic-warning)',
                    customClass: {
                        popup: 'classic-popup'
                    }
                });
                return false;
            }
            
            if (optimizationInProgress) {
                return false;
            }
            
            optimizationInProgress = true;
            showProgressModal();
            simulateDetailedProgress();
            
            // Auto-hide progress after 15 seconds as a safety measure
            setTimeout(function() {
                if (optimizationInProgress) {
                    console.log('Optimization taking too long, forcing hide progress');
                    hideProgressModal();
                }
            }, 15000);
            
            return true;
        }
        
        function showProgressModal() {
            document.getElementById('progressModal').style.display = 'block';
            const optimizeBtn = document.getElementById('<%=btnOptimize.ClientID%>');
            optimizeBtn.value = '⏳ Processing...';
            optimizeBtn.disabled = true;
            
            // Reset all steps to pending
            for (let i = 1; i <= 5; i++) {
                const icon = document.getElementById(`step${i}Icon`);
                const text = document.getElementById(`step${i}Text`);
                icon.className = 'step-icon pending';
                text.className = 'step-text';
            }
            
            // Reset progress bar
            document.getElementById('progressBar').style.width = '0%';
            document.getElementById('progressPercentage').textContent = '0%';
        }
        
        function hideProgressModal() {
            document.getElementById('progressModal').style.display = 'none';
            const optimizeBtn = document.getElementById('<%=btnOptimize.ClientID%>');
            optimizeBtn.value = '🚀 Optimize SQL Script';
            optimizeBtn.disabled = false;
            optimizationInProgress = false;
        }
        
        function simulateDetailedProgress() {
            const progressBar = document.getElementById('progressBar');
            const progressPercentage = document.getElementById('progressPercentage');
            
            const steps = [
                { 
                    stepNum: 1, 
                    progress: 20, 
                    title: 'Parsing SQL Structure',
                    details: [
                        'Tokenizing SQL statements...',
                        'Identifying query blocks...',
                        'Validating syntax structure...'
                    ]
                },
                { 
                    stepNum: 2, 
                    progress: 40, 
                    title: 'Analyzing Query Patterns',
                    details: [
                        'Scanning for DATEDIFF functions...',
                        'Detecting ISNULL patterns...',
                        'Identifying JOIN opportunities...'
                    ]
                },
                { 
                    stepNum: 3, 
                    progress: 60, 
                    title: 'Applying Optimizations',
                    details: [
                        'Converting date functions...',
                        'Optimizing null checks...',
                        'Restructuring JOIN clauses...'
                    ]
                },
                { 
                    stepNum: 4, 
                    progress: 80, 
                    title: 'Validating Results',
                    details: [
                        'Checking syntax integrity...',
                        'Verifying logical equivalence...',
                        'Testing performance improvements...'
                    ]
                },
                { 
                    stepNum: 5, 
                    progress: 100, 
                    title: 'Generating Statistics',
                    details: [
                        'Counting applied optimizations...',
                        'Calculating performance metrics...',
                        'Preparing final report...'
                    ]
                }
            ];
            
            let currentStep = 0;
            
            const updateStep = () => {
                if (currentStep < steps.length) {
                    const step = steps[currentStep];
                    
                    // Mark current step as active
                    const stepIcon = document.getElementById(`step${step.stepNum}Icon`);
                    const stepText = document.getElementById(`step${step.stepNum}Text`);
                    
                    stepIcon.className = 'step-icon active';
                    stepText.className = 'step-text active';
                    
                    // Update progress bar
                    progressBar.style.width = step.progress + '%';
                    progressPercentage.textContent = step.progress + '%';
                    
                    // Simulate sub-steps
                    let detailIndex = 0;
                    const updateDetails = () => {
                        if (detailIndex < step.details.length) {
                            console.log(`${step.title}: ${step.details[detailIndex]}`);
                            detailIndex++;
                            setTimeout(updateDetails, 300);
                        } else {
                            // Mark step as completed
                            stepIcon.className = 'step-icon completed';
                            stepIcon.innerHTML = '✓';
                            stepText.className = 'step-text completed';
                            
                            currentStep++;
                            setTimeout(updateStep, 500);
                        }
                    };
                    
                    setTimeout(updateDetails, 200);
                }
            };
            
            updateStep();
        }
        
        function showOptimizationStats(stats) {
            try {
                console.log('Showing optimization stats:', stats);
                
                // Update statistics with animation
                const statElements = [
                    { id: 'statBlocks', value: stats.blocks || stats.blocksProcessed || 0 },
                    { id: 'statOptimizations', value: stats.optimizations || stats.totalOptimizations || 0 },
                    { id: 'statDateDiff', value: stats.dateDiffOptimizations || 0 },
                    { id: 'statIsNull', value: stats.isNullOptimizations || 0 },
                    { id: 'statJoin', value: stats.joinOptimizations || 0 },
                    { id: 'statWhere', value: stats.whereClauseOptimizations || 0 }
                ];
                
                statElements.forEach((stat, index) => {
                    setTimeout(() => {
                        animateStatNumber(stat.id, stat.value);
                    }, index * 200);
                });
                
                // Show stats panel with fade-in effect
                const statsPanel = document.getElementById('optimizationStats');
                statsPanel.style.display = 'block';
                statsPanel.style.opacity = '0';
                
                setTimeout(() => {
                    statsPanel.style.transition = 'opacity 0.5s ease';
                    statsPanel.style.opacity = '1';
                }, 100);
                
                // Ensure the optimized SQL textarea is visible and has content
                const optimizedTextarea = document.getElementById('<%=txtOptimizedSQL.ClientID%>');
                if (optimizedTextarea) {
                    console.log('Optimized textarea found, content length:', optimizedTextarea.value.length);
                    if (optimizedTextarea.value.trim() === '') {
                        console.warn('Optimized textarea is empty!');
                    }
                    
                    // Highlight the optimized textarea briefly
                    optimizedTextarea.style.border = '3px solid var(--classic-success)';
                    setTimeout(() => {
                        optimizedTextarea.style.border = 'none';
                    }, 2000);
                }
            } catch (error) {
                console.error('Error showing optimization stats:', error);
            }
        }
        
        function animateStatNumber(elementId, targetValue) {
            const element = document.getElementById(elementId);
            const startValue = 0;
            const duration = 1000;
            const startTime = performance.now();
            
            function updateNumber(currentTime) {
                const elapsed = currentTime - startTime;
                const progress = Math.min(elapsed / duration, 1);
                const currentValue = Math.floor(startValue + (targetValue - startValue) * progress);
                
                element.textContent = currentValue;
                
                if (progress < 1) {
                    requestAnimationFrame(updateNumber);
                }
            }
            
            requestAnimationFrame(updateNumber);
        }
        
        function hideOptimizationStats() {
            const statsPanel = document.getElementById('optimizationStats');
            statsPanel.style.transition = 'opacity 0.3s ease';
            statsPanel.style.opacity = '0';
            setTimeout(() => {
                statsPanel.style.display = 'none';
            }, 300);
        }
        
        function copyOptimizedSQL() {
            const optimizedSQL = document.getElementById('<%=txtOptimizedSQL.ClientID%>').value;
            
            if (!optimizedSQL.trim()) {
                Swal.fire({
                    title: 'No Optimized SQL Available',
                    text: 'Please run the SQL optimization process first to generate optimized code.',
                    icon: 'info',
                    confirmButtonColor: 'var(--classic-accent)',
                    customClass: {
                        popup: 'classic-popup'
                    }
                });
                return;
            }
            
            navigator.clipboard.writeText(optimizedSQL).then(function() {
                Swal.fire({
                    title: 'Successfully Copied!',
                    text: 'The optimized SQL script has been copied to your clipboard.',
                    icon: 'success',
                    timer: 2500,
                    showConfirmButton: false,
                    customClass: {
                        popup: 'classic-popup'
                    }
                });
                
                // Visual feedback on the button
                const copyBtn = event.target.closest('button');
                const originalText = copyBtn.innerHTML;
                copyBtn.innerHTML = '<i class="bx bx-check"></i> Copied!';
                copyBtn.style.background = 'var(--classic-success)';
                
                setTimeout(() => {
                    copyBtn.innerHTML = originalText;
                    copyBtn.style.background = 'var(--classic-warning)';
                }, 2000);
                
            }).catch(function(err) {
                console.error('Could not copy text: ', err);
                Swal.fire({
                    title: 'Copy Operation Failed',
                    text: 'Unable to copy to clipboard. Please select the text manually and copy using Ctrl+C.',
                    icon: 'error',
                    confirmButtonColor: 'var(--classic-danger)',
                    customClass: {
                        popup: 'classic-popup'
                    }
                });
            });
        }
        
        // Function to ensure optimized SQL is displayed
        function ensureOptimizedSQLDisplay() {
            const optimizedTextarea = document.getElementById('<%=txtOptimizedSQL.ClientID%>');
            if (optimizedTextarea && optimizedTextarea.value.trim() !== '') {
                console.log('Optimized SQL content:', optimizedTextarea.value.substring(0, 100) + '...');
                
                // Scroll the optimized panel into view
                optimizedTextarea.scrollIntoView({ behavior: 'smooth', block: 'center' });
                
                // Add a subtle highlight animation
                optimizedTextarea.style.boxShadow = '0 0 20px var(--classic-success)';
                setTimeout(() => {
                    optimizedTextarea.style.transition = 'box-shadow 1s ease';
                    optimizedTextarea.style.boxShadow = 'none';
                }, 3000);
            } else {
                console.log('No optimized SQL content found');
            }
        }
        
        // Page initialization
        document.addEventListener('DOMContentLoaded', function() {
            console.log('SQL Optimizer initialized with classic design');
            
            // Initialize textareas
            const textareas = document.querySelectorAll('.sql-textarea');
            textareas.forEach(textarea => {
                // Add line numbers (visual enhancement)
                textarea.addEventListener('scroll', syncLineNumbers);
                textarea.addEventListener('input', function() {
                    // Auto-save to localStorage
                    if (this.id.includes('Original')) {
                        localStorage.setItem('sqlOptimizer_originalSQL', this.value);
                    }
                });
            });
            
            // Restore saved SQL from localStorage
            const savedSQL = localStorage.getItem('sqlOptimizer_originalSQL');
            if (savedSQL) {
                const originalTextarea = document.getElementById('<%=txtOriginalSQL.ClientID%>');
                if (originalTextarea && !originalTextarea.value.trim()) {
                    originalTextarea.value = savedSQL;
                }
            }
            
            // Add keyboard shortcuts
            document.addEventListener('keydown', function(e) {
                // Ctrl+Enter to optimize
                if (e.ctrlKey && e.key === 'Enter') {
                    e.preventDefault();
                    document.getElementById('<%=btnOptimize.ClientID%>').click();
                }
                
                // Ctrl+Shift+C to copy optimized SQL
                if (e.ctrlKey && e.shiftKey && e.key === 'C') {
                    e.preventDefault();
                    copyOptimizedSQL();
                }
            });
            
            // Show keyboard shortcuts hint
            setTimeout(() => {
                console.log('💡 Keyboard shortcuts: Ctrl+Enter (Optimize), Ctrl+Shift+C (Copy)');
            }, 2000);
            
            // Debug: Log textarea elements
            console.log('Original SQL textarea:', document.getElementById('<%=txtOriginalSQL.ClientID%>'));
            console.log('Optimized SQL textarea:', document.getElementById('<%=txtOptimizedSQL.ClientID%>'));
        });
        
        function syncLineNumbers() {
            // Placeholder for line number synchronization
            // This could be enhanced with actual line numbers
        }
    </script></asp:Content>
