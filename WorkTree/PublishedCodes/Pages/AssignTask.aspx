<%@ Page Title="Assign Task" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="AssignTask.aspx.cs" Inherits="WorkTree.Pages.AssignTask" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/sweetalert2.min.js"></script>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <!-- jQuery UI -->
    <link rel="stylesheet" href="../Styles/jquery-ui.min.css" />
    <script src="../Scripts/jquery-ui.min.js"></script>

    <!-- SheetJS for Excel parsing -->
    <script src="../Scripts/xlsx.full.min.js"></script>

    <!-- Popup Tingle -->
    <link rel="stylesheet" href="../Styles/tingle.min.css" />
    <script src="../Scripts/tingle.min.js"></script>

    <!-- AOS Library -->
    <link rel="stylesheet" href="../Styles/aos.css" />
    <script src="../Scripts/aos.js"></script>
  

    <style>
        /* Main Container */
        .container {
            margin-top: 6% !important;
            max-width: 900px;
            font-family: "Poppins", sans-serif;
            background: #ffffff;
            padding: 30px;
            margin: 50px auto;
            border-radius: 10px;
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease-in-out;
        }

        /* Form Heading */
        h2 {
            text-align: center;
            font-size: 26px;
            font-weight: bold;
            color: #2c3e50;
            padding-bottom: 15px;
            border-bottom: 2px solid #ddd;
        }

        /* Grid Layout for Form Fields */
        .form-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }

        /* Form Field Styling */
        .form-group {
            padding: 15px;
            border-radius: 10px;
            background: #f8f9fa; /* Light background */
        }


            .form-group:hover {
                transform: scale(1.02);
            }

        label {
            font-weight: bold;
            font-size: 14px;
            color: #444;
        }

        .form-control {
            height: 45px !important;
            padding: 2px !important;
            font-size: 16px; /* Increase font size */
            line-height: 1.5; /* Adjust line height */
            overflow: visible; /* Ensure text is not clipped */
            text-overflow: ellipsis; /* Prevent text overflow */
        }

            .form-control:focus {
                border-color: #007bff;
                outline: none;
            }

        /* Button Styling */
        .btn-primary {
            background-color: #2c3e50;
            color: #fff;
            border: none;
            padding: 12px 18px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            transition: background 0.3s ease-in-out;
            display: block;
            margin: 20px auto;
        }

            .btn-primary:hover {
                background-color: #1a252f;
            }

        /* AOS Animation */
        [data-aos] {
            opacity: 0;
            transform: translateY(20px);
            transition: opacity 0.6s ease-out, transform 0.6s ease-out;
        }

            [data-aos].aos-animate {
                opacity: 1;
                transform: translateY(0);
            }

        /* Validation Styling */
        .error-field {
            border: 2px solid red !important;
            background-color: #ffe5e5;
        }

        .error-msg {
            color: red;
            font-size: 12px;
            position: absolute;
            bottom: -18px;
            left: 5px;
            display: none;
        }

        .selected-employee-container {
            display: flex;
            flex-wrap: wrap;
            gap: 5px;
            align-items: center;
            padding: 5px;
            min-height: 45px;
            background-color: #f8f9fa;
            border: 1px solid #ced4da;
            border-radius: 5px;
        }

        .selected-employee-container {
            max-height: 200px;
            overflow-y: auto;
        }

        .employee-chip {
            display: flex;
            align-items: center;
            max-width: 200px;
            width: auto;
            display: inline-block;
            margin-right: 10px;
            margin-bottom: 10px;
            background-color: #007bff;
            color: white;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 14px;
        }

            .employee-chip .remove-btn {
                margin-left: 8px;
                cursor: pointer;
                font-weight: bold;
            }


        .custom-employee-modal .tingle-modal-box {
            max-width: 600px;
        }

        .employee-item {
            cursor: pointer;
            padding: 10px;
            border: 1px solid #ccc;
            margin-top: 5px;
            border-radius: 5px;
        }

            .employee-item.selected-employee {
                background-color: #28a745;
                color: white;
                font-weight: bold;
            }

        /* Bulk Import Section - Comic Style */
        .bulk-import-section {
            margin-top: 40px;
            padding: 25px;
            background: #fff;
            border: 4px solid #000;
            box-shadow: 6px 6px 0 #000;
        }

        .bulk-import-section h3 {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            color: #000;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 3px solid #000;
        }

        .bulk-import-actions {
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
            align-items: center;
            margin-bottom: 20px;
        }

        .btn-comic {
            font-family: 'Comic Neue', cursive; font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            border: 3px solid #000;
            background: #fff;
            color: #000;
            padding: 12px 20px;
            cursor: pointer;
            box-shadow: 4px 4px 0 #000;
            transition: transform 0.1s ease, box-shadow 0.1s ease;
            text-decoration: none;
            display: inline-block;
        }

        .btn-comic:hover {
            background: #000;
            color: #fff;
            transform: translate(-2px, -2px);
            box-shadow: 6px 6px 0 #000;
            text-decoration: none;
        }

        .btn-comic:active {
            transform: translate(2px, 2px);
            box-shadow: 2px 2px 0 #000;
        }

        .btn-comic.btn-download {
            background: #f5f5f5;
        }

        .btn-comic.btn-import {
            background: #000;
            color: #fff;
        }

        .btn-comic.btn-import:hover {
            background: #fff;
            color: #000;
        }

        .file-upload-wrapper {
            position: relative;
            display: inline-block;
        }

        .file-upload-input {
            position: absolute;
            left: 0;
            top: 0;
            opacity: 0;
            width: 100%;
            height: 100%;
            cursor: pointer;
        }

        .file-name-display {
            display: inline-block;
            padding: 10px 15px;
            border: 2px dashed #000;
            background: #f5f5f5;
            font-family: 'Comic Neue', cursive;
            min-width: 200px;
            text-align: center;
        }

        /* Import Results - Comic Style */
        .import-results {
            margin-top: 20px;
            display: none;
        }

        .import-results.show {
            display: block;
        }

        .import-results-header {
            font-family: 'Comic Neue', cursive; font-weight: 700;
            background: #000;
            color: #fff;
            padding: 10px 15px;
            border: 3px solid #000;
        }

        .import-results-body {
            border: 3px solid #000;
            border-top: none;
            padding: 15px;
            max-height: 300px;
            overflow-y: auto;
            background: #fff;
        }

        .result-item {
            padding: 10px;
            margin-bottom: 8px;
            border: 2px solid #000;
            font-family: 'Comic Neue', cursive;
        }

        .result-item.success {
            background: #f5f5f5;
            border-left: 5px solid #000;
        }

        .result-item.error {
            background: #fff;
            border-left: 5px solid #000;
            border-style: dashed;
        }

        .result-item .row-num {
            font-weight: bold;
            font-family: 'Comic Neue', cursive; font-weight: 700;
        }

        /* Progress Bar - Comic Style */
        .import-progress {
            display: none;
            margin: 15px 0;
        }

        .import-progress.show {
            display: block;
        }

        .progress-bar-container {
            width: 100%;
            height: 25px;
            border: 3px solid #000;
            background: #fff;
            box-shadow: 3px 3px 0 #000;
        }

        .progress-bar-fill {
            height: 100%;
            background: #000;
            width: 0%;
            transition: width 0.3s ease;
        }

        .progress-text {
            text-align: center;
            margin-top: 8px;
            font-family: 'Comic Neue', cursive; font-weight: 700;
            letter-spacing: 1px;
        }

        /* Approval level rows */
        .approval-row {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 10px;
            padding: 10px;
            background: #fff;
            border: 1px solid #ddd;
            border-radius: 8px;
        }
        .approval-row .level-num {
            font-weight: bold;
            color: #2c3e50;
            min-width: 25px;
            font-size: 14px;
        }
        .approval-row select {
            flex: 1;
            height: 38px;
            padding: 4px 8px;
            border: 1px solid #ced4da;
            border-radius: 5px;
            font-size: 14px;
        }
        .approval-row .btn-remove-level {
            background: none;
            border: 1px solid #dc3545;
            color: #dc3545;
            border-radius: 5px;
            padding: 6px 10px;
            cursor: pointer;
            font-size: 13px;
        }
        .approval-row .btn-remove-level:hover {
            background: #dc3545;
            color: #fff;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="container">
        <h2>Assign Task</h2>
        <asp:UpdatePanel runat="server">
            <ContentTemplate>
                <div class="form-container">
                    <div class="form-group" data-aos="fade-up">
                        <label>Project Name:</label>
                        <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-control field-validate">
                            <asp:ListItem Text="Select Project" Value="" />
                        </asp:DropDownList>
                        <span class="error-msg">Please select a project.</span>
                    </div>

                    <div class="form-group" data-aos="fade-up">
                        <label>Task Title:</label>
                        <asp:TextBox ID="txtTaskTitle" runat="server" CssClass="form-control field-validate"></asp:TextBox>
                        <span class="error-msg">Task title is required.</span>
                    </div>

                    <div class="form-group" data-aos="fade-up">
                        <label>Points:</label>
                        <asp:TextBox ID="txtPoints" runat="server" CssClass="form-control field-validate" TextMode="Number"></asp:TextBox>
                        <span class="error-msg">Points must be greater than 0.</span>
                    </div>

                    <div class="form-group" data-aos="fade-up">
                        <label>Status:</label>
                        <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control field-validate">
                            <asp:ListItem Text="Select Status" Value="" />
                        </asp:DropDownList>
                        <span class="error-msg">Please select a status.</span>
                    </div>

                    <div class="form-group" data-aos="fade-up">
                        <label>Description:</label>
                        <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="4" CssClass="form-control field-validate"></asp:TextBox>
                        <span class="error-msg">Please provide a description.</span>
                    </div>

                    <div class="form-group" data-aos="fade-up">
                        <label>Due Date:</label>
                        <asp:TextBox ID="txtDueDate" runat="server" CssClass="form-control datepicker field-validate" TextMode="Date"></asp:TextBox>
                        <span class="error-msg">Please select a due date.</span>
                    </div>

                    <div class="form-group" data-aos="fade-up">
                        <label>Assign To:</label>
                        <div id="selectedEmployeesContainer" class="selected-employee-container form-control" style="min-height: 45px;"></div>
                        <button type="button" class="btn btn-info mt-2" id="btnOpenEmployeeModal">Select Employees</button>
                        <asp:HiddenField ID="hfSelectedEmployees" runat="server" />
                    </div>
                </div>

                <!-- Approval Levels Section -->
                <div class="approval-section" data-aos="fade-up" style="margin-top:20px; padding:20px; border-radius:10px; background:#f8f9fa; border:1px solid #e0e0e0;">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                        <label style="font-size:15px; font-weight:bold; color:#2c3e50; margin:0;">
                            <i class="fas fa-user-check" style="margin-right:6px;"></i> Approval Levels <span style="font-weight:normal; color:#888; font-size:12px;">(Optional)</span>
                        </label>
                        <button type="button" class="btn btn-sm btn-outline-secondary" id="btnAddApprovalLevel" style="font-size:13px;">
                            <i class="fas fa-plus"></i> Add Level
                        </button>
                    </div>
                    <div id="approvalLevelsContainer"></div>
                    <div id="noApprovalsMsg" style="color:#888; font-size:13px; text-align:center; padding:10px;">
                        No approval levels set. Task can be closed by the assignee.
                    </div>
                </div>
                <asp:HiddenField ID="hfApprovalData" runat="server" />

                <asp:Button ID="btnAssignTask" OnClick="btnAssignTask_Click" runat="server" Text="Assign Task" CssClass="btn btn-primary mt-3" OnClientClick="return validateForm();" />
            </ContentTemplate>
        </asp:UpdatePanel>

        <!-- Bulk Import Section -->
        <div class="bulk-import-section" data-aos="fade-up">
            <h3>Bulk Import Tasks</h3>
            <p style="font-family: 'Comic Neue', cursive; margin-bottom: 15px;">
                Import multiple tasks at once using a CSV or Excel file. Download the template, fill in your data, and upload.
            </p>

            <div class="bulk-import-actions">
                <a href="../Handlers/BulkTaskTemplate.ashx" class="btn-comic btn-download">
                    Download Excel Template
                </a>

                <div class="file-upload-wrapper">
                    <span class="file-name-display" id="fileNameDisplay">Choose CSV/Excel File...</span>
                    <input type="file" id="bulkImportFile" class="file-upload-input" accept=".csv,.xlsx,.xls" />
                </div>

                <button type="button" class="btn-comic btn-import" id="btnBulkImport" disabled>
                    Import Tasks
                </button>
            </div>

            <!-- Progress Bar -->
            <div class="import-progress" id="importProgress">
                <div class="progress-bar-container">
                    <div class="progress-bar-fill" id="progressBarFill"></div>
                </div>
                <div class="progress-text" id="progressText">Processing...</div>
            </div>

            <!-- Import Results -->
            <div class="import-results" id="importResults">
                <div class="import-results-header">
                    Import Results
                </div>
                <div class="import-results-body" id="importResultsBody">
                </div>
            </div>
        </div>
    </div>


    <!-- Employee Status Modal -->
    <div class="modal fade" id="employeeStatusModal" tabindex="-1" role="dialog">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Employee Status</h5>
                    <button type="button" class="close" data-dismiss="modal">&times;</button>
                </div>
                <div class="modal-body" id="employeeStatusBody"></div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-success" id="btnConfirmAssign">Confirm Assignment</button>
                </div>
            </div>
        </div>
    </div>
    <script>
        AOS.init();

        function validateForm() {
            let isValid = true;

            $(".field-validate").each(function () {
                let value = $(this).val().trim();
                let errorMsg = $(this).siblings(".error-msg");

                console.log("Validating field: ", $(this).attr('id'), " with value: ", value); // Log field and value

                if (value === "" || (this.type === "number" && parseInt(value) <= 0)) {
                    console.log("Validation failed for: ", $(this).attr('id')); // Log validation failure

                    $(this).addClass("error-field");
                    errorMsg.fadeIn();

                    setTimeout(() => {
                        $(this).removeClass("error-field");
                        errorMsg.fadeOut();
                    }, 4000);

                    isValid = false;
                }
            });

            if (!isValid) return false;

            Swal.fire({
                title: "Task Assigned!",
                text: "The task has been successfully assigned.",
                icon: "success",
                confirmButtonText: "OK"
            }).then((result) => {
                if (result.isConfirmed) {
                    __doPostBack('<%= btnAssignTask.UniqueID %>', '');
                }
            });

            return false;
        }

        $(function () {
            if ($.fn.datepicker) {
                let today = new Date().toISOString().split('T')[0]; // Get today's date in the correct format
                $("#<%= txtDueDate.ClientID %>").attr("min", today);

                // Initialize jQuery UI DatePicker
                $("#<%= txtDueDate.ClientID %>").datepicker({
                    dateFormat: "yy-mm-dd",  // Ensure this is consistent with your backend expectations
                    showAnim: "slideDown",
                    changeMonth: true,
                    changeYear: true,
                    minDate: 0,  // Prevent selecting past dates
                    beforeShow: function (input, inst) {
                        setTimeout(function () {
                            inst.dpDiv.css({ "z-index": 9999 });
                        }, 0);
                    }
                });
            } else {
                console.error("jQuery UI not loaded properly.");
            }
        });


        // Create Tingle Modal for Employee Selection
        let employeeModal = new tingle.modal({
            footer: true,
            stickyFooter: false,
            closeMethods: ['overlay', 'button', 'escape'],
            closeLabel: "Close",
            cssClass: ['custom-employee-modal'],
            onOpen: function () {
                loadEmployees(); // load employees when modal opens
            },
        });

        // Modal content HTML
        employeeModal.setContent(`
    <h4>Select Employees</h4>
    <input type="text" id="txtSearchEmployee" class="form-control" placeholder="Search Employee">
    <ul id="employeeList" class="list-group mt-2"></ul>
`);

        // Modal Footer Buttons
        employeeModal.addFooterBtn('Confirm Selection', 'tingle-btn tingle-btn--primary', function () {
            employeeModal.close();

            let employeeIds = selectedEmployees.map(e => e.id).join(",");

            let employeeNames = selectedEmployees.map(e => e.name).join(", ");

            updateSelectedEmployeesTextbox();
            checkEmployeeAssignments(selectedEmployees);
        });

        let selectedEmployees = [];

        // Button to open the Tingle modal
        $("#btnOpenEmployeeModal").click(function () {
            employeeModal.open();
        });

        // Load employees via AJAX
        function loadEmployees() {
            $("#employeeList").empty();
            $.ajax({
                url: "AssignTask.aspx/GetEmployees",
                type: "POST",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    let employees = response.d;
                    employees.forEach(emp => {
                        let isSelected = selectedEmployees.some(e => e.id === emp.Id);
                        $("#employeeList").append(`
                    <li class="list-group-item employee-item ${isSelected ? 'selected-employee' : ''}" data-id="${emp.Id}">
                        ${emp.Name}
                    </li>
                `);
                    });
                }
            });
        }

        // Filter employees
        $(document).on("keyup", "#txtSearchEmployee", function () {
            let searchText = $(this).val().toLowerCase();
            $(".employee-item").each(function () {
                let employeeName = $(this).text().toLowerCase();
                $(this).toggle(employeeName.includes(searchText));
            });
        });

        // Select/deselect employee
        // Select/deselect employee with confirmation
        $(document).on("click", ".employee-item", function () {
            let $this = $(this);
            let empId = $this.data("id");
            let empName = $this.text();
            showLoader();
            let index = selectedEmployees.findIndex(e => e.id === empId);
            let alreadySelected = index !== -1;

            $.ajax({
                url: "AssignTask.aspx/CheckEmployeeAssignments", // You will create this WebMethod
                type: "POST",
                data: JSON.stringify({ employeeId: empId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    hideLoader();
                    let tasks = response.d;

                    if (tasks.length > 0) {
                        let html = `<div style="max-height:300px; overflow-y:auto;">`;
                        tasks.forEach(task => {
                            html += `
                <div style="
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                    padding: 12px 16px;
                    margin-bottom: 8px;
                    border-radius: 8px;
                    background: #f0f4f8;
                    border-left: 5px solid #007bff;
                    font-family: 'Segoe UI', sans-serif;
                ">
                    <div style="font-weight: 600; color: #2c3e50;">
                        ${task.ProjectName}
                    </div>
                    <div style="font-size: 13px; color: #555;">
                        Due: <strong>${task.DueDate}</strong>
                    </div>
                </div>`;
                        });
                        html += `</div>`;

                        Swal.fire({
                            title: `${empName} already has tasks`,
                            html: html + "<br><strong>Do you still want to assign a new one?</strong>",
                            icon: "warning",
                            showCancelButton: true,
                            confirmButtonText: "Yes, Assign",
                            cancelButtonText: "Cancel",
                            width: 550
                        }).then((result) => {
                            if (result.isConfirmed) {
                                toggleEmployeeSelection(empId, empName, $this, alreadySelected);
                            }
                        });
                    } else {
                        toggleEmployeeSelection(empId, empName, $this, alreadySelected);
                    }
                }
                ,
                error: function () {
                    hideLoader();
                    Swal.fire("Error", "Could not check assignments.", "error");
                }
            });
        });

        function toggleEmployeeSelection(empId, empName, $element, alreadySelected) {
            if (alreadySelected) {
                selectedEmployees = selectedEmployees.filter(e => e.id !== empId);
                $element.removeClass("selected-employee");
            } else {
                selectedEmployees.push({ id: empId, name: empName });
                $element.addClass("selected-employee");
            }

            updateSelectedEmployeesTextbox();
        }


        function updateSelectedEmployeesTextbox() {
            let container = document.getElementById("selectedEmployeesContainer");
            container.innerHTML = ""; // Clear previous

            selectedEmployees.forEach(emp => {
                let chip = document.createElement("div");
                chip.className = "employee-chip";
                chip.textContent = emp.name;

                let removeBtn = document.createElement("span");
                removeBtn.className = "remove-btn";
                removeBtn.innerHTML = "&times;";
                removeBtn.onclick = function () {
                    // Remove from array
                    selectedEmployees = selectedEmployees.filter(e => e.id !== emp.id);
                    updateSelectedEmployeesTextbox();
                };

                chip.appendChild(removeBtn);
                container.appendChild(chip);
            });

            // Update hidden field for backend usage
            $("#<%= hfSelectedEmployees.ClientID %>").val(selectedEmployees.map(e => e.id).join(","));
        }

        // ========== Bulk Import Functionality ==========

        let selectedFile = null;

        // File selection handler
        $("#bulkImportFile").on("change", function () {
            const file = this.files[0];
            if (file) {
                const validExtensions = ['.csv', '.xlsx', '.xls'];
                const fileExt = file.name.substring(file.name.lastIndexOf('.')).toLowerCase();

                if (!validExtensions.includes(fileExt)) {
                    Swal.fire("Error", "Please select a CSV or Excel file (.csv, .xlsx, .xls)", "error");
                    this.value = '';
                    return;
                }

                selectedFile = file;
                $("#fileNameDisplay").text(file.name);
                $("#btnBulkImport").prop("disabled", false);
            } else {
                selectedFile = null;
                $("#fileNameDisplay").text("Choose CSV/Excel File...");
                $("#btnBulkImport").prop("disabled", true);
            }
        });

        // Bulk import button click
        $("#btnBulkImport").on("click", function () {
            if (!selectedFile) {
                Swal.fire("Error", "Please select a file first.", "error");
                return;
            }

            const fileExt = selectedFile.name.substring(selectedFile.name.lastIndexOf('.')).toLowerCase();

            if (fileExt === '.csv') {
                // Handle CSV file
                const reader = new FileReader();
                reader.onload = function (e) {
                    const csvContent = e.target.result;
                    processBulkImport(csvContent);
                };
                reader.readAsText(selectedFile);
            } else {
                // Handle Excel file (.xlsx, .xls)
                const reader = new FileReader();
                reader.onload = function (e) {
                    try {
                        const data = new Uint8Array(e.target.result);
                        const workbook = XLSX.read(data, { type: 'array' });

                        // Get the first sheet (Task Import Data)
                        const firstSheetName = workbook.SheetNames[0];
                        const worksheet = workbook.Sheets[firstSheetName];

                        // Convert to CSV
                        const csvContent = XLSX.utils.sheet_to_csv(worksheet);
                        processBulkImport(csvContent);
                    } catch (error) {
                        Swal.fire("Error", "Failed to read Excel file: " + error.message, "error");
                    }
                };
                reader.readAsArrayBuffer(selectedFile);
            }
        });

        // Process bulk import
        function processBulkImport(csvContent) {
            // Parse CSV
            const lines = csvContent.split('\n').filter(line => line.trim() && !line.trim().startsWith('#'));

            if (lines.length < 2) {
                Swal.fire("Error", "CSV file is empty or contains only headers.", "error");
                return;
            }

            const header = lines[0].split(',').map(h => h.trim());
            const dataLines = lines.slice(1);

            // Validate header
            const requiredHeaders = ['ProjectID', 'TaskTitle', 'Description', 'Points', 'DueDate', 'Status', 'EmployeeIDs'];
            // Approvals is optional, not in requiredHeaders
            const missingHeaders = requiredHeaders.filter(h => !header.includes(h));

            if (missingHeaders.length > 0) {
                Swal.fire("Error", "Missing required columns: " + missingHeaders.join(", "), "error");
                return;
            }

            // Parse data rows
            const tasks = [];
            dataLines.forEach((line, index) => {
                if (!line.trim()) return;

                const values = parseCSVLine(line);
                if (values.length >= 7) {
                    var approvalsIdx = header.indexOf('Approvals');
                    tasks.push({
                        rowNum: index + 2,
                        ProjectID: values[header.indexOf('ProjectID')],
                        TaskTitle: values[header.indexOf('TaskTitle')],
                        Description: values[header.indexOf('Description')],
                        Points: values[header.indexOf('Points')],
                        DueDate: values[header.indexOf('DueDate')],
                        Status: values[header.indexOf('Status')],
                        EmployeeIDs: values[header.indexOf('EmployeeIDs')],
                        Approvals: approvalsIdx >= 0 && values.length > approvalsIdx ? values[approvalsIdx] : ''
                    });
                }
            });

            if (tasks.length === 0) {
                Swal.fire("Error", "No valid data rows found in CSV.", "error");
                return;
            }

            // Confirm before importing
            Swal.fire({
                title: 'Confirm Import',
                html: `<p>You are about to import <strong>${tasks.length}</strong> task(s).</p><p>Continue?</p>`,
                icon: 'question',
                showCancelButton: true,
                confirmButtonText: 'Yes, Import',
                cancelButtonText: 'Cancel'
            }).then((result) => {
                if (result.isConfirmed) {
                    executeBulkImport(tasks);
                }
            });
        }

        // Parse CSV line handling quoted values
        function parseCSVLine(line) {
            const result = [];
            let current = '';
            let inQuotes = false;

            for (let i = 0; i < line.length; i++) {
                const char = line[i];

                if (char === '"') {
                    inQuotes = !inQuotes;
                } else if (char === ',' && !inQuotes) {
                    result.push(current.trim());
                    current = '';
                } else {
                    current += char;
                }
            }
            result.push(current.trim());

            return result;
        }

        // Execute bulk import via AJAX
        function executeBulkImport(tasks) {
            // Show progress
            $("#importProgress").addClass("show");
            $("#importResults").removeClass("show");
            $("#importResultsBody").empty();

            let processed = 0;
            const total = tasks.length;
            const results = [];

            // Process tasks sequentially
            function processNext() {
                if (processed >= total) {
                    // All done - show results
                    showImportResults(results);
                    return;
                }

                const task = tasks[processed];
                updateProgress(processed, total, `Processing row ${task.rowNum}...`);

                $.ajax({
                    url: "AssignTask.aspx/BulkImportTask",
                    type: "POST",
                    data: JSON.stringify({ task: task }),
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        results.push({
                            rowNum: task.rowNum,
                            success: response.d.Success,
                            message: response.d.Message
                        });
                        processed++;
                        processNext();
                    },
                    error: function (xhr) {
                        results.push({
                            rowNum: task.rowNum,
                            success: false,
                            message: "Server error: " + (xhr.responseJSON?.Message || "Unknown error")
                        });
                        processed++;
                        processNext();
                    }
                });
            }

            processNext();
        }

        // Update progress bar
        function updateProgress(current, total, text) {
            const percent = Math.round((current / total) * 100);
            $("#progressBarFill").css("width", percent + "%");
            $("#progressText").text(text);
        }

        // Show import results
        function showImportResults(results) {
            $("#importProgress").removeClass("show");
            $("#progressBarFill").css("width", "0%");

            let successCount = results.filter(r => r.success).length;
            let errorCount = results.filter(r => !r.success).length;

            let html = `<div style="margin-bottom: 15px; font-family: 'Comic Neue', cursive; font-weight: 700;">
                Success: ${successCount} | Errors: ${errorCount}
            </div>`;

            results.forEach(r => {
                html += `<div class="result-item ${r.success ? 'success' : 'error'}">
                    <span class="row-num">Row ${r.rowNum}:</span> ${r.message}
                </div>`;
            });

            $("#importResultsBody").html(html);
            $("#importResults").addClass("show");

            // Clear file selection
            $("#bulkImportFile").val('');
            selectedFile = null;
            $("#fileNameDisplay").text("Choose CSV/Excel File...");
            $("#btnBulkImport").prop("disabled", true);

            // Show summary
            if (errorCount === 0) {
                Swal.fire("Success!", `All ${successCount} tasks imported successfully!`, "success");
            } else if (successCount === 0) {
                Swal.fire("Failed", `All ${errorCount} tasks failed to import. Check results below.`, "error");
            } else {
                Swal.fire("Partial Success", `${successCount} tasks imported, ${errorCount} failed. Check results below.`, "warning");
            }
        }

        // ========== Dynamic Status Loading ==========
        (function loadStatuses() {
            $.ajax({
                url: "AssignTask.aspx/GetActiveStatuses",
                type: "POST",
                data: "{}",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (resp) {
                    var ddl = $("#<%= ddlStatus.ClientID %>");
                    var current = ddl.val();
                    ddl.find("option:not(:first)").remove();
                    resp.d.forEach(function (s) {
                        ddl.append($("<option>").val(s.name).text(s.name));
                    });
                    if (current) ddl.val(current);
                }
            });
        })();

        // ========== Approval Levels ==========
        var approvalLevels = [];
        var rolesCache = null;

        function loadRoles(callback) {
            if (rolesCache) { callback(rolesCache); return; }
            $.ajax({
                url: "AssignTask.aspx/GetRoles",
                type: "POST",
                data: "{}",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (resp) {
                    rolesCache = resp.d;
                    callback(rolesCache);
                }
            });
        }

        $("#btnAddApprovalLevel").on("click", function () {
            loadRoles(function (roles) {
                addApprovalRow(roles);
            });
        });

        function addApprovalRow(roles) {
            var level = approvalLevels.length + 1;
            var id = Date.now();
            approvalLevels.push({ id: id, level: level, roleId: 0, employeeId: 0 });

            var roleOptions = '<option value="">Select Role</option>';
            roles.forEach(function (r) {
                roleOptions += '<option value="' + r.id + '">' + r.name + '</option>';
            });

            var html = '<div class="approval-row" data-id="' + id + '">' +
                '<span class="level-num">' + level + '</span>' +
                '<select class="approval-role">' + roleOptions + '</select>' +
                '<select class="approval-employee" disabled><option value="">Select Employee</option></select>' +
                '<button type="button" class="btn-remove-level" title="Remove"><i class="fas fa-times"></i></button>' +
                '</div>';
            $("#approvalLevelsContainer").append(html);
            $("#noApprovalsMsg").hide();
            updateApprovalHidden();
        }

        // Role change → load employees for that role
        $(document).on("change", ".approval-role", function () {
            var row = $(this).closest(".approval-row");
            var empSelect = row.find(".approval-employee");
            var roleId = $(this).val();

            empSelect.html('<option value="">Loading...</option>').prop("disabled", true);

            if (!roleId) {
                empSelect.html('<option value="">Select Employee</option>');
                updateApprovalHidden();
                return;
            }

            $.ajax({
                url: "AssignTask.aspx/GetEmployeesByRole",
                type: "POST",
                data: JSON.stringify({ roleId: parseInt(roleId) }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (resp) {
                    var opts = '<option value="">Select Employee</option>';
                    resp.d.forEach(function (e) {
                        opts += '<option value="' + e.id + '">' + e.name + '</option>';
                    });
                    empSelect.html(opts).prop("disabled", false);
                }
            });
            updateApprovalHidden();
        });

        $(document).on("change", ".approval-employee", function () {
            updateApprovalHidden();
        });

        // Remove approval level
        $(document).on("click", ".btn-remove-level", function () {
            var row = $(this).closest(".approval-row");
            var id = row.data("id");
            approvalLevels = approvalLevels.filter(function (a) { return a.id !== id; });
            row.remove();
            renumberApprovalLevels();
            if (approvalLevels.length === 0) $("#noApprovalsMsg").show();
            updateApprovalHidden();
        });

        function renumberApprovalLevels() {
            $(".approval-row").each(function (i) {
                $(this).find(".level-num").text(i + 1);
                if (approvalLevels[i]) approvalLevels[i].level = i + 1;
            });
        }

        function updateApprovalHidden() {
            // Build "Level:RoleID:EmployeeID,..." string
            var parts = [];
            $(".approval-row").each(function (i) {
                var roleId = $(this).find(".approval-role").val() || "0";
                var empId = $(this).find(".approval-employee").val() || "0";
                if (empId && empId !== "0") {
                    parts.push((i + 1) + ":" + roleId + ":" + empId);
                }
            });
            $("#<%= hfApprovalData.ClientID %>").val(parts.join(","));
        }


    </script>
</asp:Content>
