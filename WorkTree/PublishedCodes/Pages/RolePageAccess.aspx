<%@ Page Title="Role Page Access" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="RolePageAccess.aspx.cs" Inherits="WorkTree.Pages.RolePageAccess" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
     <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="../Styles/bootstrap.min.css" rel="stylesheet">
    <link href="../Libs/fontawesome/css/all.min.css" rel="stylesheet">
    <link href="../Styles/select2.min.css" rel="stylesheet">
    <style>
        .page-container {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            background-color: #f8f9fa;
        }
        .main-card {
            background: #fff;
            border-radius: 15px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            width: 100%;
            max-width: 1200px;
            padding: 30px;
            margin-top:6%
        }
        .module-card {
            background: #fff;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            margin-bottom: 1.5rem;
            transition: all 0.3s ease;
            height: 100%;
            border: 1px solid #e9ecef;
        }
        .module-card:hover {
            box-shadow: 0 4px 8px rgba(0,0,0,0.15);
            transform: translateY(-2px);
        }
        .module-header {
            background-color: #f8f9fa;
            padding: 15px;
            border-bottom: 1px solid #dee2e6;
            border-radius: 8px 8px 0 0;
            font-weight: 600;
        }
        .module-body {
            padding: 15px;
        }
        .page-item {
            padding: 8px 0;
            border-bottom: 1px solid #eee;
        }
        .page-item:last-child {
            border-bottom: none;
        }
        .form-check {
            margin-bottom: 8px;
        }
        .module-icon {
            color: #3498db;
            margin-right: 8px;
        }
        .select2-container {
            width: 100% !important;
        }
        .page-title {
            color: #2c3e50;
            margin-bottom: 25px;
            font-weight: 600;
        }
        .save-btn {
            background: linear-gradient(45deg, #3498db, #2980b9);
            border: none;
            padding: 10px 25px;
            color: white;
            border-radius: 25px;
            transition: all 0.3s ease;
        }
        .save-btn:hover {
            transform: scale(1.05);
            box-shadow: 0 4px 8px rgba(0,0,0,0.2);
        }
        .form-check{
            display: flex !important;
            align-items:center;
            gap:10px;
        }
        .toast-container {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1000;
        }
        .toast {
            min-width: 300px;
            max-width: 500px;
            background: white;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            margin-bottom: 10px;
            opacity: 0;
            transition: opacity 0.5s ease-in-out;
        }
        .toast.show {
            opacity: 1;
        }
        .toast-header {
            padding: 12px 15px;
            border-bottom: 1px solid #eee;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .toast-body {
            padding: 15px;
        }
        .toast-success {
            border-left: 4px solid #28a745;
        }
        .toast-danger {
            border-left: 4px solid #dc3545;
        }
        @keyframes slideIn {
            from {
                transform: translateX(100%);
                opacity: 0;
            }
            to {
                transform: translateX(0);
                opacity: 1;
            }
        }
        @keyframes fadeOut {
            from {
                opacity: 1;
            }
            to {
                opacity: 0;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    
    <div class="page-container">
        <div class="main-card">
            <asp:UpdatePanel ID="upMain" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="row mb-4">
                        <div class="col">
                            <h2 class="page-title"><i class="fas fa-shield-alt"></i> Role Page Access</h2>
                        </div>
                    </div>

                    <div class="row mb-4">
                        <div class="col-md-4">
                            <div class="form-group">
                                <label for="ddlRoles" class="form-label">Select Role:</label>
                                <asp:DropDownList ID="ddlRoles" runat="server" CssClass="form-control select2" 
                                    AutoPostBack="true" OnSelectedIndexChanged="ddlRoles_SelectedIndexChanged">
                                </asp:DropDownList>
                            </div>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col">
                            <asp:Panel ID="moduleContainer" runat="server" CssClass="row">
                                <!-- Module cards will be added here dynamically -->
                            </asp:Panel>

                            <div class="mt-4 text-center">
                                <asp:Button ID="btnSave" runat="server" Text="Save Permissions" 
                                    CssClass="save-btn" OnClick="btnSave_Click" />
                            </div>
                        </div>
                    </div>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="ddlRoles" EventName="SelectedIndexChanged" />
                    <asp:AsyncPostBackTrigger ControlID="btnSave" EventName="Click" />
                </Triggers>
            </asp:UpdatePanel>
        </div>
    </div>

    <!-- Toast Container -->
    <div class="toast-container" id="toastContainer"></div>

    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/bootstrap.min.js"></script>
    <script src="../Scripts/select2.min.js"></script>
    <script type="text/javascript">
        function pageLoad() {
            $('.select2').select2({
                placeholder: "Select a role",
                allowClear: true
            });
        }

        // Prevent Select2 from causing full postback
        $(document).ready(function() {
            $('.select2').on('select2:select', function(e) {
                e.preventDefault();
                $(this).trigger('change');
            });
        });

        function showToast(message, type) {
            const toastContainer = document.getElementById('toastContainer');
            const toast = document.createElement('div');
            toast.className = `toast toast-${type}`;
            
            const toastContent = `
                <div class="toast-header">
                    <strong>${type === 'success' ? 'Success' : 'Error'}</strong>
                    <button type="button" class="btn-close" onclick="removeToast(this)"></button>
                </div>
                <div class="toast-body">
                    ${message}
                </div>
            `;
            
            toast.innerHTML = toastContent;
            toastContainer.appendChild(toast);
            
            // Show the toast with animation
            requestAnimationFrame(() => {
                toast.style.display = 'block';
                requestAnimationFrame(() => {
                    toast.classList.add('show');
                });
            });
            
            // Auto remove after 5 seconds
            setTimeout(() => {
                removeToast(toast.querySelector('.btn-close'));
            }, 5000);
        }

        function removeToast(closeButton) {
            const toast = closeButton.closest('.toast');
            toast.classList.remove('show');
            setTimeout(() => {
                toast.remove();
            }, 500);
        }
    </script>
</asp:Content> 