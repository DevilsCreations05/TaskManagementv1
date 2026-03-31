<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AccessDenied.aspx.cs" Inherits="WorkTree.Pages.AccessDenied" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Access Denied</title>
     <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="../Content/bootstrap.min.css" rel="stylesheet" />
    <style>
        .access-denied-container {
            text-align: center;
            margin-top: 100px;
        }
        .error-icon {
            font-size: 72px;
            color: #dc3545;
            margin-bottom: 20px;
        }
        .error-message {
            font-size: 24px;
            color: #343a40;
            margin-bottom: 30px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <div class="access-denied-container">
                <div class="error-icon">
                    <i class="glyphicon glyphicon-lock"></i>
                </div>
                <div class="error-message">
                    <h1>Access Denied</h1>
                    <p>You do not have permission to access this page.</p>
                </div>
                <div>
                    <asp:Button ID="btnGoBack" runat="server" Text="Go Back" CssClass="btn btn-primary" OnClick="btnGoBack_Click" />
                    <asp:Button ID="btnGoHome" runat="server" Text="Go to Home" CssClass="btn btn-default" OnClick="btnGoHome_Click" />
                </div>
            </div>
        </div>
    </form>
</body>
</html> 