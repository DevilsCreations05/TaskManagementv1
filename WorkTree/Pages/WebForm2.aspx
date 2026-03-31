<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="WebForm2.aspx.cs" Inherits="WorkTree.Pages.WebForm2" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
        <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/jquery-ui.min.js"></script>
    <link rel="stylesheet" href="../Styles/jquery-ui.min.css">
    <link href="../Styles/bootstrap.min.css" rel="stylesheet">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title></title>
    <style>

    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <span class="text-secondary-emphasis">Enter Msg : </span>
            <asp:TextBox CssClass="input-group-text" runat="server" ID="txtPass"></asp:TextBox><br />
            <asp:LinkButton runat="server" ID="lnkRedirect" CssClass="btn btn-outline-info" OnClick="Unnamed_Click">Click To Redirect</asp:LinkButton>
        </div>
    </form>
</body>
</html>
