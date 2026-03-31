<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="WebForm1.aspx.cs" Inherits="WorkTree.Pages.WebForm1" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Email Composer</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link href="../Libs/bootstrap-icons/bootstrap-icons.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="../Styles/sweetalert2.min.css" />
    <style>
      body {
        background-color: #1e1e2f;
        color: #f1f1f1;
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    }

    .email-composer-container {
        padding: 30px;
        background-color: #2b2b3c;
        border-radius: 12px;
        box-shadow: 0 4px 15px rgba(0, 0, 0, 0.5);
    }

    table {
        width: 100%;
        border-collapse: separate;
        border-spacing: 0 20px;
    }

    th {
        background-color: #3a3a4f;
        padding: 15px;
        border-radius: 10px;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    td {
        padding: 15px;
        background-color: #3a3a4f;
        border-radius: 10px;
        text-align: center;
        transition: background-color 0.3s;
    }

    textarea {
        width: 100%;
        height: 50px;
        background-color: #252536;
        color: #fff;
        border: none;
        border-radius: 5px;
        padding: 10px;
        resize: none;
    }

    select {
        width: 100%;
        padding: 10px;
        background-color: #252536;
        color: #fff;
        border-radius: 5px;
        border: none;
    }

    .status-container {
        position: relative;
    }

    .status-checkbox {
        display: none;
    }

    .status-label {
        cursor: pointer;
        padding: 10px 20px;
        border-radius: 5px;
        background-color: #ff9f43;
        color: #fff;
        display: inline-block;
        transition: background-color 0.3s, color 0.3s;
    }

    .status-checkbox:checked + .status-label {
        background-color: #2ecc71;
    }

    .add-row-btn {
        margin-top: 20px;
        padding: 10px 20px;
        border: none;
        border-radius: 5px;
        background-color: #4e4e70;
        color: #fff;
        cursor: pointer;
        transition: background-color 0.3s;
    }

    .add-row-btn:hover {
        background-color: #6c6c90;
    }

    tr {
        opacity: 0;
        transform: translateY(20px);
        transition: opacity 0.5s ease, transform 0.5s ease;
    }

    tr.show-row {
        opacity: 1;
        transform: translateY(0);
    }
    </style>
</head>
<body>
    <div class="email-composer-container">
        <h2>Email Composer</h2>
        <form id="form1" runat="server">
            <input type="text" id="emailSubject" placeholder="Subject" required />
            <table id="taskTable">
                <thead>
                    <tr>
                        <th>Project</th>
                        <th>Module</th>
                        <th>Task</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <!-- Dynamic rows will be added here -->
                </tbody>
            </table>
            <button type="button" id="addRowBtn" class="add-row-btn">Add Row</button>
            <button type="button" id="sendEmailBtn" class="send-email-btn">Send Email</button>
        </form>
    </div>

    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script>
        $(document).ready(function () {
            fetchProjects();

            function addNewRow() {
                var rowId = Date.now();
                var rowHtml = `<tr>
                <td>
                    <select class="project-dropdown">
                        <option value="">Select Project</option>
                    </select>
                </td>
                <td>
                    <select class="module-dropdown">
                        <option value="">Select Module</option>
                    </select>
                </td>
                <td>
                    <textarea class="task-area"></textarea>
                </td>
                <td class="status-container">
                    <input type="checkbox" class="status-checkbox" id="statusCheckbox${rowId}" />
                    <label for="statusCheckbox${rowId}" class="status-label">Pending</label>
                </td>
                <td>
                    <button type="button" class="remove-row-btn">Remove</button>
                </td>
            </tr>`;
                var newRow = $(rowHtml).appendTo('#taskTable tbody');
                setTimeout(function () {
                    newRow.addClass('show-row');
                }, 10);
                fetchProjects();
            }

            $(document).on('click', '.status-label', function () {
                var checkbox = $(this).prev('.status-checkbox');
                checkbox.prop('checked', !checkbox.prop('checked')).trigger('change');
            });

            $(document).on('change', '.status-checkbox', function () {
                var label = $(this).next('.status-label');
                label.text($(this).is(':checked') ? 'Completed' : 'Pending');
            });

            $('#addRowBtn').off('click').on('click', function () {
                addNewRow();
            });

            $(document).on('change', '.project-dropdown', function () {
                var projectId = $(this).val();
                var moduleDropdown = $(this).closest('tr').find('.module-dropdown');
                loadModules(projectId, moduleDropdown);
            });

            $(document).on('click', '.remove-row-btn', function () {
                $(this).closest('tr').remove();
            });

            function fetchProjects() {
                $.ajax({
                    type: "POST",
                    url: "HomeQA.aspx/GetProjectHeaderData",
                    data: '{}',
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        var projects = response.d;
                        var projectDropdown = $('#projectName');
                        projectDropdown.empty(); // Clear the dropdown
                        projectDropdown.append('<option value="">Select Project</option>'); // Default option

                        $.each(projects, function (index, project) {
                            projectDropdown.append('<option value="' + project.ProjectId + '">' + project.ProjectName + '</option>');
                        });
                    },
                    error: function (err) {
                        console.log("Error fetching projects: ", err);
                    }
                });
            }
            function loadModules(projectId, moduleDropdown)  {
                $.ajax({
                    type: "POST",
                    url: "HomeQA.aspx/GetModuleData",
                    data: JSON.stringify({ projectId: projectId }), 
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        var modules = response.d;
                        moduleDropdown.empty(); 
                        moduleDropdown.append('<option value="">Select Module</option>'); 

                        $.each(modules, function (index, module) {
                            moduleDropdown.append('<option value="' + module.ModuleId + '">' + module.ModuleName + '</option>');
                        });
                    },
                    error: function (err) {
                        console.log("Error fetching modules: ", err);
                    }
                });
            }
            function sendEmail() {
                var subject = $('#emailSubject').val();
                var tableData = [];
                $('#taskTable tbody tr').each(function () {
                    var row = $(this);
                    var project = row.find('.project-dropdown').val();
                    var module = row.find('.module-dropdown').val();
                    var task = row.find('.task-area').val();
                    var status = row.find('.status-checkbox').is(':checked') ? 'Completed' : 'Pending';
                    tableData.push({ Project: project, Module: module, Task: task, Status: status });
                });

                $.ajax({
                    type: "POST",
                    url: "WebForm1.aspx/SendEmail",
                    data: JSON.stringify({ subject: subject, tableData: tableData }),
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        alert("Email sent successfully!");
                    },
                    error: function (error) {
                        console.error("Error sending email:", error);
                    }
                });
            }
        });
    </script>
</body>
</html>