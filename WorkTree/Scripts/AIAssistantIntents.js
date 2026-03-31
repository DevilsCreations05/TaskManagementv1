// ============================================
// AI ASSISTANT - INTENT DEFINITIONS
// ============================================
// To add a new intent, just add another registry.register() call below.
// Each intent needs: patterns (regex array), handler (function), optional extractParams, priority, keywords, hint.
//
// Handler returns: { text, html?, speak?, action? }
//   text   - plain text (required)
//   html   - rich HTML for chat panel (optional, overrides text)
//   speak  - clean text for voice output (optional)
//   action - function() to run after showing response (optional)
//
// keywords - array of strings for fuzzy suggestion matching
// hint     - example phrase shown in "did you mean" suggestions
//
// NOTE: Input is pre-normalized before matching:
//   - Filler prefixes removed ("can you", "please", "i want to", etc.)
//   - Duplicate consecutive words collapsed ("help help" → "help")
//   - Trailing punctuation stripped
// ============================================
(function () {
    'use strict';

    if (!window.AIAssistant) {
        console.error('AIAssistant.js must load before AIAssistantIntents.js');
        return;
    }

    var registry = window.AIAssistant._registry = new window.AIAssistant.IntentRegistry();
    var api = window.AIAssistant.ApiClient;

    // ------------------------------------------
    // Helpers
    // ------------------------------------------
    function escHtml(str) {
        if (!str) return '';
        var div = document.createElement('div');
        div.textContent = str;
        return div.innerHTML;
    }

    function swalRow(label, value) {
        return '<div style="display:flex;justify-content:space-between;padding:5px 0;border-bottom:1px solid rgba(26,26,26,0.06);font-size:0.88rem;">'
            + '<span style="font-weight:700;color:#8a8a8a;text-transform:uppercase;font-size:0.76rem;letter-spacing:0.5px;">' + label + '</span>'
            + '<span style="font-weight:700;color:#1a1a1a;">' + value + '</span></div>';
    }

    function swalTaskCard(task) {
        return '<div style="border:1.5px solid #1a1a1a;padding:12px;margin-bottom:10px;background:#fff;text-align:left;">'
            + '<div style="font-weight:800;font-size:0.92rem;color:#1a1a1a;margin-bottom:6px;text-transform:uppercase;letter-spacing:0.3px;">'
            + escHtml(task.title) + '</div>'
            + swalRow('Status', escHtml(task.status))
            + swalRow('Due', escHtml(task.dueDate))
            + swalRow('Points', task.points)
            + swalRow('Project', escHtml(task.project))
            + '</div>';
    }

    function pick(arr) {
        return arr[Math.floor(Math.random() * arr.length)];
    }

    // ===========================================
    // HELP (highest priority)
    // ===========================================
    registry.register('HELP', {
        patterns: [
            /^help$/i,
            /\bhelp\s*me\b/i,
            /^(what can you do|commands|options|menu|\?)$/i,
            /^(show|list)\s*(help|commands|options)/i,
            /^what\s+(do you|can you)\s+(do|help)/i,
            /^how\s+does\s+this\s+work/i
        ],
        handler: function () {
            var html = '<strong>Here\'s what I can do:</strong><br><br>'
                + '<strong>Navigate</strong><br>"open tasks", "go to settings", "open devhub"<br><br>'
                + '<strong>My Tasks</strong><br>"show my tasks", "my pending tasks"<br><br>'
                + '<strong>Task Stats</strong><br>"how many tasks", "task summary"<br><br>'
                + '<strong>Projects</strong><br>"project info [name]", "project team [name]"<br><br>'
                + '<strong>People</strong><br>"find [name]", "employees", "who is [name]"<br><br>'
                + '<strong>Employee Details</strong><br>"what is [name] working on", "employee details [name]"<br><br>'
                + '<strong>My Profile</strong><br>"my points", "my info"<br><br>'
                + '<strong>Org Stats</strong><br>"show org stats", "profit and loss report" <em>(admin)</em><br><br>'
                + '<strong>Create</strong><br>"create a post", "create a task"<br><br>'
                + '<strong>Utility</strong><br>"clear" to reset chat, "what time is it"<br><br>'
                + '<em style="font-size:0.75rem;color:#8a8a8a;">Tip: Ctrl+/ to toggle &bull; Hold mic for voice</em>';
            return {
                html: html,
                speak: 'I can help you navigate pages, show your tasks, look up project info, find employees, create posts, and more. Just ask!'
            };
        },
        priority: 10,
        keywords: ['help', 'command', 'option', 'what', 'how', 'guide', 'menu'],
        hint: 'help'
    });

    // ===========================================
    // GREETING
    // ===========================================
    registry.register('GREETING', {
        patterns: [
            /^(hi|hello|hey|howdy|yo|sup|hola)$/i,
            /^good\s*(morning|afternoon|evening|day)/i,
            /^(hi|hello|hey)\s+(there|buddy|assistant|bot)/i,
            /^how\s+are\s+you/i,
            /^what'?s?\s+up/i
        ],
        handler: function (params, ctx) {
            var greetings = [
                'Hello ' + ctx.employeeName + '! How can I help you today?',
                'Hey ' + ctx.employeeName + '! What would you like to do?',
                'Hi there! Ask me about tasks, projects, or say "help" for a full list.',
                'Hey! I\'m ready to help. What do you need?'
            ];
            return { text: pick(greetings), speak: pick(greetings) };
        },
        priority: 1,
        keywords: ['hi', 'hello', 'hey', 'morning', 'evening', 'afternoon'],
        hint: 'hello'
    });

    // ===========================================
    // AFFIRMATION  — yes, ok, sure, etc.
    // ===========================================
    registry.register('AFFIRMATION', {
        patterns: [
            /^(yes|yeah|yep|yup|sure|ok|okay|alright|right|correct|exactly|absolutely|definitely|of course)$/i,
            /^(sounds good|that's? right|go ahead|do it|proceed)$/i
        ],
        handler: function () {
            var responses = [
                'Great! What would you like me to do? Try saying "help" for options.',
                'Alright! Tell me what you need, or say "help" to see what I can do.',
                'Sure thing! Just let me know what to do next.'
            ];
            return { text: pick(responses), speak: pick(responses) };
        },
        priority: 1,
        keywords: [],
        hint: ''
    });

    // ===========================================
    // NEGATION  — no, nope, cancel, etc.
    // ===========================================
    registry.register('NEGATION', {
        patterns: [
            /^(no|nope|nah|never mind|cancel|forget it|not now|nothing|none)$/i,
            /^no\s+(thanks|thank you|that's all)/i
        ],
        handler: function () {
            var responses = [
                'No worries! I\'m here if you need anything.',
                'Alright, just let me know whenever you need help!',
                'Okay! Say "help" anytime to see what I can do.'
            ];
            return { text: pick(responses), speak: pick(responses) };
        },
        priority: 1,
        keywords: [],
        hint: ''
    });

    // ===========================================
    // WHO_ARE_YOU  — identity questions
    // ===========================================
    registry.register('WHO_ARE_YOU', {
        patterns: [
            /^who\s+are\s+you$/i,
            /^what\s+are\s+you$/i,
            /^what('?s|\s+is)\s+your\s+name/i,
            /^tell\s+me\s+about\s+(yourself|you)/i,
            /^introduce\s+yourself/i,
            /^are\s+you\s+(a\s+bot|ai|real|human)/i
        ],
        handler: function (params, ctx) {
            var text = 'I\'m WorkTree Assistant — your local AI helper built right into the app! I can navigate pages, show your tasks, look up projects and employees, and more. I work entirely offline with pattern matching, no external API needed. Say "help" to see everything I can do!';
            return { text: text, speak: text };
        },
        priority: 3,
        keywords: ['who', 'name', 'yourself', 'bot', 'assistant'],
        hint: 'who are you'
    });

    // ===========================================
    // DATE_TIME  — current date/time
    // ===========================================
    registry.register('DATE_TIME', {
        patterns: [
            /what\s*(time|day|date)\s*(is\s*it)?/i,
            /^(time|date|today)$/i,
            /^what'?s?\s+the\s+(time|date|day)/i,
            /^(current|today'?s?)\s*(time|date|day)/i
        ],
        handler: function () {
            var now = new Date();
            var days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
            var months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
            var day = days[now.getDay()];
            var date = months[now.getMonth()] + ' ' + now.getDate() + ', ' + now.getFullYear();
            var hours = now.getHours();
            var mins = now.getMinutes();
            var ampm = hours >= 12 ? 'PM' : 'AM';
            hours = hours % 12 || 12;
            var time = hours + ':' + (mins < 10 ? '0' : '') + mins + ' ' + ampm;

            var html = '<strong>' + day + '</strong><br>'
                + date + '<br>'
                + '<span style="font-size:1.1rem;font-weight:800;">' + time + '</span>';
            var speak = 'It\'s ' + day + ', ' + date + ', ' + time;
            return { html: html, speak: speak };
        },
        priority: 3,
        keywords: ['time', 'date', 'day', 'today', 'clock'],
        hint: 'what time is it'
    });

    // ===========================================
    // CREATE_POST  — navigate to DevHub to create a post
    // ===========================================
    registry.register('CREATE_POST', {
        patterns: [
            /(?:create|make|write|add|new|post)\s+(?:a\s+)?(?:new\s+)?(?:post|discussion|thread)/i,
            /^(new\s+post|write\s+post|add\s+post)$/i,
            /(?:post|write)\s+(?:something|anything)/i,
            /(?:create|make)\s+(?:a\s+)?(?:new\s+)?(?:dev\s*hub|devhub)\s+post/i
        ],
        handler: function () {
            return {
                text: 'Taking you to Dev Hub to create a post...',
                html: 'Taking you to <strong>Dev Hub</strong> to create a post...',
                speak: 'Opening Dev Hub for you to create a post.',
                action: function () {
                    setTimeout(function () { window.location.href = 'DevHub.aspx'; }, 600);
                }
            };
        },
        priority: 6,
        keywords: ['post', 'discussion', 'thread', 'devhub', 'write', 'blog'],
        hint: 'create a post'
    });

    // ===========================================
    // CREATE_TASK  — navigate to Assign Task page
    // ===========================================
    registry.register('CREATE_TASK', {
        patterns: [
            /(?:create|make|add|new|assign)\s+(?:a\s+)?(?:new\s+)?task/i,
            /^(new\s+task|add\s+task)$/i
        ],
        handler: function () {
            return {
                text: 'Taking you to Assign Task...',
                html: 'Taking you to <strong>Assign Task</strong>...',
                speak: 'Opening Assign Task page.',
                action: function () {
                    setTimeout(function () { window.location.href = 'AssignTask.aspx'; }, 600);
                }
            };
        },
        priority: 6,
        keywords: ['create task', 'new task', 'assign task', 'add task'],
        hint: 'create a task'
    });

    // ===========================================
    // NAVIGATE
    // ===========================================
    var NAV_MAP = {
        'dashboard':        { url: 'TaskStatus.aspx',              label: 'Dashboard' },
        'task status':      { url: 'TaskStatus.aspx',              label: 'Task Status' },
        'tasks':            { url: 'TaskStatus.aspx',              label: 'Task Status' },
        'my tasks':         { url: 'TaskStatus.aspx',              label: 'Task Status' },
        'assigned tasks':   { url: 'TaskStatus.aspx',              label: 'Task Status' },
        'assign task':      { url: 'AssignTask.aspx',              label: 'Assign Task' },
        'assign':           { url: 'AssignTask.aspx',              label: 'Assign Task' },
        'settings':         { url: 'Settings.aspx',                label: 'Settings' },
        'services':         { url: 'Services.aspx',                label: 'Services' },
        'control hub':      { url: 'ControlHub.aspx',              label: 'Control Hub' },
        'controlhub':       { url: 'ControlHub.aspx',              label: 'Control Hub' },
        'devhub':           { url: 'DevHub.aspx',                  label: 'Dev Hub' },
        'dev hub':          { url: 'DevHub.aspx',                  label: 'Dev Hub' },
        'portfolio':        { url: 'TPorfolio.aspx',               label: 'Portfolio' },
        'work status':      { url: 'DailyWorkStatus.aspx',         label: 'Daily Work Status' },
        'daily status':     { url: 'DailyWorkStatus.aspx',         label: 'Daily Work Status' },
        'work management':  { url: 'WorkManagement.aspx',          label: 'Work Management' },
        'exception':        { url: 'ExceptionLogger.aspx',         label: 'Exception Logger' },
        'exceptions':       { url: 'ExceptionLogger.aspx',         label: 'Exception Logger' },
        'import':           { url: 'Import.aspx',                  label: 'Import' },
        'role access':      { url: 'RolePageAccess.aspx',          label: 'Role Page Access' },
        'task assignment':  { url: 'TaskAssignmentControl.aspx',   label: 'Task Assignment Control' },
        'task control':     { url: 'TaskAssignmentControl.aspx',   label: 'Task Assignment Control' },
        'admin report':     { url: 'AdminWorkStatusReport.aspx',   label: 'Admin Work Status Report' },
        'invoice':          { url: 'InvoiceUpload.aspx',           label: 'Invoice Upload' },
        'register':         { url: 'Register.aspx',                label: 'Register' }
    };

    registry.register('NAVIGATE', {
        patterns: [
            /(?:open|go\s+to|navigate\s+to|take\s+me\s+to|launch|visit|show\s+me)\s+(.+)/i,
            /^go\s+(.+)/i
        ],
        extractParams: function (match) {
            return { target: match[1].trim().toLowerCase().replace(/\s*(page|screen|section)\s*$/i, '').trim() };
        },
        handler: function (params) {
            var target = params.target;

            if (NAV_MAP[target]) {
                var page = NAV_MAP[target];
                return {
                    text: 'Opening ' + page.label + '...',
                    html: 'Opening <strong>' + escHtml(page.label) + '</strong>...',
                    speak: 'Opening ' + page.label,
                    action: function () {
                        setTimeout(function () { window.location.href = page.url; }, 600);
                    }
                };
            }

            var bestKey = null, bestScore = 0;
            var keys = Object.keys(NAV_MAP);
            for (var i = 0; i < keys.length; i++) {
                var key = keys[i];
                if (key.indexOf(target) !== -1 || target.indexOf(key) !== -1) {
                    var score = Math.min(key.length, target.length) / Math.max(key.length, target.length);
                    if (score > bestScore) { bestScore = score; bestKey = key; }
                }
            }

            if (bestKey && bestScore > 0.3) {
                var pg = NAV_MAP[bestKey];
                return {
                    text: 'Opening ' + pg.label + '...',
                    html: 'Opening <strong>' + escHtml(pg.label) + '</strong>...',
                    speak: 'Opening ' + pg.label,
                    action: function () {
                        setTimeout(function () { window.location.href = pg.url; }, 600);
                    }
                };
            }

            return {
                text: 'I couldn\'t find a page matching "' + escHtml(target) + '". Try "help" to see available commands.',
                speak: 'I couldn\'t find that page.'
            };
        },
        priority: 5,
        keywords: ['open', 'go', 'page', 'navigate', 'visit', 'launch', 'dashboard', 'settings'],
        hint: 'open [page name]'
    });

    // ===========================================
    // QUERY_MY_TASKS  — results in SweetAlert popup
    // ===========================================
    registry.register('QUERY_MY_TASKS', {
        patterns: [
            /(?:show|get|list|display|what\s+are|see)\s+my\s+(tasks|assignments|work)/i,
            /my\s+(current|pending|open|active|assigned)\s+(tasks|assignments)/i,
            /what\s+(?:am\s+i|do\s+i\s+have)\s+(?:working\s+on|to\s+do|assigned)/i,
            /^my\s+tasks$/i,
            /what\s+(?:tasks|work)\s+(?:do\s+)?i\s+have/i,
            /(?:what|show|list).*(?:my|i)\s*(?:have|got|working|doing|pending)/i,
            /what(?:'s| is) on my (?:plate|list|agenda|todo)/i,
            /(?:any|do i have)\s+(?:pending|open|active)?\s*(?:tasks|work|assignments)/i,
            /^(?:pending|open|active)\s+tasks$/i,
            /^tasks$/i
        ],
        handler: function (params, ctx) {
            return api.call('AssistantGetMyTasks').then(function (data) {
                if (!data.success) return { text: 'Could not load your tasks. ' + (data.message || ''), speak: 'Could not load your tasks.' };

                var tasks = data.tasks;
                if (!tasks || tasks.length === 0) {
                    return { text: 'You have no active tasks currently assigned.', speak: 'You have no active tasks assigned.' };
                }

                var chatMsg = 'Found <strong>' + tasks.length + ' active task' + (tasks.length !== 1 ? 's' : '') + '</strong>. Opening details...';

                return {
                    html: chatMsg,
                    speak: 'You have ' + tasks.length + ' active task' + (tasks.length !== 1 ? 's' : '') + '. '
                        + (tasks.length > 0 ? 'First one is ' + tasks[0].title + ', due ' + tasks[0].dueDate : ''),
                    action: function () {
                        var popupHtml = '<div style="max-height:400px;overflow-y:auto;padding:4px;">';
                        for (var i = 0; i < tasks.length; i++) {
                            popupHtml += swalTaskCard(tasks[i]);
                        }
                        popupHtml += '</div>';

                        Swal.fire({
                            title: 'Your Active Tasks (' + tasks.length + ')',
                            html: popupHtml,
                            width: '520px',
                            confirmButtonText: 'Close',
                            showCloseButton: true,
                            footer: '<a href="TaskStatus.aspx" style="font-weight:700;color:#1a1a1a;text-decoration:underline;">View all in Task Status &rarr;</a>'
                        });
                    }
                };
            });
        },
        priority: 6,
        keywords: ['task', 'tasks', 'assignment', 'work', 'pending', 'todo', 'assigned'],
        hint: 'show my tasks'
    });

    // ===========================================
    // QUERY_TASK_STATS  — results in SweetAlert popup
    // ===========================================
    registry.register('QUERY_TASK_STATS', {
        patterns: [
            /how\s+many\s+(tasks|assignments)/i,
            /task\s+(count|summary|stats|statistics|overview)/i,
            /(?:my|the)\s+task\s+(count|summary|stats)/i,
            /^task\s+summary$/i,
            /^(total|all)\s+tasks$/i
        ],
        handler: function (params, ctx) {
            return api.call('AssistantGetTaskStats').then(function (data) {
                if (!data.success) return { text: 'Could not load task statistics.', speak: 'Could not load task statistics.' };

                var stats = data.stats;
                var chatMsg = '<strong>' + data.total + ' total tasks</strong>. Opening summary...';

                var speakText = 'You have ' + data.total + ' total tasks. ';
                for (var j = 0; j < stats.length; j++) {
                    speakText += stats[j].count + ' ' + stats[j].status + '. ';
                }

                return {
                    html: chatMsg,
                    speak: speakText,
                    action: function () {
                        var popupHtml = '<div style="text-align:left;padding:4px;">';
                        for (var i = 0; i < stats.length; i++) {
                            var pct = data.total > 0 ? Math.round((stats[i].count / data.total) * 100) : 0;
                            popupHtml += '<div style="display:flex;align-items:center;justify-content:space-between;padding:8px 0;border-bottom:1px solid rgba(26,26,26,0.06);">'
                                + '<span style="font-weight:700;font-size:0.9rem;color:#1a1a1a;">' + escHtml(stats[i].status) + '</span>'
                                + '<div style="display:flex;align-items:center;gap:10px;">'
                                + '<div style="width:100px;height:8px;background:rgba(26,26,26,0.08);overflow:hidden;">'
                                + '<div style="width:' + pct + '%;height:100%;background:#1a1a1a;"></div></div>'
                                + '<span style="font-weight:800;font-size:0.9rem;min-width:30px;text-align:right;">' + stats[i].count + '</span>'
                                + '</div></div>';
                        }
                        popupHtml += '<div style="display:flex;justify-content:space-between;padding:10px 0 0;margin-top:4px;border-top:1.5px solid #1a1a1a;">'
                            + '<span style="font-weight:800;font-size:1rem;text-transform:uppercase;letter-spacing:1px;">Total</span>'
                            + '<span style="font-weight:800;font-size:1rem;">' + data.total + '</span></div>';
                        popupHtml += '</div>';

                        Swal.fire({
                            title: 'Task Summary',
                            html: popupHtml,
                            width: '450px',
                            confirmButtonText: 'Close',
                            showCloseButton: true
                        });
                    }
                };
            });
        },
        priority: 4,
        keywords: ['count', 'summary', 'statistics', 'stats', 'how many', 'overview', 'total'],
        hint: 'task summary'
    });

    // ===========================================
    // QUERY_PROJECT_INFO  — results in SweetAlert popup
    // ===========================================
    registry.register('QUERY_PROJECT_INFO', {
        patterns: [
            /(?:details?|info|information)\s+(?:of|for|about)\s+project\s+(.+)/i,
            /(?:full|complete)\s+details?\s+(?:of|for|about)?\s*(?:project\s+)?(.+)/i,
            /(?:find|search|look\s*up|show|get|display)\s+project\s+(.+)/i,
            /(?:project|proj)\s+(?:info|information|details?|status)\s+(?:for|of|about)?\s*(.+)/i,
            /(?:tell\s+me|info|details?|information)\s+about\s+(?:project\s+)?(.+)/i,
            /what\s+(?:is|about)\s+project\s+(.+)/i,
            /(.+?)\s+project\s+(?:info|information|details?|status)/i,
            /^project\s+(.+)/i
        ],
        extractParams: function (match) {
            return { projectName: match[1].trim() };
        },
        handler: function (params) {
            return api.call('AssistantGetProjectInfo', { projectName: params.projectName }).then(function (data) {
                if (!data.success) return { text: data.message || 'Project not found.', speak: 'Project not found.' };

                var p = data.project;
                var chatMsg = 'Found project <strong>' + escHtml(p.projectName) + '</strong>. Opening details...';

                var infraItems = data.infra || [];

                return {
                    html: chatMsg,
                    speak: 'Project ' + p.projectName + ' for client ' + p.clientName + ', status ' + p.status + ', with ' + p.taskCount + ' tasks.',
                    action: function () {
                        var balance = (p.income || 0) - (p.budget || 0);
                        var balColor = balance >= 0 ? '#4caf50' : '#e53935';

                        var popupHtml = '<div style="text-align:left;padding:4px;">'
                            + swalRow('Project Name', escHtml(p.projectName))
                            + swalRow('Client', escHtml(p.clientName))
                            + swalRow('Status', '<span style="display:inline-block;padding:2px 8px;border:1.5px solid #1a1a1a;font-size:0.72rem;font-weight:800;letter-spacing:0.5px;text-transform:uppercase;">' + escHtml(p.status) + '</span>')
                            + swalRow('End Date', escHtml(p.endDate))
                            + swalRow('Total Tasks', p.taskCount);

                        // Financials (if available)
                        if (p.budget > 0 || p.income > 0) {
                            popupHtml += '<div style="margin:10px 0 6px;font-weight:800;font-size:0.7rem;color:#aaa;text-transform:uppercase;letter-spacing:2px;">FINANCIALS</div>'
                                + swalRow('Budget', '\u20B9' + Number(p.budget).toLocaleString())
                                + swalRow('Income', '\u20B9' + Number(p.income).toLocaleString())
                                + swalRow('Balance', '<span style="color:' + balColor + ';font-weight:800;">' + (balance >= 0 ? '+' : '') + '\u20B9' + Number(balance).toLocaleString() + '</span>');
                        }

                        // Infrastructure section (SVN, Git, etc.)
                        if (infraItems.length > 0) {
                            popupHtml += '<div style="margin:10px 0 6px;font-weight:800;font-size:0.7rem;color:#aaa;text-transform:uppercase;letter-spacing:2px;">INFRASTRUCTURE</div>';
                            for (var i = 0; i < infraItems.length; i++) {
                                var item = infraItems[i];
                                var label = item.key.replace(/([A-Z])/g, ' $1').replace(/^./, function (c) { return c.toUpperCase(); }).trim();
                                popupHtml += '<div style="display:flex;justify-content:space-between;align-items:center;padding:5px 0;border-bottom:1px solid rgba(26,26,26,0.06);font-size:0.88rem;">'
                                    + '<span style="font-weight:700;color:#8a8a8a;text-transform:uppercase;font-size:0.72rem;letter-spacing:0.5px;">' + escHtml(label) + '</span>'
                                    + '<div style="display:flex;align-items:center;gap:6px;">'
                                    + '<span style="font-weight:700;color:#1a1a1a;max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + escHtml(item.value) + '">' + escHtml(item.value) + '</span>'
                                    + '<button class="infra-copy-btn" data-copy="' + escHtml(item.value) + '" '
                                    + 'style="background:none;border:1.5px solid #1a1a1a;cursor:pointer;padding:2px 6px;font-size:0.75rem;display:flex;align-items:center;" title="Copy">'
                                    + '<i class="bx bx-copy"></i></button>'
                                    + '</div></div>';
                            }
                        }

                        popupHtml += '</div>';

                        Swal.fire({
                            title: 'Project Details',
                            html: popupHtml,
                            width: '480px',
                            confirmButtonText: 'Close',
                            showCloseButton: true,
                            didOpen: function () {
                                var btns = document.querySelectorAll('.infra-copy-btn');
                                for (var b = 0; b < btns.length; b++) {
                                    btns[b].addEventListener('click', function () {
                                        var btn = this;
                                        var val = btn.getAttribute('data-copy');
                                        navigator.clipboard.writeText(val).then(function () {
                                            btn.innerHTML = '<i class="bx bx-check"></i>';
                                            setTimeout(function () { btn.innerHTML = '<i class="bx bx-copy"></i>'; }, 1200);
                                        });
                                    });
                                }
                            }
                        });
                    }
                };
            });
        },
        priority: 7,
        keywords: ['project', 'proj', 'client', 'project info', 'details', 'find project'],
        hint: 'project info [name]'
    });

    // ===========================================
    // QUERY_PROJECT_TEAM  — results in SweetAlert popup
    // ===========================================
    registry.register('QUERY_PROJECT_TEAM', {
        patterns: [
            /(?:who\s+is|who's|team|members?)\s+(?:on|in|for)\s+(?:project\s+)?(.+)/i,
            /project\s+team\s+(?:for|of)?\s*(.+)/i,
            /team\s+(?:for|of|on)\s+(.+)/i
        ],
        extractParams: function (match) {
            return { projectName: match[1].trim() };
        },
        handler: function (params) {
            return api.call('AssistantGetProjectTeam', { projectName: params.projectName }).then(function (data) {
                if (!data.success) return { text: data.message || 'Could not find project team.', speak: 'Could not find project team.' };

                var members = data.members;
                if (!members || members.length === 0) {
                    return { text: 'No team members found for "' + escHtml(params.projectName) + '".', speak: 'No team members found.' };
                }

                var chatMsg = 'Found <strong>' + members.length + ' team member' + (members.length !== 1 ? 's' : '') + '</strong> for ' + escHtml(params.projectName) + '. Opening details...';

                return {
                    html: chatMsg,
                    speak: 'The team has ' + members.length + ' member' + (members.length !== 1 ? 's' : '') + '. '
                        + members.slice(0, 3).map(function (m) { return m.name; }).join(', ')
                        + (members.length > 3 ? ' and others.' : '.'),
                    action: function () {
                        var popupHtml = '<div style="text-align:left;max-height:350px;overflow-y:auto;padding:4px;">';
                        for (var i = 0; i < members.length; i++) {
                            popupHtml += '<div style="display:flex;justify-content:space-between;align-items:center;padding:8px 0;border-bottom:1px solid rgba(26,26,26,0.06);">'
                                + '<div><span style="font-weight:800;font-size:0.9rem;color:#1a1a1a;">' + escHtml(members[i].name) + '</span></div>'
                                + '<span style="font-size:0.8rem;color:#8a8a8a;font-weight:700;">' + escHtml(members[i].department || 'N/A') + '</span>'
                                + '</div>';
                        }
                        popupHtml += '</div>';

                        Swal.fire({
                            title: 'Team: ' + params.projectName + ' (' + members.length + ')',
                            html: popupHtml,
                            width: '450px',
                            confirmButtonText: 'Close',
                            showCloseButton: true
                        });
                    }
                };
            });
        },
        priority: 4,
        keywords: ['team', 'member', 'members', 'who is on', 'crew'],
        hint: 'team for [project]'
    });

    // ===========================================
    // QUERY_EMPLOYEE  — results in SweetAlert popup
    // ===========================================
    registry.register('QUERY_EMPLOYEE', {
        patterns: [
            /(?:find|search|look\s*up)\s+(?:employees?|persons?|users?|people|staff)?\s*(.+)/i,
            /who\s+is\s+(.+)/i,
            /^(employees?|people|staff|users?)$/i,
            /(?:show|list|get|display)\s+(?:all\s+)?(?:employees?|people|staff|users?)/i
        ],
        extractParams: function (match, input) {
            if (/^(employees?|people|staff|users?)$/i.test(input) ||
                /(?:show|list|get|display)\s+(?:all\s+)?(?:employees?|people|staff|users?)/i.test(input)) {
                return { name: '' };
            }
            return { name: match[1] ? match[1].trim() : '' };
        },
        handler: function (params) {
            var searchName = params.name;

            if (/^(projects?|teams?)\b/i.test(searchName) || /^(?:all\s+)?projects?$/i.test(searchName)) {
                var projName = searchName.replace(/^(?:all\s+)?(projects?|teams?)\s*/i, '').replace(/\s*(project|team)s?\s*$/i, '').trim();
                if (projName && !/^(all|every|list)$/i.test(projName)) {
                    return Promise.resolve({
                        text: 'Did you mean "project info ' + escHtml(projName) + '"?',
                        speak: 'Did you mean project info ' + projName + '?'
                    });
                }
                return Promise.resolve({
                    text: 'To get project details, try <strong>"project info [name]"</strong> — e.g., "project info Arla".',
                    speak: 'Try saying project info followed by the project name.'
                });
            }

            return api.call('AssistantSearchEmployee', { name: searchName }).then(function (data) {
                if (!data.success) return { text: data.message || 'Could not search employees.', speak: 'Could not search employees.' };

                var employees = data.employees;
                if (!employees || employees.length === 0) {
                    var noMsg = searchName ? 'No employees found matching "' + escHtml(searchName) + '".' : 'No employees found.';
                    return { text: noMsg, speak: 'No employees found.' };
                }

                var label = searchName ? 'matching "' + escHtml(searchName) + '"' : '';
                var chatMsg = 'Found <strong>' + employees.length + ' employee' + (employees.length !== 1 ? 's' : '') + '</strong> ' + label + '. Opening details...';

                return {
                    html: chatMsg,
                    speak: 'Found ' + employees.length + ' employee' + (employees.length !== 1 ? 's' : '') + '. ' + employees[0].name + (employees.length > 1 ? ' and others.' : '.'),
                    action: function () {
                        var popupHtml = '<div style="text-align:left;max-height:380px;overflow-y:auto;padding:4px;">';
                        for (var i = 0; i < employees.length; i++) {
                            var emp = employees[i];
                            var statusDot = emp.isActive
                                ? '<span style="display:inline-block;width:8px;height:8px;border-radius:50%;background:#4caf50;margin-right:6px;"></span>'
                                : '<span style="display:inline-block;width:8px;height:8px;border-radius:50%;background:#ccc;margin-right:6px;"></span>';
                            popupHtml += '<div style="border:1.5px solid #1a1a1a;padding:12px;margin-bottom:8px;background:#fff;">'
                                + '<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:4px;">'
                                + '<span style="font-weight:800;font-size:0.92rem;color:#1a1a1a;">' + statusDot + escHtml(emp.name) + '</span>'
                                + '<span style="font-size:0.76rem;color:#8a8a8a;font-weight:700;">ID: ' + emp.id + '</span>'
                                + '</div>'
                                + '<div style="font-size:0.82rem;color:#5a5a5a;font-weight:700;">' + escHtml(emp.department || 'No Department') + '</div>'
                                + '</div>';
                        }
                        popupHtml += '</div>';

                        var title = searchName ? 'Employees: "' + searchName + '"' : 'All Employees';
                        Swal.fire({
                            title: title + ' (' + employees.length + ')',
                            html: popupHtml,
                            width: '480px',
                            confirmButtonText: 'Close',
                            showCloseButton: true
                        });
                    }
                };
            });
        },
        priority: 2,
        keywords: ['employee', 'employees', 'person', 'people', 'staff', 'user', 'users', 'find', 'search', 'who'],
        hint: 'find [name]'
    });

    // ===========================================
    // QUERY_EMPLOYEE_DETAILS — rich employee view with tasks + chart
    // ===========================================
    registry.register('QUERY_EMPLOYEE_DETAILS', {
        patterns: [
            /what(?:'s| is)\s+(.+?)\s+working\s+on/i,
            /what\s+(?:employee|emp)\s+(.+?)\s+(?:working|doing|assigned)/i,
            /(?:show|get|display)\s+(?:details?|info)\s+(?:for|of|about)\s+(?:employee\s+)?(.+)/i,
            /employee\s+details?\s+(?:for|of)?\s*(.+)/i,
            /(.+?)(?:'s)\s+(?:current\s+)?(?:tasks?|work(?:ing)?|assignments?|status)\b/i
        ],
        extractParams: function (match) {
            return { name: match[1] ? match[1].trim() : '' };
        },
        handler: function (params) {
            var searchName = params.name;

            return api.call('AssistantGetEmployeeDetails', { name: searchName }).then(function (data) {
                if (!data.success) return { text: data.message || 'Could not fetch employee details.', speak: data.message || 'Could not fetch employee details.' };

                var emp = data.employee;
                var tasks = data.tasks || [];
                var isAdmin = data.isAdmin;

                var chatMsg = 'Found <strong>' + escHtml(emp.name) + '</strong>. Opening details...';

                return {
                    html: chatMsg,
                    speak: emp.name + ' is working on ' + tasks.length + ' active task' + (tasks.length !== 1 ? 's' : '') + '.',
                    action: function () {
                        var statusDot = emp.isActive
                            ? '<span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:#4caf50;margin-right:8px;"></span>'
                            : '<span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:#ccc;margin-right:8px;"></span>';
                        var roleBadge = '<span style="display:inline-block;padding:2px 8px;border:1.5px solid #1a1a1a;font-size:0.68rem;font-weight:800;letter-spacing:1px;text-transform:uppercase;margin-left:8px;">'
                            + escHtml(emp.role) + '</span>';

                        // Tooltip content (hover on name)
                        var tooltipLines = ['Joined: ' + escHtml(emp.dateJoined)];
                        if (emp.email) tooltipLines.push('Email: ' + escHtml(emp.email));
                        if (isAdmin && emp.ctc >= 0) tooltipLines.push('CTC: \u20B9' + Number(emp.ctc).toLocaleString());
                        var tooltip = tooltipLines.join('&#10;');

                        var popupHtml = '<div style="text-align:left;padding:4px;">';

                        // Employee header card
                        popupHtml += '<div style="border:1.5px solid #1a1a1a;padding:16px;margin-bottom:12px;background:#fff;">'
                            + '<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">'
                            + '<span title="' + tooltip + '" style="font-weight:800;font-size:1.05rem;color:#1a1a1a;cursor:help;">' + statusDot + escHtml(emp.name) + '</span>'
                            + roleBadge
                            + '</div>'
                            + '<div style="display:flex;gap:20px;flex-wrap:wrap;font-size:0.82rem;color:#5a5a5a;font-weight:700;">'
                            + '<span><i class="bx bx-id-card" style="margin-right:4px;"></i>ID: ' + emp.id + '</span>'
                            + '<span><i class="bx bx-building-house" style="margin-right:4px;"></i>' + escHtml(emp.department || 'No Dept') + '</span>'
                            + '<span><i class="bx bx-star" style="margin-right:4px;"></i>' + emp.points + ' pts</span>';
                        if (isAdmin && emp.ctc >= 0) {
                            popupHtml += '<span><i class="bx bx-rupee" style="margin-right:4px;"></i>CTC: \u20B9' + Number(emp.ctc).toLocaleString() + '</span>';
                        }
                        popupHtml += '</div></div>';

                        // Tasks section
                        if (tasks.length === 0) {
                            popupHtml += '<div style="text-align:center;padding:16px;color:#8a8a8a;font-weight:700;font-size:0.85rem;">No active tasks assigned</div>';
                        } else {
                            popupHtml += '<div style="font-weight:800;font-size:0.75rem;color:#aaa;text-transform:uppercase;letter-spacing:2px;margin-bottom:8px;">ACTIVE TASKS (' + tasks.length + ')</div>';

                            // Status color map
                            var statusColors = {
                                'not started': '#8a8a8a', 'in progress': '#1a73e8',
                                'on hold': '#e67e22', 'qa review': '#9b59b6',
                                'completed': '#4caf50'
                            };

                            popupHtml += '<div style="max-height:280px;overflow-y:auto;">';
                            for (var i = 0; i < tasks.length; i++) {
                                var t = tasks[i];
                                var sColor = statusColors[(t.status || '').toLowerCase()] || '#8a8a8a';
                                var statusBadge = '<span style="display:inline-block;padding:2px 6px;background:' + sColor + ';color:#fff;font-size:0.68rem;font-weight:800;letter-spacing:0.5px;">'
                                    + escHtml(t.status) + '</span>';

                                popupHtml += '<div style="border:1px solid rgba(26,26,26,0.1);padding:10px 12px;margin-bottom:4px;background:#fff;display:flex;align-items:center;justify-content:space-between;gap:8px;">'
                                    + '<div style="flex:1;min-width:0;">'
                                    + '<div style="font-weight:700;font-size:0.85rem;color:#1a1a1a;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;" title="' + escHtml(t.title) + '">' + escHtml(t.title) + '</div>'
                                    + '<div style="font-size:0.75rem;color:#8a8a8a;margin-top:2px;">' + escHtml(t.project) + ' &middot; Due: ' + escHtml(t.dueDate) + (t.points ? ' &middot; ' + t.points + ' pts' : '') + '</div>'
                                    + '</div>'
                                    + statusBadge
                                    + '</div>';
                            }
                            popupHtml += '</div>';

                            // Mini donut chart for task status distribution
                            if (tasks.length > 2) {
                                popupHtml += '<div style="margin-top:12px;text-align:center;">'
                                    + '<canvas id="empTaskChart" width="200" height="120"></canvas></div>';
                            }
                        }
                        popupHtml += '</div>';

                        Swal.fire({
                            title: escHtml(emp.name),
                            html: popupHtml,
                            width: '540px',
                            confirmButtonText: 'Close',
                            showCloseButton: true,
                            didOpen: function () {
                                // Render mini chart if canvas exists
                                var canvas = document.getElementById('empTaskChart');
                                if (canvas && typeof Chart !== 'undefined') {
                                    var counts = {};
                                    for (var j = 0; j < tasks.length; j++) {
                                        var s = tasks[j].status || 'Unknown';
                                        counts[s] = (counts[s] || 0) + 1;
                                    }
                                    var labels = Object.keys(counts);
                                    var values = labels.map(function (l) { return counts[l]; });
                                    var colors = labels.map(function (l) {
                                        var sc = {
                                            'Not Started': '#8a8a8a', 'In Progress': '#1a73e8',
                                            'On Hold': '#e67e22', 'QA Review': '#9b59b6',
                                            'Completed': '#4caf50'
                                        };
                                        return sc[l] || '#1a1a1a';
                                    });
                                    new Chart(canvas, {
                                        type: 'doughnut',
                                        data: {
                                            labels: labels,
                                            datasets: [{ data: values, backgroundColor: colors, borderWidth: 1.5, borderColor: '#1a1a1a' }]
                                        },
                                        options: {
                                            responsive: false,
                                            plugins: {
                                                legend: { position: 'right', labels: { font: { family: "'Comic Neue', cursive", weight: 'bold', size: 11 }, color: '#1a1a1a' } }
                                            }
                                        }
                                    });
                                }
                            }
                        });
                    }
                };
            });
        },
        priority: 6,
        keywords: ['working', 'tasks', 'assigned', 'employee', 'details', 'what', 'doing'],
        hint: 'what is [name] working on'
    });

    // ===========================================
    // QUERY_MY_PROFILE  — results in SweetAlert popup
    // ===========================================
    registry.register('QUERY_MY_PROFILE', {
        patterns: [
            /my\s+(points|score|info|profile|details)/i,
            /how\s+many\s+points\s+(?:do\s+i\s+have|have\s+i)/i,
            /what(?:'s| is)\s+my\s+(points|score|info|profile)/i,
            /^my\s+profile$/i,
            /^(about\s+me|my\s+account)$/i
        ],
        handler: function (params, ctx) {
            return api.call('AssistantGetMyProfile').then(function (data) {
                if (!data.success) return { text: 'Could not load your profile.', speak: 'Could not load your profile.' };

                var p = data.profile;
                var chatMsg = 'Here\'s your profile, <strong>' + escHtml(p.name) + '</strong>. Opening details...';

                return {
                    html: chatMsg,
                    speak: 'Your name is ' + p.name + '. You have ' + p.totalPoints + ' points. Your role is ' + ctx.role + '.',
                    action: function () {
                        var popupHtml = '<div style="text-align:left;padding:4px;">'
                            + swalRow('Name', escHtml(p.name))
                            + swalRow('Employee ID', p.id)
                            + swalRow('Department', escHtml(p.department || 'N/A'))
                            + swalRow('Role', escHtml(ctx.role))
                            + swalRow('Total Points', '<span style="font-size:1.1rem;">' + p.totalPoints + '</span>')
                            + '</div>';

                        Swal.fire({
                            title: 'My Profile',
                            html: popupHtml,
                            width: '400px',
                            confirmButtonText: 'Close',
                            showCloseButton: true
                        });
                    }
                };
            });
        },
        priority: 5,
        keywords: ['profile', 'points', 'score', 'my info', 'my details', 'about me'],
        hint: 'my profile'
    });

    // ===========================================
    // QUERY_ORG_STATS — org-wide statistics with Chart.js (admin only)
    // ===========================================
    registry.register('QUERY_ORG_STATS', {
        patterns: [
            /(?:show|get|display)\s+(?:org|organization|company|overall|current)\s+(?:stats|statistics|status|overview)/i,
            /(?:profit|loss|budget|income|balance|financial|finance)\s+(?:stats|statistics|report|overview|summary|details)/i,
            /(?:how\s+(?:are|is)\s+(?:we|the\s+company|the\s+org)\s+doing)/i,
            /(?:current|overall)\s+(?:status|statistics|stats)\b/i
        ],
        handler: function () {
            return api.call('AssistantGetOrgStatistics', {}).then(function (data) {
                if (!data.success) return { text: data.message, speak: data.message };

                var ts = data.taskStats;
                var fin = data.financials;
                var emp = data.empStats;
                var projects = data.projects || [];

                var balanceSign = fin.balance >= 0 ? '+' : '';
                var chatMsg = 'Organization: <strong>\u20B9' + Number(fin.totalIncome).toLocaleString() + '</strong> income, '
                    + '<strong>\u20B9' + Number(fin.totalBudget).toLocaleString() + '</strong> budget, '
                    + 'Balance: <strong>' + balanceSign + '\u20B9' + Number(fin.balance).toLocaleString() + '</strong>';

                return {
                    html: chatMsg,
                    speak: 'Total income is ' + Number(fin.totalIncome).toLocaleString() + ' rupees. Budget is ' + Number(fin.totalBudget).toLocaleString() + ' rupees. Balance is ' + Number(fin.balance).toLocaleString() + ' rupees.',
                    action: function () {
                        var profitColor = fin.balance >= 0 ? '#4caf50' : '#e53935';
                        var netProfit = fin.balance - emp.totalCTC;
                        var netColor = netProfit >= 0 ? '#4caf50' : '#e53935';

                        var popupHtml = '<div style="text-align:left;padding:4px;">';

                        // Summary cards row
                        popupHtml += '<div style="display:grid;grid-template-columns:repeat(2,1fr);gap:8px;margin-bottom:14px;">';
                        popupHtml += statsCard('Total Income', '\u20B9' + Number(fin.totalIncome).toLocaleString(), '#1a73e8');
                        popupHtml += statsCard('Total Budget', '\u20B9' + Number(fin.totalBudget).toLocaleString(), '#e67e22');
                        popupHtml += statsCard('Balance', (fin.balance >= 0 ? '+' : '') + '\u20B9' + Number(fin.balance).toLocaleString(), profitColor);
                        popupHtml += statsCard('Employee CTC', '\u20B9' + Number(emp.totalCTC).toLocaleString(), '#9b59b6');
                        popupHtml += '</div>';

                        // Net profit card
                        popupHtml += '<div style="border:2px solid ' + netColor + ';padding:12px;text-align:center;margin-bottom:14px;background:' + netColor + '10;">'
                            + '<div style="font-size:0.7rem;font-weight:800;color:' + netColor + ';text-transform:uppercase;letter-spacing:2px;">Net Profit (Income - Budget - CTC)</div>'
                            + '<div style="font-size:1.3rem;font-weight:800;color:' + netColor + ';margin-top:4px;">'
                            + (netProfit >= 0 ? '+' : '') + '\u20B9' + Number(netProfit).toLocaleString()
                            + '</div></div>';

                        // Workforce summary
                        popupHtml += '<div style="display:flex;gap:12px;margin-bottom:14px;font-size:0.82rem;font-weight:700;color:#5a5a5a;">'
                            + '<span>' + emp.active + '/' + emp.total + ' Active Employees</span>'
                            + '<span>' + ts.total + ' Total Tasks</span>'
                            + '</div>';

                        // Charts row
                        popupHtml += '<div style="display:grid;grid-template-columns:1.5fr 1fr;gap:12px;">';
                        popupHtml += '<div><div style="font-weight:800;font-size:0.7rem;color:#aaa;text-transform:uppercase;letter-spacing:1px;margin-bottom:6px;">Budget vs Income</div>'
                            + '<canvas id="orgBarChart" height="180"></canvas></div>';
                        popupHtml += '<div><div style="font-weight:800;font-size:0.7rem;color:#aaa;text-transform:uppercase;letter-spacing:1px;margin-bottom:6px;">Task Status</div>'
                            + '<canvas id="orgPieChart" height="180"></canvas></div>';
                        popupHtml += '</div></div>';

                        Swal.fire({
                            title: 'Organization Statistics',
                            html: popupHtml,
                            width: '640px',
                            confirmButtonText: 'Close',
                            showCloseButton: true,
                            didOpen: function () {
                                // Load Chart.js dynamically if not present
                                function renderCharts() {
                                    // Bar chart: Budget vs Income per project
                                    var barCanvas = document.getElementById('orgBarChart');
                                    if (barCanvas && projects.length > 0) {
                                        var projNames = projects.map(function (p) { return p.name; });
                                        var budgets = projects.map(function (p) { return p.budget; });
                                        var incomes = projects.map(function (p) { return p.income; });

                                        new Chart(barCanvas, {
                                            type: 'bar',
                                            data: {
                                                labels: projNames,
                                                datasets: [
                                                    { label: 'Budget', data: budgets, backgroundColor: '#e67e22', borderColor: '#1a1a1a', borderWidth: 1.5 },
                                                    { label: 'Income', data: incomes, backgroundColor: '#1a73e8', borderColor: '#1a1a1a', borderWidth: 1.5 }
                                                ]
                                            },
                                            options: {
                                                responsive: true,
                                                plugins: { legend: { labels: { font: { family: "'Comic Neue', cursive", weight: 'bold', size: 11 }, color: '#1a1a1a' } } },
                                                scales: {
                                                    x: { ticks: { font: { family: "'Comic Neue', cursive", size: 10 }, maxRotation: 45 } },
                                                    y: { ticks: { font: { family: "'Comic Neue', cursive", size: 10 } } }
                                                }
                                            }
                                        });
                                    }

                                    // Pie chart: Task status
                                    var pieCanvas = document.getElementById('orgPieChart');
                                    if (pieCanvas) {
                                        var taskLabels = ['Not Started', 'In Progress', 'On Hold', 'Completed'];
                                        var taskValues = [ts.notStarted, ts.inProgress, ts.onHold, ts.completed];
                                        var taskColors = ['#8a8a8a', '#1a73e8', '#e67e22', '#4caf50'];

                                        new Chart(pieCanvas, {
                                            type: 'doughnut',
                                            data: {
                                                labels: taskLabels,
                                                datasets: [{ data: taskValues, backgroundColor: taskColors, borderWidth: 1.5, borderColor: '#1a1a1a' }]
                                            },
                                            options: {
                                                responsive: true,
                                                plugins: { legend: { position: 'bottom', labels: { font: { family: "'Comic Neue', cursive", weight: 'bold', size: 10 }, color: '#1a1a1a', padding: 8 } } }
                                            }
                                        });
                                    }
                                }

                                if (typeof Chart !== 'undefined') {
                                    renderCharts();
                                } else {
                                    // Dynamically load Chart.js
                                    var script = document.createElement('script');
                                    script.src = '../Scripts/chart.umd.min.js';
                                    script.onload = renderCharts;
                                    document.head.appendChild(script);
                                }
                            }
                        });

                        function statsCard(label, value, color) {
                            return '<div style="border:1.5px solid #1a1a1a;padding:10px 12px;background:#fff;">'
                                + '<div style="font-size:0.65rem;font-weight:800;color:#aaa;text-transform:uppercase;letter-spacing:1px;">' + label + '</div>'
                                + '<div style="font-size:1.1rem;font-weight:800;color:' + color + ';margin-top:4px;">' + value + '</div></div>';
                        }
                    }
                };
            });
        },
        priority: 5,
        keywords: ['org', 'organization', 'statistics', 'profit', 'loss', 'budget', 'income', 'balance', 'finance', 'financial', 'company'],
        hint: 'show org stats'
    });

    // ===========================================
    // QUERY_CREDENTIALS  — project config/credentials
    // ===========================================
    registry.register('QUERY_CREDENTIALS', {
        patterns: [
            // "SVN credentials for Almal", "database config for Almal"
            /^(svn|git|github|database|db|api|server|ftp|ssh|vpn|rdp|live|staging|prod)\s+(?:credentials?|creds?|config|info|details|connection\s*string|login|password|access|url|setup)\s+(?:for|of)\s+(?:project\s+)?(.+)/i,
            // "SVN details of arla project", "database details for arla"
            /(svn|git|github|database|db|api|server|ftp|ssh|vpn|rdp|live|staging|prod)\s+(?:details?|password|setup|access|info)\s+(?:for|of)\s+(.+)/i,
            // "credentials for Almal", "config for Almal"
            /(?:credentials?|creds?|config|connection\s*string)\s+(?:for|of)\s+(?:project\s+)?(.+)/i,
            // "SVN credentials", "database config" (no project)
            /^(svn|git|github|database|db|api|server|ftp|ssh|vpn|rdp|live|staging|prod)\s+(?:credentials?|creds?|config|info|details|connection\s*string|login|password|access|url|setup)$/i,
            // "Almal SVN", "Almal database credentials"
            /(.+?)\s+(svn|git|github|database|db|api|server|ftp|ssh|vpn|rdp|live|staging|prod)\s*(?:credentials?|creds?|config|info|details|password|access|setup)?$/i,
            // "what are the svn details for almal"
            /what\s+(?:are|is)\s+(?:the\s+)?(svn|git|database|db|api|server)\s+(?:details?|credentials?|config|password|info)\s+(?:for|of)\s+(.+)/i
        ],
        extractParams: function (match, input) {
            var types = ['svn', 'git', 'github', 'database', 'db', 'api', 'server', 'ftp', 'ssh', 'vpn', 'rdp', 'live', 'staging', 'prod'];
            var configType = '';
            var projectName = '';

            // Pattern 1: type + for + project
            var m1 = input.match(/^(svn|git|github|database|db|api|server|ftp|ssh|vpn|rdp|live|staging|prod)\s+(?:credentials?|creds?|config|info|details|connection\s*string|login|password|access|url)\s+(?:for|of)\s+(?:project\s+)?(.+)/i);
            if (m1) { configType = m1[1]; projectName = m1[2]; }

            // Pattern 2: credentials for project (no type)
            if (!configType) {
                var m2 = input.match(/(?:credentials?|creds?|config|connection\s*string)\s+(?:for|of)\s+(?:project\s+)?(.+)/i);
                if (m2) { projectName = m2[1]; configType = 'all'; }
            }

            // Pattern 3: type only (no project)
            if (!configType) {
                var m3 = input.match(/^(svn|git|github|database|db|api|server|ftp|ssh|vpn|rdp|live|staging|prod)\s+(?:credentials?|creds?|config|info|details|connection\s*string|login|password|access|url)$/i);
                if (m3) { configType = m3[1]; }
            }

            // Pattern 4: project + type
            if (!configType) {
                var m4 = input.match(/(.+?)\s+(svn|git|github|database|db|api|server|ftp|ssh|vpn|rdp|live|staging|prod)\s*(?:credentials?|creds?|config|info|details)?$/i);
                if (m4) { projectName = m4[1]; configType = m4[2]; }
            }

            // Normalize DB type
            if (configType.toLowerCase() === 'db') configType = 'Database';
            if (configType.toLowerCase() === 'github') configType = 'Git';

            return { projectName: projectName.trim(), configType: configType.trim() };
        },
        handler: function (params) {
            return api.call('AssistantGetProjectConfig', {
                projectName: params.projectName,
                configType: params.configType
            }).then(function (data) {
                if (!data.success) return { text: data.message || 'Could not fetch configurations.', speak: 'Could not fetch configurations.' };

                var configs = data.configs;
                if (!configs || configs.length === 0) {
                    var noMsg = 'No configurations found';
                    if (params.projectName) noMsg += ' for "' + escHtml(params.projectName) + '"';
                    if (params.configType && params.configType !== 'all') noMsg += ' (type: ' + escHtml(params.configType) + ')';
                    noMsg += '. An admin can add them by saying "add config".';
                    return { text: noMsg, speak: 'No configurations found.' };
                }

                var label = params.projectName ? escHtml(configs[0].project) : 'Global';
                var chatMsg = 'Found <strong>' + configs.length + ' config' + (configs.length !== 1 ? 's' : '') + '</strong> for ' + label + '. Opening details...';

                return {
                    html: chatMsg,
                    speak: 'Found ' + configs.length + ' configuration entries.',
                    action: function () {
                        var popupHtml = '<div style="text-align:left;max-height:400px;overflow-y:auto;padding:4px;">';
                        var currentType = '';
                        for (var i = 0; i < configs.length; i++) {
                            var c = configs[i];
                            if (c.type !== currentType) {
                                currentType = c.type;
                                popupHtml += '<div style="font-weight:800;font-size:0.82rem;color:#1a1a1a;text-transform:uppercase;letter-spacing:1px;margin:' + (i > 0 ? '14px' : '0') + ' 0 6px;border-bottom:1.5px solid #1a1a1a;padding-bottom:4px;">'
                                    + escHtml(currentType) + '</div>';
                            }
                            var valDisplay = '<span style="font-family:monospace;font-size:0.82rem;word-break:break-all;">' + escHtml(c.value) + '</span>';
                            if (!c.isSensitive) {
                                valDisplay += ' <a onclick="navigator.clipboard.writeText(\'' + c.value.replace(/'/g, "\\'").replace(/\\/g, '\\\\') + '\');this.textContent=\'Copied!\';var a=this;setTimeout(function(){a.textContent=\'Copy\'},1500);" '
                                    + 'style="font-size:0.7rem;font-weight:800;color:#1a1a1a;text-decoration:underline;cursor:pointer;margin-left:6px;">Copy</a>';
                            }
                            popupHtml += '<div style="padding:4px 0;border-bottom:1px solid rgba(26,26,26,0.06);">'
                                + '<div style="font-weight:700;font-size:0.78rem;color:#8a8a8a;text-transform:uppercase;letter-spacing:0.5px;">' + escHtml(c.key) + '</div>'
                                + '<div style="margin-top:2px;">' + valDisplay + '</div>'
                                + (c.notes ? '<div style="font-size:0.72rem;color:#aaa;margin-top:2px;font-style:italic;">' + escHtml(c.notes) + '</div>' : '')
                                + '</div>';
                        }
                        popupHtml += '</div>';

                        // Add infrastructure section if available
                        var infraItems = data.infra || [];
                        if (infraItems.length > 0) {
                            popupHtml += '<div style="margin-top:14px;">';
                            popupHtml += '<div style="font-weight:800;font-size:0.82rem;color:#1a1a1a;text-transform:uppercase;letter-spacing:1px;border-bottom:1.5px solid #1a1a1a;padding-bottom:4px;margin-bottom:6px;">Infrastructure</div>';
                            for (var k = 0; k < infraItems.length; k++) {
                                var inf = infraItems[k];
                                var infraCopy = ' <a onclick="navigator.clipboard.writeText(\'' + inf.value.replace(/'/g, "\\'").replace(/\\/g, '\\\\') + '\');this.textContent=\'Copied!\';var a=this;setTimeout(function(){a.textContent=\'Copy\'},1500);" '
                                    + 'style="font-size:0.7rem;font-weight:800;color:#1a1a1a;text-decoration:underline;cursor:pointer;margin-left:6px;">Copy</a>';
                                popupHtml += '<div style="padding:4px 0;border-bottom:1px solid rgba(26,26,26,0.06);">'
                                    + '<div style="font-weight:700;font-size:0.78rem;color:#8a8a8a;text-transform:uppercase;letter-spacing:0.5px;">' + escHtml(inf.key) + '</div>'
                                    + '<div style="margin-top:2px;"><span style="font-family:monospace;font-size:0.82rem;word-break:break-all;">' + escHtml(inf.value) + '</span>' + infraCopy + '</div>'
                                    + '</div>';
                            }
                            popupHtml += '</div>';
                        }

                        Swal.fire({
                            title: (params.projectName ? configs[0].project : 'Global') + ' — Configurations',
                            html: popupHtml,
                            width: '520px',
                            confirmButtonText: 'Close',
                            showCloseButton: true
                        });
                    }
                };
            });
        },
        priority: 7,
        keywords: ['svn', 'git', 'credential', 'credentials', 'config', 'database', 'connection', 'password', 'login', 'api', 'server', 'ftp', 'ssh', 'cred'],
        hint: 'svn credentials for [project]'
    });

    // ===========================================
    // QUERY_FULL_DETAILS  — project full details (info + team + configs)
    // ===========================================
    registry.register('QUERY_FULL_DETAILS', {
        patterns: [
            /(?:full|all|complete|everything)\s+(?:details?|info)\s+(?:for|of|about)\s+(?:project\s+)?(.+)/i,
            /(?:tell\s+me\s+)?everything\s+about\s+(?:project\s+)?(.+)/i,
            /(?:full|all)\s+(?:project\s+)?details?\s+(.+)/i
        ],
        extractParams: function (match) {
            return { projectName: match[1].trim() };
        },
        handler: function (params) {
            return api.call('AssistantGetProjectFullDetails', { projectName: params.projectName }).then(function (data) {
                if (!data.success) return { text: data.message || 'Project not found.', speak: 'Project not found.' };

                var p = data.project;
                var team = data.team;
                var configs = data.configs;
                var chatMsg = 'Found full details for <strong>' + escHtml(p.projectName) + '</strong>. Opening...';

                return {
                    html: chatMsg,
                    speak: 'Here are the full details for project ' + p.projectName + '.',
                    action: function () {
                        var popupHtml = '<div style="text-align:left;max-height:450px;overflow-y:auto;padding:4px;">';

                        // Project Info section
                        popupHtml += '<div style="font-weight:800;font-size:0.82rem;color:#1a1a1a;text-transform:uppercase;letter-spacing:1px;margin:0 0 6px;border-bottom:1.5px solid #1a1a1a;padding-bottom:4px;">Project Info</div>';
                        popupHtml += swalRow('Client', escHtml(p.clientName));
                        popupHtml += swalRow('Status', escHtml(p.status));
                        popupHtml += swalRow('Start', escHtml(p.startDate));
                        popupHtml += swalRow('End', escHtml(p.endDate));
                        popupHtml += swalRow('Tasks', p.taskCount);

                        // Team section
                        if (team && team.length > 0) {
                            popupHtml += '<div style="font-weight:800;font-size:0.82rem;color:#1a1a1a;text-transform:uppercase;letter-spacing:1px;margin:14px 0 6px;border-bottom:1.5px solid #1a1a1a;padding-bottom:4px;">Team (' + team.length + ')</div>';
                            for (var t = 0; t < team.length; t++) {
                                popupHtml += '<div style="display:flex;justify-content:space-between;padding:3px 0;font-size:0.85rem;">'
                                    + '<span style="font-weight:700;">' + escHtml(team[t].name) + '</span>'
                                    + '<span style="color:#8a8a8a;font-size:0.78rem;">' + escHtml(team[t].department || '') + '</span>'
                                    + '</div>';
                            }
                        }

                        // Configs section
                        if (configs && configs.length > 0) {
                            var currentType = '';
                            for (var c = 0; c < configs.length; c++) {
                                var cfg = configs[c];
                                if (cfg.type !== currentType) {
                                    currentType = cfg.type;
                                    popupHtml += '<div style="font-weight:800;font-size:0.82rem;color:#1a1a1a;text-transform:uppercase;letter-spacing:1px;margin:14px 0 6px;border-bottom:1.5px solid #1a1a1a;padding-bottom:4px;">'
                                        + escHtml(currentType) + '</div>';
                                }
                                var val = '<span style="font-family:monospace;font-size:0.82rem;word-break:break-all;">' + escHtml(cfg.value) + '</span>';
                                if (!cfg.isSensitive) {
                                    val += ' <a onclick="navigator.clipboard.writeText(\'' + cfg.value.replace(/'/g, "\\'").replace(/\\/g, '\\\\') + '\');this.textContent=\'Copied!\';var a=this;setTimeout(function(){a.textContent=\'Copy\'},1500);" '
                                        + 'style="font-size:0.7rem;font-weight:800;color:#1a1a1a;text-decoration:underline;cursor:pointer;margin-left:6px;">Copy</a>';
                                }
                                popupHtml += '<div style="padding:4px 0;border-bottom:1px solid rgba(26,26,26,0.06);">'
                                    + '<div style="font-weight:700;font-size:0.78rem;color:#8a8a8a;text-transform:uppercase;letter-spacing:0.5px;">' + escHtml(cfg.key) + '</div>'
                                    + '<div style="margin-top:2px;">' + val + '</div>'
                                    + (cfg.notes ? '<div style="font-size:0.72rem;color:#aaa;margin-top:2px;font-style:italic;">' + escHtml(cfg.notes) + '</div>' : '')
                                    + '</div>';
                            }
                        } else {
                            popupHtml += '<div style="font-weight:800;font-size:0.82rem;color:#1a1a1a;text-transform:uppercase;letter-spacing:1px;margin:14px 0 6px;border-bottom:1.5px solid #1a1a1a;padding-bottom:4px;">Configurations</div>';
                            popupHtml += '<div style="color:#8a8a8a;font-size:0.82rem;padding:6px 0;">No configurations saved yet. Admin can add via "add config".</div>';
                        }

                        popupHtml += '</div>';

                        Swal.fire({
                            title: p.projectName + ' — Full Details',
                            html: popupHtml,
                            width: '550px',
                            confirmButtonText: 'Close',
                            showCloseButton: true
                        });
                    }
                };
            });
        },
        priority: 8,
        keywords: ['full details', 'everything', 'complete', 'all details', 'full info'],
        hint: 'full details [project name]'
    });

    // ===========================================
    // ADD_CONFIG  — admin adds project config (SweetAlert form)
    // ===========================================
    registry.register('ADD_CONFIG', {
        patterns: [
            /(?:add|save|set|store|new)\s+(?:project\s+)?(?:config|credential|cred|configuration)/i,
            /(?:add|save)\s+(?:svn|git|database|db|api|server|ftp|ssh)\s+(?:config|credential|info)/i
        ],
        handler: function (params, ctx) {
            if (ctx.role.toLowerCase() !== 'admin') {
                return { text: 'Only admins can add project configurations. Please contact your admin.', speak: 'Only admins can add configurations.' };
            }

            return {
                text: 'Opening configuration form...',
                speak: 'Opening the configuration form.',
                action: function () {
                    Swal.fire({
                        title: 'Add Project Config',
                        html: '<div style="text-align:left;">'
                            + '<label style="font-weight:700;font-size:0.78rem;text-transform:uppercase;letter-spacing:0.5px;color:#8a8a8a;display:block;margin-bottom:4px;">Project Name <em style="font-size:0.7rem;">(leave empty for global)</em></label>'
                            + '<input id="swalCfgProject" class="swal2-input" placeholder="e.g. Almal" style="margin:0 0 10px;width:100%;box-sizing:border-box;">'
                            + '<label style="font-weight:700;font-size:0.78rem;text-transform:uppercase;letter-spacing:0.5px;color:#8a8a8a;display:block;margin-bottom:4px;">Type</label>'
                            + '<select id="swalCfgType" class="swal2-select" style="margin:0 0 10px;width:100%;box-sizing:border-box;border:1.5px solid #1a1a1a;padding:8px;font-family:Comic Neue,cursive;">'
                            + '<option value="SVN">SVN</option><option value="Git">Git / GitHub</option><option value="Database">Database</option>'
                            + '<option value="API">API</option><option value="Server">Server</option><option value="FTP">FTP</option>'
                            + '<option value="SSH">SSH</option><option value="VPN">VPN</option><option value="Live">Live</option>'
                            + '<option value="Staging">Staging</option><option value="Other">Other</option></select>'
                            + '<label style="font-weight:700;font-size:0.78rem;text-transform:uppercase;letter-spacing:0.5px;color:#8a8a8a;display:block;margin-bottom:4px;">Key</label>'
                            + '<input id="swalCfgKey" class="swal2-input" placeholder="e.g. URL, Username, Password" style="margin:0 0 10px;width:100%;box-sizing:border-box;">'
                            + '<label style="font-weight:700;font-size:0.78rem;text-transform:uppercase;letter-spacing:0.5px;color:#8a8a8a;display:block;margin-bottom:4px;">Value</label>'
                            + '<input id="swalCfgValue" class="swal2-input" placeholder="e.g. https://svn.example.com/repo" style="margin:0 0 10px;width:100%;box-sizing:border-box;">'
                            + '<div style="display:flex;align-items:center;gap:8px;margin-bottom:10px;">'
                            + '<input type="checkbox" id="swalCfgSensitive" style="width:16px;height:16px;">'
                            + '<label for="swalCfgSensitive" style="font-weight:700;font-size:0.82rem;">Sensitive (mask in display)</label></div>'
                            + '<label style="font-weight:700;font-size:0.78rem;text-transform:uppercase;letter-spacing:0.5px;color:#8a8a8a;display:block;margin-bottom:4px;">Notes <em style="font-size:0.7rem;">(optional)</em></label>'
                            + '<input id="swalCfgNotes" class="swal2-input" placeholder="e.g. Read-only access" style="margin:0;width:100%;box-sizing:border-box;">'
                            + '</div>',
                        width: '480px',
                        confirmButtonText: 'Save',
                        showCancelButton: true,
                        cancelButtonText: 'Cancel',
                        showCloseButton: true,
                        focusConfirm: false,
                        preConfirm: function () {
                            var key = document.getElementById('swalCfgKey').value.trim();
                            var value = document.getElementById('swalCfgValue').value.trim();
                            if (!key || !value) {
                                Swal.showValidationMessage('Key and Value are required.');
                                return false;
                            }
                            return {
                                projectName: document.getElementById('swalCfgProject').value.trim(),
                                configType: document.getElementById('swalCfgType').value,
                                configKey: key,
                                configValue: value,
                                isSensitive: document.getElementById('swalCfgSensitive').checked,
                                notes: document.getElementById('swalCfgNotes').value.trim()
                            };
                        }
                    }).then(function (result) {
                        if (!result.isConfirmed) return;
                        api.call('AssistantSaveProjectConfig', result.value).then(function (data) {
                            if (data.success) {
                                Swal.fire({ title: 'Saved!', text: 'Configuration saved successfully.', icon: 'success', timer: 1500, showConfirmButton: false });
                            } else {
                                Swal.fire({ title: 'Error', text: data.message || 'Could not save.', icon: 'error' });
                            }
                        });
                    });
                }
            };
        },
        priority: 7,
        keywords: ['add config', 'save config', 'new config', 'add credential', 'save credential'],
        hint: 'add config'
    });

    // ===========================================
    // CLEAR CHAT
    // ===========================================
    registry.register('CLEAR', {
        patterns: [
            /^(clear|reset|clean|new\s+chat|start\s+over)$/i,
            /^clear\s+(chat|messages|history|screen|all)/i
        ],
        handler: function () {
            setTimeout(function () {
                if (window.aiAssistant) window.aiAssistant.clearChat();
            }, 200);
            return { text: 'Chat cleared!', speak: 'Cleared.' };
        },
        priority: 3,
        keywords: ['clear', 'reset', 'clean', 'new chat'],
        hint: 'clear'
    });

    // ===========================================
    // VAGUE_QUERY — handles "show me stuff", "give me info"
    // ===========================================
    registry.register('VAGUE_QUERY', {
        patterns: [
            /^(?:show|get|tell)\s+(?:me\s+)?(?:something|stuff|things|everything|all|info)$/i,
            /^(?:i need|i want)\s+(?:info|information|data|details)$/i,
            /^(?:what can i see|what do you have|what's available)$/i
        ],
        handler: function () {
            var html = 'What would you like to see?<br><br>'
                + '<a class="ai-card-link" style="display:block;margin:3px 0;cursor:pointer;" onclick="document.getElementById(\'aiAssistantInput\').value=\'show my tasks\';window.aiAssistant._submitInput();">&rarr; My tasks</a>'
                + '<a class="ai-card-link" style="display:block;margin:3px 0;cursor:pointer;" onclick="document.getElementById(\'aiAssistantInput\').value=\'task summary\';window.aiAssistant._submitInput();">&rarr; Task summary</a>'
                + '<a class="ai-card-link" style="display:block;margin:3px 0;cursor:pointer;" onclick="document.getElementById(\'aiAssistantInput\').value=\'my profile\';window.aiAssistant._submitInput();">&rarr; My profile</a>'
                + '<a class="ai-card-link" style="display:block;margin:3px 0;cursor:pointer;" onclick="document.getElementById(\'aiAssistantInput\').value=\'help\';window.aiAssistant._submitInput();">&rarr; Full command list</a>';
            return {
                text: 'What would you like to see?',
                html: html,
                speak: 'What would you like to see? You can ask about tasks, projects, or say help.'
            };
        },
        priority: 0,
        keywords: ['stuff', 'things', 'something', 'everything', 'info'],
        hint: ''
    });

    // ===========================================
    // FOLLOW_UP — handles "and the team?", "what about credentials?"
    // ===========================================
    registry.register('FOLLOW_UP', {
        patterns: [
            /^(?:and|also|what about|how about)\s+(?:the\s+)?(.+?)[\s?]*$/i,
            /^(?:show|get)\s+(?:me\s+)?that$/i,
            /^(?:yes|yeah|sure|ok)[\s,]+(?:show|get|tell)\s+(?:me\s+)?(.+)/i
        ],
        handler: function () {
            var text = 'I need a bit more context. Could you be more specific? For example: "project info Almal" or "show my tasks".';
            return {
                text: text,
                html: text + '<br><br><em style="font-size:0.75rem;color:#8a8a8a;">Tip: Turn on AI mode for follow-up support.</em>',
                speak: 'I need more context. Could you be more specific?'
            };
        },
        priority: 0,
        keywords: ['also', 'and', 'what about'],
        hint: ''
    });

    // ===========================================
    // THANKS / BYE
    // ===========================================
    registry.register('THANKS', {
        patterns: [
            /^(thanks|thank\s*you|thx|ty|cheers|cool|great|awesome|nice|perfect|wonderful)$/i,
            /^(bye|goodbye|see\s+ya|later|see\s+you|take\s+care|good\s*night)$/i,
            /^that('?s|\s+is)\s+(all|it|enough|great|perfect)/i
        ],
        handler: function () {
            var responses = [
                'You\'re welcome! Let me know if you need anything else.',
                'Happy to help!',
                'Anytime! Just say "help" if you need me again.',
                'Glad I could help!'
            ];
            return { text: pick(responses), speak: pick(responses) };
        },
        priority: 1,
        keywords: ['thanks', 'thank', 'bye', 'goodbye', 'cheers'],
        hint: 'thanks'
    });

})();
