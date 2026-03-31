<%@ Page Language="C#" AutoEventWireup="true" CodeFile="DataTransfer.aspx.cs" Inherits="WorkTree.Pages.DataTransfer" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>SQL Server to SQLite Data Transfer</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .container { max-width: 800px; margin: 0 auto; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input[type="text"], select { width: 100%; padding: 8px; border: 1px solid #ccc; border-radius: 4px; }
        .button { background-color: #4CAF50; color: white; padding: 10px 20px; border: none; border-radius: 4px; cursor: pointer; }
        .button:hover { background-color: #45a049; }
        .status { margin-top: 20px; padding: 10px; border-radius: 4px; }
        .success { background-color: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
        .error { background-color: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
        .info { background-color: #d1ecf1; color: #0c5460; border: 1px solid #b6d4db; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <h1>SQL Server to SQLite Data Transfer</h1>
            
            <div class="form-group">
                <label for="txtConnectionString">SQL Server Connection String:</label>
                <asp:TextBox ID="txtConnectionString" runat="server" CssClass="form-control" 
                    placeholder="Server=localhost;Database=YourDB;Integrated Security=true;"></asp:TextBox>
            </div>
            
            <div class="form-group">
                <asp:Button ID="btnConnect" runat="server" Text="Connect & Load Tables" 
                    CssClass="button" OnClick="btnConnect_Click" />
            </div>
            
            <div class="form-group">
                <label for="ddlTables">Select Table:</label>
                <asp:DropDownList ID="ddlTables" runat="server" CssClass="form-control" 
                    AutoPostBack="true" OnSelectedIndexChanged="ddlTables_SelectedIndexChanged">
                </asp:DropDownList>
            </div>
            
            <div class="form-group">
                <label for="txtSQLitePath">SQLite Database Path:</label>
                <asp:TextBox ID="txtSQLitePath" runat="server" CssClass="form-control" 
                    placeholder="C:\path\to\database.sqlite"></asp:TextBox>
                <br />
                <label for="fileUpload">Or Upload SQLite Database:</label>
                <asp:FileUpload ID="fileUpload" runat="server" accept=".sqlite,.db,.sqlite3" />
                <asp:Button ID="btnUpload" runat="server" Text="Upload" CssClass="button" 
                    OnClick="btnUpload_Click" />
            </div>
            
            <div class="form-group">
                <asp:Button ID="btnTransfer" runat="server" Text="Transfer Data to SQLite" 
                    CssClass="button" OnClick="btnTransfer_Click" />
            </div>
            
            <asp:Label ID="lblStatus" runat="server" CssClass="status"></asp:Label>
            
            <div class="form-group">
                <asp:Label ID="lblTableInfo" runat="server"></asp:Label>
            </div>
        </div>
    </form>
</body>
</html>