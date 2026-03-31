using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Microsoft.AspNet.SignalR;

 namespace WorkTree.Pages
{
    public class SignalRHub : Hub
    {
        public void SendNotification(string message)
        {
            // Broadcast message to all connected clients
            Clients.All.receiveNotification(message);
        }
    }
}