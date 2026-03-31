// Real-time Chat System with SignalR
class ChatSystem {
    constructor() {
        this.connection = null;
        this.currentConversationId = null;
        this.currentUserCode = null;
        this.isTyping = false;
        this.typingTimeout = null;
        this.replyToMessage = null;
        this.messagePollingInterval = null;
        this.unreadCount = 0;
        
        this.init();
    }

    async init() {
        try {
            // Initialize SignalR connection
            await this.initSignalR();
            
            // Setup UI event handlers
            this.setupEventHandlers();
            
            // Load initial data
            await this.loadConversations();
            await this.updateUnreadCount();
            
            // Set user as online
            this.updateOnlineStatus(true);
            
            // Setup periodic updates
            this.setupPeriodicUpdates();
            
            console.log('Chat system initialized successfully');
        } catch (error) {
            console.error('Failed to initialize chat system:', error);
            this.showError('Failed to initialize chat system');
        }
    }

    async initSignalR() {
        try {
            // Check if SignalR is available
            if (typeof signalR === 'undefined') {
                console.warn('SignalR not available, falling back to polling');
                this.startMessagePolling();
                return;
            }
            
            // Initialize SignalR connection
            this.connection = new signalR.HubConnectionBuilder()
                .withUrl("/signalr/chatHub")
                .withAutomaticReconnect()
                .build();

            // Setup event handlers
            this.connection.on("ReceiveMessage", (message) => {
                this.handleNewMessage(message);
            });

            this.connection.on("ReceiveNotification", (notification) => {
                this.handleNotification(notification);
            });

            this.connection.on("UserTyping", (conversationId, userCode, userName) => {
                this.handleUserTyping(conversationId, userCode, userName);
            });

            this.connection.on("UserStoppedTyping", (conversationId, userCode) => {
                this.handleUserStoppedTyping(conversationId, userCode);
            });

            this.connection.on("UserOnline", (userCode) => {
                this.handleUserOnline(userCode);
            });

            this.connection.on("UserOffline", (userCode) => {
                this.handleUserOffline(userCode);
            });

            this.connection.on("MessagesRead", (conversationId, userCode) => {
                this.handleMessagesRead(conversationId, userCode);
            });

            // Start connection
            await this.connection.start();
            console.log('SignalR connected');
        } catch (error) {
            console.error('SignalR connection failed:', error);
            // Fallback to polling if SignalR fails
            this.startMessagePolling();
        }
    }

    setupEventHandlers() {
        // Chat toggle button
        document.getElementById('chatToggle').addEventListener('click', () => {
            this.toggleChatWindow();
        });

        // Chat window controls
        document.getElementById('chatMinimizeBtn').addEventListener('click', () => {
            this.minimizeChatWindow();
        });

        document.getElementById('chatCloseBtn').addEventListener('click', () => {
            this.closeChatWindow();
        });

        // New chat button
        document.getElementById('newChatBtn').addEventListener('click', () => {
            this.showNewChatModal();
        });

        // Close new chat modal
        document.getElementById('closeNewChatModal').addEventListener('click', () => {
            this.hideNewChatModal();
        });

        // Back to conversations
        document.getElementById('backToConversations').addEventListener('click', () => {
            this.showConversationsList();
        });

        // Message input
        const messageInput = document.getElementById('messageInput');
        messageInput.addEventListener('input', () => {
            this.handleMessageInput();
        });

        messageInput.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                this.sendMessage();
            }
        });

        // Send message button
        document.getElementById('sendMessageBtn').addEventListener('click', () => {
            this.sendMessage();
        });

        // Cancel reply
        document.getElementById('cancelReply').addEventListener('click', () => {
            this.cancelReply();
        });

        // Conversation search
        document.getElementById('conversationSearch').addEventListener('input', (e) => {
            this.searchConversations(e.target.value);
        });

        // User search in new chat modal
        document.getElementById('userSearchInput').addEventListener('input', (e) => {
            this.searchUsers(e.target.value);
        });

        // Click outside modal to close
        document.getElementById('newChatModal').addEventListener('click', (e) => {
            if (e.target.id === 'newChatModal') {
                this.hideNewChatModal();
            }
        });

        // Auto-resize message input
        messageInput.addEventListener('input', () => {
            this.autoResizeTextarea(messageInput);
        });

        // Handle window beforeunload to set user offline
        window.addEventListener('beforeunload', () => {
            this.updateOnlineStatus(false);
        });
    }

    toggleChatWindow() {
        const chatWindow = document.getElementById('chatWindow');
        const isVisible = chatWindow.classList.contains('show');
        
        if (isVisible) {
            this.closeChatWindow();
        } else {
            this.openChatWindow();
        }
    }

    openChatWindow() {
        const chatWindow = document.getElementById('chatWindow');
        chatWindow.classList.add('show');
        chatWindow.classList.remove('minimized');
        
        // Load conversations if not loaded
        if (!document.getElementById('conversationsContainer').children.length) {
            this.loadConversations();
        }
    }

    closeChatWindow() {
        const chatWindow = document.getElementById('chatWindow');
        chatWindow.classList.remove('show');
        
        // Leave current conversation group
        if (this.currentConversationId && this.connection) {
            this.connection.invoke("LeaveConversation", this.currentConversationId.toString());
        }
        
        this.showConversationsList();
    }

    minimizeChatWindow() {
        const chatWindow = document.getElementById('chatWindow');
        chatWindow.classList.toggle('minimized');
    }

    async loadConversations() {
        try {
            this.showLoading('conversationsContainer');
            
            const response = await this.makeRequest('ChatService.aspx/GetUserConversations', {});
            
            if (response.success) {
                this.renderConversations(response.conversations);
            } else {
                this.showError('Failed to load conversations');
            }
        } catch (error) {
            console.error('Error loading conversations:', error);
            this.showError('Failed to load conversations');
        }
    }

    renderConversations(conversations) {
        const container = document.getElementById('conversationsContainer');
        
        if (!conversations || conversations.length === 0) {
            container.innerHTML = `
                <div class="chat-empty-state">
                    <i class="bx bx-message-dots"></i>
                    <h4>No Conversations</h4>
                    <p>Start a new conversation to begin chatting</p>
                </div>
            `;
            return;
        }

        container.innerHTML = conversations.map(conv => this.createConversationItem(conv)).join('');
        
        // Add click handlers
        container.querySelectorAll('.conversation-item').forEach(item => {
            item.addEventListener('click', () => {
                const conversationId = parseInt(item.dataset.conversationId);
                this.openConversation(conversationId);
            });
        });
    }

    createConversationItem(conversation) {
        const timeAgo = this.getTimeAgo(conversation.lastMessageDate);
        const unreadBadge = conversation.unreadCount > 0 ? 
            `<div class="conversation-unread">${conversation.unreadCount > 99 ? '99+' : conversation.unreadCount}</div>` : '';
        
        const onlineIndicator = conversation.otherUserCode && this.isUserOnline(conversation.otherUserCode) ? 
            '<div class="conversation-online-indicator"></div>' : '';

        return `
            <div class="conversation-item" data-conversation-id="${conversation.conversationId}">
                ${onlineIndicator}
                <div class="conversation-header">
                    <div class="conversation-name">${this.escapeHtml(conversation.displayName)}</div>
                    <div class="conversation-time">${timeAgo}</div>
                </div>
                <div class="conversation-preview">${this.escapeHtml(conversation.lastMessage || 'No messages yet')}</div>
                ${unreadBadge}
            </div>
        `;
    }

    async openConversation(conversationId) {
        try {
            this.currentConversationId = conversationId;
            
            // Join conversation group for real-time updates
            if (this.connection) {
                await this.connection.invoke("JoinConversation", conversationId.toString());
            }
            
            // Mark messages as read
            await this.markMessagesAsRead(conversationId);
            
            // Load messages
            await this.loadMessages(conversationId);
            
            // Show chat messages view
            this.showChatMessages();
            
            // Update conversation header
            this.updateConversationHeader(conversationId);
            
        } catch (error) {
            console.error('Error opening conversation:', error);
            this.showError('Failed to open conversation');
        }
    }

    async loadMessages(conversationId, lastMessageId = null) {
        try {
            const response = await this.makeRequest('ChatService.aspx/GetConversationMessages', {
                conversationId: conversationId,
                pageSize: 50,
                lastMessageId: lastMessageId
            });
            
            if (response.success) {
                this.renderMessages(response.messages, lastMessageId === null);
                this.scrollToBottom();
            } else {
                this.showError('Failed to load messages');
            }
        } catch (error) {
            console.error('Error loading messages:', error);
            this.showError('Failed to load messages');
        }
    }

    renderMessages(messages, clearContainer = true) {
        const container = document.getElementById('messagesContainer');
        
        if (clearContainer) {
            container.innerHTML = '';
        }
        
        if (!messages || messages.length === 0) {
            if (clearContainer) {
                container.innerHTML = `
                    <div class="chat-empty-state">
                        <i class="bx bx-message"></i>
                        <h4>No Messages</h4>
                        <p>Start the conversation by sending a message</p>
                    </div>
                `;
            }
            return;
        }

        // Reverse messages to show oldest first
        const reversedMessages = [...messages].reverse();
        
        reversedMessages.forEach(message => {
            const messageElement = this.createMessageElement(message);
            if (clearContainer) {
                container.appendChild(messageElement);
            } else {
                container.insertBefore(messageElement, container.firstChild);
            }
        });
    }

    createMessageElement(message) {
        const messageDiv = document.createElement('div');
        const isSent = message.senderCode === this.getCurrentUserCode();
        const timeStr = this.formatMessageTime(message.sentDate);
        
        messageDiv.className = `message-bubble ${isSent ? 'sent' : 'received'}`;
        messageDiv.dataset.messageId = message.messageId;
        
        let senderInfo = '';
        if (!isSent) {
            senderInfo = `<div class="message-sender">${this.escapeHtml(message.senderName)}</div>`;
        }
        
        let replyInfo = '';
        if (message.replyToMessageId) {
            replyInfo = `
                <div class="message-reply">
                    <strong>${this.escapeHtml(message.replyToSender)}</strong>
                    <p>${this.escapeHtml(message.replyToMessage)}</p>
                </div>
            `;
        }
        
        messageDiv.innerHTML = `
            <div class="message-content">
                ${senderInfo}
                ${replyInfo}
                <div class="message-text">${this.escapeHtml(message.messageText)}</div>
                <div class="message-time">${timeStr}</div>
            </div>
        `;
        
        // Add double-click to reply
        messageDiv.addEventListener('dblclick', () => {
            this.setReplyToMessage(message);
        });
        
        return messageDiv;
    }

    async sendMessage() {
        const messageInput = document.getElementById('messageInput');
        const messageText = messageInput.value.trim();
        
        if (!messageText || !this.currentConversationId) {
            return;
        }
        
        try {
            const sendBtn = document.getElementById('sendMessageBtn');
            sendBtn.disabled = true;
            
            const requestData = {
                conversationId: this.currentConversationId,
                messageText: messageText,
                messageType: 1,
                replyToMessageId: this.replyToMessage ? this.replyToMessage.messageId : null
            };
            
            // Send via SignalR if available, otherwise use AJAX
            if (this.connection && this.connection.state === signalR.HubConnectionState.Connected) {
                await this.connection.invoke("SendMessage", 
                    requestData.conversationId, 
                    requestData.messageText, 
                    requestData.messageType, 
                    requestData.replyToMessageId
                );
            } else {
                const response = await this.makeRequest('ChatService.aspx/SendMessage', requestData);
                if (response.success) {
                    // Add message to UI immediately for better UX
                    this.addMessageToUI({
                        messageId: response.messageId,
                        conversationId: this.currentConversationId,
                        senderCode: response.senderCode,
                        senderName: response.senderName,
                        messageText: messageText,
                        sentDate: response.sentDate,
                        replyToMessageId: requestData.replyToMessageId
                    });
                }
            }
            
            // Clear input and reset state
            messageInput.value = '';
            this.autoResizeTextarea(messageInput);
            this.cancelReply();
            this.stopTyping();
            
            // Update send button state
            sendBtn.disabled = true;
            
        } catch (error) {
            console.error('Error sending message:', error);
            this.showError('Failed to send message');
        }
    }

    addMessageToUI(message) {
        const container = document.getElementById('messagesContainer');
        const messageElement = this.createMessageElement(message);
        container.appendChild(messageElement);
        this.scrollToBottom();
        
        // Update conversation list
        this.updateConversationPreview(message.conversationId, message.messageText);
    }

    handleNewMessage(message) {
        // Add message to UI if it's for the current conversation
        if (message.conversationId === this.currentConversationId) {
            this.addMessageToUI(message);
            
            // Mark as read if chat is open and visible
            if (document.getElementById('chatWindow').classList.contains('show')) {
                this.markMessagesAsRead(message.conversationId);
            }
        } else {
            // Update unread count and conversation list
            this.updateUnreadCount();
            this.loadConversations();
        }
        
        // Show notification if chat is closed or minimized
        if (!document.getElementById('chatWindow').classList.contains('show') || 
            document.getElementById('chatWindow').classList.contains('minimized')) {
            this.showNotification(message);
        }
    }

    handleNotification(notification) {
        this.updateUnreadCount();
        
        // Show browser notification if permitted
        if (Notification.permission === 'granted') {
            new Notification(`New message from ${notification.senderName}`, {
                body: notification.messagePreview,
                icon: '/favicon.ico'
            });
        }
    }

    handleUserTyping(conversationId, userCode, userName) {
        if (conversationId === this.currentConversationId && userCode !== this.getCurrentUserCode()) {
            this.showTypingIndicator(userName);
        }
    }

    handleUserStoppedTyping(conversationId, userCode) {
        if (conversationId === this.currentConversationId && userCode !== this.getCurrentUserCode()) {
            this.hideTypingIndicator();
        }
    }

    showTypingIndicator(userName) {
        const indicator = document.getElementById('typingIndicator');
        const text = document.getElementById('typingText');
        text.textContent = `${userName} is typing...`;
        indicator.classList.add('show');
    }

    hideTypingIndicator() {
        const indicator = document.getElementById('typingIndicator');
        indicator.classList.remove('show');
    }

    handleMessageInput() {
        const messageInput = document.getElementById('messageInput');
        const sendBtn = document.getElementById('sendMessageBtn');
        
        // Update send button state
        sendBtn.disabled = !messageInput.value.trim();
        
        // Handle typing indicator
        if (!this.isTyping) {
            this.isTyping = true;
            this.startTyping();
        }
        
        // Reset typing timeout
        clearTimeout(this.typingTimeout);
        this.typingTimeout = setTimeout(() => {
            this.isTyping = false;
            this.stopTyping();
        }, 1000);
    }

    startTyping() {
        if (this.connection && this.currentConversationId) {
            this.connection.invoke("StartTyping", this.currentConversationId);
        }
    }

    stopTyping() {
        if (this.connection && this.currentConversationId) {
            this.connection.invoke("StopTyping", this.currentConversationId);
        }
    }

    setReplyToMessage(message) {
        this.replyToMessage = message;
        
        const replyPreview = document.getElementById('replyPreview');
        const replyContent = replyPreview.querySelector('.reply-content');
        
        replyContent.querySelector('.reply-sender').textContent = message.senderName;
        replyContent.querySelector('.reply-message').textContent = message.messageText;
        
        replyPreview.classList.add('show');
        
        // Focus message input
        document.getElementById('messageInput').focus();
    }

    cancelReply() {
        this.replyToMessage = null;
        document.getElementById('replyPreview').classList.remove('show');
    }

    async markMessagesAsRead(conversationId) {
        try {
            // Mark via SignalR if available
            if (this.connection && this.connection.state === signalR.HubConnectionState.Connected) {
                await this.connection.invoke("MarkMessagesAsRead", conversationId);
            } else {
                await this.makeRequest('ChatService.aspx/MarkMessagesAsRead', {
                    conversationId: conversationId
                });
            }
            
            // Update UI
            this.updateConversationUnreadCount(conversationId, 0);
            this.updateUnreadCount();
            
        } catch (error) {
            console.error('Error marking messages as read:', error);
        }
    }

    showConversationsList() {
        document.getElementById('conversationsList').classList.remove('hidden');
        document.getElementById('chatMessages').classList.remove('show');
        document.getElementById('chatHeaderText').textContent = 'Messages';
    }

    showChatMessages() {
        document.getElementById('conversationsList').classList.add('hidden');
        document.getElementById('chatMessages').classList.add('show');
    }

    updateConversationHeader(conversationId) {
        const conversationItem = document.querySelector(`[data-conversation-id="${conversationId}"]`);
        if (conversationItem) {
            const name = conversationItem.querySelector('.conversation-name').textContent;
            document.getElementById('chatRecipientName').textContent = name;
            document.getElementById('chatHeaderText').textContent = name;
            
            // Update online status if it's a direct conversation
            // This would need additional logic to determine if user is online
        }
    }

    async showNewChatModal() {
        document.getElementById('newChatModal').classList.add('show');
        await this.loadAvailableUsers();
    }

    hideNewChatModal() {
        document.getElementById('newChatModal').classList.remove('show');
        document.getElementById('userSearchInput').value = '';
    }

    async loadAvailableUsers() {
        try {
            this.showLoading('availableUsers');
            
            const response = await this.makeRequest('ChatService.aspx/GetAvailableUsers', {});
            
            if (response.success) {
                this.renderAvailableUsers(response.users);
            } else {
                this.showError('Failed to load users');
            }
        } catch (error) {
            console.error('Error loading users:', error);
            this.showError('Failed to load users');
        }
    }

    renderAvailableUsers(users) {
        const container = document.getElementById('availableUsers');
        
        if (!users || users.length === 0) {
            container.innerHTML = `
                <div class="chat-empty-state">
                    <i class="bx bx-user"></i>
                    <h4>No Users Found</h4>
                    <p>No other users available for chat</p>
                </div>
            `;
            return;
        }

        container.innerHTML = users.map(user => this.createUserItem(user)).join('');
        
        // Add click handlers
        container.querySelectorAll('.user-item').forEach(item => {
            item.addEventListener('click', async () => {
                const userCode = item.dataset.userCode;
                await this.startDirectConversation(userCode);
            });
        });
    }

    createUserItem(user) {
        const initials = user.userName.split(' ').map(n => n[0]).join('').toUpperCase();
        const onlineStatus = user.isOnline ? 'online' : 'offline';
        const onlineIndicator = user.isOnline ? '<div class="user-online-indicator"></div>' : '';
        
        return `
            <div class="user-item" data-user-code="${user.userCode}">
                <div class="user-info">
                    <div class="user-avatar">${initials}</div>
                    <div class="user-details">
                        <div class="user-name">${this.escapeHtml(user.userName)}</div>
                        <div class="user-status ${onlineStatus}">${user.isOnline ? 'Online' : 'Offline'}</div>
                    </div>
                </div>
                ${onlineIndicator}
            </div>
        `;
    }

    async startDirectConversation(otherUserCode) {
        try {
            const response = await this.makeRequest('ChatService.aspx/GetOrCreateDirectConversation', {
                otherUserCode: otherUserCode
            });
            
            if (response.success) {
                this.hideNewChatModal();
                await this.loadConversations();
                await this.openConversation(response.conversationId);
            } else {
                this.showError('Failed to start conversation');
            }
        } catch (error) {
            console.error('Error starting conversation:', error);
            this.showError('Failed to start conversation');
        }
    }

    async updateUnreadCount() {
        try {
            const response = await this.makeRequest('ChatService.aspx/GetUnreadMessageCount', {});
            
            if (response.success) {
                this.unreadCount = response.unreadCount;
                this.updateUnreadBadge();
            }
        } catch (error) {
            console.error('Error updating unread count:', error);
        }
    }

    updateUnreadBadge() {
        const badge = document.getElementById('chatUnreadBadge');
        
        if (this.unreadCount > 0) {
            badge.textContent = this.unreadCount > 99 ? '99+' : this.unreadCount;
            badge.classList.add('show');
        } else {
            badge.classList.remove('show');
        }
    }

    updateOnlineStatus(isOnline) {
        this.makeRequest('ChatService.aspx/UpdateOnlineStatus', { isOnline: isOnline })
            .catch(error => console.error('Error updating online status:', error));
    }

    // Utility methods
    async makeRequest(url, data) {
        const response = await fetch(url, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(data)
        });
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const result = await response.json();
        return result.d || result;
    }

    showLoading(containerId) {
        const container = document.getElementById(containerId);
        container.innerHTML = `
            <div class="chat-loading">
                <div class="chat-loading-spinner"></div>
                Loading...
            </div>
        `;
    }

    showError(message) {
        console.error(message);
        // You could show a toast notification here
    }

    showNotification(message) {
        // Simple notification - you could enhance this
        if (Notification.permission === 'granted') {
            new Notification(`New message from ${message.senderName}`, {
                body: message.messageText.substring(0, 100),
                icon: '/favicon.ico'
            });
        }
    }

    escapeHtml(text) {
        if (!text) return '';
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }

    getTimeAgo(dateString) {
        if (!dateString) return '';
        
        const date = new Date(dateString);
        const now = new Date();
        const diffMs = now - date;
        const diffMins = Math.floor(diffMs / 60000);
        const diffHours = Math.floor(diffMins / 60);
        const diffDays = Math.floor(diffHours / 24);
        
        if (diffMins < 1) return 'Just now';
        if (diffMins < 60) return `${diffMins}m ago`;
        if (diffHours < 24) return `${diffHours}h ago`;
        if (diffDays < 7) return `${diffDays}d ago`;
        
        return date.toLocaleDateString();
    }

    formatMessageTime(dateString) {
        if (!dateString) return '';
        
        const date = new Date(dateString);
        const now = new Date();
        const isToday = date.toDateString() === now.toDateString();
        
        if (isToday) {
            return date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
        } else {
            return date.toLocaleDateString([], { month: 'short', day: 'numeric' });
        }
    }

    getCurrentUserCode() {
        // This should be set from the server-side user context
        return this.currentUserCode;
    }

    scrollToBottom() {
        const container = document.getElementById('messagesContainer');
        container.scrollTop = container.scrollHeight;
    }

    autoResizeTextarea(textarea) {
        textarea.style.height = 'auto';
        textarea.style.height = Math.min(textarea.scrollHeight, 100) + 'px';
    }

    searchConversations(query) {
        const items = document.querySelectorAll('.conversation-item');
        items.forEach(item => {
            const name = item.querySelector('.conversation-name').textContent.toLowerCase();
            const preview = item.querySelector('.conversation-preview').textContent.toLowerCase();
            const matches = name.includes(query.toLowerCase()) || preview.includes(query.toLowerCase());
            item.style.display = matches ? 'block' : 'none';
        });
    }

    searchUsers(query) {
        const items = document.querySelectorAll('.user-item');
        items.forEach(item => {
            const name = item.querySelector('.user-name').textContent.toLowerCase();
            const matches = name.includes(query.toLowerCase());
            item.style.display = matches ? 'block' : 'none';
        });
    }

    setupPeriodicUpdates() {
        // Update unread count every 30 seconds
        setInterval(() => {
            this.updateUnreadCount();
        }, 30000);
        
        // Refresh conversations every 5 minutes
        setInterval(() => {
            if (document.getElementById('conversationsList').classList.contains('hidden') === false) {
                this.loadConversations();
            }
        }, 300000);
    }

    startMessagePolling() {
        // Fallback polling if SignalR fails
        this.messagePollingInterval = setInterval(() => {
            if (this.currentConversationId) {
                // Poll for new messages
                this.loadMessages(this.currentConversationId);
            }
            this.updateUnreadCount();
        }, 5000);
    }

    isUserOnline(userCode) {
        // This would need to be tracked from SignalR events
        return false; // Placeholder
    }

    updateConversationPreview(conversationId, lastMessage) {
        const item = document.querySelector(`[data-conversation-id="${conversationId}"]`);
        if (item) {
            const preview = item.querySelector('.conversation-preview');
            if (preview) {
                preview.textContent = lastMessage;
            }
        }
    }

    updateConversationUnreadCount(conversationId, count) {
        const item = document.querySelector(`[data-conversation-id="${conversationId}"]`);
        if (item) {
            const badge = item.querySelector('.conversation-unread');
            if (count > 0) {
                if (badge) {
                    badge.textContent = count > 99 ? '99+' : count;
                } else {
                    const newBadge = document.createElement('div');
                    newBadge.className = 'conversation-unread';
                    newBadge.textContent = count > 99 ? '99+' : count;
                    item.appendChild(newBadge);
                }
            } else if (badge) {
                badge.remove();
            }
        }
    }

    handleUserOnline(userCode) {
        // Update UI to show user is online
        this.updateUserOnlineStatus(userCode, true);
    }

    handleUserOffline(userCode) {
        // Update UI to show user is offline
        this.updateUserOnlineStatus(userCode, false);
    }

    updateUserOnlineStatus(userCode, isOnline) {
        // Update conversation list indicators
        const conversations = document.querySelectorAll('.conversation-item');
        conversations.forEach(item => {
            // This would need conversation metadata to match user codes
            // For now, just update based on available data
        });
        
        // Update user list in new chat modal
        const userItems = document.querySelectorAll('.user-item');
        userItems.forEach(item => {
            if (item.dataset.userCode === userCode) {
                const status = item.querySelector('.user-status');
                const indicator = item.querySelector('.user-online-indicator');
                
                if (status) {
                    status.textContent = isOnline ? 'Online' : 'Offline';
                    status.className = `user-status ${isOnline ? 'online' : 'offline'}`;
                }
                
                if (isOnline && !indicator) {
                    const newIndicator = document.createElement('div');
                    newIndicator.className = 'user-online-indicator';
                    item.appendChild(newIndicator);
                } else if (!isOnline && indicator) {
                    indicator.remove();
                }
            }
        });
    }

    handleMessagesRead(conversationId, userCode) {
        // Update UI to show messages have been read
        // This could show read receipts or update message status
        console.log(`Messages read in conversation ${conversationId} by ${userCode}`);
    }
}

// Initialize chat system when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    // Request notification permission
    if ('Notification' in window && Notification.permission === 'default') {
        Notification.requestPermission();
    }
    
    // Initialize chat system
    window.chatSystem = new ChatSystem();
});