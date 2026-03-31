// ============================================
// AI ASSISTANT - CORE ENGINE
// ============================================
(function (window) {
    'use strict';

    // ------------------------------------------
    // IntentRegistry: pattern-based intent matching
    // ------------------------------------------
    function IntentRegistry() {
        this.intents = [];
    }

    IntentRegistry.prototype.register = function (name, config) {
        this.intents.push({
            name: name,
            patterns: config.patterns,
            handler: config.handler,
            extractParams: config.extractParams || null,
            priority: config.priority || 0,
            keywords: config.keywords || [],
            hint: config.hint || ''
        });
        this.intents.sort(function (a, b) { return b.priority - a.priority; });
    };

    /**
     * Normalize user input before matching:
     * - Strip punctuation, filler words, repeated words
     */
    IntentRegistry.prototype._normalize = function (input) {
        var text = input.toLowerCase().trim();
        // Strip trailing/leading punctuation
        text = text.replace(/^[.!?,;:\s]+|[.!?,;:\s]+$/g, '');
        // Remove common filler prefixes
        text = text.replace(/^(can you|could you|please|i want to|i need to|i'd like to|i would like to|will you|would you|give me|show me|get me|tell me|let me see|i want|i need|actually|basically|well|so|just|really|like)\s+/i, '');
        // Remove duplicate consecutive words: "help help" → "help"
        text = text.replace(/\b(\w+)(\s+\1)+\b/gi, '$1');
        return text.trim();
    };

    IntentRegistry.prototype.match = function (input) {
        var normalized = this._normalize(input);
        for (var i = 0; i < this.intents.length; i++) {
            var intent = this.intents[i];
            for (var j = 0; j < intent.patterns.length; j++) {
                var match = normalized.match(intent.patterns[j]);
                if (match) {
                    var params = intent.extractParams
                        ? intent.extractParams(match, normalized)
                        : {};
                    return { intent: intent, params: params, match: match };
                }
            }
        }
        return null;
    };

    IntentRegistry.prototype.suggest = function (input) {
        var words = input.toLowerCase().trim().replace(/[.!?,;:]+$/g, '').split(/\s+/);
        var matches = [];

        for (var i = 0; i < this.intents.length; i++) {
            var intent = this.intents[i];
            if (!intent.keywords.length || !intent.hint) continue;
            for (var k = 0; k < intent.keywords.length; k++) {
                var kw = intent.keywords[k];
                for (var w = 0; w < words.length; w++) {
                    if (words[w].length >= 3 && (words[w].indexOf(kw) !== -1 || kw.indexOf(words[w]) !== -1)) {
                        matches.push({ name: intent.name, hint: intent.hint });
                        k = intent.keywords.length;
                        break;
                    }
                }
            }
        }
        return matches;
    };

    IntentRegistry.prototype.process = function (input, context) {
        var result = this.match(input);
        if (!result) {
            var suggestions = this.suggest(input);
            if (suggestions.length > 0) {
                var html = 'I didn\'t quite get that. Did you mean:<br><br>';
                for (var s = 0; s < Math.min(suggestions.length, 4); s++) {
                    var hint = suggestions[s].hint;
                    var hasParam = hint.indexOf('[') !== -1;
                    if (hasParam) {
                        var prefix = hint.substring(0, hint.indexOf('[')).trim();
                        html += '<a class="ai-card-link" style="display:block;margin:4px 0;" '
                            + 'onclick="var inp=document.getElementById(\'aiAssistantInput\');inp.value=\'' + prefix.replace(/'/g, "\\'") + ' \';inp.focus();">'
                            + '&rarr; "' + hint + '"</a>';
                    } else {
                        html += '<a class="ai-card-link" style="display:block;margin:4px 0;" '
                            + 'onclick="document.getElementById(\'aiAssistantInput\').value=\'' + hint.replace(/'/g, "\\'") + '\';window.aiAssistant._submitInput();">'
                            + '&rarr; "' + hint + '"</a>';
                    }
                }
                return Promise.resolve({
                    html: html,
                    speak: 'Did you mean ' + suggestions[0].hint + '?'
                });
            }
            return Promise.resolve({
                text: "I didn't understand that. Try saying <strong>\"help\"</strong> to see what I can do.",
                html: "I didn't understand that. Try saying <strong>\"help\"</strong> to see what I can do.",
                speak: "I didn't understand that. Try saying help to see what I can do."
            });
        }
        try {
            var response = result.intent.handler(result.params, context);
            if (response && typeof response.then === 'function') {
                return response.catch(function (err) {
                    console.error('AI Assistant handler error:', err);
                    return {
                        text: 'Something went wrong processing your request. Please try again.',
                        speak: 'Something went wrong. Please try again.'
                    };
                });
            }
            return Promise.resolve(response);
        } catch (err) {
            console.error('AI Assistant handler error:', err);
            return Promise.resolve({
                text: 'Something went wrong processing your request. Please try again.',
                speak: 'Something went wrong. Please try again.'
            });
        }
    };

    // ------------------------------------------
    // Node: base processing unit for the pipeline
    // ------------------------------------------
    function Node(name) {
        this.name = name;
    }

    Node.prototype.process = function (ctx) {
        return ctx;
    };

    Node.prototype._debug = function (ctx, action) {
        if (ctx._debugMode) {
            ctx.debug.push({ node: this.name, action: action, ts: Date.now() });
        }
    };

    // ------------------------------------------
    // Pipeline: sequential chain of Nodes
    // ------------------------------------------
    function Pipeline(debugMode) {
        this.nodes = [];
        this.debugMode = !!debugMode;
    }

    Pipeline.prototype.addNode = function (node) {
        this.nodes.push(node);
        return this;
    };

    Pipeline.prototype.process = function (rawInput, chatHistory, userContext, aiMode, registry) {
        var ctx = {
            rawInput: rawInput,
            normalizedInput: '',
            mode: aiMode ? 'ai' : 'pattern',
            intent: null,
            intentName: '',
            matchResult: null,
            match: null,
            llmResponse: null,
            llmAction: '',
            llmMessage: '',
            params: {},
            chatHistory: chatHistory,
            userContext: userContext,
            response: null,
            shortCircuit: false,
            error: null,
            debug: [],
            _debugMode: this.debugMode,
            _registry: registry,
            _api: ApiClient
        };

        var nodes = this.nodes;
        var index = 0;

        function runNext(ctx) {
            if (ctx.shortCircuit || index >= nodes.length) {
                return Promise.resolve(ctx);
            }

            var node = nodes[index];
            index++;
            var startMs = Date.now();
            var result;

            try {
                result = node.process(ctx);
            } catch (err) {
                ctx.error = err;
                ctx.shortCircuit = true;
                ctx.response = ctx.response || {
                    text: 'Something went wrong. Please try again.',
                    speak: 'Something went wrong. Please try again.'
                };
                if (ctx._debugMode) {
                    ctx.debug.push({ node: node.name, action: 'ERROR: ' + err.message, ms: Date.now() - startMs });
                }
                return Promise.resolve(ctx);
            }

            var promise = (result && typeof result.then === 'function')
                ? result
                : Promise.resolve(result);

            return promise.then(function (resolvedCtx) {
                if (ctx._debugMode) {
                    var last = ctx.debug[ctx.debug.length - 1];
                    if (last && last.node === node.name && !last.ms) {
                        last.ms = Date.now() - startMs;
                    }
                }
                return runNext(resolvedCtx);
            }).catch(function (err) {
                ctx.error = err;
                ctx.shortCircuit = true;
                ctx.response = ctx.response || {
                    text: 'Something went wrong. Please try again.',
                    speak: 'Something went wrong. Please try again.'
                };
                if (ctx._debugMode) {
                    ctx.debug.push({ node: node.name, action: 'ASYNC ERROR: ' + err.message, ms: Date.now() - startMs });
                }
                return ctx;
            });
        }

        return runNext(ctx);
    };

    Pipeline.prototype.getDebugLog = function (ctx) {
        if (!ctx.debug || !ctx.debug.length) return 'No debug data.';
        var lines = ['=== Pipeline Debug ==='];
        for (var i = 0; i < ctx.debug.length; i++) {
            var d = ctx.debug[i];
            lines.push('[' + d.node + '] ' + d.action + (d.ms !== undefined ? ' (' + d.ms + 'ms)' : ''));
        }
        lines.push('=== End Pipeline ===');
        return lines.join('\n');
    };

    // ===========================================
    // PIPELINE NODES — 7 processing stages
    // ===========================================

    // --- Node 1: Preprocessing ---
    // Normalizes input: lowercase, strip fillers, fix typos
    function createPreprocessingNode() {
        var node = new Node('Preprocessing');
        var typoMap = {
            'tacks': 'tasks', 'taks': 'tasks', 'tsks': 'tasks',
            'employes': 'employees', 'employess': 'employees',
            'progect': 'project', 'proejct': 'project', 'porject': 'project',
            'credentails': 'credentials', 'credntials': 'credentials',
            'setings': 'settings', 'settigns': 'settings',
            'dashbaord': 'dashboard', 'dahsboard': 'dashboard',
            'asign': 'assign', 'assgin': 'assign'
        };

        node.process = function (ctx) {
            var text = ctx.rawInput.toLowerCase().trim();
            text = text.replace(/^[.!?,;:\s]+|[.!?,;:\s]+$/g, '');
            text = text.replace(
                /^(can you|could you|please|i want to|i need to|i'd like to|i would like to|will you|would you|give me|show me|get me|tell me|let me see|i want|i need|actually|basically|well|so|just|really|like)\s+/i,
                ''
            );
            text = text.replace(/\b(\w+)(\s+\1)+\b/gi, '$1');
            text = text.replace(/\b\w+\b/g, function (word) {
                return typoMap[word] || word;
            });
            ctx.normalizedInput = text.trim();
            this._debug(ctx, '"' + ctx.rawInput + '" -> "' + ctx.normalizedInput + '"');
            return ctx;
        };
        return node;
    }

    // --- Node 2: Classification ---
    // Determines intent via pattern matching or LLM
    function createClassificationNode() {
        var node = new Node('Classification');

        var INTENT_FOR_ACTION = {
            'SHOW_TASKS': 'QUERY_MY_TASKS',
            'TASK_STATS': 'QUERY_TASK_STATS',
            'PROJECT_INFO': 'QUERY_PROJECT_INFO',
            'PROJECT_TEAM': 'QUERY_PROJECT_TEAM',
            'PROJECT_CONFIG': 'QUERY_CREDENTIALS',
            'FULL_DETAILS': 'QUERY_FULL_DETAILS',
            'SEARCH_EMPLOYEE': 'QUERY_EMPLOYEE',
            'EMPLOYEE_DETAILS': 'QUERY_EMPLOYEE_DETAILS',
            'MY_PROFILE': 'QUERY_MY_PROFILE',
            'ORG_STATS': 'QUERY_ORG_STATS',
            'NAVIGATE': 'NAVIGATE',
            'CREATE_POST': 'CREATE_POST',
            'CREATE_TASK': 'CREATE_TASK',
            'ADD_CONFIG': 'ADD_CONFIG',
            'CLEAR': 'CLEAR'
        };

        function tryPatternMatch(registry, normalized) {
            for (var i = 0; i < registry.intents.length; i++) {
                var intent = registry.intents[i];
                for (var j = 0; j < intent.patterns.length; j++) {
                    var m = normalized.match(intent.patterns[j]);
                    if (m) return { intent: intent, match: m };
                }
            }
            return null;
        }

        function buildSuggestionResponse(suggestions) {
            var html = 'I didn\'t quite get that. Did you mean:<br><br>';
            for (var s = 0; s < Math.min(suggestions.length, 4); s++) {
                var hint = suggestions[s].hint;
                var hasParam = hint.indexOf('[') !== -1;
                if (hasParam) {
                    var prefix = hint.substring(0, hint.indexOf('[')).trim();
                    html += '<a class="ai-card-link" style="display:block;margin:4px 0;" '
                        + 'onclick="var inp=document.getElementById(\'aiAssistantInput\');inp.value=\'' + prefix.replace(/'/g, "\\'") + ' \';inp.focus();">'
                        + '&rarr; "' + hint + '"</a>';
                } else {
                    html += '<a class="ai-card-link" style="display:block;margin:4px 0;" '
                        + 'onclick="document.getElementById(\'aiAssistantInput\').value=\'' + hint.replace(/'/g, "\\'") + '\';window.aiAssistant._submitInput();">'
                        + '&rarr; "' + hint + '"</a>';
                }
            }
            return { html: html, speak: 'Did you mean ' + suggestions[0].hint + '?' };
        }

        node.process = function (ctx) {
            var registry = ctx._registry;
            var normalized = ctx.normalizedInput;

            // Always try pattern matching first
            var patternResult = tryPatternMatch(registry, normalized);

            // --- PATTERN MODE ---
            if (ctx.mode === 'pattern') {
                if (patternResult) {
                    ctx.intent = patternResult.intent;
                    ctx.intentName = patternResult.intent.name;
                    ctx.match = patternResult.match;
                    this._debug(ctx, 'Pattern: ' + ctx.intentName);
                    return ctx;
                }
                var suggestions = registry.suggest(normalized);
                if (suggestions.length > 0) {
                    ctx.response = buildSuggestionResponse(suggestions);
                    ctx.shortCircuit = true;
                    this._debug(ctx, 'No match -> ' + suggestions.length + ' suggestions');
                    return ctx;
                }
                ctx.response = {
                    text: "I didn't understand that. Try saying <strong>\"help\"</strong> to see what I can do.",
                    html: "I didn't understand that. Try saying <strong>\"help\"</strong> to see what I can do.",
                    speak: "I didn't understand that. Try saying help to see what I can do."
                };
                ctx.shortCircuit = true;
                this._debug(ctx, 'No match, no suggestions');
                return ctx;
            }

            // --- AI MODE ---
            // Fast path: high-priority pattern matches skip the LLM
            if (patternResult && patternResult.intent.priority >= 5) {
                ctx.intent = patternResult.intent;
                ctx.intentName = patternResult.intent.name;
                ctx.match = patternResult.match;
                ctx.mode = 'pattern';
                this._debug(ctx, 'AI fast-path: ' + ctx.intentName + ' (priority ' + patternResult.intent.priority + ')');
                return ctx;
            }

            // Call LLM
            var self = this;
            var api = ctx._api;
            return api.call('AssistantAIChat', {
                message: ctx.rawInput,
                history: ctx.chatHistory
            }).then(function (data) {
                ctx.llmResponse = data;

                if (!data.success) {
                    if (data.fallback) {
                        // Ollama unreachable — fall back to pattern mode
                        ctx.mode = 'pattern';
                        var modeBtn = document.getElementById('aiModeToggle');
                        if (modeBtn) modeBtn.classList.remove('active');
                        try { sessionStorage.setItem('aiAssistantAIMode', '0'); } catch (e) {}

                        var warning = '<em style="color:#8a8a8a;font-size:0.78rem;">AI unavailable — switched to pattern mode.</em><br>';
                        if (patternResult) {
                            ctx.intent = patternResult.intent;
                            ctx.intentName = patternResult.intent.name;
                            ctx.match = patternResult.match;
                            ctx.llmMessage = warning;
                            self._debug(ctx, 'LLM fallback -> pattern: ' + ctx.intentName);
                        } else {
                            var suggestions = registry.suggest(normalized);
                            var fb = suggestions.length > 0
                                ? buildSuggestionResponse(suggestions)
                                : { text: "I didn't understand that.", html: "I didn't understand that.", speak: "I didn't understand that." };
                            fb.html = warning + (fb.html || fb.text);
                            ctx.response = fb;
                            ctx.shortCircuit = true;
                            self._debug(ctx, 'LLM fallback -> no pattern');
                        }
                        return ctx;
                    }
                    ctx.response = { text: data.message || 'AI request failed.', speak: 'Something went wrong.' };
                    ctx.shortCircuit = true;
                    self._debug(ctx, 'LLM error: ' + (data.message || 'unknown'));
                    return ctx;
                }

                // LLM succeeded
                var action = (data.action || 'CHAT').toUpperCase();
                ctx.llmAction = action;
                ctx.llmMessage = data.message || '';

                if (action === 'CHAT') {
                    ctx.response = { text: ctx.llmMessage, html: ctx.llmMessage, speak: ctx.llmMessage };
                    ctx.shortCircuit = true;
                    self._debug(ctx, 'LLM -> CHAT');
                    return ctx;
                }

                var intentName = INTENT_FOR_ACTION[action];
                if (intentName) {
                    for (var i = 0; i < registry.intents.length; i++) {
                        if (registry.intents[i].name === intentName) {
                            ctx.intent = registry.intents[i];
                            ctx.intentName = intentName;
                            self._debug(ctx, 'LLM -> ' + action + ' -> ' + intentName);
                            return ctx;
                        }
                    }
                }

                // Unknown action — treat as chat
                ctx.response = { text: ctx.llmMessage, html: ctx.llmMessage, speak: ctx.llmMessage };
                ctx.shortCircuit = true;
                self._debug(ctx, 'LLM unknown action: ' + action);
                return ctx;
            });
        };
        return node;
    }

    // --- Node 3: Entity Extraction ---
    // Extracts params from regex match or normalizes LLM params
    function createEntityExtractionNode() {
        var node = new Node('EntityExtraction');
        node.process = function (ctx) {
            if (!ctx.intent) {
                this._debug(ctx, 'No intent — skip');
                return ctx;
            }

            if (ctx.match) {
                // Pattern mode: use intent's extractParams
                ctx.params = (ctx.intent.extractParams && ctx.match)
                    ? ctx.intent.extractParams(ctx.match, ctx.normalizedInput)
                    : {};
                this._debug(ctx, 'Pattern params: ' + JSON.stringify(ctx.params));
            } else {
                // AI mode: normalize LLM params
                var raw = {};
                if (ctx.llmResponse && ctx.llmResponse.params) {
                    var lp = ctx.llmResponse.params;
                    if (typeof lp === 'object') {
                        for (var k in lp) {
                            if (lp.hasOwnProperty(k)) raw[k] = lp[k];
                        }
                    }
                }
                var action = ctx.llmAction;
                switch (action) {
                    case 'PROJECT_INFO': case 'PROJECT_TEAM': case 'PROJECT_CONFIG': case 'FULL_DETAILS':
                        raw.projectName = raw.projectName || raw.name || raw.project || '';
                        break;
                    case 'SEARCH_EMPLOYEE':
                    case 'EMPLOYEE_DETAILS':
                        raw.name = raw.name || raw.employeeName || raw.employee || '';
                        break;
                    case 'NAVIGATE':
                        raw.target = (raw.page || raw.target || '').toLowerCase();
                        break;
                }
                ctx.params = raw;
                this._debug(ctx, 'LLM params: ' + JSON.stringify(ctx.params));
            }
            return ctx;
        };
        return node;
    }

    // --- Node 4: Context Resolution ---
    // Fills missing params from chat history (follow-up support)
    function createContextResolutionNode() {
        var node = new Node('ContextResolution');

        function extractFromHistory(history, pattern) {
            for (var i = history.length - 1; i >= 0; i--) {
                if (history[i].role === 'assistant') {
                    var m = history[i].content.match(pattern);
                    if (m && m[1]) return m[1];
                }
            }
            return null;
        }

        node.process = function (ctx) {
            if (!ctx.intent || !ctx.chatHistory || ctx.chatHistory.length === 0) {
                this._debug(ctx, 'Skip — no intent or history');
                return ctx;
            }

            var params = ctx.params;
            var resolved = [];
            var needsProject = (
                ctx.intentName === 'QUERY_PROJECT_INFO' ||
                ctx.intentName === 'QUERY_PROJECT_TEAM' ||
                ctx.intentName === 'QUERY_CREDENTIALS' ||
                ctx.intentName === 'QUERY_FULL_DETAILS'
            );

            if (needsProject && (!params.projectName || params.projectName === '')) {
                var projName = extractFromHistory(ctx.chatHistory, /project\s+[\w\s]*<strong>([^<]+)<\/strong>/i)
                    || extractFromHistory(ctx.chatHistory, /for\s+(?:<strong>)?([^<.,]+)/i)
                    || extractFromHistory(ctx.chatHistory, /Project\s+(\w+)/i);
                if (projName) {
                    params.projectName = projName.trim();
                    resolved.push('projectName="' + params.projectName + '"');
                }
            }

            var needsEmployee = (ctx.intentName === 'QUERY_EMPLOYEE');
            if (needsEmployee && (!params.name || params.name === '')) {
                var empName = extractFromHistory(ctx.chatHistory, /employee[^<]*<strong>([^<]+)<\/strong>/i);
                if (empName) {
                    params.name = empName.trim();
                    resolved.push('name="' + params.name + '"');
                }
            }

            this._debug(ctx, resolved.length > 0 ? 'Resolved: ' + resolved.join(', ') : 'Nothing to resolve');
            return ctx;
        };
        return node;
    }

    // --- Node 5: Role Gate ---
    // Checks role-based access for admin-only intents
    function createRoleGateNode() {
        var node = new Node('RoleGate');
        var ADMIN_ONLY = { 'QUERY_ORG_STATS': true };
        var ADMIN_FOR_OTHERS = { 'QUERY_EMPLOYEE_DETAILS': true };

        node.process = function (ctx) {
            var role = (ctx.userContext && ctx.userContext.role) || '';
            var isAdmin = /admin/i.test(role);
            var intentName = ctx.intentName || '';

            if (ADMIN_ONLY[intentName] && !isAdmin) {
                ctx.response = {
                    text: 'Organization statistics are restricted to administrators.',
                    speak: 'This information is restricted to administrators.'
                };
                ctx.shortCircuit = true;
                this._debug(ctx, 'BLOCKED: ' + intentName + ' (role: ' + role + ')');
                return ctx;
            }

            if (ADMIN_FOR_OTHERS[intentName]) {
                ctx.params = ctx.params || {};
                ctx.params._isAdmin = isAdmin;
                this._debug(ctx, 'Flagged admin=' + isAdmin + ' for ' + intentName);
            }

            this._debug(ctx, 'Passed (role: ' + role + ')');
            return ctx;
        };
        return node;
    }

    // --- Node 6: Validation ---
    // Checks required params are present, prompts if missing
    function createValidationNode() {
        var node = new Node('Validation');
        var REQUIRED = {
            'QUERY_PROJECT_INFO':  { params: ['projectName'], prompt: 'Which project would you like info on?' },
            'QUERY_PROJECT_TEAM':  { params: ['projectName'], prompt: 'Which project\'s team do you want to see?' },
            'QUERY_CREDENTIALS':   { params: ['projectName'], prompt: 'Which project\'s credentials do you need?' },
            'QUERY_FULL_DETAILS':  { params: ['projectName'], prompt: 'Which project would you like full details for?' },
            'NAVIGATE':            { params: ['target'],      prompt: 'Where would you like to go? Say "help" to see available pages.' },
            'QUERY_EMPLOYEE_DETAILS': { params: ['name'],    prompt: 'Which employee would you like details for?' }
        };

        node.process = function (ctx) {
            if (!ctx.intent) { this._debug(ctx, 'Skip'); return ctx; }
            var rules = REQUIRED[ctx.intentName];
            if (!rules) { this._debug(ctx, 'No rules for ' + ctx.intentName); return ctx; }

            var missing = [];
            for (var i = 0; i < rules.params.length; i++) {
                var key = rules.params[i];
                if (!ctx.params[key] || ctx.params[key].trim() === '') missing.push(key);
            }

            if (missing.length > 0) {
                ctx.response = { text: rules.prompt, html: rules.prompt, speak: rules.prompt };
                ctx.shortCircuit = true;
                this._debug(ctx, 'Missing: ' + missing.join(', '));
                return ctx;
            }
            this._debug(ctx, 'OK');
            return ctx;
        };
        return node;
    }

    // --- Node 6: Execution ---
    // Calls the intent handler
    function createExecutionNode() {
        var node = new Node('Execution');
        node.process = function (ctx) {
            if (!ctx.intent) { this._debug(ctx, 'Skip — no intent'); return ctx; }

            var self = this;
            var result;
            try {
                result = ctx.intent.handler(ctx.params, ctx.userContext);
            } catch (err) {
                console.error('AI Assistant handler error:', err);
                ctx.response = {
                    text: 'Something went wrong processing your request. Please try again.',
                    speak: 'Something went wrong. Please try again.'
                };
                ctx.shortCircuit = true;
                self._debug(ctx, 'Handler threw: ' + err.message);
                return ctx;
            }

            var promise = (result && typeof result.then === 'function')
                ? result : Promise.resolve(result);

            return promise.then(function (response) {
                ctx.response = response;
                self._debug(ctx, 'Handler OK: ' + ctx.intentName);
                return ctx;
            }).catch(function (err) {
                console.error('AI Assistant handler error:', err);
                ctx.response = {
                    text: 'Something went wrong processing your request. Please try again.',
                    speak: 'Something went wrong. Please try again.'
                };
                self._debug(ctx, 'Handler async error: ' + err.message);
                return ctx;
            });
        };
        return node;
    }

    // --- Node 7: Response Formatting ---
    // Merges LLM message with handler result, normalizes response shape
    function createResponseFormattingNode() {
        var node = new Node('ResponseFormatting');
        node.process = function (ctx) {
            if (!ctx.response) {
                ctx.response = {
                    text: "I didn't understand that. Try saying \"help\" to see what I can do.",
                    html: "I didn't understand that. Try saying <strong>\"help\"</strong> to see what I can do.",
                    speak: "I didn't understand that. Try saying help to see what I can do."
                };
                this._debug(ctx, 'No response — fallback');
                return ctx;
            }

            // Merge LLM message with handler response
            if (ctx.llmMessage && ctx.mode === 'ai') {
                var msg = ctx.llmMessage;
                if (ctx.response.action) {
                    ctx.response.html = msg;
                } else {
                    ctx.response.html = msg + (ctx.response.html ? '<br>' + ctx.response.html : '');
                }
                ctx.response.speak = msg;
            }

            // Ensure text/html fallbacks
            if (!ctx.response.html && ctx.response.text) {
                ctx.response.html = ctx.response.text;
            }
            if (!ctx.response.text && ctx.response.html) {
                ctx.response.text = ctx.response.html.replace(/<[^>]*>/g, '');
            }

            this._debug(ctx, 'OK');
            return ctx;
        };
        return node;
    }

    // ------------------------------------------
    // ApiClient: wrapper for WebMethod AJAX calls
    // ------------------------------------------
    var ApiClient = {
        call: function (methodName, data) {
            return new Promise(function (resolve, reject) {
                $.ajax({
                    type: 'POST',
                    url: 'AIAssistantService.aspx/' + methodName,
                    data: JSON.stringify(data || {}),
                    contentType: 'application/json; charset=utf-8',
                    dataType: 'json',
                    success: function (response) {
                        resolve(response.d);
                    },
                    error: function (xhr, status, error) {
                        console.error('AI API error:', methodName, error);
                        reject(new Error('Server request failed'));
                    }
                });
            });
        }
    };

    // ------------------------------------------
    // SpeechManager: Web Speech API + Audio Visualizer
    // ------------------------------------------
    function SpeechManager(onResult, onInterim) {
        this.onResult = onResult;
        this.onInterim = onInterim || function () {};
        this.recognition = null;
        this.synthesis = window.speechSynthesis || null;
        this.isListening = false;
        this.alwaysListen = false;
        this.isPushToTalk = false;
        this.isSpeaking = false;
        this.supported = !!(window.SpeechRecognition || window.webkitSpeechRecognition);

        // Audio visualizer state
        this.audioCtx = null;
        this.analyser = null;
        this.micStream = null;
        this.vizAnimFrame = null;
        this.audioData = new Uint8Array(0);
        this.onAudioData = null; // callback for UI to get viz data

        if (this.supported) {
            var SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
            this.recognition = new SpeechRecognition();
            this.recognition.continuous = false;
            this.recognition.interimResults = true;
            this.recognition.maxAlternatives = 1;
            this.recognition.lang = 'en-US';
            this._bindEvents();
        }

        // Preload voices
        if (this.synthesis) {
            this.synthesis.getVoices();
            if (this.synthesis.onvoiceschanged !== undefined) {
                this.synthesis.onvoiceschanged = function () {};
            }
        }
    }

    SpeechManager.prototype._bindEvents = function () {
        var self = this;

        this.recognition.onresult = function (event) {
            if (self.isSpeaking) return;

            var finalTranscript = '';
            var interimTranscript = '';

            for (var i = event.resultIndex; i < event.results.length; i++) {
                var transcript = event.results[i][0].transcript;
                if (event.results[i].isFinal) {
                    finalTranscript += transcript;
                } else {
                    interimTranscript += transcript;
                }
            }

            // Show interim results live
            if (interimTranscript) {
                self.onInterim(interimTranscript.trim());
            }

            // Process final result
            if (finalTranscript) {
                self.onInterim(''); // clear interim
                self.onResult(finalTranscript.trim());
            }
        };

        this.recognition.onend = function () {
            self.isListening = false;
            if (self.alwaysListen && !self.isSpeaking) {
                setTimeout(function () {
                    if (self.alwaysListen && !self.isSpeaking) self.startListening();
                }, 300);
            }
            if (!self.alwaysListen && !self.isPushToTalk) {
                self._stopVisualizer();
            }
            document.dispatchEvent(new CustomEvent('ai-speech-end'));
        };

        this.recognition.onerror = function (event) {
            if (event.error === 'no-speech' || event.error === 'aborted') {
                // Silently ignore these common non-errors
            } else {
                console.warn('Speech recognition error:', event.error);
            }
            self.isListening = false;
            if (!self.alwaysListen) {
                self._stopVisualizer();
            }
            document.dispatchEvent(new CustomEvent('ai-speech-end'));
            if (event.error === 'not-allowed') {
                document.dispatchEvent(new CustomEvent('ai-speech-denied'));
            }
        };
    };

    // --- Audio Visualizer via Web Audio API ---
    SpeechManager.prototype._initAudio = function () {
        var self = this;
        if (this.audioCtx) return Promise.resolve(); // already initialized

        return navigator.mediaDevices.getUserMedia({ audio: true }).then(function (stream) {
            self.micStream = stream;
            self.audioCtx = new (window.AudioContext || window.webkitAudioContext)();
            self.analyser = self.audioCtx.createAnalyser();
            self.analyser.fftSize = 64;
            self.analyser.smoothingTimeConstant = 0.75;
            self.audioData = new Uint8Array(self.analyser.frequencyBinCount);

            var source = self.audioCtx.createMediaStreamSource(stream);
            source.connect(self.analyser);
            // Don't connect to destination — we don't want to hear mic feedback
        }).catch(function (err) {
            console.warn('Could not access microphone for visualizer:', err);
        });
    };

    SpeechManager.prototype._startVisualizer = function () {
        var self = this;

        this._initAudio().then(function () {
            if (!self.analyser) return;
            document.dispatchEvent(new CustomEvent('ai-viz-start'));

            function tick() {
                if (!self.isListening && !self.alwaysListen) {
                    self._stopVisualizer();
                    return;
                }
                self.analyser.getByteFrequencyData(self.audioData);
                if (self.onAudioData) self.onAudioData(self.audioData);
                self.vizAnimFrame = requestAnimationFrame(tick);
            }
            tick();
        });
    };

    SpeechManager.prototype._stopVisualizer = function () {
        if (this.vizAnimFrame) {
            cancelAnimationFrame(this.vizAnimFrame);
            this.vizAnimFrame = null;
        }
        document.dispatchEvent(new CustomEvent('ai-viz-stop'));
    };

    SpeechManager.prototype.startListening = function () {
        if (!this.supported || this.isListening) return;
        try {
            this.recognition.start();
            this.isListening = true;
            this._startVisualizer();
            document.dispatchEvent(new CustomEvent('ai-speech-start'));
        } catch (e) {
            console.warn('Speech start error:', e);
        }
    };

    SpeechManager.prototype.stopListening = function () {
        if (!this.supported || !this.isListening) return;
        try { this.recognition.stop(); } catch (e) { /* ignore */ }
        this.isListening = false;
        this._stopVisualizer();
    };

    SpeechManager.prototype.toggleAlwaysListen = function () {
        this.alwaysListen = !this.alwaysListen;
        if (this.alwaysListen) {
            this.recognition.continuous = true;
            this.startListening();
        } else {
            this.recognition.continuous = false;
            this.stopListening();
        }
        return this.alwaysListen;
    };

    SpeechManager.prototype.speak = function (text) {
        if (!this.synthesis) return;
        this.synthesis.cancel();
        var self = this;

        this.isSpeaking = true;
        var wasListening = this.alwaysListen;
        if (wasListening) {
            this.recognition.continuous = false;
            this.stopListening();
        }

        var utterance = new SpeechSynthesisUtterance(text);
        utterance.rate = 1.0;
        utterance.pitch = 1.1;
        utterance.volume = 0.8;

        // Pick a female voice
        var voices = this.synthesis.getVoices();
        var preferred = null;
        for (var i = 0; i < voices.length; i++) {
            var vName = voices[i].name.toLowerCase();
            if (vName.indexOf('zira') !== -1 || vName.indexOf('hazel') !== -1 ||
                vName.indexOf('susan') !== -1 || vName.indexOf('jenny') !== -1 ||
                vName.indexOf('aria') !== -1 || vName.indexOf('female') !== -1 ||
                vName.indexOf('samantha') !== -1 || vName.indexOf('karen') !== -1 ||
                vName.indexOf('moira') !== -1 || vName.indexOf('fiona') !== -1) {
                preferred = voices[i];
                break;
            }
        }
        if (!preferred) {
            for (var j = 0; j < voices.length; j++) {
                if (voices[j].lang.indexOf('en') === 0 && voices[j].name.toLowerCase().indexOf('female') !== -1) {
                    preferred = voices[j];
                    break;
                }
            }
        }
        if (preferred) utterance.voice = preferred;

        utterance.onend = function () {
            self.isSpeaking = false;
            if (wasListening) {
                setTimeout(function () {
                    self.alwaysListen = true;
                    self.recognition.continuous = true;
                    self.startListening();
                }, 500);
            }
        };

        utterance.onerror = function () {
            self.isSpeaking = false;
            if (wasListening) {
                setTimeout(function () {
                    self.alwaysListen = true;
                    self.recognition.continuous = true;
                    self.startListening();
                }, 500);
            }
        };

        this.synthesis.speak(utterance);
    };

    SpeechManager.prototype.stopSpeaking = function () {
        this.isSpeaking = false;
        if (this.synthesis) this.synthesis.cancel();
    };

    // ------------------------------------------
    // UIController: manages the widget DOM
    // ------------------------------------------
    function UIController(registry, context) {
        this.registry = registry;
        this.context = context;
        this.isOpen = false;
        this.speechOutput = true;
        this.aiMode = false;
        try { this.aiMode = sessionStorage.getItem('aiAssistantAIMode') === '1'; } catch (e) {}
        this.messagesEl = null;
        this.inputEl = null;
        this.panelEl = null;
        this.vizEl = null;
        this.vizBars = [];
        this.vizLabel = null;
        this._idleTimer = null;
        this._tipIndex = 0;
        this._chatHistory = [];

        // Build the processing pipeline (CNN brain)
        this._pipeline = new Pipeline(false);
        this._pipeline
            .addNode(createPreprocessingNode())
            .addNode(createClassificationNode())
            .addNode(createEntityExtractionNode())
            .addNode(createContextResolutionNode())
            .addNode(createRoleGateNode())
            .addNode(createValidationNode())
            .addNode(createExecutionNode())
            .addNode(createResponseFormattingNode());

        var self = this;
        this.speech = new SpeechManager(
            this._onSpeechResult.bind(this),
            this._onSpeechInterim.bind(this)
        );

        // Hook up audio data callback for visualizer
        this.speech.onAudioData = function (data) {
            self._renderVizBars(data);
        };

        this._bindEvents();
        this._restoreOrWelcome();
        this._restoreListenState();
    }

    UIController.prototype._bindEvents = function () {
        var self = this;

        // Toggle button
        var toggleBtn = document.getElementById('aiAssistantToggle');
        if (toggleBtn) {
            toggleBtn.addEventListener('click', function () { self.toggle(); });
        }

        // Close button
        var closeBtn = document.getElementById('aiAssistantClose');
        if (closeBtn) {
            closeBtn.addEventListener('click', function () { self.close(); });
        }

        // DOM references
        this.panelEl = document.getElementById('aiAssistantPanel');
        this.messagesEl = document.getElementById('aiAssistantMessages');
        this.inputEl = document.getElementById('aiAssistantInput');
        this.vizEl = document.getElementById('aiVoiceVisualizer');
        this.vizLabel = this.vizEl ? this.vizEl.querySelector('.ai-viz-label') : null;

        // Collect visualizer bar elements
        if (this.vizEl) {
            var bars = this.vizEl.querySelectorAll('.ai-viz-bars span');
            for (var b = 0; b < bars.length; b++) {
                this.vizBars.push(bars[b]);
            }
        }

        // Text input - Enter to send
        if (this.inputEl) {
            this.inputEl.addEventListener('keydown', function (e) {
                if (e.key === 'Enter' && !e.shiftKey) {
                    e.preventDefault();
                    self._submitInput();
                }
            });
        }

        // Push-to-talk button
        var micBtn = document.getElementById('aiMicBtn');
        if (micBtn) {
            if (!this.speech.supported) {
                micBtn.classList.add('unsupported');
                micBtn.title = 'Speech not supported in this browser';
            } else {
                micBtn.addEventListener('mousedown', function () {
                    self.speech.isPushToTalk = true;
                    self.speech.startListening();
                    micBtn.classList.add('recording');
                });
                micBtn.addEventListener('mouseup', function () {
                    self.speech.isPushToTalk = false;
                    self.speech.stopListening();
                    micBtn.classList.remove('recording');
                });
                micBtn.addEventListener('mouseleave', function () {
                    if (self.speech.isPushToTalk) {
                        self.speech.isPushToTalk = false;
                        self.speech.stopListening();
                        micBtn.classList.remove('recording');
                    }
                });
                micBtn.addEventListener('touchstart', function (e) {
                    e.preventDefault();
                    self.speech.isPushToTalk = true;
                    self.speech.startListening();
                    micBtn.classList.add('recording');
                });
                micBtn.addEventListener('touchend', function (e) {
                    e.preventDefault();
                    self.speech.isPushToTalk = false;
                    self.speech.stopListening();
                    micBtn.classList.remove('recording');
                });
            }
        }

        // Always-listen toggle
        var listenBtn = document.getElementById('aiListenBtn');
        if (listenBtn) {
            if (!this.speech.supported) {
                listenBtn.classList.add('unsupported');
                listenBtn.title = 'Speech not supported in this browser';
            } else {
                listenBtn.addEventListener('click', function () {
                    var active = self.speech.toggleAlwaysListen();
                    listenBtn.classList.toggle('active', active);
                    listenBtn.title = active ? 'Continuous listening ON (click to stop)' : 'Continuous listening OFF';
                    try { sessionStorage.setItem('aiAssistantListen', active ? '1' : '0'); } catch (e) {}
                });
            }
        }

        // Speech output toggle
        var speakBtn = document.getElementById('aiSpeakBtn');
        if (speakBtn) {
            speakBtn.addEventListener('click', function () {
                self.speechOutput = !self.speechOutput;
                speakBtn.classList.toggle('active', self.speechOutput);
                speakBtn.title = self.speechOutput ? 'Voice output ON' : 'Voice output OFF';
                if (!self.speechOutput) self.speech.stopSpeaking();
            });
        }

        // AI Mode toggle
        var modeBtn = document.getElementById('aiModeToggle');
        if (modeBtn) {
            if (self.aiMode) modeBtn.classList.add('active');
            modeBtn.title = self.aiMode ? 'AI mode ON (click for pattern mode)' : 'Pattern mode (click for AI mode)';
            modeBtn.addEventListener('click', function () {
                self.aiMode = !self.aiMode;
                modeBtn.classList.toggle('active', self.aiMode);
                modeBtn.title = self.aiMode ? 'AI mode ON (click for pattern mode)' : 'Pattern mode (click for AI mode)';
                try { sessionStorage.setItem('aiAssistantAIMode', self.aiMode ? '1' : '0'); } catch (e) {}
                var modeText = self.aiMode ? 'AI mode activated. I\'ll use the language model now.' : 'Switched to pattern mode. Faster responses.';
                self._addMessage('assistant', '<em style="color:#8a8a8a;font-size:0.8rem;">' + modeText + '</em>');
                if (self.speechOutput) self.speech.speak(modeText);
            });
        }

        // Keyboard shortcut: Ctrl+/
        document.addEventListener('keydown', function (e) {
            if ((e.ctrlKey || e.metaKey) && e.key === '/') {
                e.preventDefault();
                self.toggle();
            }
        });

        // Escape to close
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && self.isOpen) {
                var searchContainer = document.getElementById('searchContainer');
                if (searchContainer && searchContainer.classList.contains('show')) return;
                self.close();
            }
        });

        // Speech UI events
        document.addEventListener('ai-speech-end', function () {
            if (micBtn && !self.speech.isPushToTalk) micBtn.classList.remove('recording');
        });

        // Visualizer show/hide events
        document.addEventListener('ai-viz-start', function () {
            if (self.vizEl) self.vizEl.classList.add('active');
            if (self.vizLabel) self.vizLabel.textContent = 'Listening...';
        });

        document.addEventListener('ai-viz-stop', function () {
            if (self.vizEl) self.vizEl.classList.remove('active');
            // Reset bar heights
            for (var i = 0; i < self.vizBars.length; i++) {
                self.vizBars[i].style.height = '3px';
            }
        });
    };

    // --- Visualizer rendering ---
    UIController.prototype._renderVizBars = function (audioData) {
        if (!this.vizBars.length || !audioData.length) return;

        var barCount = this.vizBars.length;
        var binCount = audioData.length;
        var step = Math.max(1, Math.floor(binCount / barCount));

        for (var i = 0; i < barCount; i++) {
            var idx = Math.min(i * step, binCount - 1);
            var value = audioData[idx];
            // Map 0-255 to 3px-38px height
            var height = Math.max(3, (value / 255) * 38);
            this.vizBars[i].style.height = height + 'px';
        }
    };

    UIController.prototype.toggle = function () {
        if (this.isOpen) this.close();
        else this.open();
    };

    UIController.prototype.open = function () {
        if (this.panelEl) {
            this.panelEl.classList.add('show');
            this.isOpen = true;
            var input = this.inputEl;
            if (input) setTimeout(function () { input.focus(); }, 150);
            // On mobile, hide chat widget
            if (window.innerWidth <= 768) {
                var chatWidget = document.querySelector('.chat-widget');
                if (chatWidget) chatWidget.style.display = 'none';
            }
        }
    };

    UIController.prototype.close = function () {
        if (this.panelEl) {
            this.panelEl.classList.remove('show');
            this.isOpen = false;
            this._clearIdleTimer();
            this.speech.stopSpeaking();
            if (this.speech.alwaysListen) {
                this.speech.alwaysListen = false;
                this.speech.stopListening();
                var listenBtn = document.getElementById('aiListenBtn');
                if (listenBtn) listenBtn.classList.remove('active');
                try { sessionStorage.setItem('aiAssistantListen', '0'); } catch (e) {}
            }
            // On mobile, restore chat widget
            if (window.innerWidth <= 768) {
                var chatWidget = document.querySelector('.chat-widget');
                if (chatWidget) chatWidget.style.display = '';
            }
        }
    };

    UIController.STORAGE_KEY = 'aiAssistantChat';

    UIController.prototype._restoreOrWelcome = function () {
        try {
            var saved = sessionStorage.getItem(UIController.STORAGE_KEY);
            if (saved) {
                var messages = JSON.parse(saved);
                if (messages && messages.length > 0) {
                    for (var i = 0; i < messages.length; i++) {
                        var div = document.createElement('div');
                        div.className = (messages[i].role === 'user') ? 'ai-msg-user' : 'ai-msg';
                        div.innerHTML = messages[i].content;
                        this.messagesEl.appendChild(div);
                    }
                    this.messagesEl.scrollTop = this.messagesEl.scrollHeight;
                    return;
                }
            }
        } catch (e) { /* ignore storage errors */ }

        // No saved messages — show welcome
        var name = this.context.employeeName || 'there';
        this._addMessage('assistant',
            'Hi ' + name + '! I\'m your WorkTree assistant. Type or speak a command, or say <strong>"help"</strong> to see what I can do.'
        );
    };

    UIController.prototype._saveChat = function () {
        try {
            var msgs = [];
            var children = this.messagesEl.children;
            for (var i = 0; i < children.length; i++) {
                var el = children[i];
                // Skip loading dots
                if (el.classList.contains('ai-loading')) continue;
                msgs.push({
                    role: el.classList.contains('ai-msg-user') ? 'user' : 'assistant',
                    content: el.innerHTML
                });
            }
            // Keep last 50 messages max to avoid storage bloat
            if (msgs.length > 50) msgs = msgs.slice(msgs.length - 50);
            sessionStorage.setItem(UIController.STORAGE_KEY, JSON.stringify(msgs));
        } catch (e) { /* ignore quota errors */ }
    };

    UIController.prototype.clearChat = function () {
        if (this.messagesEl) this.messagesEl.innerHTML = '';
        this._chatHistory = [];
        try { sessionStorage.removeItem(UIController.STORAGE_KEY); } catch (e) {}
    };

    UIController.prototype._restoreListenState = function () {
        try {
            var listen = sessionStorage.getItem('aiAssistantListen');
            if (listen === '1' && this.speech.supported) {
                var listenBtn = document.getElementById('aiListenBtn');
                var self = this;
                setTimeout(function () {
                    var active = self.speech.toggleAlwaysListen();
                    if (listenBtn) {
                        listenBtn.classList.toggle('active', active);
                        listenBtn.title = active ? 'Continuous listening ON (click to stop)' : 'Continuous listening OFF';
                    }
                    if (active && !self.isOpen) self.open();
                }, 500);
            }
        } catch (e) { /* ignore */ }
    };

    // --- Proactive suggestion system ---
    UIController.TIPS = [
        { text: 'Would you like to see your current task statistics?', hint: 'task summary' },
        { text: 'I can show you your active tasks. Want to see them?', hint: 'show my tasks' },
        { text: 'Want to check your profile and points?', hint: 'my profile' },
        { text: 'Need to find someone? Just say "find" followed by their name.', hint: null },
        { text: 'I can look up full project details including credentials. Try "full details [project name]".', hint: null },
        { text: 'Want to create a new post on Dev Hub?', hint: 'create a post' },
        { text: 'I can tell you the date and time. Just ask!', hint: 'what time is it' },
        { text: 'Need project info? Try "project info" followed by the name.', hint: null }
    ];

    UIController.prototype._startIdleTimer = function () {
        this._clearIdleTimer();
        var self = this;
        this._idleTimer = setTimeout(function () {
            if (!self.isOpen) return;
            self._showProactiveTip();
        }, 12000);
    };

    UIController.prototype._clearIdleTimer = function () {
        if (this._idleTimer) {
            clearTimeout(this._idleTimer);
            this._idleTimer = null;
        }
    };

    UIController.prototype._showProactiveTip = function () {
        var tips = UIController.TIPS;
        if (this._tipIndex >= tips.length) this._tipIndex = 0;
        var tip = tips[this._tipIndex];
        this._tipIndex++;

        var html = '<em style="color:#5a5a5a;">' + tip.text + '</em>';
        if (tip.hint) {
            html += '<br><a class="ai-card-link" style="margin-top:4px;display:inline-block;" '
                + 'onclick="document.getElementById(\'aiAssistantInput\').value=\'' + tip.hint.replace(/'/g, "\\'") + '\';window.aiAssistant._submitInput();">'
                + '&rarr; Yes, show me</a>';
        }

        this._addMessage('assistant', html);
        if (this.speechOutput) {
            this.speech.speak(tip.text);
        }
        // Set next timer for another tip later
        this._startIdleTimer();
    };

    UIController.prototype._onSpeechInterim = function (transcript) {
        // Show live interim text in the input field so user sees what's being heard
        if (this.inputEl && transcript) {
            this.inputEl.value = transcript;
            this.inputEl.style.fontStyle = 'italic';
            this.inputEl.style.color = '#8a8a8a';
        }
        // Update visualizer label with what's being heard
        if (this.vizLabel && transcript) {
            this.vizLabel.textContent = '"' + transcript + '"';
        }
    };

    UIController.prototype._onSpeechResult = function (transcript) {
        // Clear interim styling
        if (this.inputEl) {
            this.inputEl.value = '';
            this.inputEl.style.fontStyle = '';
            this.inputEl.style.color = '';
        }
        if (this.vizLabel) {
            this.vizLabel.textContent = 'Got it!';
        }
        // Guard against empty transcripts
        if (!transcript || !transcript.trim()) return;
        if (!this.isOpen) this.open();
        this._addMessage('user', this._escHtml(transcript));
        this._processInput(transcript);
    };

    UIController.prototype._submitInput = function () {
        var text = this.inputEl.value.trim();
        if (!text) return;
        this.inputEl.value = '';
        this.inputEl.style.fontStyle = '';
        this.inputEl.style.color = '';
        this._addMessage('user', this._escHtml(text));
        this._processInput(text);
    };

    UIController.prototype._processInput = function (input) {
        var self = this;
        this._clearIdleTimer();
        var loadingEl = this._addLoading();

        this._pipeline.process(
            input,
            this._chatHistory,
            this.context,
            this.aiMode,
            this.registry
        ).then(function (ctx) {
            if (loadingEl && loadingEl.parentNode) loadingEl.parentNode.removeChild(loadingEl);

            // Sync aiMode if pipeline changed it (e.g., LLM fallback)
            if (self.aiMode && ctx.mode === 'pattern') {
                self.aiMode = false;
            }

            var response = ctx.response;
            if (!response) return;

            var text = response.html || response.text || '';
            self._addMessage('assistant', text);

            // Track chat history for LLM context (last 6 entries = 3 exchanges)
            self._chatHistory.push({ role: 'user', content: input });
            self._chatHistory.push({ role: 'assistant', content: response.speak || text.replace(/<[^>]*>/g, '') });
            if (self._chatHistory.length > 6) self._chatHistory = self._chatHistory.slice(-6);

            if (self.speechOutput && response.speak) self.speech.speak(response.speak);
            if (response.action) response.action();

            // Debug output
            if (ctx._debugMode) {
                console.log(self._pipeline.getDebugLog(ctx));
            }
        }).catch(function (err) {
            console.error('AI Assistant error:', err);
            if (loadingEl && loadingEl.parentNode) loadingEl.parentNode.removeChild(loadingEl);
            self._addMessage('assistant', 'Something went wrong. Please try again.');
        });
    };

    UIController.prototype._addMessage = function (role, content) {
        var div = document.createElement('div');
        div.className = (role === 'user') ? 'ai-msg-user' : 'ai-msg';
        div.innerHTML = content;
        this.messagesEl.appendChild(div);
        this.messagesEl.scrollTop = this.messagesEl.scrollHeight;
        this._saveChat();
        return div;
    };

    UIController.prototype._addLoading = function () {
        var div = document.createElement('div');
        div.className = 'ai-loading';
        div.innerHTML = '<span></span><span></span><span></span>';
        this.messagesEl.appendChild(div);
        this.messagesEl.scrollTop = this.messagesEl.scrollHeight;
        return div;
    };

    UIController.prototype._escHtml = function (str) {
        if (!str) return '';
        var div = document.createElement('div');
        div.textContent = str;
        return div.innerHTML;
    };

    // ------------------------------------------
    // Export to window
    // ------------------------------------------
    window.AIAssistant = {
        IntentRegistry: IntentRegistry,
        ApiClient: ApiClient,
        SpeechManager: SpeechManager,
        UIController: UIController,
        Pipeline: Pipeline,
        Node: Node
    };

})(window);
