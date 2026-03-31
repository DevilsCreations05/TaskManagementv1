// Daily Work Status - JavaScript Functions
// Table-based layout with paper-sketch theme

var wsBaseUrl = window.wsBaseUrl || 'DailyWorkStatus.aspx';

// Global state
let wsCurrentDate = null;
let wsCanEdit = true;
let wsEntryIndex = 0;
let wsUserSettings = null;
let wsProjectsCache = [];
let wsViewEmployeeId = null;
let wsIsAdminView = false;

// ============================================================
// Open / Close
// ============================================================
function openWorkStatusPopup(date, employeeId) {
    wsCurrentDate = date || new Date().toISOString().split('T')[0];
    document.getElementById('wsDatePicker').value = wsCurrentDate;

    wsViewEmployeeId = employeeId || null;
    wsIsAdminView = employeeId !== null && employeeId !== undefined;

    // Show popup
    document.getElementById('workStatusOverlay').style.display = 'block';
    document.getElementById('workStatusPopupWrapper').classList.add('show');

    // Hide chat widget
    var chatWidget = document.getElementById('chatWidget');
    if (chatWidget) chatWidget.style.display = 'none';

    // Reset
    wsEntryIndex = 0;
    wsProjectsCache = [];
    document.getElementById('wsEntriesContainer').innerHTML = '';

    // Toggle buttons for admin view
    var btns = ['wsAutoFillBtn', 'wsAddEntryBtn', 'wsSaveBtn', 'wsSubmitBtn'];
    var titleEl = document.querySelector('.ws-popup-title');

    if (wsIsAdminView) {
        wsCanEdit = false;
        btns.forEach(function(id) {
            var el = document.getElementById(id);
            if (el) el.style.display = 'none';
        });
        if (titleEl) titleEl.innerHTML = '<i class="bx bx-show"></i> View Work Status (Read Only)';
    } else {
        btns.forEach(function(id) {
            var el = document.getElementById(id);
            if (el) el.style.display = '';
        });
        if (titleEl) titleEl.innerHTML = '<i class="bx bx-calendar-check"></i> Daily Work Status';
    }

    showLoading(true);

    loadProjectsToCache().then(function() {
        if (wsIsAdminView) {
            wsCanEdit = false;
            loadWorkStatus(wsCurrentDate, wsViewEmployeeId);
        } else {
            return Promise.all([
                loadUserSettings(),
                checkEditPermission(wsCurrentDate)
            ]).then(function() {
                loadWorkStatus(wsCurrentDate);
                loadPendingSuggestions(wsCurrentDate);
            });
        }
    }).catch(function(err) {
        console.error('Error loading data:', err);
        showAlert('Error loading data: ' + err, 'error');
        showLoading(false);
    });
}

function closeWorkStatusPopup() {
    document.getElementById('workStatusOverlay').style.display = 'none';
    document.getElementById('workStatusPopupWrapper').classList.remove('show');
    var chatWidget = document.getElementById('chatWidget');
    if (chatWidget) chatWidget.style.display = '';
}

function onDateChange() {
    wsCurrentDate = document.getElementById('wsDatePicker').value;
    wsEntryIndex = 0;
    document.getElementById('wsEntriesContainer').innerHTML = '';

    showLoading(true);
    checkEditPermission(wsCurrentDate).then(function() {
        loadWorkStatus(wsCurrentDate);
        loadPendingSuggestions(wsCurrentDate);
    });
}

// ============================================================
// Data loading
// ============================================================
function loadProjectsToCache() {
    return new Promise(function(resolve) {
        $.ajax({
            type: "POST",
            url: wsBaseUrl + "/GetActiveProjectsForWorkStatus",
            data: "{}",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function(response) {
                var data = response.d || response;
                if (data && data.success) {
                    wsProjectsCache = data.data || [];
                }
                resolve();
            },
            error: function() {
                wsProjectsCache = [];
                resolve();
            }
        });
    });
}

function loadUserSettings() {
    return new Promise(function(resolve) {
        $.ajax({
            type: "POST",
            url: wsBaseUrl + "/GetUserWorkSettings",
            data: JSON.stringify({}),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function(response) {
                if (response.d.success) {
                    wsUserSettings = response.d.data;
                    document.getElementById('wsFromTime').value = wsUserSettings.DefaultFromTime;
                    document.getElementById('wsToTime').value = wsUserSettings.DefaultToTime;
                    calculateTotalMinutes();
                }
                resolve();
            },
            error: function() {
                document.getElementById('wsFromTime').value = '09:00';
                document.getElementById('wsToTime').value = '18:00';
                calculateTotalMinutes();
                resolve();
            }
        });
    });
}

function checkEditPermission(date) {
    return new Promise(function(resolve) {
        $.ajax({
            type: "POST",
            url: wsBaseUrl + "/CheckEditPermission",
            data: JSON.stringify({ workDate: date }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function(response) {
                wsCanEdit = response.d.canEdit;
                updateEditableState(wsCanEdit, response.d.reason);
                resolve();
            },
            error: function() {
                wsCanEdit = false;
                updateEditableState(false, 'Error checking permissions');
                resolve();
            }
        });
    });
}

function updateEditableState(canEdit, reason) {
    var badge = document.getElementById('wsEditableBadge');
    var saveBtn = document.getElementById('wsSaveBtn');
    var submitBtn = document.getElementById('wsSubmitBtn');
    var autoFillBtn = document.getElementById('wsAutoFillBtn');
    var addEntryBtn = document.getElementById('wsAddEntryBtn');

    if (canEdit) {
        badge.textContent = 'Editable';
        badge.className = 'ws-badge editable';
        if (saveBtn) saveBtn.style.display = 'inline-flex';
        if (submitBtn) submitBtn.style.display = 'inline-flex';
        if (autoFillBtn) autoFillBtn.disabled = false;
        if (addEntryBtn) addEntryBtn.disabled = false;
    } else {
        badge.textContent = 'Read Only';
        badge.className = 'ws-badge readonly';
        badge.title = reason || '';
        if (saveBtn) saveBtn.style.display = 'none';
        if (submitBtn) submitBtn.style.display = 'none';
        if (autoFillBtn) autoFillBtn.disabled = true;
        if (addEntryBtn) addEntryBtn.disabled = true;
    }

    // Disable all inputs
    var inputs = document.querySelectorAll('#workStatusPopupWrapper input, #workStatusPopupWrapper select, #workStatusPopupWrapper textarea');
    inputs.forEach(function(inp) {
        if (inp.id !== 'wsDatePicker') inp.disabled = !canEdit;
    });
}

function loadWorkStatus(date, employeeId) {
    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/GetDailyWorkStatus",
        data: JSON.stringify({ workDate: date, employeeId: employeeId || null }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function(response) {
            showLoading(false);
            var data = response.d || response;
            if (data.success) {
                if (data.header) {
                    var h = data.header;
                    document.getElementById('wsFromTime').value = h.FromTime;
                    document.getElementById('wsToTime').value = h.ToTime;
                    document.getElementById('wsTotalMinutes').value = h.TotalMinutes;
                    document.getElementById('wsRemarks').value = h.Remarks;

                    // Status badge
                    var statusBadge = document.getElementById('wsStatusBadge');
                    if (statusBadge) {
                        statusBadge.textContent = h.Status;
                        statusBadge.className = 'ws-badge ' + (h.Status === 'Submitted' ? 'submitted' : 'draft');
                        statusBadge.style.display = 'inline-block';
                    }

                    // If submitted and not admin view, hide edit buttons
                    if (h.Status === 'Submitted' && !wsIsAdminView) {
                        ['wsSaveBtn', 'wsSubmitBtn', 'wsAutoFillBtn', 'wsAddEntryBtn'].forEach(function(id) {
                            var el = document.getElementById(id);
                            if (el) el.style.display = 'none';
                        });
                    }

                    // Populate entries
                    data.details.forEach(function(detail) {
                        addTaskEntryWithData(detail);
                    });
                } else {
                    var statusBadge = document.getElementById('wsStatusBadge');
                    if (statusBadge) statusBadge.style.display = 'none';
                }
                updateSummary();
                updateNoEntriesMessage();
            }
        },
        error: function(xhr, status, error) {
            showLoading(false);
            showAlert('Error loading work status: ' + error, 'error');
        }
    });
}

function loadPendingSuggestions(date) {
    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/GetPendingTasksSuggestions",
        data: JSON.stringify({ workDate: date }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function(response) {
            var section = document.getElementById('wsSuggestionsSection');
            var container = document.getElementById('wsSuggestionsContainer');
            container.innerHTML = '';

            if (response.d.success && response.d.data.length > 0) {
                response.d.data.forEach(function(task) {
                    var row = document.createElement('div');
                    row.className = 'ws-suggestion-row';
                    row.dataset.taskId = task.TaskID;
                    row.innerHTML =
                        '<div>' +
                            '<div class="ws-suggestion-title">' + escapeHtml(task.TaskTitle) + '</div>' +
                            '<div class="ws-suggestion-meta">' +
                                escapeHtml(task.ProjectName) + ' &middot; ' +
                                '<span class="ws-overdue">' + task.DaysOverdue + ' days overdue</span>' +
                            '</div>' +
                        '</div>' +
                        '<button type="button" class="ws-btn ws-btn-secondary ws-btn-sm" ' +
                            'onclick=\'addSuggestionToEntries(' + JSON.stringify(task).replace(/'/g, "&#39;") + ', this)\' ' +
                            (!wsCanEdit ? 'disabled' : '') + '>' +
                            '<i class="bx bx-plus"></i> Add' +
                        '</button>';
                    container.appendChild(row);
                });
                section.style.display = 'block';
            } else {
                section.style.display = 'none';
            }
        },
        error: function() {}
    });
}

// ============================================================
// Time calculation
// ============================================================
function calculateTotalMinutes() {
    var from = document.getElementById('wsFromTime').value;
    var to = document.getElementById('wsToTime').value;
    if (from && to) {
        var fParts = from.split(':').map(Number);
        var tParts = to.split(':').map(Number);
        var diff = (tParts[0] * 60 + tParts[1]) - (fParts[0] * 60 + fParts[1]);
        if (diff < 0) diff += 24 * 60;
        document.getElementById('wsTotalMinutes').value = diff;
        updateSummary();
    }
}

// ============================================================
// Auto-fill
// ============================================================
function autoFillTasks() {
    var totalMinutes = parseInt(document.getElementById('wsTotalMinutes').value) || 0;
    if (totalMinutes <= 0) {
        showAlert('Please set working hours first', 'error');
        return;
    }

    showLoading(true);

    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/CalculateAutoFill",
        data: JSON.stringify({ workDate: wsCurrentDate, totalMinutes: totalMinutes }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function(response) {
            showLoading(false);
            var data = response.d || response;
            if (data.success) {
                if (!data.data || data.data.length === 0) {
                    showAlert('No assigned tasks found for auto-fill', 'error');
                    return;
                }

                // Clear existing
                document.getElementById('wsEntriesContainer').innerHTML = '';
                wsEntryIndex = 0;

                data.data.forEach(function(task) {
                    addTaskEntryWithData({
                        TaskAssignmentID: task.TaskAssignmentID,
                        TaskID: task.TaskID,
                        ProjectID: task.ProjectID,
                        ProjectName: task.ProjectName,
                        WorkDescription: task.WorkDescription,
                        TimeSpentMinutes: task.TimeSpentMinutes,
                        IsAutoFilled: true,
                        IsPendingTask: false
                    });
                });

                updateSummary();
                updateNoEntriesMessage();
                showAlert('Tasks auto-filled!', 'success');
            } else {
                showAlert('Error: ' + (data.error || 'Unknown error'), 'error');
            }
        },
        error: function(xhr, status, error) {
            showLoading(false);
            showAlert('Error auto-filling: ' + error, 'error');
        }
    });
}

// ============================================================
// Entry management (table rows)
// ============================================================
function addTaskEntry() {
    addTaskEntryWithData({});
    updateNoEntriesMessage();
}

function addTaskEntryWithData(data) {
    var container = document.getElementById('wsEntriesContainer');
    var index = wsEntryIndex++;
    var tr = document.createElement('tr');

    var classes = '';
    if (data.IsAutoFilled) classes += ' ws-auto-filled';
    if (data.IsPendingTask) classes += ' ws-pending';
    tr.className = classes;
    tr.setAttribute('data-index', index);

    if (wsIsAdminView) {
        // Read-only row for admin
        tr.innerHTML =
            '<td class="ws-col-num" data-label="#"><span class="ws-row-num">' + (index + 1) + '</span></td>' +
            '<td class="ws-col-project" data-label="Project"><span class="ws-readonly-val">' + escapeHtml(data.ProjectName || '-') + '</span></td>' +
            '<td class="ws-col-task" data-label="Task"><span class="ws-readonly-val">' + escapeHtml(data.TaskTitle || '-') + '</span></td>' +
            '<td class="ws-col-desc" data-label="Description"><span class="ws-readonly-val">' + escapeHtml(data.WorkDescription || '-') + '</span></td>' +
            '<td class="ws-col-min" data-label="Minutes"><strong>' + (data.TimeSpentMinutes || 0) + '</strong></td>' +
            '<td class="ws-col-act"></td>';
    } else {
        // Editable row
        tr.innerHTML =
            '<td class="ws-col-num" data-label="#"><span class="ws-row-num">' + (index + 1) + '</span></td>' +
            '<td class="ws-col-project" data-label="Project">' +
                '<select id="wsProject_' + index + '" onchange="onProjectChange(' + index + ')" ' + (!wsCanEdit ? 'disabled' : '') + '></select>' +
            '</td>' +
            '<td class="ws-col-task" data-label="Task">' +
                '<select id="wsTask_' + index + '" ' + (!wsCanEdit ? 'disabled' : '') + '>' +
                    '<option value="">-- Task --</option>' +
                '</select>' +
            '</td>' +
            '<td class="ws-col-desc" data-label="Description">' +
                '<input type="text" id="wsDescription_' + index + '" value="' + escapeHtml(data.WorkDescription || '') + '" placeholder="What did you work on?" ' + (!wsCanEdit ? 'disabled' : '') + ' />' +
            '</td>' +
            '<td class="ws-col-min" data-label="Minutes">' +
                '<input type="number" id="wsMinutes_' + index + '" value="' + (data.TimeSpentMinutes || '') + '" min="1" onchange="updateSummary()" ' + (!wsCanEdit ? 'disabled' : '') + ' />' +
            '</td>' +
            '<td class="ws-col-act">' +
                '<button type="button" class="ws-btn-remove-row" onclick="removeTaskEntry(' + index + ')" title="Remove" ' + (!wsCanEdit ? 'disabled' : '') + '>&times;</button>' +
            '</td>';

        // Hidden fields as data attributes
        tr.setAttribute('data-assignment-id', data.TaskAssignmentID || '');
        tr.setAttribute('data-auto-filled', data.IsAutoFilled || false);
        tr.setAttribute('data-pending-task', data.IsPendingTask || false);
    }

    container.appendChild(tr);

    if (!wsIsAdminView) {
        bindProjectsToSelect(index, data.ProjectID, data.TaskID);
    }

    updateSummary();
}

function bindProjectsToSelect(index, selectedProjectId, selectedTaskId) {
    var $select = $('#wsProject_' + index);
    var $taskSelect = $('#wsTask_' + index);

    $select.empty();
    $select.append($('<option></option>').val('').text('-- Project --'));

    $.each(wsProjectsCache, function(idx, project) {
        $select.append($('<option></option>').val(project.ProjectID).text(project.ProjectName));
    });

    // Init Select2
    if ($select.hasClass('select2-hidden-accessible')) $select.select2('destroy');
    $select.select2({
        width: '100%',
        placeholder: 'Project',
        dropdownParent: $('#workStatusPopupWrapper'),
        allowClear: true,
        minimumResultsForSearch: 5
    });

    if (selectedProjectId) {
        $select.val(String(selectedProjectId)).trigger('change');
        loadTasksForProject(index, selectedProjectId, selectedTaskId);
    }

    if ($taskSelect.hasClass('select2-hidden-accessible')) $taskSelect.select2('destroy');
    $taskSelect.select2({
        width: '100%',
        placeholder: 'Task',
        dropdownParent: $('#workStatusPopupWrapper'),
        allowClear: true,
        minimumResultsForSearch: 5
    });
}

function onProjectChange(index) {
    var projectId = document.getElementById('wsProject_' + index).value;
    if (projectId) {
        loadTasksForProject(index, projectId);
    } else {
        var taskSelect = document.getElementById('wsTask_' + index);
        taskSelect.innerHTML = '<option value="">-- Task --</option>';
        $(taskSelect).trigger('change');
    }
}

function loadTasksForProject(index, projectId, selectedTaskId) {
    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/GetTasksByProject",
        data: JSON.stringify({ projectId: parseInt(projectId) }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function(response) {
            var taskSelect = document.getElementById('wsTask_' + index);
            if (!taskSelect) return;
            taskSelect.innerHTML = '<option value="">-- Task --</option>';
            if (response.d.success) {
                response.d.data.forEach(function(task) {
                    var opt = document.createElement('option');
                    opt.value = task.TaskID;
                    opt.textContent = task.TaskTitle;
                    if (selectedTaskId && task.TaskID == selectedTaskId) opt.selected = true;
                    taskSelect.appendChild(opt);
                });
            }
            $(taskSelect).trigger('change');
        },
        error: function() {}
    });
}

function removeTaskEntry(index) {
    var row = document.querySelector('tr[data-index="' + index + '"]');
    if (row) {
        // Destroy Select2 instances before removing
        var $proj = $('#wsProject_' + index);
        var $task = $('#wsTask_' + index);
        if ($proj.hasClass('select2-hidden-accessible')) $proj.select2('destroy');
        if ($task.hasClass('select2-hidden-accessible')) $task.select2('destroy');
        row.remove();
        renumberRows();
        updateSummary();
        updateNoEntriesMessage();
    }
}

function renumberRows() {
    var rows = document.querySelectorAll('#wsEntriesContainer tr');
    rows.forEach(function(row, i) {
        var numEl = row.querySelector('.ws-row-num');
        if (numEl) numEl.textContent = i + 1;
    });
}

function addSuggestionToEntries(task, btn) {
    addTaskEntryWithData({
        TaskAssignmentID: task.TaskAssignmentID,
        TaskID: task.TaskID,
        ProjectID: task.ProjectID,
        WorkDescription: task.TaskTitle,
        ProjectName: task.ProjectName,
        IsPendingTask: true
    });
    updateNoEntriesMessage();

    // Remove suggestion from list
    if (btn) {
        var suggRow = btn.closest('.ws-suggestion-row');
        if (suggRow) suggRow.remove();
    }

    var container = document.getElementById('wsSuggestionsContainer');
    if (container && container.children.length === 0) {
        document.getElementById('wsSuggestionsSection').style.display = 'none';
    }
}

function updateNoEntriesMessage() {
    var container = document.getElementById('wsEntriesContainer');
    var msg = document.getElementById('wsNoEntries');
    msg.style.display = container.children.length === 0 ? 'block' : 'none';
}

// ============================================================
// Summary
// ============================================================
function updateSummary() {
    var totalMinutes = parseInt(document.getElementById('wsTotalMinutes').value) || 0;
    var allocated = 0;

    document.querySelectorAll('#wsEntriesContainer tr').forEach(function(row) {
        var idx = row.getAttribute('data-index');
        var minEl = document.getElementById('wsMinutes_' + idx);
        if (minEl) allocated += parseInt(minEl.value) || 0;
        // Admin view: read from <strong> tag
        if (!minEl) {
            var strong = row.querySelector('.ws-col-min strong');
            if (strong) allocated += parseInt(strong.textContent) || 0;
        }
    });

    var remaining = totalMinutes - allocated;

    document.getElementById('wsSummaryTotal').textContent = totalMinutes + ' min';
    document.getElementById('wsSummaryAllocated').textContent = allocated + ' min';
    document.getElementById('wsSummaryRemaining').textContent = remaining + ' min';

    var remEl = document.getElementById('wsSummaryRemaining');
    remEl.className = 'ws-summary-value ' + (remaining < 0 ? 'over' : remaining === 0 ? 'done' : 'left');
}

// ============================================================
// Save
// ============================================================
function saveWorkStatus(status) {
    var fromTime = document.getElementById('wsFromTime').value;
    var toTime = document.getElementById('wsToTime').value;
    var totalMinutes = parseInt(document.getElementById('wsTotalMinutes').value) || 0;

    if (!fromTime || !toTime) {
        showAlert('Please enter working hours', 'error');
        return;
    }

    var details = [];
    var valid = true;

    document.querySelectorAll('#wsEntriesContainer tr').forEach(function(row) {
        if (!valid) return;
        var idx = row.getAttribute('data-index');

        var descEl = document.getElementById('wsDescription_' + idx);
        var minEl = document.getElementById('wsMinutes_' + idx);
        var projEl = document.getElementById('wsProject_' + idx);
        var taskEl = document.getElementById('wsTask_' + idx);

        var description = descEl ? descEl.value.trim() : '';
        var minutes = minEl ? parseInt(minEl.value) || 0 : 0;
        var projectId = projEl ? projEl.value : '';
        var taskId = taskEl ? taskEl.value : '';
        var assignmentId = row.getAttribute('data-assignment-id');
        var isAuto = row.getAttribute('data-auto-filled') === 'true';
        var isPending = row.getAttribute('data-pending-task') === 'true';

        if (!description) {
            showAlert('Please fill work description for all entries', 'error');
            valid = false;
            return;
        }
        if (minutes <= 0) {
            showAlert('Please enter time spent for all entries', 'error');
            valid = false;
            return;
        }

        details.push({
            TaskAssignmentID: assignmentId ? parseInt(assignmentId) : null,
            TaskID: taskId ? parseInt(taskId) : null,
            ProjectID: projectId ? parseInt(projectId) : null,
            WorkDescription: description,
            TimeSpentMinutes: minutes,
            IsAutoFilled: isAuto,
            IsPendingTask: isPending
        });
    });

    if (!valid) return;

    if (details.length === 0) {
        showAlert('Please add at least one task entry', 'error');
        return;
    }

    if (status === 'Submitted') {
        Swal.fire({
            title: 'Submit Work Status?',
            text: 'Once submitted, you cannot edit this entry.',
            icon: 'question',
            showCancelButton: true,
            confirmButtonText: 'Submit',
            cancelButtonText: 'Cancel'
        }).then(function(result) {
            if (result.isConfirmed) {
                doSave(status, fromTime, toTime, totalMinutes, details);
            }
        });
        return;
    }

    doSave(status, fromTime, toTime, totalMinutes, details);
}

function doSave(status, fromTime, toTime, totalMinutes, details) {
    var model = {
        WorkDate: wsCurrentDate,
        FromTime: fromTime,
        ToTime: toTime,
        TotalMinutes: totalMinutes,
        Status: status,
        Remarks: document.getElementById('wsRemarks').value,
        Details: details
    };

    showLoading(true);
    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/SaveDailyWorkStatus",
        data: JSON.stringify({ model: model }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function(response) {
            showLoading(false);
            if (response.d.success) {
                var msg = status === 'Submitted' ? 'Work status submitted!' : 'Saved as draft!';
                showAlert(msg, 'success');
                // Show email format option
                showEmailFormatDialog(model, details);
            } else {
                showAlert('Error: ' + response.d.error, 'error');
            }
        },
        error: function(xhr, s, error) {
            showLoading(false);
            showAlert('Error saving: ' + error, 'error');
        }
    });
}

// ============================================================
// Email Format Generator
// ============================================================
function showEmailFormatDialog(model, details) {
    Swal.fire({
        title: 'Generate Email?',
        text: 'Copy a formatted summary to send via email.',
        icon: 'success',
        showCancelButton: true,
        showDenyButton: true,
        confirmButtonText: '<i class="bx bx-table"></i> Table Format',
        denyButtonText: '<i class="bx bx-list-ul"></i> Plain Text',
        cancelButtonText: 'Skip',
        reverseButtons: false
    }).then(function(result) {
        if (result.isConfirmed) {
            showEmailContent(generateTableEmail(model, details));
        } else if (result.isDenied) {
            showEmailContent(generatePlainEmail(model, details));
        } else {
            closeWorkStatusPopup();
        }
    });
}

function collectEntryDataFromDOM() {
    // Collect project/task names from the DOM (selects have display text)
    var entries = [];
    document.querySelectorAll('#wsEntriesContainer tr').forEach(function(row) {
        var idx = row.getAttribute('data-index');

        // Editable view: read from dropdowns
        var projEl = document.getElementById('wsProject_' + idx);
        var taskEl = document.getElementById('wsTask_' + idx);
        var descEl = document.getElementById('wsDescription_' + idx);
        var minEl = document.getElementById('wsMinutes_' + idx);

        var projectName = '';
        var taskName = '';
        var desc = '';
        var mins = 0;

        if (projEl) {
            // Get selected text from Select2 / native select
            var projOpt = projEl.options ? projEl.options[projEl.selectedIndex] : null;
            projectName = projOpt && projOpt.value ? projOpt.text : '';
        } else {
            // Admin/read-only: get from span
            var projSpan = row.querySelector('.ws-col-project .ws-readonly-val');
            projectName = projSpan ? projSpan.textContent : '';
        }

        if (taskEl) {
            var taskOpt = taskEl.options ? taskEl.options[taskEl.selectedIndex] : null;
            taskName = taskOpt && taskOpt.value ? taskOpt.text : '';
        } else {
            var taskSpan = row.querySelector('.ws-col-task .ws-readonly-val');
            taskName = taskSpan ? taskSpan.textContent : '';
        }

        if (descEl) {
            desc = descEl.value.trim();
        } else {
            var descSpan = row.querySelector('.ws-col-desc .ws-readonly-val');
            desc = descSpan ? descSpan.textContent : '';
        }

        if (minEl) {
            mins = parseInt(minEl.value) || 0;
        } else {
            var strong = row.querySelector('.ws-col-min strong');
            mins = strong ? parseInt(strong.textContent) || 0 : 0;
        }

        entries.push({
            projectName: projectName || '-',
            taskName: taskName || '-',
            description: desc || '-',
            minutes: mins
        });
    });
    return entries;
}

function formatMinutes(mins) {
    var h = Math.floor(mins / 60);
    var m = mins % 60;
    if (h > 0 && m > 0) return h + 'h ' + m + 'm';
    if (h > 0) return h + 'h';
    return m + 'm';
}

function formatDateReadable(dateStr) {
    var d = new Date(dateStr + 'T00:00:00');
    var opts = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
    return d.toLocaleDateString('en-US', opts);
}

function generateTableEmail(model, details) {
    var entries = collectEntryDataFromDOM();
    var date = formatDateReadable(model.WorkDate);
    var totalAllocated = entries.reduce(function(s, e) { return s + e.minutes; }, 0);

    var html = '';
    html += 'Subject: Daily Work Status - ' + model.WorkDate + '\n\n';
    html += 'Hi,\n\n';
    html += 'Please find my work status for ' + date + '.\n\n';
    html += 'Working Hours: ' + model.FromTime + ' - ' + model.ToTime + ' (' + formatMinutes(model.TotalMinutes) + ')\n\n';

    // Table header
    var colW = [4, 20, 20, 30, 8];
    var sep = '+' + colW.map(function(w) { return '-'.repeat(w + 2); }).join('+') + '+';

    html += sep + '\n';
    html += '| ' + padRight('#', colW[0]) + ' | ' + padRight('Project', colW[1]) + ' | ' + padRight('Task', colW[2]) + ' | ' + padRight('Description', colW[3]) + ' | ' + padRight('Time', colW[4]) + ' |\n';
    html += sep + '\n';

    entries.forEach(function(e, i) {
        html += '| ' + padRight(String(i + 1), colW[0]) +
                ' | ' + padRight(truncate(e.projectName, colW[1]), colW[1]) +
                ' | ' + padRight(truncate(e.taskName, colW[2]), colW[2]) +
                ' | ' + padRight(truncate(e.description, colW[3]), colW[3]) +
                ' | ' + padRight(formatMinutes(e.minutes), colW[4]) + ' |\n';
    });

    html += sep + '\n';
    html += '| ' + padRight('', colW[0]) + ' | ' + padRight('', colW[1]) + ' | ' + padRight('', colW[2]) + ' | ' + padRight('Total', colW[3]) + ' | ' + padRight(formatMinutes(totalAllocated), colW[4]) + ' |\n';
    html += sep + '\n';

    if (model.Remarks) {
        html += '\nRemarks: ' + model.Remarks + '\n';
    }

    html += '\nRegards';
    return html;
}

function generatePlainEmail(model, details) {
    var entries = collectEntryDataFromDOM();
    var date = formatDateReadable(model.WorkDate);
    var totalAllocated = entries.reduce(function(s, e) { return s + e.minutes; }, 0);

    // Group entries by project
    var byProject = {};
    entries.forEach(function(e) {
        var proj = e.projectName || 'Other';
        if (!byProject[proj]) byProject[proj] = [];
        byProject[proj].push(e);
    });

    var text = '';
    text += 'Subject: Daily Work Status - ' + model.WorkDate + '\n\n';
    text += 'Hi,\n\n';
    text += 'Please find my work status for ' + date + '.\n\n';
    text += 'Working Hours: ' + model.FromTime + ' - ' + model.ToTime + ' (' + formatMinutes(model.TotalMinutes) + ')\n';
    text += '---\n\n';

    Object.keys(byProject).forEach(function(proj) {
        var projEntries = byProject[proj];
        var projTotal = projEntries.reduce(function(s, e) { return s + e.minutes; }, 0);

        text += proj + ' (' + formatMinutes(projTotal) + ')\n';
        projEntries.forEach(function(e) {
            var line = '  - ' + e.description;
            if (e.taskName && e.taskName !== '-') line += ' [' + e.taskName + ']';
            line += ' — ' + formatMinutes(e.minutes);
            text += line + '\n';
        });
        text += '\n';
    });

    text += 'Total: ' + formatMinutes(totalAllocated) + ' / ' + formatMinutes(model.TotalMinutes) + '\n';

    if (model.Remarks) {
        text += '\nRemarks: ' + model.Remarks + '\n';
    }

    text += '\nRegards';
    return text;
}

function showEmailContent(content) {
    Swal.fire({
        title: 'Email Content',
        html: '<textarea id="wsEmailContent" readonly style="' +
              'width:100%;height:280px;padding:10px;border:1.5px solid #1a1a1a;border-radius:3px;' +
              'font-family:Consolas,monospace;font-size:0.8rem;background:#faf9f6;resize:vertical;' +
              'white-space:pre;overflow-x:auto;box-sizing:border-box;">' +
              escapeHtml(content) + '</textarea>',
        showCancelButton: true,
        confirmButtonText: '<i class="bx bx-copy"></i> Copy to Clipboard',
        cancelButtonText: 'Close',
        width: '600px',
        didOpen: function() {
            // Select all text in textarea
            var ta = document.getElementById('wsEmailContent');
            if (ta) ta.select();
        }
    }).then(function(result) {
        if (result.isConfirmed) {
            var ta = document.getElementById('wsEmailContent');
            if (ta) {
                if (navigator.clipboard && navigator.clipboard.writeText) {
                    navigator.clipboard.writeText(content).then(function() {
                        showAlert('Copied to clipboard!', 'success');
                    });
                } else {
                    ta.select();
                    document.execCommand('copy');
                    showAlert('Copied to clipboard!', 'success');
                }
            }
        }
        closeWorkStatusPopup();
    });
}

function padRight(str, len) {
    str = String(str);
    while (str.length < len) str += ' ';
    return str;
}

function truncate(str, max) {
    if (!str) return '';
    return str.length > max ? str.substring(0, max - 2) + '..' : str;
}

// ============================================================
// Utilities
// ============================================================
function showLoading(show) {
    document.getElementById('wsLoading').style.display = show ? 'flex' : 'none';
}

function showAlert(message, type) {
    var alert = document.getElementById('wsAlert');
    var icon = alert.querySelector('.ws-alert-icon i');
    var msg = alert.querySelector('.ws-alert-message');

    alert.className = 'ws-alert ' + type;
    msg.textContent = message;
    icon.className = type === 'success' ? 'bx bx-check-circle' : 'bx bx-error-circle';

    alert.style.display = 'block';
    setTimeout(function() { alert.style.display = 'none'; }, 3000);
}

function escapeHtml(str) {
    if (!str) return '';
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
}
