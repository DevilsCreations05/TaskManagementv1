<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="WebForm6.aspx.cs" Inherits="WorkTree.Pages.WebForm6" %>
<!DOCTYPE html>
<html>
<head>
    <title>WhatsApp Messages</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="styles.css" />
    <style>
        body {
    font-family: Arial, sans-serif;
    background-color: #f4f4f9;
    margin: 0;
    padding: 0;
}

.container {
    max-width: 800px;
    margin: 20px auto;
    background: #fff;
    padding: 20px;
    border-radius: 8px;
    box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
}

h1 {
    text-align: center;
    color: #333;
}

.notifications {
    border: 1px solid #ddd;
    border-radius: 8px;
    padding: 10px;
    max-height: 400px;
    overflow-y: auto;
    background-color: #fefefe;
}

.message {
    padding: 10px;
    border-bottom: 1px solid #eee;
}

.message:last-child {
    border-bottom: none;
}

.message strong {
    color: #007bff;
}

.message em {
    display: block;
    font-size: 0.8em;
    color: #666;
    margin-top: 5px;
}

    </style>
    <script>
        // Fetch messages dynamically
        async function fetchMessages() {
            try {
                const response = await fetch('http://localhost:3000/messages');
                if (!response.ok) {
                    throw new Error(`HTTP error! status: ${response.status}`);
                }
                const messages = await response.json();
                const container = document.getElementById('messageContainer');
                container.innerHTML = ''; // Clear old messages
                messages.forEach(msg => {
                    const messageDiv = document.createElement('div');
                    messageDiv.className = 'message';
                    messageDiv.innerHTML = `
                <strong>${msg.from}:</strong> ${msg.body}
                <em>${new Date(msg.timestamp).toLocaleString()}</em>
            `;
                    container.appendChild(messageDiv);
                });
            } catch (error) {
                console.error('Error fetching messages:', error);
            }
        }


        // Refresh every 5 seconds
        setInterval(fetchMessages, 5000);
        window.onload = fetchMessages;
    </script>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <h1>WhatsApp Messages</h1>
            <div id="messageContainer" class="notifications">
            </div>
        </div>
    </form>
</body>
</html>
