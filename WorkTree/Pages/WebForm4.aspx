<%@ Page Language="C#" Async="true" AutoEventWireup="true" CodeBehind="WebForm4.aspx.cs" Inherits="WorkTree.Pages.WebForm4" %>


<!DOCTYPE html>
<html>
<head runat="server">
    <title>Chat with AI</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <h2>Chat with AI</h2>
            <asp:Panel ID="ChatPanel" runat="server" ScrollBars="Vertical" Height="400px" Width="400px">
                <asp:Literal ID="ChatHistory" runat="server"></asp:Literal>
            </asp:Panel>
            <br />
            <asp:TextBox ID="UserMessage" runat="server" Width="300px" placeholder="Type your message here..."></asp:TextBox>
            <asp:Button ID="SendButton" runat="server" Text="Send" OnClick="SendButton_Click" />
        </div>
    </form>
</body>
</html>
