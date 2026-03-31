<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="InvoiceUpload.aspx.cs" Inherits="WorkTree.Pages.InvoiceUpload" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Invoice Processor</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
</head>
<body>
    <form id="form1" runat="server">
        <asp:FileUpload ID="fileUpload" runat="server" />
        <asp:Button ID="btnUpload" runat="server" Text="Upload and Process" OnClick="btnUpload_Click" />
        <br /><br />
        <asp:GridView ID="gridInvoice" runat="server" AutoGenerateColumns="true" BorderWidth="1" />
    </form>
</body>
</html>
