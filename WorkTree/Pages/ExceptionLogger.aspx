<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ExceptionLogger.aspx.cs" Inherits="WorkTree.Pages.ExceptionLogger" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Exception Logger</title>
    <link rel="stylesheet" href="../Libs/fontawesome/css/all.min.css" />
    <link rel="stylesheet" href="../Styles/sweetalert2.min.css" />
    <script src="../Scripts/sweetalert2.min.js"></script>
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <style>
    body {
            font-family: 'Arial', sans-serif;
            background-color: #f8f9fa;
            margin: 0;
            padding: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0px 4px 15px rgba(0, 0, 0, 0.2);
            width: 100%;
            text-align: center;
            animation: fadeIn 0.5s ease-in-out;
        }
        h2 {
            color: #d9534f;
        }
        .exception-box {
            background: #fff3cd;
            color: #856404;
            padding: 20px;
            border-radius: 10px;
            margin-top: 15px;
            font-size: 16px;
            word-wrap: break-word;
            max-height: 250px;
            overflow-y: auto;
            box-shadow: inset 0px 0px 5px rgba(0, 0, 0, 0.1);
            margin-bottom:15px;
        }
        .error-gif {
            width: 120px;
            height: auto;
            margin: 15px 0;
        }
      .btn-report {
            background: transparent;
            color: #28a745;
            padding: 12px 25px;
            border: 2px solid #28a745;
            border-radius: 8px;
            font-size: 18px;
            cursor: pointer;
            transition: all 0.3s ease-in-out;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            margin:0 auto;
        }
        .btn-report:hover {
            background: #28a745;
            color: white;
            transform: scale(1.05);
        }

        /* No Internet Message */
        .no-internet {
            position: fixed;
            bottom: 20px;
            left: 50%;
            transform: translateX(-50%);
            background: #dc3545;
            color: white;
            padding: 12px 20px;
            border-radius: 8px;
            display: none;
            font-size: 14px;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
            animation: slideUp 0.5s ease-in-out;
        }
        @keyframes slideUp {
            from { transform: translate(-50%, 20px); opacity: 0; }
            to { transform: translate(-50%, 0); opacity: 1; }
        }
    </style>
</head>
<body>
 <form id="form1" runat="server">
        <div class="container">
            <h2><i class="fas fa-exclamation-triangle"></i> An Error Occurred</h2>
             <img id="errorGif" class="error-gif" src="https://media2.giphy.com/media/v1.Y2lkPTc5MGI3NjExeHc1c256cjBvZTR1NXpvOWtjZ251MGw5eWsyMGJ4dGs2aGJxbW43YiZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9Zw/2IudUHdI075HL02Pkk/giphy.gif" alt="Error Illustration">
            <div class="exception-box">
                <asp:Literal ID="litExceptionMessage" runat="server"></asp:Literal>
            </div>
            <button type="button" class="btn-report" onclick="reportError()">
                <i class="fas fa-paper-plane"></i> Report to IT
            </button>
        </div>
        <div id="noInternetMessage" class="no-internet">
            <i class="fas fa-wifi"></i> No Internet Connection!
        </div>
    </form>

    <script>
        function setGifBasedOnError(errorMessage) {
            let gifUrl = "https://media.giphy.com/media/3o7abKhOpu0NwenH3O/giphy.gif"; 
            if (errorMessage.includes("database")) {
                gifUrl = "https://media.giphy.com/media/VbnUQpnihPSIgIXuZv/giphy.gif";
            } else if (errorMessage.includes("network")) {
                gifUrl = "https://media.giphy.com/media/TqiwHbFBaZ4ti/giphy.gif";
            } else if (errorMessage.includes("not found")) {
                gifUrl = "https://media.giphy.com/media/14uQ3cOFteDaU/giphy.gif";
            }
            document.getElementById("errorGif").src = gifUrl;
        }

        function reportError() {
            if (!navigator.onLine) {
                Swal.fire('No Internet!', 'Please check your connection and try again.', 'warning');
                return;
            }
            Swal.fire({
                title: 'Reporting Error...',
                text: 'Please wait...',
                icon: 'info',
                allowOutsideClick: false,
                showConfirmButton: false
            });

            $.ajax({
                type: "POST",
                url: "ExceptionLogger.aspx/ReportError",
                data: '{}',
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    Swal.fire('Success!', 'Error reported successfully.', 'success');
                },
                error: function () {
                    Swal.fire('Error!', 'Failed to report error. Please try again later.', 'error');
                }
            });
        }

        window.onload = function () {
            const errorMessage = document.getElementById("litExceptionMessage").innerText.toLowerCase();
            setGifBasedOnError(errorMessage);
        };
        function checkInternet() {
            if (!navigator.onLine) {
                document.getElementById("noInternetMessage").style.display = "block";
                setTimeout(() => {
                    document.getElementById("noInternetMessage").style.display = "none";
                }, 3000);
                return false; // Prevent button click when offline
            }
            return true; // Allow button click if online
        }

        // Auto-detect Internet Disconnection
        window.addEventListener('offline', () => {
            document.getElementById("noInternetMessage").style.display = "block";
        });

        // Auto-detect Internet Reconnection
        window.addEventListener('online', () => {
            document.getElementById("noInternetMessage").style.display = "none";
        });
    </script>
</body>
</html>
