<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="WebForm5.aspx.cs" Inherits="WorkTree.Pages.WebForm5" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link href="../Styles/TableStyles.css" rel="stylesheet" />
</head>

<body>
    <form id="form1" runat="server">
        <div>
            <div>
                <input type="text" value="filte1" id="param1" placeholder="Filter 1" />
                <input type="text" value="filte2" id="param2" placeholder="Filter 2" />
                <button type="button" class="applyFilter" onclick="applyFilters()">Apply Filters</button>
                <button type="button" class="resetFilter" onclick="applyFilters()">Reset Filters</button>
            </div>
            <div id="tableContainer" style="margin-top: 20px; text-align: center"></div>
        </div>
        <script src="../Modals.js/TabuleCreation.js"></script>
        <script src="../Scripts/ajaxLib.js"></script>

        <script>
            function applyFilters() {
                TableModule.fetchAndRenderTable({
                    fieldIds: ["param1", "param2"],
                    apiUrl: "BaseMethods.aspx/GetFilteredData",
                    tableContainerId: "tableContainer",
                    sp_procedure: "Sp_TestJavaScriptModule",
                    tableStyles: {
                        width: "80%",
                        backgroundColor: "#081c59",
                        textColor: "#333",
                        headerBackgroundColor: "#081c59",
                        headerTextColor: "#fff"
                    },
                    pageIndex: 0,
                    pageSize: 2
                });
            }

        </script>
    </form>
</body>
</html>
