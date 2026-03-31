<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="ViewAssignedTasks.aspx.cs" Inherits="WorkTree.Pages.ViewAssignedTasks" %>
<%@ Register Src="~/Modules/NotesPopup.ascx" TagPrefix="uc" TagName="NotesPopup" %>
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
    <%--<script src="../Modals.js/TabuleCreation.js"></script>--%>
    <script src="../Modals.js/TabuleCreationWithActionButton.js"></script>
    <link href="../Styles/TableStyles.css" rel="stylesheet" />
    <link href="../Styles/FilterStyles.css" rel="stylesheet" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

<div style="height:80px;"></div>
<div>
    <div style="margin-left: 5%; text-align: left;">
        <button type="button" id="toggleFilter" class="filter-toggle-btn">
            <i class="fas fa-filter"></i> Filters
        </button>
    </div>
<!-- Filter Container -->
<div id="filterPanel" class="classic-filter-box hidden">
    <div class="classic-filter-header">Filter Tasks</div>
    <div class="classic-filter-body">
        <div id="dynamicFiltersContainer" class="classic-filter-fields"></div>
        <div class="classic-filter-actions">
            <button type="button" id="btnLogFilters" class="classic-filter-btn" onclick="applyFilters()">Apply Filters</button>
        </div>
    </div>
</div>
        <div id="tableContainer" style="margin-top:10px"></div>
    </div>
        <uc:NotesPopup runat="server" ID="NotesPopup" />
    <script>
        loadDynamicFilter({
            filterName: "Projects",
            webMethod: "GetActiveProjects",
            textField: "ProjectName",
            valueField: "ProjectID",
            isMulti: true
        });
    </script>
    <script>
        // Load data on page load
        $(document).ready(function() {
            applyFilters();
        });

        function applyFilters() {
            TableModule2.fetchAndRenderTable({
                fieldIds: ["Projects"],
                apiUrl: "BaseMethods.aspx/GetFilteredData",
                tableContainerId: "tableContainer",
                sp_procedure: "usp_GetTaskDetails",
                tableStyles: {
                    width: "80%",
                    backgroundColor: "#12457c",
                    textColor: "#333",
                    headerBackgroundColor: "#4070f4",
                    headerTextColor: "#fff"
                },
                pageIndex: 0,
                pageSize: 50,
                rowActions: [
                    {
                        label: "Notes",
                        functionName: "showNotesPopup",
                        paramNames: ["TaskID", "AssignedTo"],
                        staticParams: {
                            allowEdit: false,
                            bgColor: "#fffefc",
                            buttonColor: "#3498db"
                        }
                    }
                ]
            });
        }
    </script>

</asp:Content>
