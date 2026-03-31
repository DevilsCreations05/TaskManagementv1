// Daily Work Status - JavaScript Functions
console.log('=== DailyWorkStatus.js loaded ===');
console.log('window.wsBaseUrl at load:', window.wsBaseUrl);

// Base URL for AJAX calls - use server-resolved URL if available, otherwise fallback
var wsBaseUrl = window.wsBaseUrl || 'DailyWorkStatus.aspx';
console.log('wsBaseUrl set to:', wsBaseUrl);

// Global variables
let wsCurrentDate = null;
let wsCanEdit = true;
let wsEntryIndex = 0;
let wsUserSettings = null;
let wsProjectsCache = [];  // Cache for projects
let wsViewEmployeeId = null;  // For admin viewing other users' data
let wsIsAdminView = false;  // Flag for admin read-only view

// Initialize popup
function openWorkStatusPopup(date = null, employeeId = null) {
    // Set date (default to today)
    wsCurrentDate = date || new Date().toISOString().split('T')[0];
    document.getElementById('wsDatePicker').value = wsCurrentDate;

    // Set employee ID for admin view
    wsViewEmployeeId = employeeId;
    wsIsAdminView = employeeId !== null;

    // Show popup using class
    document.getElementById('workStatusOverlay').style.display = 'block';
    document.getElementById('workStatusPopupWrapper').classList.add('show');

    // Hide chat widget when popup opens
    const chatWidget = document.getElementById('chatWidget');
    if (chatWidget) chatWidget.style.display = 'none';

    // Reset state
    wsEntryIndex = 0;
    wsProjectsCache = [];
    document.getElementById('wsEntriesContainer').innerHTML = '';

    // If admin view, disable editing
    if (wsIsAdminView) {
        wsCanEdit = false;
        // Hide action buttons for admin view
        const autoFillBtn = document.getElementById('wsAutoFillBtn');
        const addEntryBtn = document.getElementById('wsAddEntryBtn');
        const saveBtn = document.getElementById('wsSaveBtn');
        const submitBtn = document.getElementById('wsSubmitBtn');
        if (autoFillBtn) autoFillBtn.style.display = 'none';
        if (addEntryBtn) addEntryBtn.style.display = 'none';
        if (saveBtn) saveBtn.style.display = 'none';
        if (submitBtn) submitBtn.style.display = 'none';

        // Update popup title
        const popupTitle = document.querySelector('.ws-popup-title');
        if (popupTitle) popupTitle.innerHTML = '<i class="bx bx-show"></i> View Work Status (Read Only)';
    } else {
        // Reset for normal view
        const autoFillBtn = document.getElementById('wsAutoFillBtn');
        const addEntryBtn = document.getElementById('wsAddEntryBtn');
        const saveBtn = document.getElementById('wsSaveBtn');
        const submitBtn = document.getElementById('wsSubmitBtn');
        if (autoFillBtn) autoFillBtn.style.display = '';
        if (addEntryBtn) addEntryBtn.style.display = '';
        if (saveBtn) saveBtn.style.display = '';
        if (submitBtn) submitBtn.style.display = '';

        const popupTitle = document.querySelector('.ws-popup-title');
        if (popupTitle) popupTitle.innerHTML = '<i class="bx bx-calendar-check"></i> Daily Work Status';
    }

    // Load data
    showLoading(true);

    // Load projects first, then other data
    loadProjectsToCache().then(() => {
        console.log('Projects cached:', wsProjectsCache.length);
        if (wsIsAdminView) {
            // For admin view, skip user settings and edit permission check
            wsCanEdit = false;
            loadWorkStatus(wsCurrentDate, wsViewEmployeeId);
        } else {
            return Promise.all([
                loadUserSettings(),
                checkEditPermission(wsCurrentDate)
            ]).then(() => {
                loadWorkStatus(wsCurrentDate);
                loadPendingSuggestions(wsCurrentDate);
            });
        }
    }).catch(error => {
        console.error('Error loading data:', error);
        showAlert('Error loading data: ' + error, 'error');
        showLoading(false);
    });
}

// Load projects to cache (called once when popup opens)
function loadProjectsToCache() {
    return new Promise((resolve, reject) => {
        $.ajax({
            type: "POST",
            url: wsBaseUrl + "/GetActiveProjectsForWorkStatus",
            data: "{}",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function(response) {
                console.log('Projects API response:', response);
                var data = response.d || response;
                if (data && data.success) {
                    wsProjectsCache = data.data || [];
                    console.log('Projects loaded to cache:', wsProjectsCache);
                } else {
                    console.error('Failed to load projects:', data);
                    wsProjectsCache = [];
                }
                resolve();
            },
            error: function(xhr, status, error) {
                console.error('AJAX error loading projects:', error, xhr.responseText);
                wsProjectsCache = [];
                resolve(); // Still resolve to continue
            }
        });
    });
}

function closeWorkStatusPopup() {
    document.getElementById('workStatusOverlay').style.display = 'none';
    document.getElementById('workStatusPopupWrapper').classList.remove('show');

    // Show chat widget when popup closes
    const chatWidget = document.getElementById('chatWidget');
    if (chatWidget) chatWidget.style.display = '';
}

function onDateChange() {
    wsCurrentDate = document.getElementById('wsDatePicker').value;
    wsEntryIndex = 0;
    document.getElementById('wsEntriesContainer').innerHTML = '';

    showLoading(true);
    checkEditPermission(wsCurrentDate).then(() => {
        loadWorkStatus(wsCurrentDate);
        loadPendingSuggestions(wsCurrentDate);
    });
}

// Load user settings
function loadUserSettings() {
    return new Promise((resolve, reject) => {
        $.ajax({
            type: "POST",
            url: wsBaseUrl + "/GetUserWorkSettings",
            data: JSON.stringify({}),  // Required for ASP.NET WebMethods
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                if (response.d.success) {
                    wsUserSettings = response.d.data;
                    // Set default times
                    document.getElementById('wsFromTime').value = wsUserSettings.DefaultFromTime;
                    document.getElementById('wsToTime').value = wsUserSettings.DefaultToTime;
                    calculateTotalMinutes();
                }
                resolve();
            },
            error: function (xhr, status, error) {
                console.error('Error loading settings:', error);
                // Set defaults
                document.getElementById('wsFromTime').value = '09:00';
                document.getElementById('wsToTime').value = '18:00';
                calculateTotalMinutes();
                resolve();
            }
        });
    });
}


// Check edit permission
function checkEditPermission(date) {
    return new Promise((resolve, reject) => {
        $.ajax({
            type: "POST",
            url: wsBaseUrl + "/CheckEditPermission",
            data: JSON.stringify({ workDate: date }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                wsCanEdit = response.d.canEdit;
                updateEditableState(wsCanEdit, response.d.reason);
                resolve();
            },
            error: function (xhr, status, error) {
                console.error('Error checking permissions:', error);
                wsCanEdit = false;
                updateEditableState(false, 'Error checking permissions');
                resolve();
            }
        });
    });
}

function updateEditableState(canEdit, reason) {
    const badge = document.getElementById('wsEditableBadge');
    const saveBtn = document.getElementById('wsSaveBtn');
    const submitBtn = document.getElementById('wsSubmitBtn');
    const autoFillBtn = document.getElementById('wsAutoFillBtn');
    const addEntryBtn = document.getElementById('wsAddEntryBtn');

    if (canEdit) {
        badge.textContent = 'Editable';
        badge.className = 'ws-editable-badge editable';
        if (saveBtn) saveBtn.style.display = 'inline-flex';
        if (submitBtn) submitBtn.style.display = 'inline-flex';
        if (autoFillBtn) autoFillBtn.disabled = false;
        if (addEntryBtn) addEntryBtn.disabled = false;
    } else {
        badge.textContent = 'Read Only';
        badge.className = 'ws-editable-badge readonly';
        badge.title = reason;
        if (saveBtn) saveBtn.style.display = 'none';
        if (submitBtn) submitBtn.style.display = 'none';
        if (autoFillBtn) autoFillBtn.disabled = true;
        if (addEntryBtn) addEntryBtn.disabled = true;
    }

    // Disable all inputs if not editable
    const inputs = document.querySelectorAll('#workStatusPopupWrapper input, #workStatusPopupWrapper select, #workStatusPopupWrapper textarea');
    inputs.forEach(input => {
        if (input.id !== 'wsDatePicker') {
            input.disabled = !canEdit;
        }
    });
}

// Load existing work status
function loadWorkStatus(date, employeeId = null) {
    // Always include employeeId in request (ASP.NET WebMethods require all parameters)
    const requestData = {
        workDate: date,
        employeeId: employeeId  // Will be null for current user
    };

    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/GetDailyWorkStatus",
        data: JSON.stringify(requestData),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            showLoading(false);
            var data = response.d || response;
            if (data.success) {
                if (data.header) {
                    // Populate header
                    const header = data.header;
                    document.getElementById('wsFromTime').value = header.FromTime;
                    document.getElementById('wsToTime').value = header.ToTime;
                    document.getElementById('wsTotalMinutes').value = header.TotalMinutes;
                    document.getElementById('wsRemarks').value = header.Remarks;

                    // Show current status
                    const statusBadge = document.getElementById('wsStatusBadge');
                    if (statusBadge) {
                        statusBadge.textContent = header.Status;
                        statusBadge.className = 'ws-status-badge ' + (header.Status === 'Submitted' ? 'submitted' : 'draft');
                        statusBadge.style.display = 'inline-block';
                    }

                    // If submitted, hide edit buttons (not for admin)
                    if (header.Status === 'Submitted' && !wsIsAdminView) {
                        const saveBtn = document.getElementById('wsSaveBtn');
                        const submitBtn = document.getElementById('wsSubmitBtn');
                        const autoFillBtn = document.getElementById('wsAutoFillBtn');
                        const addEntryBtn = document.getElementById('wsAddEntryBtn');
                        if (saveBtn) saveBtn.style.display = 'none';
                        if (submitBtn) submitBtn.style.display = 'none';
                        if (autoFillBtn) autoFillBtn.style.display = 'none';
                        if (addEntryBtn) addEntryBtn.style.display = 'none';
                    }

                    // Populate entries
                    data.details.forEach(detail => {
                        addTaskEntryWithData(detail);
                    });
                } else {
                    // No existing entry - hide status badge
                    const statusBadge = document.getElementById('wsStatusBadge');
                    if (statusBadge) statusBadge.style.display = 'none';
                }
                updateSummary();
                updateNoEntriesMessage();
            }
        },
        error: function (xhr, status, error) {
            showLoading(false);
            console.error('Error loading work status:', error, xhr.responseText);
            showAlert('Error loading work status: ' + error, 'error');
        }
    });
}

// Load pending suggestions
function loadPendingSuggestions(date) {
    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/GetPendingTasksSuggestions",
        data: JSON.stringify({ workDate: date }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            const section = document.getElementById('wsSuggestionsSection');
            const container = document.getElementById('wsSuggestionsContainer');
            container.innerHTML = '';

            if (response.d.success && response.d.data.length > 0) {
                response.d.data.forEach(task => {
                    const item = document.createElement('div');
                    item.className = 'ws-suggestion-item';
                    item.dataset.taskId = task.TaskID;
                    item.innerHTML = `
                        <div class="ws-suggestion-info">
                            <div class="ws-suggestion-title">${escapeHtml(task.TaskTitle)}</div>
                            <div class="ws-suggestion-meta">
                                ${escapeHtml(task.ProjectName)} |
                                <span class="ws-overdue-days">${task.DaysOverdue} days overdue</span>
                            </div>
                        </div>
                        <button type="button" class="ws-btn ws-btn-secondary" onclick='addSuggestionToEntries(${JSON.stringify(task).replace(/'/g, "&#39;")}, this)' ${!wsCanEdit ? 'disabled' : ''}>
                            <i class="bx bx-plus"></i> Add
                        </button>
                    `;
                    container.appendChild(item);
                });
                section.style.display = 'block';
            } else {
                section.style.display = 'none';
            }
        },
        error: function (xhr, status, error) {
            console.error('Error loading suggestions:', error);
        }
    });
}

// Calculate total minutes
function calculateTotalMinutes() {
    const fromTime = document.getElementById('wsFromTime').value;
    const toTime = document.getElementById('wsToTime').value;

    if (fromTime && toTime) {
        const from = parseTime(fromTime);
        const to = parseTime(toTime);
        let diff = to - from;
        if (diff < 0) diff += 24 * 60; // Handle overnight
        document.getElementById('wsTotalMinutes').value = diff;
        updateSummary();
    }
}

function parseTime(timeStr) {
    const [hours, minutes] = timeStr.split(':').map(Number);
    return hours * 60 + minutes;
}

// Auto-fill tasks
function autoFillTasks() {
    const totalMinutes = parseInt(document.getElementById('wsTotalMinutes').value) || 0;
    console.log('autoFillTasks called, totalMinutes:', totalMinutes);

    if (totalMinutes <= 0) {
        showAlert('Please set working hours first', 'error');
        return;
    }

    showLoading(true);
    var ajaxUrl = wsBaseUrl + "/CalculateAutoFill";
    console.log('Auto-fill URL:', ajaxUrl);
    console.log('Work date:', wsCurrentDate);

    $.ajax({
        type: "POST",
        url: ajaxUrl,
        data: JSON.stringify({
            workDate: wsCurrentDate,
            totalMinutes: totalMinutes
        }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            showLoading(false);
            console.log('Auto-fill response:', response);

            var data = response.d || response;
            if (data.success) {
                if (!data.data || data.data.length === 0) {
                    showAlert('No assigned tasks found for auto-fill (status != Completed)', 'error');
                    return;
                }

                console.log('Auto-fill tasks found:', data.data.length);

                // Clear existing entries
                document.getElementById('wsEntriesContainer').innerHTML = '';
                wsEntryIndex = 0;

                // Add auto-filled entries
                data.data.forEach(task => {
                    console.log('Adding auto-fill task:', task);
                    addTaskEntryWithData({
                        ...task,
                        IsAutoFilled: true
                    });
                });

                updateSummary();
                updateNoEntriesMessage();
                showAlert('Tasks auto-filled successfully!', 'success');
            } else {
                showAlert('Error: ' + (data.error || 'Unknown error'), 'error');
            }
        },
        error: function (xhr, status, error) {
            showLoading(false);
            console.error('Auto-fill error:', error);
            console.error('Response:', xhr.responseText);
            showAlert('Error auto-filling tasks: ' + error, 'error');
        }
    });
}

// Add task entry
function addTaskEntry() {
    addTaskEntryWithData({});
    updateNoEntriesMessage();
}

function addTaskEntryWithData(data) {
    const container = document.getElementById('wsEntriesContainer');
    const index = wsEntryIndex++;

    let entryHtml;

    if (wsIsAdminView) {
        // Admin view - show plain text instead of dropdowns (read-only)
        entryHtml = `
            <div class="ws-entry-row ${data.IsAutoFilled ? 'auto-filled' : ''} ${data.IsPendingTask ? 'pending-task' : ''}" data-index="${index}">
                <div class="ws-entry-header">
                    <div style="display: flex; align-items: center;">
                        <span class="ws-entry-number">#${index + 1}</span>
                        <span class="ws-entry-badges">
                            ${data.IsAutoFilled ? '<span class="auto-badge">Auto</span>' : ''}
                            ${data.IsPendingTask ? '<span class="pending-badge">Pending</span>' : ''}
                        </span>
                    </div>
                </div>
                <div class="ws-entry-body" style="display: grid; grid-template-columns: 1fr 1fr 2fr 100px; gap: 15px; align-items: start;">
                    <div class="ws-form-group">
                        <label>Project</label>
                        <div class="ws-readonly-text">${escapeHtml(data.ProjectName || '-')}</div>
                    </div>
                    <div class="ws-form-group">
                        <label>Task</label>
                        <div class="ws-readonly-text">${escapeHtml(data.TaskTitle || '-')}</div>
                    </div>
                    <div class="ws-form-group">
                        <label>Work Description</label>
                        <div class="ws-readonly-text">${escapeHtml(data.WorkDescription || '-')}</div>
                    </div>
                    <div class="ws-form-group">
                        <label>Minutes</label>
                        <div class="ws-readonly-text"><strong>${data.TimeSpentMinutes || 0}</strong></div>
                    </div>
                </div>
            </div>
        `;
        container.insertAdjacentHTML('beforeend', entryHtml);
    } else {
        // Normal editable view with dropdowns
        entryHtml = `
            <div class="ws-entry-row ${data.IsAutoFilled ? 'auto-filled' : ''} ${data.IsPendingTask ? 'pending-task' : ''}" data-index="${index}">
                <div class="ws-entry-header">
                    <div style="display: flex; align-items: center;">
                        <span class="ws-entry-number">#${index + 1}</span>
                        <span class="ws-entry-badges">
                            ${data.IsAutoFilled ? '<span class="auto-badge">Auto</span>' : ''}
                            ${data.IsPendingTask ? '<span class="pending-badge">Pending</span>' : ''}
                        </span>
                    </div>
                    <button type="button" class="ws-btn-remove" onclick="removeTaskEntry(${index})" ${!wsCanEdit ? 'disabled' : ''}>&times;</button>
                </div>
                <div class="ws-entry-body">
                    <div class="ws-form-group">
                        <label>Project</label>
                        <select id="wsProject_${index}" onchange="onProjectChange(${index})" ${!wsCanEdit ? 'disabled' : ''}>
                        </select>
                    </div>
                    <div class="ws-form-group">
                        <label>Task (Optional)</label>
                        <select id="wsTask_${index}" ${!wsCanEdit ? 'disabled' : ''}>
                            <option value="">-- Select Task --</option>
                        </select>
                    </div>
                    <div class="ws-form-group" style="flex: 2;">
                        <label>Work Description</label>
                        <input type="text" id="wsDescription_${index}" value="${escapeHtml(data.WorkDescription || '')}" required ${!wsCanEdit ? 'disabled' : ''} />
                    </div>
                    <div class="ws-form-group" style="max-width: 120px;">
                        <label>Minutes</label>
                        <input type="number" id="wsMinutes_${index}" value="${data.TimeSpentMinutes || ''}" min="1" onchange="updateSummary()" ${!wsCanEdit ? 'disabled' : ''} />
                    </div>
                </div>
                <input type="hidden" id="wsTaskAssignmentID_${index}" value="${data.TaskAssignmentID || ''}" />
                <input type="hidden" id="wsIsAutoFilled_${index}" value="${data.IsAutoFilled || false}" />
                <input type="hidden" id="wsIsPendingTask_${index}" value="${data.IsPendingTask || false}" />
            </div>
        `;
        container.insertAdjacentHTML('beforeend', entryHtml);

        // Bind projects to this entry's select (only for editable view)
        bindProjectsToSelect(index, data.ProjectID, data.TaskID);
    }

    updateSummary();
}

// Bind projects to a specific select element using cached data
function bindProjectsToSelect(index, selectedProjectId, selectedTaskId) {
    var $select = $(`#wsProject_${index}`);
    var $taskSelect = $(`#wsTask_${index}`);

    console.log('bindProjectsToSelect called for index:', index, 'projectId:', selectedProjectId);
    console.log('Using cached projects:', wsProjectsCache.length);

    // Clear existing options
    $select.empty();
    $select.append($('<option></option>').val('').text('-- Select Project --'));

    // Add project options from cache
    $.each(wsProjectsCache, function(idx, project) {
        $select.append($('<option></option>')
            .val(project.ProjectID)
            .text(project.ProjectName)
        );
    });

    // Initialize Select2 AFTER options are added
    if ($select.hasClass('select2-hidden-accessible')) {
        $select.select2('destroy');
    }
    $select.select2({
        width: '100%',
        placeholder: 'Select Project',
        dropdownParent: $('#workStatusPopupWrapper'),
        allowClear: true
    });

    // Set selected value if provided
    if (selectedProjectId) {
        console.log('Setting selected project:', selectedProjectId);
        $select.val(String(selectedProjectId)).trigger('change');
        loadTasksForProject(index, selectedProjectId, selectedTaskId);
    }

    // Initialize Select2 for tasks
    if ($taskSelect.hasClass('select2-hidden-accessible')) {
        $taskSelect.select2('destroy');
    }
    $taskSelect.select2({
        width: '100%',
        placeholder: 'Select Task',
        dropdownParent: $('#workStatusPopupWrapper'),
        allowClear: true
    });
}

function addSuggestionToEntries(task, buttonElement) {
    // Add entry with task data
    addTaskEntryWithData({
        TaskAssignmentID: task.TaskAssignmentID,
        TaskID: task.TaskID,
        ProjectID: task.ProjectID,
        WorkDescription: task.TaskTitle,
        ProjectName: task.ProjectName,
        IsPendingTask: true
    });
    updateNoEntriesMessage();

    // Remove this suggestion from the list
    if (buttonElement) {
        const suggestionItem = buttonElement.closest('.ws-suggestion-item');
        if (suggestionItem) {
            suggestionItem.remove();
        }
    }

    // Hide suggestions section if empty
    const container = document.getElementById('wsSuggestionsContainer');
    if (container && container.children.length === 0) {
        document.getElementById('wsSuggestionsSection').style.display = 'none';
    }
}

function removeTaskEntry(index) {
    const entry = document.querySelector(`.ws-entry-row[data-index="${index}"]`);
    if (entry) {
        entry.remove();
        updateSummary();
        updateNoEntriesMessage();
    }
}

function onProjectChange(index) {
    const projectId = document.getElementById(`wsProject_${index}`).value;
    if (projectId) {
        loadTasksForProject(index, projectId);
    } else {
        const taskSelect = document.getElementById(`wsTask_${index}`);
        taskSelect.innerHTML = '<option value="">-- Select Task --</option>';
        $(taskSelect).trigger('change');
    }
}

function loadTasksForProject(index, projectId, selectedTaskId = null) {
    $.ajax({
        type: "POST",
        url: wsBaseUrl + "/GetTasksByProject",
        data: JSON.stringify({ projectId: parseInt(projectId) }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            const taskSelect = document.getElementById(`wsTask_${index}`);
            taskSelect.innerHTML = '<option value="">-- Select Task --</option>';
            if (response.d.success) {
                response.d.data.forEach(task => {
                    const option = document.createElement('option');
                    option.value = task.TaskID;
                    option.textContent = task.TaskTitle;
                    if (selectedTaskId && task.TaskID == selectedTaskId) {
                        option.selected = true;
                    }
                    taskSelect.appendChild(option);
                });
            }
            $(taskSelect).trigger('change');
        },
        error: function (xhr, status, error) {
            console.error('Error loading tasks:', error);
        }
    });
}

function updateNoEntriesMessage() {
    const container = document.getElementById('wsEntriesContainer');
    const noEntries = document.getElementById('wsNoEntries');
    noEntries.style.display = container.children.length === 0 ? 'block' : 'none';
}

// Update summary
function updateSummary() {
    const totalMinutes = parseInt(document.getElementById('wsTotalMinutes').value) || 0;
    let allocatedMinutes = 0;

    document.querySelectorAll('.ws-entry-row').forEach(entry => {
        const index = entry.dataset.index;
        const minutes = parseInt(document.getElementById(`wsMinutes_${index}`)?.value) || 0;
        allocatedMinutes += minutes;
    });

    const remaining = totalMinutes - allocatedMinutes;

    document.getElementById('wsSummaryTotal').textContent = totalMinutes + ' min';
    document.getElementById('wsSummaryAllocated').textContent = allocatedMinutes + ' min';
    document.getElementById('wsSummaryRemaining').textContent = remaining + ' min';

    // Color code remaining
    const remainingEl = document.getElementById('wsSummaryRemaining');
    if (remaining < 0) {
        remainingEl.style.color = '#e74c3c';
    } else if (remaining === 0) {
        remainingEl.style.color = '#2ecc71';
    } else {
        remainingEl.style.color = '#e67e22';
    }
}

// Save work status
function saveWorkStatus(status = 'Draft') {
    // Validation
    const fromTime = document.getElementById('wsFromTime').value;
    const toTime = document.getElementById('wsToTime').value;
    const totalMinutes = parseInt(document.getElementById('wsTotalMinutes').value) || 0;

    if (!fromTime || !toTime) {
        showAlert('Please enter working hours', 'error');
        return;
    }

    // Collect entries
    const details = [];
    let valid = true;

    document.querySelectorAll('.ws-entry-row').forEach(entry => {
        const index = entry.dataset.index;
        const description = document.getElementById(`wsDescription_${index}`)?.value?.trim();
        const minutes = parseInt(document.getElementById(`wsMinutes_${index}`)?.value) || 0;
        const projectId = document.getElementById(`wsProject_${index}`)?.value;
        const taskId = document.getElementById(`wsTask_${index}`)?.value;
        const taskAssignmentId = document.getElementById(`wsTaskAssignmentID_${index}`)?.value;
        const isAutoFilled = document.getElementById(`wsIsAutoFilled_${index}`)?.value === 'true';
        const isPendingTask = document.getElementById(`wsIsPendingTask_${index}`)?.value === 'true';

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
            TaskAssignmentID: taskAssignmentId ? parseInt(taskAssignmentId) : null,
            TaskID: taskId ? parseInt(taskId) : null,
            ProjectID: projectId ? parseInt(projectId) : null,
            WorkDescription: description,
            TimeSpentMinutes: minutes,
            IsAutoFilled: isAutoFilled,
            IsPendingTask: isPendingTask
        });
    });

    if (!valid) return;

    if (details.length === 0) {
        showAlert('Please add at least one task entry', 'error');
        return;
    }

    // Confirm before submitting
    if (status === 'Submitted') {
        if (!confirm('Once submitted, you cannot edit this entry. Are you sure you want to submit?')) {
            return;
        }
    }

    const model = {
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
        success: function (response) {
            showLoading(false);
            if (response.d.success) {
                const msg = status === 'Submitted' ? 'Work status submitted successfully!' : 'Work status saved as draft!';
                showAlert(msg, 'success');
                setTimeout(() => {
                    closeWorkStatusPopup();
                }, 1500);
            } else {
                showAlert('Error: ' + response.d.error, 'error');
            }
        },
        error: function (xhr, status, error) {
            showLoading(false);
            showAlert('Error saving: ' + error, 'error');
        }
    });
}

// Utility functions
function showLoading(show) {
    document.getElementById('wsLoading').style.display = show ? 'flex' : 'none';
}

function showAlert(message, type = 'success') {
    const alert = document.getElementById('wsAlert');
    const icon = alert.querySelector('.ws-alert-icon i');
    const msg = alert.querySelector('.ws-alert-message');

    alert.className = 'ws-alert ' + type;
    msg.textContent = message;
    icon.className = type === 'success' ? 'bx bx-check-circle' : 'bx bx-error-circle';

    alert.style.display = 'block';
    setTimeout(() => {
        alert.style.display = 'none';
    }, 3000);
}

function escapeHtml(str) {
    if (!str) return '';
    const div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
}
