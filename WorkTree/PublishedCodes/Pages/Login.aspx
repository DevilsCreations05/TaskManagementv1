<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="WorkTree.Pages.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Login Page</title>
    <link rel="stylesheet" href="../Styles/bootstrap.min.css" />
    <link rel="stylesheet" href="../Libs/fontawesome/css/all.min.css" />
    <link rel="stylesheet" href="../Styles/sweetalert2.min.css" />
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/gsap.min.js"></script>
    <script src="../Scripts/sweetalert2.min.js"></script>
    <style>
        /* ============================================
           PAPER SKETCH LOGIN
           ============================================ */
        @import url('https://fonts.googleapis.com/css2?family=Comic+Neue:wght@400;700&display=swap');

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body, html {
            height: 100%;
            width: 100%;
            font-family: 'Comic Neue', cursive;
            display: flex;
            justify-content: center;
            align-items: center;
            background-color: #faf9f6;
            background-image:
                linear-gradient(rgba(26,26,26,0.03) 1px, transparent 1px),
                linear-gradient(90deg, rgba(26,26,26,0.03) 1px, transparent 1px);
            background-size: 24px 24px;
            position: relative;
            overflow: hidden;
        }

        /* Cursor */
        * { cursor: crosshair; }
        a, button, [role="button"], .btn, input[type="submit"],
        .register-container, .register-icon {
            cursor: pointer !important;
        }
        input[type="text"], input[type="password"], textarea {
            cursor: text !important;
        }

        /* Canvases */
        #loginBgCanvas {
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            pointer-events: none;
            z-index: 0;
        }

        #loginParticleCanvas {
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            pointer-events: none;
            z-index: 99999;
        }

        /* ============ LOGIN CARD ============ */
        .login-card {
            position: relative;
            background: #faf9f6;
            padding: 48px 40px 40px;
            width: 380px;
            border: 2px solid #1a1a1a;
            box-shadow: 4px 4px 0 rgba(26, 26, 26, 0.12);
            z-index: 10;
            visibility: hidden;
        }

        .login-card h1 {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.75rem;
            text-align: center;
            margin-bottom: 28px;
            color: #1a1a1a;
            text-transform: uppercase;
            letter-spacing: 4px;
            position: relative;
            padding-bottom: 14px;
        }

        .login-card h1::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 40px;
            height: 2px;
            background: #1a1a1a;
        }

        /* ============ INPUT FIELDS ============ */
        .input-wrapper {
            position: relative;
            margin-bottom: 18px;
        }

        .login-card input {
            width: 100%;
            padding: 14px 16px;
            margin-bottom: 0;
            border: 1.5px solid #d4d1ca;
            background: #fff;
            font-family: 'Comic Neue', cursive;
            font-size: 14px;
            font-weight: 700;
            color: #1a1a1a;
            transition: border-color 0.25s ease, box-shadow 0.25s ease;
            outline: none;
        }

        .login-card input:focus {
            border-color: #1a1a1a;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.08);
        }

        .login-card input::placeholder {
            color: #aaa;
            font-family: 'Comic Neue', cursive;
            font-weight: 400;
        }

        /* ============ BUTTON ============ */
        .login-card button,
        .login-card .btn {
            width: auto;
            padding: 12px 28px;
            background: #1a1a1a;
            color: #faf9f6;
            border: 2px solid #1a1a1a;
            cursor: pointer;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 14px;
            text-transform: uppercase;
            letter-spacing: 2px;
            transition: background 0.2s ease, color 0.2s ease, box-shadow 0.2s ease;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.15);
        }

        .login-card button:hover,
        .login-card .btn:hover {
            background: #faf9f6;
            color: #1a1a1a;
            box-shadow: 3px 3px 0 rgba(26, 26, 26, 0.2);
        }

        .login-card button:active,
        .login-card .btn:active {
            box-shadow: 1px 1px 0 rgba(26, 26, 26, 0.1);
            transform: translate(1px, 1px);
        }

        /* ============ ERROR STATE ============ */
        .form-control.error {
            border-color: #1a1a1a;
            background: #f5f3ef;
            animation: shake 0.4s ease;
        }

        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-4px); }
            75% { transform: translateX(4px); }
        }

        /* Error popup speech bubble */
        .popup-message {
            display: none;
            position: absolute;
            bottom: 100%;
            left: 10px;
            background: #faf9f6;
            color: #1a1a1a;
            padding: 6px 14px;
            border: 1.5px solid #1a1a1a;
            font-size: 12px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            margin-bottom: 6px;
            white-space: nowrap;
            z-index: 10;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.1);
        }

        .popup-message::after {
            content: '';
            position: absolute;
            bottom: -8px;
            left: 14px;
            width: 0; height: 0;
            border: 6px solid transparent;
            border-top-color: #1a1a1a;
            border-bottom: 0;
        }

        .popup-message::before {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 16px;
            width: 0; height: 0;
            border: 4px solid transparent;
            border-top-color: #faf9f6;
            border-bottom: 0;
            z-index: 1;
        }

        .popup-message.visible {
            display: block;
            animation: popIn 0.3s ease;
        }

        @keyframes popIn {
            0% { transform: scale(0.85); opacity: 0; }
            100% { transform: scale(1); opacity: 1; }
        }

        /* ============ REGISTER LINK ============ */
        .register-container {
            position: absolute;
            bottom: 10px;
            left: 10px;
            display: flex;
            align-items: center;
            cursor: pointer;
        }

        .register-icon {
            font-size: 14px;
            font-weight: 700;
            color: #1a1a1a;
            background: #faf9f6;
            border: 1.5px solid #1a1a1a;
            width: 32px;
            height: 32px;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: background 0.2s ease, color 0.2s ease;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.1);
            font-family: 'Comic Neue', cursive;
        }

        .register-full-text {
            font-size: 12px;
            font-weight: 700;
            color: #1a1a1a;
            margin-left: 8px;
            opacity: 0;
            transform: translateX(-12px);
            white-space: nowrap;
            transition: opacity 0.25s ease, transform 0.25s ease;
            font-family: 'Comic Neue', cursive;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .register-container:hover .register-icon {
            background: #1a1a1a;
            color: #faf9f6;
        }

        .register-container:hover .register-full-text {
            opacity: 1;
            transform: translateX(0);
        }

        /* ============ SWEETALERT2 ============ */
        .swal2-popup {
            border: 1.5px solid #1a1a1a !important;
            box-shadow: 4px 4px 0 rgba(26, 26, 26, 0.08) !important;
            border-radius: 0 !important;
            background: #faf9f6 !important;
            font-family: 'Comic Neue', cursive !important;
        }

        .swal2-title {
            font-family: 'Comic Neue', cursive !important;
            font-weight: 700 !important;
            letter-spacing: 1px !important;
            color: #1a1a1a !important;
        }

        .swal2-html-container {
            font-family: 'Comic Neue', cursive !important;
            color: #2d2d2d !important;
        }

        .swal2-confirm, .swal2-cancel {
            border: 1.5px solid #1a1a1a !important;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.1) !important;
            border-radius: 0 !important;
            font-family: 'Comic Neue', cursive !important;
            font-weight: 700 !important;
            letter-spacing: 1px !important;
        }

        /* ============ RESPONSIVE ============ */
        @media (max-width: 480px) {
            .login-card {
                width: calc(100% - 32px);
                padding: 36px 28px 32px;
            }
            .login-card h1 { font-size: 1.4rem; letter-spacing: 2px; }
        }
    </style>
</head>
<body>

    <canvas id="loginBgCanvas"></canvas>
    <canvas id="loginParticleCanvas"></canvas>

    <%--   <div class="login-card">
        <h1>Login</h1>
        <asp:Label ID="lblError" runat="server" Text="" ForeColor="Red" />
        <form id="loginForm" runat="server">
            <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" Placeholder="Username"></asp:TextBox>
            <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" Placeholder="Password" TextMode="Password"></asp:TextBox>
            <div style="display: flex; justify-content: center; margin-top: 10px;">
                <asp:Button ID="btnLogin" runat="server" CssClass="btn btn-outline-primary" Text="Login" OnClick="btnLogin_Click" />
            </div>
        </form>
    </div>--%>
    <div class="login-card">
        <h1>Login</h1>
        <asp:Label ID="lblError" runat="server" Text="" ForeColor="Red" />
        <form id="loginForm" runat="server">
            <asp:UpdatePanel ID="UpdatePanel1" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <asp:ScriptManager ID="ScriptManager1" runat="server" />
                    <div class="input-wrapper">
                        <span class="popup-message" id="usernameError">Username is required</span>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" Placeholder="Username"></asp:TextBox>
                    </div>
                    <div class="input-wrapper">
                        <span class="popup-message" id="passwordError">Password is required</span>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" Placeholder="Password" TextMode="Password"></asp:TextBox>
                    </div>
                    <div style="display: flex; justify-content: center; margin-top: 10px;">
                        <asp:Button ID="btnLogin" runat="server" CssClass="btn btn-outline-primary" Text="Login" OnClientClick="return validateForm();" OnClick="btnLogin_Click" />
                        <a href="Register.aspx" style="text-decoration:none;display:flex;justify-content:center;align-items:center"> <div class="register-container">
                            <div class="register-icon">R</div>
                            <div class="register-full-text">Register</div></a>
                        </div>
                    </div>
                    <asp:HiddenField ID="hiddenRole" runat="server" />
<asp:Button ID="btnConfirmRole" runat="server" OnClick="btnConfirmRole_Click" Style="display:none;" />

                </ContentTemplate>
            </asp:UpdatePanel>
        </form>
    </div>



    <div id="notification" style="display: none; position: fixed; top: 0; left: 0; width: 100%; z-index: 999; background-color: red; color: white; text-align: center; padding: 10px;">
        <span id="notificationMessage"></span>
        <button onclick="closeNotification()" style="float: right; margin-right: 10px; padding: 5px; background-color: white; border: none; color: red; font-weight: bold;">X</button>
    </div>
    <script>
        function validateForm() {
            var isValid = true;

            var username = document.getElementById('<%= txtUsername.ClientID %>');
            var password = document.getElementById('<%= txtPassword.ClientID %>');

            var usernameError = document.getElementById('usernameError');
            var passwordError = document.getElementById('passwordError');

            // Reset previous error states
            username.classList.remove("error");
            password.classList.remove("error");
            usernameError.classList.remove("visible");
            passwordError.classList.remove("visible");

            // Validate Username
            if (username.value.trim() === "") {
                username.classList.add("error");
                usernameError.classList.add("visible");
                setTimeout(function () {
                    usernameError.classList.remove("visible");
                }, 2000); // 2 seconds
                isValid = false;
            }

            // Validate Password
            if (password.value.trim() === "") {
                password.classList.add("error");
                passwordError.classList.add("visible");
                setTimeout(function () {
                    passwordError.classList.remove("visible");
                }, 2000); // 2 seconds
                isValid = false;
            }

            return isValid;
        }
        function showNotification(message) {
            var notification = document.getElementById('notification');
            var messageSpan = document.getElementById('notificationMessage');
            messageSpan.innerText = message;
            notification.style.display = 'block';
            setTimeout(() => {
                notification.style.display = 'none';
            }, 4000);
        }

        function closeNotification() {
            var notification = document.getElementById('notification');
            notification.style.display = 'none';
        }
        // ============================================
        // BACKGROUND CANVAS - floating sketch shapes
        // ============================================
        (function () {
            const canvas = document.getElementById('loginBgCanvas');
            if (!canvas) return;
            const ctx = canvas.getContext('2d');
            let shapes = [];

            function resize() {
                canvas.width = window.innerWidth;
                canvas.height = window.innerHeight;
            }
            resize();
            window.addEventListener('resize', resize);

            const count = 28;
            for (let i = 0; i < count; i++) {
                shapes.push({
                    x: Math.random() * window.innerWidth,
                    y: Math.random() * window.innerHeight,
                    vx: (Math.random() - 0.5) * 0.25,
                    vy: (Math.random() - 0.5) * 0.2,
                    type: Math.floor(Math.random() * 5),
                    size: Math.random() * 14 + 6,
                    rotation: Math.random() * Math.PI * 2,
                    rotSpeed: (Math.random() - 0.5) * 0.004,
                    opacity: Math.random() * 0.08 + 0.06,
                    phase: Math.random() * Math.PI * 2,
                    pulseSpeed: Math.random() * 0.008 + 0.004
                });
            }

            function drawShape(s, time) {
                ctx.save();
                ctx.translate(s.x, s.y);
                ctx.rotate(s.rotation);
                var pulse = 1 + Math.sin(time * s.pulseSpeed + s.phase) * 0.15;
                ctx.globalAlpha = s.opacity * pulse;
                ctx.strokeStyle = '#1a1a1a';
                ctx.lineWidth = 1.5;

                switch (s.type) {
                    case 0: // circle
                        ctx.beginPath();
                        ctx.arc(0, 0, s.size, 0, Math.PI * 2);
                        ctx.stroke();
                        break;
                    case 1: // cross
                        ctx.beginPath();
                        ctx.moveTo(-s.size, 0); ctx.lineTo(s.size, 0);
                        ctx.moveTo(0, -s.size); ctx.lineTo(0, s.size);
                        ctx.stroke();
                        break;
                    case 2: // diagonal line
                        ctx.beginPath();
                        ctx.moveTo(-s.size, -s.size * 0.5);
                        ctx.lineTo(s.size, s.size * 0.5);
                        ctx.stroke();
                        break;
                    case 3: // square
                        ctx.strokeRect(-s.size * 0.5, -s.size * 0.5, s.size, s.size);
                        break;
                    case 4: // triangle
                        ctx.beginPath();
                        ctx.moveTo(0, -s.size);
                        ctx.lineTo(s.size * 0.866, s.size * 0.5);
                        ctx.lineTo(-s.size * 0.866, s.size * 0.5);
                        ctx.closePath();
                        ctx.stroke();
                        break;
                }
                ctx.restore();
            }

            var time = 0;
            function animate() {
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                time++;
                shapes.forEach(function (s) {
                    s.x += s.vx;
                    s.y += s.vy;
                    s.rotation += s.rotSpeed;
                    if (s.x < -60) s.x = canvas.width + 60;
                    if (s.x > canvas.width + 60) s.x = -60;
                    if (s.y < -60) s.y = canvas.height + 60;
                    if (s.y > canvas.height + 60) s.y = -60;
                    drawShape(s, time);
                });
                requestAnimationFrame(animate);
            }
            animate();
        })();

        // ============================================
        // PARTICLE TRAIL
        // ============================================
        (function () {
            const canvas = document.getElementById('loginParticleCanvas');
            if (!canvas) return;
            const ctx = canvas.getContext('2d');
            let particles = [];
            let lastX = -100, lastY = -100;

            function resize() {
                canvas.width = window.innerWidth;
                canvas.height = window.innerHeight;
            }
            resize();
            window.addEventListener('resize', resize);

            document.addEventListener('mousemove', function (e) {
                var mx = e.clientX, my = e.clientY;
                var dx = mx - lastX, dy = my - lastY;
                var dist = Math.sqrt(dx * dx + dy * dy);
                if (dist > 3) {
                    var count = Math.min(Math.floor(dist / 4), 5);
                    for (var i = 0; i < count; i++) {
                        particles.push({
                            x: mx + (Math.random() - 0.5) * 6,
                            y: my + (Math.random() - 0.5) * 6,
                            vx: (Math.random() - 0.5) * 0.8,
                            vy: Math.random() * 0.5 + 0.2,
                            life: 1,
                            decay: 0.015 + Math.random() * 0.015,
                            size: Math.random() * 2 + 0.8
                        });
                    }
                    lastX = mx;
                    lastY = my;
                }
            });

            function animate() {
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                for (var i = particles.length - 1; i >= 0; i--) {
                    var p = particles[i];
                    p.x += p.vx;
                    p.y += p.vy;
                    p.life -= p.decay;
                    if (p.life <= 0) { particles.splice(i, 1); continue; }
                    ctx.globalAlpha = p.life * 0.6;
                    ctx.fillStyle = '#1a1a1a';
                    ctx.beginPath();
                    ctx.arc(p.x, p.y, p.size * p.life, 0, Math.PI * 2);
                    ctx.fill();
                }
                ctx.globalAlpha = 1;
                if (particles.length > 200) particles.splice(0, particles.length - 200);
                requestAnimationFrame(animate);
            }
            animate();

            if ('ontouchstart' in window) canvas.style.display = 'none';
        })();

        // ============================================
        // GSAP ENTRANCE ANIMATION
        // ============================================
        (function () {
            var card = document.querySelector('.login-card');
            var h1 = card.querySelector('h1');
            var inputs = card.querySelectorAll('.input-wrapper');
            var btnRow = card.querySelector('div[style*="display: flex"]');

            var tl = gsap.timeline({ delay: 0.2 });

            // Card entrance
            tl.fromTo(card,
                { opacity: 0, y: 30, scale: 0.97, visibility: 'hidden' },
                { opacity: 1, y: 0, scale: 1, visibility: 'visible', duration: 0.6, ease: 'power3.out' }
            );

            // Heading
            tl.fromTo(h1,
                { opacity: 0, y: 12 },
                { opacity: 1, y: 0, duration: 0.4, ease: 'power2.out', clearProps: 'all' },
                '-=0.3'
            );

            // Inputs stagger
            tl.fromTo(inputs,
                { opacity: 0, y: 14 },
                { opacity: 1, y: 0, duration: 0.35, stagger: 0.1, ease: 'power2.out', clearProps: 'all' },
                '-=0.2'
            );

            // Button row
            if (btnRow) {
                tl.fromTo(btnRow,
                    { opacity: 0, y: 10 },
                    { opacity: 1, y: 0, duration: 0.35, ease: 'power2.out', clearProps: 'all' },
                    '-=0.15'
                );
            }
        })();
    </script>
        <script>
            function showRoleSelection(roles) {
                const options = roles.reduce((acc, role) => {
                    acc[role] = role;
                    return acc;
                }, {});

                Swal.fire({
                    title: 'Select Role',
                    input: 'select',
                    inputOptions: options,
                    inputPlaceholder: 'Choose your role',
                    showCancelButton: true
                }).then((result) => {
                    if (result.isConfirmed && result.value) {
                        document.getElementById('<%= hiddenRole.ClientID %>').value = result.value;
                document.getElementById('<%= btnConfirmRole.ClientID %>').click();
            }
        });
           }
        </script>

  
</body>
</html>

