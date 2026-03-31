<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DiagnoseDashboard.aspx.cs" Inherits="WorkTree.Pages.DiagnoseDashboard" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Dashboard Diagnosis</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .result { background: #f5f5f5; padding: 10px; margin: 10px 0; border-left: 4px solid #007acc; }
        .error { border-left-color: #d32f2f; background: #ffebee; }
        .success { border-left-color: #388e3c; background: #e8f5e9; }
        table { border-collapse: collapse; width: 100%; margin: 10px 0; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #f2f2f2; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <h1>Admin Dashboard Diagnosis</h1>
        <asp:Button ID="btnDiagnose" runat="server" Text="Run Diagnosis" OnClick="btnDiagnose_Click" />
        
        <asp:Literal ID="resultsLiteral" runat="server"></asp:Literal>
    </form>
</body>
</html>