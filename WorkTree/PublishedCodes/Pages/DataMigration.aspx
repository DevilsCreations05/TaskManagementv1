<%@ Page Title="Data Migration" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="DataMigration.aspx.cs" Inherits="WorkTree.Pages.DataMigration" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="../Styles/select2.min.css" rel="stylesheet" />
    <link href="../Libs/fontawesome/css/all.min.css" rel="stylesheet" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        /* Toast Notification Styles */
        .toast-container {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 9999;
            max-width: 400px;
        }
        
        .toast {
            display: none;
            margin-bottom: 10px;
            padding: 15px 20px;
            border-radius: 6px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            animation: slideInRight 0.3s ease-out;
            position: relative;
            min-width: 300px;
        }
        
        .toast.show {
            display: block;
        }
        
        .toast-success {
            background: linear-gradient(135deg, #28a745, #20c997);
            color: white;
            border-left: 4px solid #155724;
        }
        
        .toast-error {
            background: linear-gradient(135deg, #dc3545, #e74c3c);
            color: white;
            border-left: 4px solid #721c24;
        }
        
        .toast-warning {
            background: linear-gradient(135deg, #ffc107, #f39c12);
            color: #212529;
            border-left: 4px solid #856404;
        }
        
        .toast-info {
            background: linear-gradient(135deg, #17a2b8, #3498db);
            color: white;
            border-left: 4px solid #0c5460;
        }
        
        .toast-icon {
            float: left;
            margin-right: 10px;
            font-size: 18px;
            margin-top: 2px;
        }
        
        .toast-content {
            margin-left: 30px;
        }
        
        .toast-title {
            font-weight: bold;
            margin-bottom: 5px;
        }
        
        .toast-close {
            position: absolute;
            top: 10px;
            right: 15px;
            background: none;
            border: none;
            color: inherit;
            font-size: 18px;
            cursor: pointer;
            opacity: 0.7;
        }
        
        .toast-close:hover {
            opacity: 1;
        }
        
        @keyframes slideInRight {
            from {
                transform: translateX(100%);
                opacity: 0;
            }
            to {
                transform: translateX(0);
                opacity: 1;
            }
        }
        
        @keyframes slideOutRight {
            from {
                transform: translateX(0);
                opacity: 1;
            }
            to {
                transform: translateX(100%);
                opacity: 0;
            }
        }
        
        /* Responsive Layout */
        .migration-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 15px;
            margin-top: 5%;
        }
        
        .page-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px 0;
            margin-bottom: 30px;
            border-radius: 10px;
            text-align: center;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        
        .page-header h2 {
            margin: 0;
            font-size: 2.5rem;
            font-weight: 300;
        }
        
        .page-header p {
            margin: 10px 0 0;
            opacity: 0.9;
            font-size: 1.1rem;
        }
        
        /* Connection Panels */
        .connection-panel {
            background: white;
            border: 1px solid #e0e6ed;
            border-radius: 12px;
            padding: 25px;
            margin-bottom: 25px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08);
            transition: all 0.3s ease;
        }
        
        .connection-panel:hover {
            box-shadow: 0 4px 20px rgba(0,0,0,0.12);
            transform: translateY(-2px);
        }
        
        .panel-header {
            display: flex;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid #f8f9fa;
        }
        
        .panel-icon {
            font-size: 24px;
            margin-right: 12px;
            padding: 10px;
            border-radius: 50%;
            width: 44px;
            height: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .sql-server-icon {
            background: linear-gradient(135deg, #0078d4, #106ebe);
            color: white;
        }
        
        .postgresql-icon {
            background: linear-gradient(135deg, #336791, #2d5985);
            color: white;
        }
        
        .table-icon {
            background: linear-gradient(135deg, #28a745, #20c997);
            color: white;
        }
        
        .migration-icon {
            background: linear-gradient(135deg, #ffc107, #f39c12);
            color: #212529;
        }
        
        .panel-title {
            font-size: 1.4rem;
            font-weight: 600;
            color: #2c3e50;
            margin: 0;
        }
        
        /* Form Controls */
        .form-group {
            margin-bottom: 20px;
            position: relative;
        }
        
        .form-label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #495057;
            font-size: 0.95rem;
        }
        
        .form-control {
            width: 100%;
            padding: 12px 16px;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            background: #fafbfc;
        }
        
        .form-control:focus {
            outline: none;
            border-color: #007bff;
            background: white;
            box-shadow: 0 0 0 3px rgba(0,123,255,0.1);
        }
        
        .form-control.error {
            border-color: #dc3545;
            background: #fff5f5;
        }
        
        .validation-error {
            color: #dc3545;
            font-size: 0.875rem;
            margin-top: 5px;
            display: none;
        }
        
        .validation-error.show {
            display: block;
        }
        
        /* Buttons */
        .btn {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.3s ease;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            position: relative;
            overflow: hidden;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
        }
        
        .btn:active {
            transform: translateY(0);
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #007bff, #0056b3);
            color: white;
        }
        
        .btn-success {
            background: linear-gradient(135deg, #28a745, #20c997);
            color: white;
        }
        
        .btn-secondary {
            background: linear-gradient(135deg, #6c757d, #5a6268);
            color: white;
        }
        
        .btn:disabled {
            opacity: 0.6;
            cursor: not-allowed;
            transform: none !important;
            box-shadow: none !important;
        }
        
        /* Progress Bar */
        .progress-container {
            margin-top: 25px;
            padding: 20px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }
        
        .progress {
            width: 100%;
            height: 30px;
            background: #e9ecef;
            border-radius: 15px;
            overflow: hidden;
            position: relative;
        }
        
        .progress-bar {
            height: 100%;
            background: linear-gradient(90deg, #007bff, #0056b3);
            transition: width 0.6s ease;
            border-radius: 15px;
            position: relative;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
        }
        
        .progress-text {
            margin-top: 15px;
            font-weight: 500;
            color: #495057;
            text-align: center;
        }
        
        /* Checkboxes */
        .checkbox-group {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            margin: 20px 0;
        }
        
        .custom-checkbox {
            display: flex;
            align-items: center;
            cursor: pointer;
            user-select: none;
        }
        
        .custom-checkbox input[type="checkbox"] {
            display: none;
        }
        
        .checkbox-mark {
            width: 20px;
            height: 20px;
            border: 2px solid #dee2e6;
            border-radius: 4px;
            margin-right: 10px;
            position: relative;
            transition: all 0.3s ease;
        }
        
        .custom-checkbox input[type="checkbox"]:checked + .checkbox-mark {
            background: linear-gradient(135deg, #007bff, #0056b3);
            border-color: #007bff;
        }
        
        .custom-checkbox input[type="checkbox"]:checked + .checkbox-mark:after {
            content: '✓';
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            color: white;
            font-weight: bold;
            font-size: 12px;
        }
        
        /* Responsive Design */
        @media (max-width: 768px) {
            .migration-container {
                padding: 10px;
            }
            
            .page-header {
                padding: 20px 15px;
                margin-bottom: 20px;
            }
            
            .page-header h2 {
                font-size: 2rem;
            }
            
            .connection-panel {
                padding: 20px 15px;
                margin-bottom: 20px;
            }
            
            .panel-header {
                flex-direction: column;
                text-align: center;
            }
            
            .panel-icon {
                margin-right: 0;
                margin-bottom: 10px;
            }
            
            .btn {
                width: 100%;
                margin-bottom: 10px;
            }
            
            .toast-container {
                left: 10px;
                right: 10px;
                max-width: none;
            }
            
            .toast {
                min-width: auto;
            }
        }
        
        @media (max-width: 576px) {
            .checkbox-group {
                flex-direction: column;
            }
            
            .form-control {
                padding: 10px 12px;
            }
        }
        
        /* Select2 Customization */
        .select2-container {
            max-width: 400px !important;
            margin-bottom: 10px;
        }
        
        .select2-container--default .select2-selection--single {
            height: 48px;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            background: #fafbfc;
        }
        
        .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 44px;
            padding-left: 16px;
            color: #495057;
        }
        
        .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 44px;
            right: 16px;
        }
        
        .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: #007bff;
            box-shadow: 0 0 0 3px rgba(0,123,255,0.1);
        }
        
        .select2-dropdown {
            border: 2px solid #007bff;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        
        .select2-container--default .select2-results__option--highlighted[aria-selected] {
            background-color: #007bff;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <!-- Toast Container -->
    <div class="toast-container" id="toastContainer"></div>
    
    <div class="migration-container" st>
        <!-- Page Header -->
        <div class="page-header">
            <h2><i class="fas fa-exchange-alt"></i> Data Migration Tool</h2>
            <p>Transfer data seamlessly from SQL Server to PostgreSQL</p>
        </div>
                
        <!-- SQL Server Connection Panel -->
        <div class="connection-panel">
            <div class="panel-header">
                <div class="panel-icon sql-server-icon">
                    <i class="fas fa-database"></i>
                </div>
                <h4 class="panel-title">SQL Server Connection</h4>
            </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label"><i class="fas fa-server"></i> Server:</label>
                                <asp:TextBox ID="txtSqlServer" runat="server" CssClass="form-control" placeholder="localhost\\SQLEXPRESS"></asp:TextBox>
                                <div class="validation-error" id="<%= txtSqlServer.ClientID %>Error"></div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label>Database:</label>
                                <asp:TextBox ID="txtSqlDatabase" runat="server" CssClass="form-control" placeholder="YourDatabase"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label>Username:</label>
                                <asp:TextBox ID="txtSqlUsername" runat="server" CssClass="form-control" placeholder="sa"></asp:TextBox>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label>Password:</label>
                                <asp:TextBox ID="txtSqlPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="password"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="form-group">
                        <asp:UpdatePanel ID="UpdatePanelSql" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <asp:Button ID="btnTestSqlConnection" runat="server" Text="Test SQL Connection" 
                                    CssClass="btn btn-primary" OnClick="btnTestSqlConnection_Click" 
                                    OnClientClick="return validateSqlConnection();" CausesValidation="false" />
                            </ContentTemplate>
                        </asp:UpdatePanel>
                        <small class="text-muted d-block mt-2">
                            <i class="fas fa-info-circle"></i> Leave username/password empty for Windows Authentication
                        </small>
                    </div>
                </div>

                <!-- PostgreSQL Connection Panel -->
                <div class="connection-panel">
                    <h4>PostgreSQL Connection</h4>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label>Host:</label>
                                <asp:TextBox ID="txtPgHost" runat="server" CssClass="form-control" placeholder="localhost"></asp:TextBox>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label>Port:</label>
                                <asp:TextBox ID="txtPgPort" runat="server" CssClass="form-control" Text="5432" placeholder="5432"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4">
                            <div class="form-group">
                                <label>Database:</label>
                                <asp:TextBox ID="txtPgDatabase" runat="server" CssClass="form-control" placeholder="postgres"></asp:TextBox>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="form-group">
                                <label>Username:</label>
                                <asp:TextBox ID="txtPgUsername" runat="server" CssClass="form-control" placeholder="postgres"></asp:TextBox>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="form-group">
                                <label>Password:</label>
                                <asp:TextBox ID="txtPgPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="password"></asp:TextBox>
                            </div>
                        </div>
                    </div>
                    <div class="form-group">
                        <asp:UpdatePanel ID="UpdatePanelPg" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <asp:Button ID="btnTestPgConnection" runat="server" Text="Test PostgreSQL Connection" 
                                    CssClass="btn btn-primary" OnClick="btnTestPgConnection_Click" 
                                    OnClientClick="return validatePgConnection();" CausesValidation="false" />
                            </ContentTemplate>
                        </asp:UpdatePanel>
                    </div>
                </div>

                <!-- Table Selection Panel -->
                <div class="connection-panel">
                    <div class="panel-header">
                        <div class="panel-icon table-icon">
                            <i class="fas fa-table"></i>
                        </div>
                        <h4 class="panel-title">Table Selection</h4>
                    </div>
                    
                    <asp:UpdatePanel ID="UpdatePanelTables" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="form-group">
                                <label class="form-label"><i class="fas fa-list"></i> Select Table:</label>
                                <asp:DropDownList ID="ddlTables" runat="server" CssClass="form-control select2-dropdown">
                                    <asp:ListItem Value="">-- Select Table --</asp:ListItem>
                                </asp:DropDownList>
                                <div class="validation-error" id="<%= ddlTables.ClientID %>Error"></div>
                            </div>
                            
                            <div class="form-group">
                                <asp:Button ID="btnLoadTables" runat="server" Text="Load Tables" 
                                    CssClass="btn btn-secondary" OnClick="btnLoadTables_Click" 
                                    OnClientClick="return validateSqlConnection();" CausesValidation="false" />
                                <small class="text-muted d-block mt-2">
                                    <i class="fas fa-info-circle"></i> Test SQL Server connection first, then load available tables
                                </small>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>

                <!-- Migration Controls -->
                <div class="connection-panel">
                    <h4>Migration Controls</h4>
                    <div class="form-group">
                        <asp:CheckBox ID="chkCreateTable" runat="server" Text="Create table if not exists" Checked="true" />
                    </div>
                    <div class="form-group">
                        <asp:CheckBox ID="chkTruncateTable" runat="server" Text="Truncate existing table before migration" />
                    </div>
                    <div class="form-group">
                        <asp:UpdatePanel ID="UpdatePanelMigration" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <asp:Button ID="btnStartMigration" runat="server" Text="🚀 Start Migration" 
                                    CssClass="btn btn-success" OnClick="btnStartMigration_Click" 
                                    OnClientClick="return validateMigration();" CausesValidation="false" />
                            </ContentTemplate>
                        </asp:UpdatePanel>
                    </div>
                </div>

                <!-- Progress Panel -->
                <div class="progress-container" id="progressContainer" style="display: none;">
                    <h4>Migration Progress</h4>
                    <div class="progress">
                        <div class="progress-bar" id="progressBar" role="progressbar" style="width: 0%;">0%</div>
                    </div>
                    <div id="progressText" style="margin-top: 10px;">Ready to start migration...</div>
                    <asp:UpdatePanel ID="UpdatePanel1" runat="server">
                        <ContentTemplate>
                            <asp:Timer ID="Timer1" runat="server" Interval="1000" OnTick="Timer1_Tick" Enabled="false"></asp:Timer>
                            <asp:Label ID="lblProgress" runat="server" CssClass="progress-text"></asp:Label>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>

                <!-- Messages Panel -->
                <div id="messagesPanel">
                    <asp:Label ID="lblMessage" runat="server" CssClass="error-message" Visible="false"></asp:Label>
                    <asp:Label ID="lblSuccess" runat="server" CssClass="success-message" Visible="false"></asp:Label>
                </div>
            </div>
        </div>
    </div>

    <!-- Load jQuery first -->
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <!-- Then load Select2 -->
    <script src="../Scripts/select2.min.js"></script>
    <script type="text/javascript">
        // Toast Notification System
        function showToast(type, title, message, duration = 5000) {
            try {
                // Ensure toast container exists
                let toastContainer = document.getElementById('toastContainer');
                if (!toastContainer) {
                    console.warn('Toast container not found, creating one...');
                    toastContainer = document.createElement('div');
                    toastContainer.id = 'toastContainer';
                    toastContainer.className = 'toast-container';
                    document.body.appendChild(toastContainer);
                }
                
                const toastId = 'toast_' + Date.now();
                
                const icons = {
                    'success': 'fas fa-check-circle',
                    'error': 'fas fa-exclamation-circle', 
                    'warning': 'fas fa-exclamation-triangle',
                    'info': 'fas fa-info-circle'
                };
                
                const toast = document.createElement('div');
                toast.id = toastId;
                toast.className = `toast toast-${type}`;
                toast.innerHTML = `
                    <i class="toast-icon ${icons[type]}"></i>
                    <div class="toast-content">
                        <div class="toast-title">${title}</div>
                        <div class="toast-message">${message}</div>
                    </div>
                    <button class="toast-close" onclick="hideToast('${toastId}')">&times;</button>
                `;
                
                toastContainer.appendChild(toast);
                
                // Show toast with animation
                setTimeout(() => {
                    toast.classList.add('show');
                }, 100);
                
                // Auto hide
                if (duration > 0) {
                    setTimeout(() => {
                        hideToast(toastId);
                    }, duration);
                }
            } catch (error) {
                console.error('Error showing toast:', error);
                // Fallback to alert if toast system fails
                alert(`${type.toUpperCase()}: ${title}\n${message}`);
            }
        }
        
        function hideToast(toastId) {
            try {
                const toast = document.getElementById(toastId);
                if (toast) {
                    toast.style.animation = 'slideOutRight 0.3s ease-out';
                    setTimeout(() => {
                        if (toast && toast.parentNode) {
                            toast.remove();
                        }
                    }, 300);
                }
            } catch (error) {
                console.error('Error hiding toast:', error);
            }
        }
        
        // Client-side Validation
        function validateField(fieldId, value, errorMsg) {
            const field = document.getElementById(fieldId);
            const errorDiv = document.getElementById(fieldId + 'Error');
            
            if (!value || value.trim() === '') {
                field.classList.add('error');
                if (errorDiv) {
                    errorDiv.textContent = errorMsg;
                    errorDiv.classList.add('show');
                }
                return false;
            } else {
                field.classList.remove('error');
                if (errorDiv) {
                    errorDiv.classList.remove('show');
                }
                return true;
            }
        }
        
        function validateSqlConnection() {
            let isValid = true;
            
            const server = document.getElementById('<%= txtSqlServer.ClientID %>').value;
            const database = document.getElementById('<%= txtSqlDatabase.ClientID %>').value;
            
            if (!validateField('<%= txtSqlServer.ClientID %>', server, 'Server name is required')) {
                isValid = false;
            }
            
            if (!validateField('<%= txtSqlDatabase.ClientID %>', database, 'Database name is required')) {
                isValid = false;
            }
            
            if (!isValid) {
                showToast('error', 'Validation Error', 'Please fill in all required SQL Server connection fields.');
            }
            
            return isValid;
        }
        
        function validatePgConnection() {
            let isValid = true;
            
            const host = document.getElementById('<%= txtPgHost.ClientID %>').value;
            const port = document.getElementById('<%= txtPgPort.ClientID %>').value;
            const database = document.getElementById('<%= txtPgDatabase.ClientID %>').value;
            const username = document.getElementById('<%= txtPgUsername.ClientID %>').value;
            const password = document.getElementById('<%= txtPgPassword.ClientID %>').value;
            
            if (!validateField('<%= txtPgHost.ClientID %>', host, 'Host is required')) isValid = false;
            if (!validateField('<%= txtPgDatabase.ClientID %>', database, 'Database name is required')) isValid = false;
            if (!validateField('<%= txtPgUsername.ClientID %>', username, 'Username is required')) isValid = false;
            if (!validateField('<%= txtPgPassword.ClientID %>', password, 'Password is required')) isValid = false;
            
            // Validate port
            if (!port || isNaN(port) || parseInt(port) < 1 || parseInt(port) > 65535) {
                validateField('<%= txtPgPort.ClientID %>', '', 'Port must be between 1 and 65535');
                isValid = false;
            }
            
            if (!isValid) {
                showToast('error', 'Validation Error', 'Please fill in all required PostgreSQL connection fields.');
            }
            
            return isValid;
        }
        
        function validateMigration() {
            // Check if table is selected
            const table = document.getElementById('<%= ddlTables.ClientID %>').value;
            if (!table || table === '') {
                showToast('error', 'Validation Error', 'Please select a table for migration.');
                return false;
            }
            
            // Check PostgreSQL connection details
            const pgHost = document.getElementById('<%= txtPgHost.ClientID %>').value;
            const pgDatabase = document.getElementById('<%= txtPgDatabase.ClientID %>').value;
            const pgUsername = document.getElementById('<%= txtPgUsername.ClientID %>').value;
            const pgPassword = document.getElementById('<%= txtPgPassword.ClientID %>').value;
            
            if (!pgHost || !pgDatabase || !pgUsername || !pgPassword) {
                showToast('error', 'Validation Error', 'Please fill in all PostgreSQL connection details and test the connection before starting migration.');
                return false;
            }
            
            // Recommend testing PostgreSQL connection first
            showToast('warning', 'Recommendation', 'Make sure you have tested the PostgreSQL connection before starting migration.');
            
            return true;
        }
        
        // Progress Functions
        function showProgress() {
            document.getElementById('progressContainer').style.display = 'block';
            showToast('info', 'Migration Started', 'Data migration process has begun. Please wait...');
        }
        
        function updateProgress(percentage, text) {
            const progressBar = document.getElementById('progressBar');
            const progressText = document.getElementById('progressText');
            
            progressBar.style.width = percentage + '%';
            progressBar.textContent = percentage + '%';
            progressText.textContent = text;
        }
        
        function hideProgress() {
            document.getElementById('progressContainer').style.display = 'none';
        }
        
        // Ensure toast system is ready
        function ensureToastSystem() {
            if (!document.getElementById('toastContainer')) {
                const toastContainer = document.createElement('div');
                toastContainer.id = 'toastContainer';
                toastContainer.className = 'toast-container';
                document.body.appendChild(toastContainer);
                console.log('Toast container created');
            }
        }
        
        
        // Initialize or reinitialize Select2 dropdowns
        function initializeSelect2() {
            try {
                console.log('=== INITIALIZING SELECT2 ===');
                
                // Check if jQuery is available
                if (typeof $ === 'undefined' || typeof jQuery === 'undefined') {
                    console.error('jQuery is not loaded! Retrying in 500ms...');
                    setTimeout(initializeSelect2, 500);
                    return;
                }
                
                // Check if Select2 is available
                if (typeof $.fn.select2 === 'undefined') {
                    console.error('Select2 plugin is not loaded! Retrying in 500ms...');
                    setTimeout(initializeSelect2, 500);
                    return;
                }
                
                // Use the specific dropdown ID instead of class selector
                var dropdown = $('#<%= ddlTables.ClientID %>');
                console.log('Found dropdown element by ID:', dropdown.length);
                console.log('Options in dropdown:', dropdown.find('option').length);
                
                if (dropdown.length === 0) {
                    console.warn('Dropdown element not found with ID: <%= ddlTables.ClientID %>');
                    return;
                }
                
                // Destroy existing Select2 instances
                if (dropdown.hasClass('select2-hidden-accessible')) {
                    console.log('Destroying existing Select2...');
                    dropdown.select2('destroy');
                }
                
                // Reinitialize Select2 with search enabled
                console.log('Applying Select2...');
                dropdown.select2({
                    placeholder: '-- Select Table --',
                    allowClear: true,
                    width: '60%',
                    minimumResultsForSearch: 0, // Always show search box
                    dropdownAutoWidth: false,
                    theme: 'default'
                });
                
                console.log('Select2 initialized successfully');
                console.log('Has Select2 class:', dropdown.hasClass('select2-hidden-accessible'));
                console.log('=== END SELECT2 INIT ===');
            } catch (error) {
                console.error('Error initializing Select2:', error);
                console.log('jQuery available:', typeof $ !== 'undefined');
                console.log('Select2 available:', typeof $.fn.select2 !== 'undefined');
            }
        }
        
        // Handle UpdatePanel postbacks
        function pageLoad(sender, args) {
            // This function is called after every partial postback
            if (args && typeof args.get_isPartialLoad === 'function' && args.get_isPartialLoad()) {
                console.log('Partial postback detected...');
                
                // Check if this was the tables UpdatePanel
                if (typeof args.get_panelsUpdated === 'function') {
                    var panelsUpdated = args.get_panelsUpdated();
                    for (var i = 0; i < panelsUpdated.length; i++) {
                        console.log('Panel updated:', panelsUpdated[i].id);
                        if (panelsUpdated[i].id.indexOf('UpdatePanelTables') > -1) {
                            console.log('Tables panel updated by pageLoad, reinitializing Select2...');
                            setTimeout(function() {
                                var dropdown = $('#<%= ddlTables.ClientID %>');
                                console.log('PageLoad - Dropdown found:', dropdown.length);
                                console.log('PageLoad - Options count:', dropdown.find('option').length);
                                
                                if (dropdown.length > 0 && dropdown.find('option').length > 1) {
                                    // Destroy and reinitialize Select2
                                    if (dropdown.hasClass('select2-hidden-accessible')) {
                                        dropdown.select2('destroy');
                                    }
                                    
                                    dropdown.select2({
                                        placeholder: '-- Select Table --',
                                        allowClear: true,
                                        width: '60%',
                                        minimumResultsForSearch: 0,
                                        dropdownAutoWidth: false,
                                        theme: 'default'
                                    });
                                    
                                    console.log('PageLoad Select2 reinitialization completed');
                                }
                            }, 300);
                            break;
                        }
                    }
                }
            } else {
                // Initial page load - ensure Select2 is initialized
                console.log('Initial page load detected');
                setTimeout(function() {
                    initializeSelect2();
                }, 500);
            }
        }
        
        // Initialize page
        $(document).ready(function() {
            console.log('Document ready fired');
            console.log('jQuery version:', $.fn.jquery);
            console.log('Select2 available:', typeof $.fn.select2 !== 'undefined');
            
            // Ensure toast system is available
            ensureToastSystem();
            
            // Initialize Select2 with delay to ensure everything is loaded
            setTimeout(() => {
                console.log('Initializing Select2 on document ready...');
                initializeSelect2();
            }, 100);
            
            // Real-time validation
            const inputs = document.querySelectorAll('.form-control');
            inputs.forEach(input => {
                input.addEventListener('blur', function() {
                    if (this.hasAttribute('required') || this.closest('.form-group').querySelector('.validation-error')) {
                        const errorDiv = document.getElementById(this.id + 'Error');
                        if (errorDiv) {
                            if (this.value.trim() === '') {
                                this.classList.add('error');
                                errorDiv.classList.add('show');
                            } else {
                                this.classList.remove('error');
                                errorDiv.classList.remove('show');
                            }
                        }
                    }
                });
                
                input.addEventListener('focus', function() {
                    this.classList.remove('error');
                });
            });
            
            // Show welcome message
            setTimeout(() => {
                console.log('About to show welcome toast...');
                showToast('info', 'Welcome!', 'Configure your database connections to begin data migration.');
            }, 1000);
        });
    </script>
</asp:Content>