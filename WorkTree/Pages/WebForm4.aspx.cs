using System;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

namespace WorkTree.Pages
{
    public partial class WebForm4 : System.Web.UI.Page
    {
        private static readonly string apiKey = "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";
        private static readonly string endpoint = "https://api.deepseek.com/chat/completions";

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected async void SendButton_Click(object sender, EventArgs e)
        {
            string userMessage = UserMessage.Text.Trim();
            if (string.IsNullOrWhiteSpace(userMessage))
                return;

            string chatHistory = ChatHistory.Text;
            string aiReply = await GetAIResponse(userMessage);

            ChatHistory.Text += $"<b>You:</b> {userMessage}<br/>";
            ChatHistory.Text += $"<b>AI:</b> {aiReply}<br/><br/>";
            UserMessage.Text = "";
        }

        private async Task<string> GetAIResponse(string prompt)
        {
            using (var client = new HttpClient())
            {
                client.DefaultRequestHeaders.Add("Authorization", $"Bearer {apiKey}");
                client.DefaultRequestHeaders.Add("HTTP-Referer", "http://localhost");
                client.DefaultRequestHeaders.Add("X-Title", "WorkTree AI");

                var requestBody = new
                {
                    model = "deepseek/deepseek-chat-v3-0324:free",
                    messages = new object[]
                    {
                new { role = "user", content = prompt }
                    }
                };

                var json = JsonConvert.SerializeObject(requestBody);
                var content = new StringContent(json, Encoding.UTF8, "application/json");

                var response = await client.PostAsync(endpoint, content);
                var responseString = await response.Content.ReadAsStringAsync();

                if (!response.IsSuccessStatusCode)
                {
                    return $"API Error: {response.StatusCode}<br/>{responseString}";
                }

                try
                {
                    dynamic result = JsonConvert.DeserializeObject(responseString);
                    return result.choices[0].message.content.ToString();
                }
                catch (Exception ex)
                {
                    return $"Error parsing response: {ex.Message}<br/>{responseString}";
                }
            }
        }



    }
}