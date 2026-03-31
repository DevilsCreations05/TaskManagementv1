<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="NotesPopup.ascx.cs" Inherits="WorkTree.Modules.NotesPopup" %>

<style type="text/css">
    #notesPopupWrapper {
        display: none;
        position: fixed;
        top: 15%;
        left: 50%;
        transform: translateX(-50%);
        width: 500px;
        max-width: 94vw;
        background: #fef9e7;
        border: 2px solid #d4ac0d;
        border-radius: 10px;
        z-index: 2000;
        box-shadow: 0 4px 8px rgba(0,0,0,0.2);
        animation: slideIn 0.4s ease;
        font-family: 'Segoe UI', sans-serif;
        box-sizing: border-box;
    }

    @keyframes slideIn {
        from {
            opacity: 0;
            top: 0;
        }

        to {
            opacity: 1;
            top: 15%;
        }
    }

    .popup-header {
        background: #f9e79f;
        padding: 10px;
        font-weight: bold;
        border-bottom: 1px solid #d4ac0d;
        text-align: center;
    }

    .popup-body {
        padding: 0 15px;
        background: white;
        height: 200px;
        overflow-y: auto;
        border-top: 1px dashed #ccc;
        border-bottom: 1px dashed #ccc;
        position: relative;
    }

    #notesText {
        width: 100%;
        height: 100%;
        border: none;
        background: transparent;
        outline: none;
        resize: none;
        line-height: 30px;
        font-size: 14px;
        font-family: 'Courier New', monospace;
        background-image: repeating-linear-gradient(white, white 28px, #f0f0f0 29px);
    }

    .popup-footer {
        padding: 10px;
        text-align: right;
        background: #fef9e7;
    }

        .popup-footer button {
            margin-left: 10px;
            padding: 6px 14px;
            border-radius: 6px;
            font-weight: bold;
            cursor: pointer;
            border: 1px solid transparent;
            transition: 0.2s;
        }

    #notesOverlay {
        display: none;
        position: fixed;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background: rgba(0,0,0,0.5);
        z-index: 1999;
    }

    .custom-alert {
        display: none;
        position: fixed;
        top: 20px;
        right: 20px;
        padding: 15px 25px;
        border-radius: 8px;
        background: white;
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        z-index: 2100;
        animation: slideInRight 0.3s ease, fadeOut 0.3s ease 2.7s forwards;
        max-width: 350px;
        border-left: 4px solid;
    }

    .custom-alert.success {
        border-left-color: #2ecc71;
        background: linear-gradient(to right, #f0fff4, white);
    }

    .custom-alert.error {
        border-left-color: #e74c3c;
        background: linear-gradient(to right, #fff5f5, white);
    }

    .custom-alert-content {
        display: flex;
        align-items: center;
        gap: 12px;
    }

    .custom-alert-icon {
        width: 24px;
        height: 24px;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 50%;
    }

    .success .custom-alert-icon {
        background: #2ecc71;
        color: white;
    }

    .error .custom-alert-icon {
        background: #e74c3c;
        color: white;
    }

    .custom-alert-message {
        flex: 1;
        font-size: 14px;
        color: #2c3e50;
    }

    @keyframes slideInRight {
        from {
            transform: translateX(100%);
            opacity: 0;
        }
        to {
            transform: translateX(0);
            opacity: 1;
        }
    }

    @keyframes fadeOut {
        from {
            opacity: 1;
        }
        to {
            opacity: 0;
        }
    }

    @media (max-width: 600px) {
        #notesPopupWrapper {
            width: 96vw;
            max-width: 96vw;
            top: 8%;
            border-radius: 8px;
        }

        .popup-header {
            font-size: 0.9rem;
            padding: 8px 10px;
            word-break: break-word;
        }

        .popup-body {
            height: 180px;
            padding: 0 10px;
        }

        #notesText {
            font-size: 13px;
            line-height: 28px;
        }

        .popup-footer {
            padding: 8px;
            display: flex;
            justify-content: flex-end;
            gap: 8px;
        }

        .popup-footer button {
            margin-left: 0;
            padding: 8px 16px;
            font-size: 0.85rem;
        }

        .custom-alert {
            right: 10px;
            left: 10px;
            max-width: none;
        }
    }
</style>

<div id="notesOverlay"></div>
<div id="customAlert" class="custom-alert">
    <div class="custom-alert-content">
        <div class="custom-alert-icon">
            <i class="fas fa-check"></i>
        </div>
        <div class="custom-alert-message"></div>
    </div>
</div>

<div id="notesPopupWrapper">
    <div class="popup-header">
        Notes for Project <span id="lblProjectId"></span>- Emp <span id="lblEmpId"></span>
        <span id="lblTaskId" style="display: none;"></span>
    </div>
    <div class="popup-body">
        <textarea id="notesText"></textarea>
    </div>
    <div class="popup-footer">
        <button type="button" id="btnClose" onclick="closeNotesPopup()">Close</button>
        <button type="button" id="btnSaveNotes" onclick="saveNotes()">Save</button>
    </div>
</div>

<script>
    let allowEditing = true;
    let popupColor = '#fef9e7';
    let btnBaseColor = '#3498db'; // default blue

    function shadeColor(color, percent) {
        let f = parseInt(color.slice(1), 16),
            t = percent < 0 ? 0 : 255,
            p = percent < 0 ? percent * -1 : percent,
            R = f >> 16,
            G = f >> 8 & 0x00FF,
            B = f & 0x0000FF;
        return "#" + (0x1000000 +
            (Math.round((t - R) * p) + R) * 0x10000 +
            (Math.round((t - G) * p) + G) * 0x100 +
            (Math.round((t - B) * p) + B))
            .toString(16)
            .slice(1);
    }

    function applyButtonTheme(baseColor) {
        const dark = shadeColor(baseColor, -0.2);
        const light = shadeColor(baseColor, 0.4);
        const border = shadeColor(baseColor, -0.3);

        $('.popup-footer button').css({
            'background-color': baseColor,
            'border-color': border,
            'color': '#fff'
        }).hover(function () {
            $(this).css('background-color', dark);
        }, function () {
            $(this).css('background-color', baseColor);
        });
    }

    function showNotesPopup(projectId, empId, options = {}) {
        $('#lblProjectId').text(projectId);
        $('#lblEmpId').text(empId);
        $('#lblTaskId').text(projectId); // Store task ID for saving

        allowEditing = options.allowEdit !== false;
        popupColor = options.bgColor || '#fef9e7';
        btnBaseColor = options.buttonColor || '#3498db';

        $('#notesPopupWrapper').css('background-color', popupColor);
        $('#notesText').prop('readonly', !allowEditing);
        $('#btnSaveNotes').toggle(allowEditing);
        applyButtonTheme(btnBaseColor);

        $('#notesOverlay').show();
        $('#notesPopupWrapper').show();

        // Load notes from backend
        $.ajax({
            type: "POST",
            url: "TaskStatus.aspx/GetTaskNotes",
            data: JSON.stringify({
                taskId: projectId,
                empId: empId
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                if (response.d.success) {
                    $('#notesText').val(response.d.note);
                } else {
                    showAlert("Error loading notes: " + response.d.error, "error");
                }
            },
            error: function (xhr, status, error) {
                showAlert("Error loading notes: " + error, "error");
            }
        });
    }

    function closeNotesPopup() {
        $('#notesPopupWrapper').hide();
        $('#notesOverlay').hide();
    }

    function showAlert(message, type = 'success') {
        const alert = $('#customAlert');
        const icon = alert.find('.custom-alert-icon i');
        
        // Reset classes
        alert.removeClass('success error');
        
        // Set new classes and content
        alert.addClass(type);
        alert.find('.custom-alert-message').text(message);
        
        // Update icon
        icon.removeClass('fa-check fa-times');
        icon.addClass(type === 'success' ? 'fa-check' : 'fa-times');
        
        // Show alert
        alert.css('display', 'block');
        
        // Hide after 3 seconds
        setTimeout(() => {
            alert.css('display', 'none');
        }, 3000);
    }

    function saveNotes() {
        const empId = $('#lblEmpId').text();
        const taskId = $('#lblTaskId').text();
        const note = $('#notesText').val();

        $.ajax({
            type: "POST",
            url: "TaskStatus.aspx/SaveNote",
            data: JSON.stringify({
                taskId: parseInt(taskId),
                empId: parseInt(empId),
                noteText: note
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                if (response.d === "success") {
                    showAlert("Note saved successfully!", "success");
                    setTimeout(() => {
                        closeNotesPopup();
                    }, 1000);
                } else {
                    showAlert("Error saving note: " + response.d, "error");
                }
            },
            error: function (xhr, status, error) {
                showAlert("Error: " + error, "error");
            }
        });
    }

</script>
