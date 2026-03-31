<%@ Page Title="User Mapping" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="UserMapping.aspx.cs" Inherits="WorkTree.Pages.UserMapping" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="../Styles/select2.min.css" rel="stylesheet" />
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/select2.min.js"></script>
    <style>
        .mapping-container {
            padding: 20px;
        }
        .employee-select {
            width: 100%;
            margin-bottom: 20px;
        }
        .Employee-list {
            margin-top: 20px;
        }
        .role-item {
            padding: 10px;
            margin: 5px 0;
            border: 1px solid #ddd;
            border-radius: 4px;
            cursor: pointer;
        }
        .role-item.selected {
            background-color: #e3f2fd;
            border-color: #2196f3;
        }
        .save-button {
            margin-top: 20px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="mapping-container">
        <h2>User Role Mapping</h2>
        
        <div class="form-group">
            <label for="ddlEmployees">Select Employee:</label>
            <select id="ddlEmployees" class="form-control employee-select">
                <option value="">Select an employee...</option>
            </select>
        </div>

        <div class="Employee-list">
            <h3>Employees</h3>
            <div id="empContainer">
                <!-- Employees will be populated here -->
            </div>
        </div>

        <asp:Button ID="btnSave" runat="server" Text="Save Mapping" CssClass="btn btn-primary save-button" OnClick="btnSave_Click" />
    </div>

    <script type="text/javascript">
        $(document).ready(function () {
            // Initialize Select2
            $('#ddlEmployees').select2({
                placeholder: "Select an employee...",
                allowClear: true
            });

            // Load employees
            loadEmployees();

            // Handle role selection
            $(document).on('click', '.role-item', function () {
                $(this).toggleClass('selected');
            });
        });

        function loadEmployees() {
            $.ajax({
                type: "POST",
                url: "UserMapping.aspx/GetEmployees",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var employees = response.d;
                    var select = $('#ddlEmployees');
                    select.empty();
                    select.append($('<option></option>').val('').text('Select an employee...'));
                    
                    $.each(employees, function (index, employee) {
                        select.append($('<option></option>')
                            .val(employee.Id)
                            .text(employee.EmployeeName + ' (' + employee.EmployeeID + ')'));
                    });
                }
            });
        }

        function loadEmployees() {
            $.ajax({
                type: "POST",
                url: "UserMapping.aspx/GetRoles",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var roles = response.d;
                    var container = $('#empContainer');
                    container.empty();
                    
                    $.each(roles, function (index, role) {
                        container.append(
                            $('<div></div>')
                                .addClass('role-item')
                                .attr('data-roleid', role.EmployeeID)
                                .text(role.EmployeeName)
                        );
                    });
                }
            });
        }

        $('#ddlEmployees').on('change', function () {
            var selectedEmployeeId = $(this).val();
            if (selectedEmployeeId) {
                loadEmployees();
                loadExistingMappings(selectedEmployeeId);
            }
        });

        function loadExistingMappings(employeeId) {
            $.ajax({
                type: "POST",
                url: "UserMapping.aspx/GetExistingMappings",
                data: JSON.stringify({ employeeId: employeeId }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var mappings = response.d;
                    $('.role-item').removeClass('selected');
                    
                    $.each(mappings, function (index, mapping) {
                        $('.role-item[data-roleid="' + mapping.RoleID + '"]').addClass('selected');
                    });
                }
            });
        }
    </script>
</asp:Content> 