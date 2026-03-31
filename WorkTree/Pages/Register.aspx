<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WorkTree.Pages.Register" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Register</title>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="../Styles/bootstrap.min.css" />
    <link rel="stylesheet" href="../Styles/sweetalert2.min.css" />
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/bootstrap.min.js"></script>
    <script src="../Scripts/sweetalert2.min.js"></script>
    <script src="../Scripts/gsap.min.js"></script>
    <style>
        /* ============================================
           PAPER SKETCH REGISTER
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
            overflow: auto;
        }

        /* Cursor */
        * { cursor: crosshair; }
        a, button, [role="button"], .btn, input[type="submit"],
        .login-link, span.btn { cursor: pointer !important; }
        input[type="text"], input[type="password"], textarea, select { cursor: text !important; }

        /* Canvases */
        #regBgCanvas {
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            pointer-events: none;
            z-index: 0;
        }

        #regParticleCanvas {
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            pointer-events: none;
            z-index: 99999;
        }

        /* ============ REGISTER CARD ============ */
        .register-card {
            position: relative;
            background: #faf9f6;
            padding: 40px 36px 36px;
            width: 420px;
            max-width: calc(100% - 32px);
            border: 2px solid #1a1a1a;
            box-shadow: 4px 4px 0 rgba(26, 26, 26, 0.12);
            z-index: 10;
            visibility: hidden;
            margin: 20px auto;
        }

        .register-card h1 {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.6rem;
            text-align: center;
            margin-bottom: 24px;
            color: #1a1a1a;
            text-transform: uppercase;
            letter-spacing: 3px;
            position: relative;
            padding-bottom: 12px;
        }

        .register-card h1::after {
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

        .input-wrapper label {
            display: block;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 12px;
            color: #1a1a1a;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 6px;
            position: static;
        }

        .register-card input[type="text"],
        .register-card input[type="password"],
        .register-card select {
            width: 100%;
            padding: 12px 14px;
            border: 1.5px solid #d4d1ca;
            background: #fff;
            font-family: 'Comic Neue', cursive;
            font-size: 14px;
            font-weight: 700;
            color: #1a1a1a;
            transition: border-color 0.25s ease, box-shadow 0.25s ease;
            outline: none;
        }

        .register-card input[type="text"]:focus,
        .register-card input[type="password"]:focus,
        .register-card select:focus {
            border-color: #1a1a1a;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.08);
        }

        .register-card input::placeholder {
            color: #aaa;
            font-family: 'Comic Neue', cursive;
            font-weight: 400;
        }

        /* ============ BUTTON ============ */
        .register-card .btn-register {
            width: 100%;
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
            margin-top: 6px;
        }

        .register-card .btn-register:hover {
            background: #faf9f6;
            color: #1a1a1a;
            box-shadow: 3px 3px 0 rgba(26, 26, 26, 0.2);
        }

        .register-card .btn-register:active {
            box-shadow: 1px 1px 0 rgba(26, 26, 26, 0.1);
            transform: translate(1px, 1px);
        }

        /* Send OTP button */
        .btn-otp {
            display: inline-block;
            padding: 6px 14px;
            background: #faf9f6;
            color: #1a1a1a;
            border: 1.5px solid #1a1a1a;
            cursor: pointer;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: background 0.2s ease, color 0.2s ease;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.1);
            margin-top: 6px;
        }

        .btn-otp:hover {
            background: #1a1a1a;
            color: #faf9f6;
        }

        /* ============ ERROR STATE ============ */
        .input-error {
            border-color: #1a1a1a !important;
            background: #f5f3ef !important;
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
            top: -2px;
            right: 0;
            background: #faf9f6;
            color: #1a1a1a;
            padding: 4px 12px;
            border: 1.5px solid #1a1a1a;
            font-size: 11px;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            white-space: nowrap;
            z-index: 10;
            box-shadow: 2px 2px 0 rgba(26, 26, 26, 0.1);
        }

        .popup-message.visible {
            display: block;
            animation: popIn 0.3s ease;
        }

        @keyframes popIn {
            0% { transform: scale(0.85); opacity: 0; }
            100% { transform: scale(1); opacity: 1; }
        }

        /* ============ LOGIN LINK ============ */
        .login-row {
            text-align: center;
            margin-top: 16px;
            font-size: 13px;
            font-weight: 700;
            color: #666;
        }

        .login-link {
            color: #1a1a1a;
            text-decoration: none;
            border-bottom: 1.5px solid #1a1a1a;
            padding-bottom: 1px;
            transition: opacity 0.2s ease;
            font-weight: 700;
        }

        .login-link:hover {
            opacity: 0.6;
        }

        /* ============ NOTIFICATION ============ */
        .sketch-notification {
            display: none;
            position: fixed;
            top: 16px;
            left: 50%;
            transform: translateX(-50%);
            background: #faf9f6;
            padding: 10px 24px;
            border: 1.5px solid #1a1a1a;
            box-shadow: 3px 3px 0 rgba(26, 26, 26, 0.1);
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 13px;
            z-index: 100000;
            white-space: nowrap;
        }

        /* ============ SWEETALERT2 OVERRIDES ============ */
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

        .swal2-select {
            border: 1.5px solid #1a1a1a !important;
            font-family: 'Comic Neue', cursive !important;
            font-weight: 700 !important;
            background: #fff !important;
            padding: 10px 14px !important;
            font-size: 14px !important;
        }

        /* ============ RESPONSIVE ============ */
        @media (max-width: 480px) {
            body {
                padding: 16px;
                align-items: flex-start;
            }

            .register-card {
                width: 100%;
                max-width: 100%;
                padding: 28px 20px 24px;
            }

            .register-card h1 {
                font-size: 1.3rem;
                letter-spacing: 2px;
                margin-bottom: 18px;
            }

            .input-wrapper {
                margin-bottom: 14px;
            }

            .input-wrapper label {
                font-size: 11px;
            }

            .register-card input[type="text"],
            .register-card input[type="password"],
            .register-card select {
                padding: 10px 12px;
                font-size: 13px;
            }

            .register-card .btn-register {
                padding: 10px 20px;
                font-size: 13px;
            }

            .popup-message {
                position: relative;
                top: auto;
                right: auto;
                margin-top: 4px;
                white-space: normal;
                font-size: 11px;
            }
        }

        @media (max-width: 360px) {
            .register-card {
                padding: 22px 16px 20px;
            }

            .register-card h1 {
                font-size: 1.15rem;
            }
        }
    </style>
</head>
<body>

    <canvas id="regBgCanvas"></canvas>
    <canvas id="regParticleCanvas"></canvas>

    <div id="notificationPopup" class="sketch-notification"></div>

    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" />
        <asp:UpdatePanel ID="updMain" runat="server">
            <ContentTemplate>
                <div class="register-card">
                    <h1>Register</h1>

                    <div class="input-wrapper">
                        <span class="popup-message" id="empIdError"></span>
                        <label for="<%= txtEmployeeId.ClientID %>">Employee ID</label>
                        <asp:TextBox ID="txtEmployeeId" runat="server" Placeholder="Enter your employee ID" />
                    </div>

                    <div class="input-wrapper">
                        <span class="popup-message" id="nameError"></span>
                        <label for="<%= txtName.ClientID %>">Name</label>
                        <asp:TextBox ID="txtName" runat="server" Placeholder="Enter your full name" />
                    </div>

                    <div class="input-wrapper">
                        <span class="popup-message" id="emailError"></span>
                        <label for="<%= txtEmail.ClientID %>">Email</label>
                        <asp:TextBox ID="txtEmail" runat="server" Placeholder="yourname@winitsoftware.com" onblur="emailAlert()" oninput="checkEmail()" />
                        <span id="btnSendOtp" class="btn-otp" style="display: none;" onclick="sendOtp()">Send OTP</span>
                    </div>

                    <div class="input-wrapper" id="otpField" style="display: none;">
                        <label for="<%= txtOtp.ClientID %>">OTP</label>
                        <asp:TextBox ID="txtOtp" runat="server" Placeholder="Enter OTP" />
                    </div>

                    <div class="input-wrapper">
                        <span class="popup-message" id="passwordError"></span>
                        <label for="<%= txtPassword.ClientID %>">Password</label>
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" Placeholder="Create a password" />
                    </div>

                    <div class="input-wrapper" style="display: none;">
                        <span class="popup-message" id="roleError"></span>
                        <label>Role</label>
                        <select id="ddlRole" runat="server">
                            <option value="">Select Role</option>
                        </select>
                    </div>

                    <asp:Button ID="btnRegister" runat="server" CssClass="btn-register" Text="Register" OnClick="btnRegister_Click" />

                    <div class="login-row">
                        Already have an account? <a href="Login.aspx" class="login-link">Login</a>
                    </div>
                </div>

                <asp:HiddenField ID="hfRoleId" runat="server" />
            </ContentTemplate>
        </asp:UpdatePanel>
    </form>

    <script>
        // ============================================
        // BACKGROUND CANVAS - floating sketch shapes
        // ============================================
        (function () {
            var canvas = document.getElementById('regBgCanvas');
            if (!canvas) return;
            var ctx = canvas.getContext('2d');
            var shapes = [];

            function resize() {
                canvas.width = window.innerWidth;
                canvas.height = window.innerHeight;
            }
            resize();
            window.addEventListener('resize', resize);

            var count = 28;
            for (var i = 0; i < count; i++) {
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
                    case 0:
                        ctx.beginPath(); ctx.arc(0, 0, s.size, 0, Math.PI * 2); ctx.stroke(); break;
                    case 1:
                        ctx.beginPath(); ctx.moveTo(-s.size, 0); ctx.lineTo(s.size, 0);
                        ctx.moveTo(0, -s.size); ctx.lineTo(0, s.size); ctx.stroke(); break;
                    case 2:
                        ctx.beginPath(); ctx.moveTo(-s.size, -s.size * 0.5);
                        ctx.lineTo(s.size, s.size * 0.5); ctx.stroke(); break;
                    case 3:
                        ctx.strokeRect(-s.size * 0.5, -s.size * 0.5, s.size, s.size); break;
                    case 4:
                        ctx.beginPath(); ctx.moveTo(0, -s.size);
                        ctx.lineTo(s.size * 0.866, s.size * 0.5);
                        ctx.lineTo(-s.size * 0.866, s.size * 0.5);
                        ctx.closePath(); ctx.stroke(); break;
                }
                ctx.restore();
            }

            var time = 0;
            function animate() {
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                time++;
                shapes.forEach(function (s) {
                    s.x += s.vx; s.y += s.vy; s.rotation += s.rotSpeed;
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
            var canvas = document.getElementById('regParticleCanvas');
            if (!canvas) return;
            var ctx = canvas.getContext('2d');
            var particles = [];
            var lastX = -100, lastY = -100;

            function resize() { canvas.width = window.innerWidth; canvas.height = window.innerHeight; }
            resize();
            window.addEventListener('resize', resize);

            document.addEventListener('mousemove', function (e) {
                var mx = e.clientX, my = e.clientY;
                var dx = mx - lastX, dy = my - lastY;
                var dist = Math.sqrt(dx * dx + dy * dy);
                if (dist > 3) {
                    var cnt = Math.min(Math.floor(dist / 4), 5);
                    for (var i = 0; i < cnt; i++) {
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
                    lastX = mx; lastY = my;
                }
            });

            function animate() {
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                for (var i = particles.length - 1; i >= 0; i--) {
                    var p = particles[i];
                    p.x += p.vx; p.y += p.vy; p.life -= p.decay;
                    if (p.life <= 0) { particles.splice(i, 1); continue; }
                    ctx.globalAlpha = p.life * 0.6;
                    ctx.fillStyle = '#1a1a1a';
                    ctx.beginPath(); ctx.arc(p.x, p.y, p.size * p.life, 0, Math.PI * 2); ctx.fill();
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
            var card = document.querySelector('.register-card');
            if (!card) return;
            var h1 = card.querySelector('h1');
            var inputs = card.querySelectorAll('.input-wrapper');
            var btn = card.querySelector('.btn-register');
            var loginRow = card.querySelector('.login-row');

            var tl = gsap.timeline({ delay: 0.2 });

            tl.fromTo(card,
                { opacity: 0, y: 30, scale: 0.97, visibility: 'hidden' },
                { opacity: 1, y: 0, scale: 1, visibility: 'visible', duration: 0.6, ease: 'power3.out' }
            );

            tl.fromTo(h1,
                { opacity: 0, y: 12 },
                { opacity: 1, y: 0, duration: 0.4, ease: 'power2.out', clearProps: 'all' },
                '-=0.3'
            );

            tl.fromTo(inputs,
                { opacity: 0, y: 14 },
                { opacity: 1, y: 0, duration: 0.35, stagger: 0.08, ease: 'power2.out', clearProps: 'all' },
                '-=0.2'
            );

            if (btn) {
                tl.fromTo(btn,
                    { opacity: 0, y: 10 },
                    { opacity: 1, y: 0, duration: 0.35, ease: 'power2.out', clearProps: 'all' },
                    '-=0.1'
                );
            }

            if (loginRow) {
                tl.fromTo(loginRow,
                    { opacity: 0, y: 8 },
                    { opacity: 1, y: 0, duration: 0.3, ease: 'power2.out', clearProps: 'all' },
                    '-=0.1'
                );
            }
        })();

        // ============================================
        // EMAIL VALIDATION & OTP
        // ============================================
        function validateEmail(email) {
            var emailRegex = /^[^\s@]+@winitsoftware\.com$/i;
            return emailRegex.test(email);
        }

        function checkEmail() {
            var emailInput = document.getElementById('<%= txtEmail.ClientID %>');
            var sendOtpButton = document.getElementById('btnSendOtp');

            if (emailInput.value.trim() !== '') {
                if (validateEmail(emailInput.value)) {
                    $.ajax({
                        type: "POST",
                        url: "Register.aspx/CheckEmailExists",
                        data: JSON.stringify({ email: emailInput.value }),
                        contentType: "application/json; charset=utf-8",
                        dataType: "json",
                        success: function (response) {
                            if (response.d) {
                                emailInput.style.borderColor = "#1a1a1a";
                                emailInput.style.background = "#f5f3ef";
                                showNotification("Email already registered", '#c0392b', 2000);
                                emailInput.value = "";
                                sendOtpButton.style.display = 'none';
                            } else {
                                emailInput.style.borderColor = "#1a1a1a";
                                emailInput.style.background = "#fff";
                                sendOtpButton.style.display = 'inline-block';
                            }
                        },
                        error: function () {
                            showNotification("Error validating email.", '#c0392b', 2000);
                        }
                    });
                } else {
                    emailInput.style.borderColor = "#d4d1ca";
                    sendOtpButton.style.display = 'none';
                }
            } else {
                sendOtpButton.style.display = 'none';
            }
        }

        function emailAlert() {
            var email = document.getElementById('<%= txtEmail.ClientID %>');
            if (!validateEmail(email.value) && email.value.length !== 0) {
                showNotification("Please enter your winit email.", '#c0392b', 2000);
            }
        }

        function sendOtp() {
            var email = $('#<%= txtEmail.ClientID %>').val();
            var sendOtpButton = $('#btnSendOtp');
            var otpField = $('#otpField');

            if (validateEmail(email)) {
                sendOtpButton.text('Sending...').css('pointer-events', 'none');

                $.ajax({
                    type: "POST",
                    url: "Register.aspx/SendOtp",
                    data: JSON.stringify({ email: email }),
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        showNotification(response.d, '#1a1a1a', 2000);
                        otpField.show();
                        sendOtpButton.text('OTP Sent').css('pointer-events', 'auto');
                        sendOtpButton.hide();
                    },
                    error: function () {
                        showNotification("Error sending OTP. Please try again.", '#c0392b', 2000);
                        sendOtpButton.text('Send OTP').css('pointer-events', 'auto');
                    }
                });
            } else {
                showNotification("Please enter a valid email.", '#c0392b', 2000);
            }
        }

        // ============================================
        // FORM VALIDATION
        // ============================================
        function validateForm() {
            var isValid = true;

            var empId = document.getElementById('<%= txtEmployeeId.ClientID %>');
            var name = document.getElementById('<%= txtName.ClientID %>');
            var email = document.getElementById('<%= txtEmail.ClientID %>');
            var password = document.getElementById('<%= txtPassword.ClientID %>');

            var empIdError = document.getElementById('empIdError');
            var nameError = document.getElementById('nameError');
            var emailError = document.getElementById('emailError');
            var passwordError = document.getElementById('passwordError');

            resetError(empId, empIdError);
            resetError(name, nameError);
            resetError(email, emailError);
            resetError(password, passwordError);

            if (empId.value.trim() === "") {
                showError(empId, empIdError, "Employee ID is required");
                isValid = false;
            }

            if (name.value.trim() === "") {
                showError(name, nameError, "Name is required");
                isValid = false;
            }

            if (email.value.trim() === "") {
                showError(email, emailError, "Email is required");
                isValid = false;
            } else if (!validateEmail(email.value.trim())) {
                showError(email, emailError, "Invalid email format");
                isValid = false;
            }

            if (password.value.trim() === "") {
                showError(password, passwordError, "Password is required");
                isValid = false;
            }

            return isValid;
        }

        function showError(field, errorElement, message) {
            field.classList.add("input-error");
            errorElement.textContent = message;
            errorElement.classList.add("visible");
            setTimeout(function () {
                errorElement.classList.remove("visible");
            }, 2000);
        }

        function resetError(field, errorElement) {
            field.classList.remove("input-error");
            errorElement.classList.remove("visible");
        }

        // ============================================
        // NOTIFICATION
        // ============================================
        function showNotification(message, color, duration) {
            var notif = $('#notificationPopup');
            notif.text(message).css({
                color: color,
                borderColor: color,
                display: 'block',
                opacity: 0
            });
            notif.animate({ opacity: 1 }, 250, function () {
                setTimeout(function () { notif.fadeOut(250); }, duration);
            });
        }

        // ============================================
        // EMPLOYEE ID CHECK
        // ============================================
        function checkEmployeeId() {
            var empId = document.getElementById('<%= txtEmployeeId.ClientID %>').value;
            if (empId.trim() !== "") {
                $.ajax({
                    type: "POST",
                    url: "Register.aspx/CheckEmployeeId",
                    data: JSON.stringify({ empId: empId }),
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        var txtEmpId = document.getElementById('<%= txtEmployeeId.ClientID %>');
                        if (response.d) {
                            txtEmpId.style.borderColor = "#1a1a1a";
                            txtEmpId.style.background = "#f5f3ef";
                            showNotification("Employee ID already exists", '#c0392b', 2000);
                            txtEmpId.value = "";
                        } else {
                            txtEmpId.style.borderColor = "#1a1a1a";
                            txtEmpId.style.background = "#fff";
                        }
                    },
                    error: function () {
                        showNotification("Error validating Employee ID.", '#c0392b', 2000);
                    }
                });
            }
        }

        // ============================================
        // ROLES LOADING
        // ============================================
        function getRoles() {
            $.ajax({
                type: "POST",
                url: "Register.aspx/GetSoftwareRoles",
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                success: function (response) {
                    var roles = response.d;
                    var ddl = $('#<%= ddlRole.ClientID %>');
                    ddl.empty();
                    ddl.append($('<option>', { value: '', text: '-- Select Role --' }));
                    $.each(roles, function (index, role) {
                        ddl.append($('<option>', { value: role, text: role }));
                    });
                },
                error: function () {
                    showNotification("Failed to load roles.", '#c0392b', 2000);
                }
            });
        }

        // ============================================
        // REGISTER BUTTON HANDLER
        // ============================================
        $(document).ready(function () {
            $('#<%= txtEmployeeId.ClientID %>').on('input', checkEmployeeId);
            getRoles();

            $("#<%= btnRegister.ClientID %>").click(function (e) {
                e.preventDefault();

                if (!validateForm()) return;

                $.ajax({
                    url: 'Register.aspx/GetAllRoles',
                    type: 'POST',
                    contentType: 'application/json',
                    success: function (response) {
                        var roles = response.d;
                        var html = '<select id="roleSelect" class="swal2-select" style="border:1.5px solid #1a1a1a !important; font-family: Comic Neue, cursive !important; font-weight:700 !important; background:#fff !important; padding:10px 14px !important;">';
                        roles.forEach(function (role) {
                            if (role.RoleName !== 'Admin' && role.RoleName !== 'Manager') {
                                html += '<option value="' + role.RoleID + '">' + role.RoleName + '</option>';
                            }
                        });
                        html += '</select>';

                        Swal.fire({
                            title: 'Select Your Role',
                            html: html,
                            showCancelButton: true,
                            confirmButtonText: 'Confirm',
                            confirmButtonColor: '#1a1a1a',
                            cancelButtonColor: '#999',
                            preConfirm: function () {
                                var selectedRoleId = $('#roleSelect').val();
                                if (!selectedRoleId) {
                                    Swal.showValidationMessage('Please select a role');
                                }
                                return selectedRoleId;
                            }
                        }).then(function (result) {
                            if (result.isConfirmed) {
                                var selectedRoleId = result.value;
                                $('<input>').attr({
                                    type: 'hidden',
                                    id: 'hdnRoleId',
                                    name: 'hdnRoleId',
                                    value: selectedRoleId
                                }).appendTo('#form1');

                                __doPostBack('<%= btnRegister.UniqueID %>', '');
                            }
                        });
                    }
                });
            });
        });

        function redirectToLogin() {
            window.location.href = "Login.aspx";
        }
    </script>
</body>
</html>
