<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Import.aspx.cs" Inherits="WorkTree.Pages.Import" %>

<!DOCTYPE html>
<html>
<head>
    <title>Advanced Excel Import</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="../Styles/bootstrap.min.css" rel="stylesheet" />
    <link href="../Libs/fontawesome/css/all.min.css" rel="stylesheet" />
    <link href="../Styles/toastr.min.css" rel="stylesheet" />
    <style>
        .import-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        .card {
            border: none;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            border-radius: 10px;
        }
        .card-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 10px 10px 0 0 !important;
        }
        .file-upload-area {
            border: 2px dashed #dee2e6;
            border-radius: 10px;
            padding: 40px;
            text-align: center;
            background: #f8f9fa;
            transition: all 0.3s ease;
        }
        .file-upload-area:hover {
            border-color: #667eea;
            background: #e3f2fd;
        }
        .file-upload-area.dragover {
            border-color: #667eea;
            background: #e3f2fd;
        }
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border: none;
            border-radius: 25px;
            padding: 10px 30px;
        }
        .btn-success {
            background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
            border: none;
            border-radius: 25px;
            padding: 10px 30px;
        }
        .loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100vw;
            height: 100vh;
            background: rgba(0, 0, 0, 0.5);
            display: none;
            z-index: 9999;
        }
        .loading-overlay.show {
            display: flex !important;
            justify-content: center !important;
            align-items: center !important;
        }
        .loading-spinner {
            background: white;
            padding: 40px;
            border-radius: 8px;
            text-align: center;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
            min-width: 400px;
            border: 1px solid #ddd;
        }
        .loading-title {
            color: #333;
            font-size: 1.2rem;
            margin-bottom: 20px;
        }
        .progress {
            height: 20px;
            background-color: #f0f0f0;
            border-radius: 4px;
            overflow: hidden;
            margin-bottom: 15px;
        }
        .progress-bar {
            height: 100%;
            background-color: #007bff;
            color: white;
            text-align: center;
            line-height: 20px;
            font-size: 12px;
            transition: width 0.3s ease;
        }
        .progress-text {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
        }
        .status-text {
            color: #888;
            font-size: 12px;
            font-style: italic;
        }
        .loading-icon {
            font-size: 2rem;
            color: #007bff;
            margin-bottom: 15px;
        }
        .preview-table {
            max-height: 400px;
            overflow-y: auto;
        }
        .form-control:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 0.2rem rgba(102, 126, 234, 0.25);
        }
        .connection-string-section {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="import-container">
            <div class="card">
                <div class="card-header">
                    <h3 class="mb-0"><i class="fas fa-file-excel me-2"></i>Advanced Excel Import</h3>
                </div>
                <div class="card-body">
                    <!-- Connection String Section -->
                    <div class="connection-string-section">
                        <h5><i class="fas fa-database me-2"></i>Database Connection</h5>
                        <div class="row">
                            <div class="col-md-6">
                                <label class="form-label">Connection Type:</label>
                                <asp:DropDownList ID="ddlConnectionType" runat="server" CssClass="form-select">
                                    <asp:ListItem Value="default" Text="Default (CocaCola)" />
                                    <asp:ListItem Value="custom" Text="Custom Connection String" />
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-6" id="customConnectionDiv" style="display: none;">
                                <label class="form-label">Custom Connection String:</label>
                                <asp:TextBox ID="txtCustomConnection" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" 
                                    placeholder="Server=server;Database=database;User Id=user;Password=password;"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <!-- File Upload Section -->
                    <div class="row">
                        <div class="col-md-8">
                            <label class="form-label">Select Excel File:</label>
                            <div class="file-upload-area" id="fileUploadArea">
                                <i class="fas fa-cloud-upload-alt fa-3x text-muted mb-3"></i>
                                <p class="mb-2">Drag and drop your Excel file here or click to browse</p>
                                <asp:FileUpload ID="FileUpload1" runat="server" CssClass="form-control" style="display: none;" />
                                <button type="button" class="btn btn-outline-primary" onclick="document.getElementById('FileUpload1').click();">Browse Files</button>
                                <p class="text-muted mt-2">Supported formats: .xlsx, .xls</p>
                            </div>
                            <div id="selectedFileName" class="mt-2"></div>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Table Name:</label>
                            <asp:TextBox ID="txtTableName" runat="server" CssClass="form-control" placeholder="Enter custom table name (optional)"></asp:TextBox>
                            <small class="text-muted">If empty, Excel filename will be used</small>
                        </div>
                    </div>

                    <!-- Action Buttons -->
                    <div class="row mt-4">
                        <div class="col-12">
                            <asp:Button ID="btnPreview" runat="server" Text="Preview Data" CssClass="btn btn-primary me-2" OnClick="btnPreview_Click" />
                            <asp:Button ID="btnImport" runat="server" Text="Import to Database" CssClass="btn btn-success" OnClick="btnImport_Click" />
                        </div>
                    </div>

                    <!-- Data Preview Section -->
                    <div class="mt-4" id="previewSection" runat="server" visible="false">
                        <h5><i class="fas fa-table me-2"></i>Data Preview</h5>
                        <div class="preview-table">
                            <asp:GridView ID="GridView1" runat="server" CssClass="table table-striped table-hover" AutoGenerateColumns="true" />
                        </div>
                    </div>

                    <!-- Table Structure Section -->
                    <div class="mt-4" id="tableStructureSection" runat="server" visible="false">
                        <h5><i class="fas fa-table me-2"></i>Created Table Structure</h5>
                        <div class="alert alert-info">
                            <strong>Table Name:</strong> <span id="createdTableName" runat="server"></span><br>
                            <strong>Total Records:</strong> <span id="totalRecords" runat="server"></span>
                        </div>
                        <asp:GridView ID="GridViewTableStructure" runat="server" CssClass="table table-sm table-bordered" AutoGenerateColumns="false">
                            <Columns>
                                <asp:BoundField DataField="ColumnName" HeaderText="Column Name" />
                                <asp:BoundField DataField="DataType" HeaderText="Data Type" />
                                <asp:BoundField DataField="IsNullable" HeaderText="Nullable" />
                                <asp:BoundField DataField="DefaultValue" HeaderText="Default Value" />
                            </Columns>
                        </asp:GridView>
                    </div>

                    <!-- Import History Section -->
                    <div class="mt-4">
                        <h5><i class="fas fa-history me-2"></i>Import History</h5>
                        <asp:GridView ID="GridViewHistory" runat="server" CssClass="table table-sm table-bordered" AutoGenerateColumns="false">
                            <Columns>
                                <asp:BoundField DataField="ImportDate" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                                <asp:BoundField DataField="TableName" HeaderText="Table Name" />
                                <asp:BoundField DataField="FileName" HeaderText="File Name" />
                                <asp:BoundField DataField="RecordsCount" HeaderText="Records" />
                                <asp:BoundField DataField="Status" HeaderText="Status" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
        </div>

        <!-- Loading Overlay -->
        <div class="loading-overlay" id="loadingOverlay">
            <div class="loading-spinner">
                <!-- Icon -->
                <div class="loading-icon">
                    <i class="fas fa-file-excel"></i>
                </div>
                
                <!-- Title -->
                <div class="loading-title" id="loadingMessage">Processing your request...</div>
                
                <!-- Progress Bar -->
                <div class="progress">
                    <div class="progress-bar" role="progressbar" style="width: 0%" id="progressBar">
                        <span id="progressPercent">0%</span>
                    </div>
                </div>
                
                <!-- Progress Text -->
                <div class="progress-text" id="progressText">0 records processed</div>
                
                <!-- Status Text -->
                <div class="status-text" id="statusText">Initializing...</div>
            </div>
        </div>

        <script src="../Scripts/bootstrap.min.js"></script>
        <script src="../Scripts/jquery-3.6.4.min.js"></script>
        <script src="../Scripts/toastr.min.js"></script>
        <script>
            $(document).ready(function() {
                // Show/hide custom connection string input
                $('#ddlConnectionType').change(function() {
                    if ($(this).val() === 'custom') {
                        $('#customConnectionDiv').show();
                    } else {
                        $('#customConnectionDiv').hide();
                    }
                });

                // File upload handling
                $('#FileUpload1').change(function() {
                    var fileName = $(this).val().split('\\').pop();
                    if (fileName) {
                        $('#selectedFileName').html('<i class="fas fa-file-excel text-success"></i> ' + fileName);
                        
                        // Always update table name with new file name (remove extension and clean up)
                        var tableName = fileName.replace(/\.[^/.]+$/, ""); // Remove extension
                        tableName = cleanTableName(tableName); // Clean up for SQL
                        $('#txtTableName').val(tableName);
                    }
                });

                // Clean table name function
                function cleanTableName(name) {
                    // Replace spaces and special characters with underscores
                    var cleaned = name.replace(/[^a-zA-Z0-9]/g, '_');
                    
                    // Remove multiple consecutive underscores
                    cleaned = cleaned.replace(/_+/g, '_');
                    
                    // Remove leading/trailing underscores
                    cleaned = cleaned.replace(/^_+|_+$/g, '');
                    
                    // If name starts with a number, prefix with 'T_'
                    if (cleaned.match(/^[0-9]/)) {
                        cleaned = 'T_' + cleaned;
                    }
                    
                    // Ensure it's not empty
                    if (cleaned === '') {
                        cleaned = 'ImportedTable';
                    }
                    
                    return cleaned;
                }

                // Clean table name on manual input
                $('#txtTableName').on('input', function() {
                    var currentValue = $(this).val();
                    var cleanedValue = cleanTableName(currentValue);
                    
                    // Only update if it's different to avoid cursor jumping
                    if (currentValue !== cleanedValue) {
                        $(this).val(cleanedValue);
                    }
                });

                // Drag and drop functionality
                $('#fileUploadArea').on('dragover', function(e) {
                    e.preventDefault();
                    $(this).addClass('dragover');
                });

                $('#fileUploadArea').on('dragleave', function(e) {
                    e.preventDefault();
                    $(this).removeClass('dragover');
                });

                $('#fileUploadArea').on('drop', function(e) {
                    e.preventDefault();
                    $(this).removeClass('dragover');
                    var files = e.originalEvent.dataTransfer.files;
                    if (files.length > 0) {
                        var fileInput = document.getElementById('FileUpload1');
                        fileInput.files = files;
                        $(fileInput).trigger('change');
                    }
                });

                // Show loading overlay on form submission
                $('#btnImport, #btnPreview').click(function() {
                    if ($('#FileUpload1').get(0).files.length === 0) {
                        toastr.error('Please select a file to upload.');
                        return false;
                    }
                    
                    // Reset progress
                    resetProgress();
                    $('#progressBar').css('width', '0%');
                    $('#progressPercent').text('0%');
                    $('#progressText').text('0 records processed');
                    $('#loadingMessage').text('Processing your request...');
                    $('#statusText').text('Reading Excel file...');
                    
                    $('#loadingOverlay').addClass('show');
                });
            });

            function showToast(type, message) {
                toastr[type](message);
            }

            function hideLoading() {
                $('#loadingOverlay').removeClass('show');
            }

            function updateProgress(current, total, message, status) {
                var percentage = Math.round((current / total) * 100);
                $('#progressBar').css('width', percentage + '%');
                $('#progressPercent').text(percentage + '%');
                $('#progressText').text(current + ' of ' + total + ' records processed');
                $('#loadingMessage').text(message);
                $('#statusText').text(status || 'Processing...');
            }

            // Track progress globally
            window.importProgress = {
                total: 0,
                current: 0,
                isActive: false
            };
            
            function resetProgress() {
                window.importProgress = {
                    total: 0,
                    current: 0,
                    isActive: false
                };
            }
            
            function setTotalRecords(total) {
                window.importProgress.total = total;
                window.importProgress.isActive = true;
            }
        </script>
    </form>
</body>
</html>
