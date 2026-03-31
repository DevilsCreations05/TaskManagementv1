using System;
using System.Web.Services;

namespace WorkTree.Handlers
{
    public class LocalCheckoutHandler
    {
        [WebMethod]
        public static object GenerateProtocolUrl(string repoUrl, string destinationPath, string repoType)
        {
            try
            {
                // Create a custom protocol URL that a local handler can process
                // Format: worktree://checkout?type=git&url=encodedUrl&path=encodedPath
                string encodedUrl = Uri.EscapeDataString(repoUrl);
                string encodedPath = Uri.EscapeDataString(destinationPath);
                
                string protocolUrl = $"worktree://checkout?type={repoType}&url={encodedUrl}&path={encodedPath}";
                
                return new
                {
                    Success = true,
                    ProtocolUrl = protocolUrl,
                    Message = "Click the link to open in WorkTree Checkout Tool"
                };
            }
            catch (Exception ex)
            {
                return new
                {
                    Success = false,
                    Message = ex.Message
                };
            }
        }
    }
}