<%@ Page Title="Settings" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="WorkTree.Pages.Settings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="../Libs/fontawesome/css/all.min.css" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <style>
        .settings-page {
            max-width: 900px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .settings-page h2 {
            font-family: 'Comic Neue', cursive;
            font-size: 2rem;
            font-weight: 700;
            color: #1a1a1a;
            margin-bottom: 30px;
        }

        /* Section cards */
        .settings-section {
            background: #faf9f6;
            border: 1.5px solid #1a1a1a;
            border-radius: 12px;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.08);
            padding: 28px 32px;
            margin-bottom: 32px;
        }
        .settings-section h3 {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 1.3rem;
            color: #1a1a1a;
            margin: 0 0 6px 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .settings-section h3 i {
            font-size: 1.1rem;
            opacity: 0.7;
        }
        .section-desc {
            font-family: 'Comic Neue', cursive;
            color: #666;
            font-size: 0.92rem;
            margin-bottom: 22px;
        }

        /* Password form */
        .pw-form {
            max-width: 420px;
        }
        .pw-field {
            margin-bottom: 18px;
        }
        .pw-field label {
            display: block;
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            color: #1a1a1a;
            margin-bottom: 6px;
        }
        .pw-field .input-wrap {
            position: relative;
        }
        .pw-field input {
            width: 100%;
            padding: 10px 40px 10px 14px;
            border: 1.5px solid #1a1a1a;
            border-radius: 8px;
            background: #fff;
            font-family: 'Comic Neue', cursive;
            font-size: 0.95rem;
            color: #1a1a1a;
            outline: none;
            transition: box-shadow 0.2s;
            box-sizing: border-box;
        }
        .pw-field input:focus {
            box-shadow: 3px 3px 0 rgba(26,26,26,0.1);
        }
        .pw-field .toggle-pw {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #999;
            font-size: 0.95rem;
            background: none;
            border: none;
            padding: 0;
        }
        .pw-field .toggle-pw:hover {
            color: #1a1a1a;
        }
        .pw-field .field-error {
            color: #e15759;
            font-family: 'Comic Neue', cursive;
            font-size: 0.82rem;
            margin-top: 4px;
            display: none;
        }
        .pw-btn {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.95rem;
            padding: 10px 28px;
            border: 1.5px solid #1a1a1a;
            border-radius: 8px;
            background: #1a1a1a;
            color: #faf9f6;
            cursor: pointer;
            transition: all 0.2s;
            margin-top: 4px;
        }
        .pw-btn:hover {
            background: #faf9f6;
            color: #1a1a1a;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
        }
        .pw-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        /* Cursor animation picker */
        .cursor-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 18px;
        }
        .cursor-card {
            flex: 1 1 200px;
            max-width: calc(25% - 14px);
            min-height: 170px;
            border: 1.5px solid #ccc;
            border-radius: 10px;
            background: #fff;
            padding: 14px 10px 12px;
            text-align: center;
            cursor: pointer;
            transition: all 0.25s;
            position: relative;
            box-sizing: border-box;
        }
        .cursor-card:hover {
            border-color: #1a1a1a;
            box-shadow: 3px 3px 0 rgba(26,26,26,0.08);
            transform: translateY(-2px);
        }
        .cursor-card.active {
            border-color: #1a1a1a;
            border-width: 2px;
            box-shadow: 4px 4px 0 rgba(26,26,26,0.12);
        }
        .cursor-card.active::after {
            content: '\f00c';
            font-family: 'Font Awesome 5 Free';
            font-weight: 900;
            position: absolute;
            top: 8px;
            right: 10px;
            color: #1a1a1a;
            font-size: 0.8rem;
        }
        .cursor-card canvas {
            width: 100%;
            height: 110px;
            border: 1px solid #eee;
            border-radius: 6px;
            background: #faf9f6;
            display: block;
            margin-bottom: 10px;
        }
        .cursor-card .card-label {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            color: #1a1a1a;
        }
        .cursor-card .card-desc {
            font-family: 'Comic Neue', cursive;
            font-size: 0.78rem;
            color: #888;
            margin-top: 2px;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .settings-page {
                margin: 20px auto;
            }
            .settings-section {
                padding: 20px 18px;
            }
            .cursor-card {
                max-width: calc(50% - 9px);
            }
            .cursor-grid {
                gap: 12px;
            }
        }
        @media (max-width: 480px) {
            .cursor-card {
                max-width: 100%;
                flex: 1 1 100%;
            }
            .cursor-grid {
                gap: 12px;
            }
            .settings-section {
                padding: 16px 14px;
            }
            .pw-form {
                max-width: 100%;
            }
        }

        /* Status Master table */
        .sm-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            font-family: 'Comic Neue', cursive;
        }
        .sm-table thead th {
            font-weight: 700;
            font-size: 0.85rem;
            color: #1a1a1a;
            padding: 10px 12px;
            border-bottom: 2px solid #1a1a1a;
            text-align: left;
        }
        .sm-table tbody tr {
            transition: background 0.15s;
        }
        .sm-table tbody tr:hover {
            background: rgba(26,26,26,0.03);
        }
        .sm-table tbody td {
            padding: 10px 12px;
            border-bottom: 1px solid #e0e0e0;
            font-size: 0.92rem;
            vertical-align: middle;
        }
        .sm-table tbody tr.inactive td {
            opacity: 0.45;
        }
        .badge-closing {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 20px;
            font-size: 0.78rem;
            font-weight: 700;
            background: #1a1a1a;
            color: #faf9f6;
        }
        .badge-normal {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 20px;
            font-size: 0.78rem;
            font-weight: 700;
            background: #e8e8e4;
            color: #666;
        }
        .sm-btn {
            background: none;
            border: 1.5px solid #1a1a1a;
            border-radius: 6px;
            width: 30px;
            height: 30px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 0.8rem;
            color: #1a1a1a;
            transition: all 0.2s;
            padding: 0;
        }
        .sm-btn:hover {
            background: #1a1a1a;
            color: #faf9f6;
        }
        .sm-btn:disabled {
            opacity: 0.3;
            cursor: not-allowed;
        }
        .sm-btn:disabled:hover {
            background: none;
            color: #1a1a1a;
        }
        .sm-toggle {
            position: relative;
            width: 40px;
            height: 22px;
            border-radius: 11px;
            background: #ccc;
            border: 1.5px solid #1a1a1a;
            cursor: pointer;
            transition: background 0.2s;
            display: inline-block;
            vertical-align: middle;
        }
        .sm-toggle.on {
            background: #1a1a1a;
        }
        .sm-toggle::after {
            content: '';
            position: absolute;
            top: 2px;
            left: 2px;
            width: 14px;
            height: 14px;
            border-radius: 50%;
            background: #faf9f6;
            border: 1px solid #1a1a1a;
            transition: transform 0.2s;
        }
        .sm-toggle.on::after {
            transform: translateX(18px);
        }
        .sm-add-btn {
            font-family: 'Comic Neue', cursive;
            font-weight: 700;
            font-size: 0.9rem;
            padding: 8px 20px;
            border: 1.5px dashed #1a1a1a;
            border-radius: 8px;
            background: transparent;
            color: #1a1a1a;
            cursor: pointer;
            transition: all 0.2s;
            margin-top: 14px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .sm-add-btn:hover {
            background: #1a1a1a;
            color: #faf9f6;
            border-style: solid;
        }
        .sm-actions {
            display: flex;
            gap: 4px;
        }
    </style>

    <asp:HiddenField ID="hfUserRole" runat="server" />
    <div class="settings-page">
        <h2><i class="fas fa-cog" style="opacity:0.5"></i> Settings</h2>

        <!-- Change Password Section -->
        <div class="settings-section" id="sectionPassword">
            <h3><i class="fas fa-lock"></i> Change Password</h3>
            <p class="section-desc">Update your account password. You'll need your current password to make changes.</p>
            <div class="pw-form">
                <div class="pw-field">
                    <label for="txtCurrentPw">Current Password</label>
                    <div class="input-wrap">
                        <input type="password" id="txtCurrentPw" placeholder="Enter current password" autocomplete="current-password" />
                        <button type="button" class="toggle-pw" tabindex="-1"><i class="fas fa-eye"></i></button>
                    </div>
                    <div class="field-error" id="errCurrent"></div>
                </div>
                <div class="pw-field">
                    <label for="txtNewPw">New Password</label>
                    <div class="input-wrap">
                        <input type="password" id="txtNewPw" placeholder="Enter new password" autocomplete="new-password" />
                        <button type="button" class="toggle-pw" tabindex="-1"><i class="fas fa-eye"></i></button>
                    </div>
                    <div class="field-error" id="errNew"></div>
                </div>
                <div class="pw-field">
                    <label for="txtConfirmPw">Confirm New Password</label>
                    <div class="input-wrap">
                        <input type="password" id="txtConfirmPw" placeholder="Re-enter new password" autocomplete="new-password" />
                        <button type="button" class="toggle-pw" tabindex="-1"><i class="fas fa-eye"></i></button>
                    </div>
                    <div class="field-error" id="errConfirm"></div>
                </div>
                <button type="button" class="pw-btn" id="btnChangePw">
                    <i class="fas fa-save"></i> Update Password
                </button>
            </div>
        </div>

        <!-- Cursor Animation Section -->
        <div class="settings-section" id="sectionCursor">
            <h3><i class="fas fa-mouse-pointer"></i> Cursor Animation</h3>
            <p class="section-desc">Choose the trail effect that follows your cursor. Changes apply instantly.</p>
            <div class="cursor-grid">
                <div class="cursor-card" data-mode="particle">
                    <canvas id="prevParticle" width="200" height="110"></canvas>
                    <div class="card-label">Particle</div>
                    <div class="card-desc">Soft falling dots</div>
                </div>
                <div class="cursor-card" data-mode="coderain">
                    <canvas id="prevCoderain" width="200" height="110"></canvas>
                    <div class="card-label">Code Rain</div>
                    <div class="card-desc">Coding themed</div>
                </div>
                <div class="cursor-card" data-mode="minimal">
                    <canvas id="prevMinimal" width="200" height="110"></canvas>
                    <div class="card-label">Minimal</div>
                    <div class="card-desc">Clean & subtle</div>
                </div>
                <div class="cursor-card" data-mode="pixelsparks">
                    <canvas id="prevPixelsparks" width="200" height="110"></canvas>
                    <div class="card-label">Pixel Sparks</div>
                    <div class="card-desc">Retro gaming</div>
                </div>
            </div>
        </div>

        <!-- Status Master Section (Admin Only) -->
        <div class="settings-section" id="sectionStatusMaster" style="display:none;">
            <h3><i class="fas fa-list-ol"></i> Status Master</h3>
            <p class="section-desc">Manage task status options. Drag to reorder. "Closing" statuses require approval to set.</p>
            <div id="smTableWrap">
                <table class="sm-table">
                    <thead>
                        <tr>
                            <th style="width:40px;"></th>
                            <th>Status Name</th>
                            <th style="width:100px;">Type</th>
                            <th style="width:70px;">Active</th>
                            <th style="width:80px;">Actions</th>
                        </tr>
                    </thead>
                    <tbody id="smBody"></tbody>
                </table>
            </div>
            <button type="button" class="sm-add-btn" id="btnAddStatus">
                <i class="fas fa-plus"></i> Add Status
            </button>
        </div>
    </div>

    <script>
    $(document).ready(function () {
        // =============================================
        // PASSWORD TOGGLE
        // =============================================
        document.querySelectorAll('.toggle-pw').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var input = this.parentElement.querySelector('input');
                var icon = this.querySelector('i');
                if (input.type === 'password') {
                    input.type = 'text';
                    icon.classList.replace('fa-eye', 'fa-eye-slash');
                } else {
                    input.type = 'password';
                    icon.classList.replace('fa-eye-slash', 'fa-eye');
                }
            });
        });

        // =============================================
        // PASSWORD CHANGE
        // =============================================
        document.getElementById('btnChangePw').addEventListener('click', function () {
            var current = document.getElementById('txtCurrentPw').value.trim();
            var newPw = document.getElementById('txtNewPw').value.trim();
            var confirm = document.getElementById('txtConfirmPw').value.trim();
            var valid = true;

            // Reset errors
            document.querySelectorAll('.field-error').forEach(function (el) { el.style.display = 'none'; });

            if (!current) {
                showFieldError('errCurrent', 'Please enter your current password.');
                valid = false;
            }
            if (!newPw) {
                showFieldError('errNew', 'Please enter a new password.');
                valid = false;
            } else if (newPw.length < 4) {
                showFieldError('errNew', 'Password must be at least 4 characters.');
                valid = false;
            }
            if (!confirm) {
                showFieldError('errConfirm', 'Please confirm your new password.');
                valid = false;
            } else if (newPw !== confirm) {
                showFieldError('errConfirm', 'Passwords do not match.');
                valid = false;
            }
            if (current && newPw && current === newPw) {
                showFieldError('errNew', 'New password must be different from current.');
                valid = false;
            }

            if (!valid) return;

            var btn = this;
            btn.disabled = true;
            btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Updating...';

            $.ajax({
                type: 'POST',
                url: 'Settings.aspx/ChangePassword',
                data: JSON.stringify({ currentPassword: current, newPassword: newPw }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (resp) {
                    var d = resp.d;
                    if (d.success) {
                        Swal.fire({ icon: 'success', title: 'Done!', text: d.message });
                        document.getElementById('txtCurrentPw').value = '';
                        document.getElementById('txtNewPw').value = '';
                        document.getElementById('txtConfirmPw').value = '';
                    } else {
                        Swal.fire({ icon: 'error', title: 'Oops', text: d.message });
                    }
                },
                error: function () {
                    Swal.fire({ icon: 'error', title: 'Error', text: 'Something went wrong. Please try again.' });
                },
                complete: function () {
                    btn.disabled = false;
                    btn.innerHTML = '<i class="fas fa-save"></i> Update Password';
                }
            });
        });

        function showFieldError(id, msg) {
            var el = document.getElementById(id);
            el.textContent = msg;
            el.style.display = 'block';
        }

        // =============================================
        // CURSOR ANIMATION PICKER
        // =============================================
        var currentAnim = (typeof window.getCursorAnimation === 'function')
            ? window.getCursorAnimation()
            : (localStorage.getItem('cursorAnimation') || 'particle');

        // Mark active card
        function markActive(mode) {
            document.querySelectorAll('.cursor-card').forEach(function (c) {
                c.classList.toggle('active', c.getAttribute('data-mode') === mode);
            });
        }
        markActive(currentAnim);

        // Card click handler
        document.querySelectorAll('.cursor-card').forEach(function (card) {
            card.addEventListener('click', function () {
                var mode = this.getAttribute('data-mode');
                if (typeof window.setCursorAnimation === 'function') {
                    window.setCursorAnimation(mode);
                } else {
                    localStorage.setItem('cursorAnimation', mode);
                }
                currentAnim = mode;
                markActive(mode);
            });
        });

        // =============================================
        // MINI CANVAS PREVIEWS
        // =============================================
        var codeChars = ['0','1','{','}','<','>',';','/','=>','()'];
        var sparkColors = ['#e15759','#f28e2b','#59a14f','#4e79a7','#edc949'];

        var previews = [
            { id: 'prevParticle', mode: 'particle' },
            { id: 'prevCoderain', mode: 'coderain' },
            { id: 'prevMinimal', mode: 'minimal' },
            { id: 'prevPixelsparks', mode: 'pixelsparks' }
        ];

        // Each preview gets its own particle array + simulated mouse path
        var previewStates = {};

        previews.forEach(function (pv) {
            var cvs = document.getElementById(pv.id);
            if (!cvs) return;
            // Set actual pixel dimensions from CSS display size
            var rect = cvs.getBoundingClientRect();
            cvs.width = Math.round(rect.width) || 200;
            cvs.height = 110;
            previewStates[pv.mode] = {
                canvas: cvs,
                ctx: cvs.getContext('2d'),
                particles: [],
                t: Math.random() * 1000, // offset so each preview looks different
                w: cvs.width,
                h: cvs.height
            };
        });

        // Simulate a mouse path (figure-8 / wave)
        function fakeMouse(state, mode) {
            var t = state.t;
            var w = state.w, h = state.h;
            var cx = w / 2, cy = h / 2;
            // Lissajous curve for smooth looping path
            var mx = cx + Math.sin(t * 0.02) * (w * 0.32);
            var my = cy + Math.cos(t * 0.035) * (h * 0.3);
            return { x: mx, y: my };
        }

        function spawnPreview(mx, my, mode) {
            var p = { x: mx, y: my, life: 1 };
            switch (mode) {
                case 'coderain':
                    p.ch = codeChars[Math.floor(Math.random() * codeChars.length)];
                    p.x += (Math.random() - 0.5) * 6;
                    p.vx = (Math.random() - 0.5) * 0.2;
                    p.vy = Math.random() * 0.5 + 0.6;
                    p.decay = 0.015 + Math.random() * 0.01;
                    p.size = Math.floor(Math.random() * 3) + 8;
                    break;
                case 'minimal':
                    p.x += (Math.random() - 0.5) * 3;
                    p.y += (Math.random() - 0.5) * 3;
                    p.vx = (Math.random() - 0.5) * 0.15;
                    p.vy = Math.random() * 0.2 + 0.08;
                    p.decay = 0.03 + Math.random() * 0.02;
                    p.size = Math.random() * 1.5 + 1.5;
                    break;
                case 'pixelsparks':
                    p.x += (Math.random() - 0.5) * 4;
                    p.y += (Math.random() - 0.5) * 4;
                    p.vx = (Math.random() - 0.5) * 2.2;
                    p.vy = (Math.random() - 0.5) * 2.2;
                    p.decay = 0.025 + Math.random() * 0.02;
                    p.size = Math.floor(Math.random() * 2.5) + 1.5;
                    p.color = sparkColors[Math.floor(Math.random() * sparkColors.length)];
                    break;
                default: // particle
                    p.x += (Math.random() - 0.5) * 5;
                    p.y += (Math.random() - 0.5) * 5;
                    p.vx = (Math.random() - 0.5) * 0.6;
                    p.vy = Math.random() * 0.4 + 0.15;
                    p.decay = 0.018 + Math.random() * 0.012;
                    p.size = Math.random() * 1.5 + 0.6;
                    break;
            }
            return p;
        }

        function drawPreview(ctx, p, mode) {
            ctx.globalAlpha = p.life * 0.7;
            switch (mode) {
                case 'coderain':
                    ctx.fillStyle = '#1a1a1a';
                    ctx.font = p.size + 'px monospace';
                    ctx.fillText(p.ch, p.x, p.y);
                    break;
                case 'minimal':
                    ctx.fillStyle = '#1a1a1a';
                    ctx.beginPath();
                    ctx.arc(p.x, p.y, p.size * p.life, 0, Math.PI * 2);
                    ctx.fill();
                    break;
                case 'pixelsparks':
                    ctx.fillStyle = p.color;
                    var s = p.size * p.life;
                    ctx.fillRect(p.x - s / 2, p.y - s / 2, s, s);
                    break;
                default:
                    ctx.fillStyle = '#1a1a1a';
                    ctx.beginPath();
                    ctx.arc(p.x, p.y, p.size * p.life, 0, Math.PI * 2);
                    ctx.fill();
                    break;
            }
        }

        function animatePreviews() {
            for (var mode in previewStates) {
                var st = previewStates[mode];
                var ctx = st.ctx;
                ctx.clearRect(0, 0, st.w, st.h);

                // Advance time
                st.t += 1;

                // Spawn particles along simulated path
                var mouse = fakeMouse(st, mode);
                var count = mode === 'minimal' ? 1 : (mode === 'pixelsparks' ? 3 : 2);
                for (var i = 0; i < count; i++) {
                    st.particles.push(spawnPreview(mouse.x, mouse.y, mode));
                }

                // Draw simulated cursor dot
                ctx.globalAlpha = 0.25;
                ctx.fillStyle = '#1a1a1a';
                ctx.beginPath();
                ctx.arc(mouse.x, mouse.y, 3, 0, Math.PI * 2);
                ctx.fill();

                // Update and draw particles
                for (var j = st.particles.length - 1; j >= 0; j--) {
                    var p = st.particles[j];
                    p.x += p.vx;
                    p.y += p.vy;
                    p.life -= p.decay;
                    if (p.life <= 0) { st.particles.splice(j, 1); continue; }
                    drawPreview(ctx, p, mode);
                }
                ctx.globalAlpha = 1;

                // Cap particle count
                if (st.particles.length > 80) st.particles.splice(0, st.particles.length - 80);
            }
            requestAnimationFrame(animatePreviews);
        }
        animatePreviews();

        // =============================================
        // STATUS MASTER (Admin only)
        // =============================================
        var userRole = $('#<%= hfUserRole.ClientID %>').val() || '';
        var isAdmin = userRole.toLowerCase() === 'admin';
        var statusList = [];

        if (isAdmin) {
            $('#sectionStatusMaster').show();
            loadStatuses();
        }

        function loadStatuses() {
            $.ajax({
                type: 'POST',
                url: 'Settings.aspx/GetStatuses',
                data: '{}',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (resp) {
                    if (resp.d.success) {
                        statusList = resp.d.statuses;
                        renderStatusTable();
                    }
                }
            });
        }

        function renderStatusTable() {
            var tbody = $('#smBody');
            tbody.empty();
            for (var i = 0; i < statusList.length; i++) {
                var s = statusList[i];
                var inactiveClass = s.isActive ? '' : ' inactive';
                var toggleClass = s.isActive ? ' on' : '';
                var typeBadge = s.isClosingStatus
                    ? '<span class="badge-closing">Closing</span>'
                    : '<span class="badge-normal">Normal</span>';
                var row = '<tr class="sm-row' + inactiveClass + '" data-id="' + s.statusId + '">' +
                    '<td class="sm-actions">' +
                        '<button class="sm-btn sm-up" title="Move Up"' + (i === 0 ? ' disabled' : '') + '><i class="fas fa-chevron-up"></i></button>' +
                        '<button class="sm-btn sm-down" title="Move Down"' + (i === statusList.length - 1 ? ' disabled' : '') + '><i class="fas fa-chevron-down"></i></button>' +
                    '</td>' +
                    '<td><strong>' + escHtml(s.statusName) + '</strong></td>' +
                    '<td>' + typeBadge + '</td>' +
                    '<td><span class="sm-toggle' + toggleClass + '" data-id="' + s.statusId + '"></span></td>' +
                    '<td><button class="sm-btn sm-edit" data-id="' + s.statusId + '" title="Edit"><i class="fas fa-pen"></i></button></td>' +
                '</tr>';
                tbody.append(row);
            }
        }

        function escHtml(str) {
            var div = document.createElement('div');
            div.appendChild(document.createTextNode(str));
            return div.innerHTML;
        }

        // Toggle active
        $(document).on('click', '.sm-toggle', function () {
            var id = $(this).data('id');
            var toggle = $(this);
            $.ajax({
                type: 'POST',
                url: 'Settings.aspx/ToggleStatusActive',
                data: JSON.stringify({ statusId: id }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (resp) {
                    if (resp.d.success) loadStatuses();
                    else Swal.fire({ icon: 'error', title: 'Error', text: resp.d.message });
                }
            });
        });

        // Move up/down
        $(document).on('click', '.sm-up, .sm-down', function () {
            var btn = $(this);
            var row = btn.closest('.sm-row');
            var id = row.data('id');
            var idx = statusList.findIndex(function (s) { return s.statusId === id; });
            var isUp = btn.hasClass('sm-up');

            if (isUp && idx > 0) {
                var temp = statusList[idx];
                statusList[idx] = statusList[idx - 1];
                statusList[idx - 1] = temp;
            } else if (!isUp && idx < statusList.length - 1) {
                var temp2 = statusList[idx];
                statusList[idx] = statusList[idx + 1];
                statusList[idx + 1] = temp2;
            } else return;

            var ids = statusList.map(function (s) { return s.statusId; }).join(',');
            renderStatusTable();

            $.ajax({
                type: 'POST',
                url: 'Settings.aspx/ReorderStatuses',
                data: JSON.stringify({ statusIds: ids }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json'
            });
        });

        // Edit status
        $(document).on('click', '.sm-edit', function () {
            var id = $(this).data('id');
            var status = statusList.find(function (s) { return s.statusId === id; });
            if (!status) return;
            showStatusPopup(status);
        });

        // Add new status
        $('#btnAddStatus').on('click', function () {
            showStatusPopup(null);
        });

        function showStatusPopup(status) {
            var isEdit = status !== null;
            Swal.fire({
                title: isEdit ? 'Edit Status' : 'Add Status',
                html:
                    '<div style="text-align:left;font-family:Comic Neue,cursive;">' +
                    '<label style="font-weight:700;font-size:0.9rem;display:block;margin-bottom:6px;">Status Name</label>' +
                    '<input id="swalStatusName" class="swal2-input" style="margin:0 0 14px 0;width:100%;box-sizing:border-box;border:1.5px solid #1a1a1a;border-radius:8px;font-family:Comic Neue,cursive;" value="' + (isEdit ? escHtml(status.statusName) : '') + '" />' +
                    '<label style="font-weight:700;font-size:0.9rem;display:flex;align-items:center;gap:8px;cursor:pointer;">' +
                    '<input type="checkbox" id="swalIsClosing"' + (isEdit && status.isClosingStatus ? ' checked' : '') + ' style="width:16px;height:16px;" />' +
                    ' Closing Status (requires approval)</label>' +
                    '</div>',
                confirmButtonText: isEdit ? 'Update' : 'Add',
                showCancelButton: true,
                focusConfirm: false,
                preConfirm: function () {
                    var name = document.getElementById('swalStatusName').value.trim();
                    if (!name) { Swal.showValidationMessage('Status name is required.'); return false; }
                    return { name: name, isClosing: document.getElementById('swalIsClosing').checked };
                }
            }).then(function (result) {
                if (!result.isConfirmed) return;
                var data = {
                    statusId: isEdit ? status.statusId : 0,
                    statusName: result.value.name,
                    isClosingStatus: result.value.isClosing
                };
                $.ajax({
                    type: 'POST',
                    url: 'Settings.aspx/SaveStatus',
                    data: JSON.stringify(data),
                    contentType: 'application/json; charset=utf-8',
                    dataType: 'json',
                    success: function (resp) {
                        if (resp.d.success) {
                            Swal.fire({ icon: 'success', title: 'Done!', text: resp.d.message, timer: 1500, showConfirmButton: false });
                            loadStatuses();
                        } else {
                            Swal.fire({ icon: 'error', title: 'Error', text: resp.d.message });
                        }
                    }
                });
            });
        }

        // =============================================
        // GSAP ENTRANCE (if available)
        // =============================================
        if (typeof gsap !== 'undefined') {
            gsap.from('.settings-page h2', { opacity: 0, y: -20, duration: 0.5, ease: 'power2.out', clearProps: 'all' });
            gsap.from('#sectionPassword', { opacity: 0, y: 20, duration: 0.5, delay: 0.15, ease: 'power2.out', clearProps: 'all' });
            gsap.from('#sectionCursor', { opacity: 0, y: 20, duration: 0.5, delay: 0.3, ease: 'power2.out', clearProps: 'all' });
            gsap.from('.cursor-card', {
                opacity: 0, y: 15, duration: 0.4, delay: 0.4,
                stagger: 0.08, ease: 'power2.out', clearProps: 'all'
            });
            if (isAdmin) {
                gsap.from('#sectionStatusMaster', { opacity: 0, y: 20, duration: 0.5, delay: 0.45, ease: 'power2.out', clearProps: 'all' });
            }
        }
    });
    </script>
</asp:Content>
