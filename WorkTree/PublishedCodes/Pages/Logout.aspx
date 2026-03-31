<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Logout.aspx.cs" Inherits="WorkTree.Pages.Logout" %>

<!DOCTYPE html>
<html>
<head>
    <title>Logging Out...</title>
    <meta name="viewport" content="width=device-width" />
    <link rel="stylesheet" href="../Styles/sweetalert2.min.css" />
    <style>
        body {
            margin: 0;
            background: linear-gradient(to right, #2c3e50, #3498db);
            color: white;
            font-family: 'Segoe UI', sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            overflow: hidden;
        }

        .logout-container {
            text-align: center;
            animation: fadeInUp 1s ease-out forwards;
        }

        .logout-container h1 {
            font-size: 2.5em;
            margin-bottom: 10px;
        }

        .logout-container p {
            font-size: 1.2em;
            margin-bottom: 30px;
        }

        .progress-bar {
            width: 300px;
            height: 10px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 5px;
            overflow: hidden;
            margin: 0 auto;
        }

        .progress {
            height: 100%;
            width: 0%;
            background-color: #ffffff;
            animation: loadProgress 3s linear forwards;
        }

        @keyframes loadProgress {
            to { width: 100%; }
        }

        @keyframes fadeInUp {
            from {
                transform: translateY(40px);
                opacity: 0;
            }
            to {
                transform: translateY(0px);
                opacity: 1;
            }
        }
    </style>
</head>
<body>
    <div class="logout-container">
        <h1>Signing You Out</h1>
        <p>Please wait while we safely log you out...</p>
        <div class="progress-bar">
            <div class="progress"></div>
        </div>
    </div>

    <script>
        // Redirect to login after animation
        setTimeout(() => {
            window.location.href = 'Login.aspx';
        }, 3000);
    </script>
</body>
</html>