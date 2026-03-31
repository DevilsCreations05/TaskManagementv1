using System;
using System.Collections.Generic;
using System.IO;
using System.Web.Script.Serialization;

public partial class Webhook : System.Web.UI.Page
{
    // Static list to hold messages temporarily
    public static List<Message> Messages = new List<Message>();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Request.HttpMethod == "POST")
        {
            using (var reader = new StreamReader(Request.InputStream))
            {
                string requestBody = reader.ReadToEnd();
                ProcessIncomingMessage(requestBody);
            }
        }
    }

    private void ProcessIncomingMessage(string json)
    {
        var serializer = new JavaScriptSerializer();
        dynamic data = serializer.DeserializeObject(json);

        // Extract messages from the incoming webhook payload
        var messages = data["entry"][0]["changes"][0]["value"]["messages"];
        if (messages != null)
        {
            foreach (var message in messages)
            {
                string chatId = message["from"];
                string text = message["text"]?["body"] ?? "Unsupported message type";
                DateTime timestamp = DateTimeOffset
                    .FromUnixTimeSeconds(Convert.ToInt64(message["timestamp"]))
                    .DateTime;

                // Add to the static list
                Messages.Add(new Message
                {
                    ChatId = chatId,
                    Sender = chatId, // For simplicity, using chatId as sender
                    Text = text,
                    Timestamp = timestamp
                });
            }
        }
    }

    // Message structure
    public class Message
    {
        public string ChatId { get; set; }
        public string Sender { get; set; }
        public string Text { get; set; }
        public DateTime Timestamp { get; set; }
    }
}
