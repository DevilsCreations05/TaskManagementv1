// Simple Chat System (No SignalR Dependencies)
class ChatSystem {
    constructor() {
        this.currentConversationId = null;
        this.currentUserCode = null;
        this.messagePollingInterval = null;
        this.replyToMessage = null;
        this.unreadCount = 0;
        this.lastMessageId = null;
        
        this.init();
    }

    async init() {
        try {
            // Get current user code from server-side variable
            if (typeof userCode !== 'undefined') {
                this.currentUserCode = userCode;
                console.log('Current user code:', this.currentUserCode);
            } else {
                console.warn('userCode variable not found - check MasterPage');
            }
            
            // Setup UI event handlers
            this.setupEventHandlers();
            
            // Load initial data
            await this.loadConversations();
            await this.updateUnreadCount();
            
            // Set user as online
            this.updateOnlineStatus(true);
            
            // Setup periodic updates (polling every 5 seconds)
            this.setupPeriodicUpdates();
            
            console.log('Chat system initialized successfully (polling mode)');
        } catch (error) {
            console.error('Failed to initialize chat system:', error);
            this.showError('Failed to initialize chat system: ' + error.message);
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

        // Scroll to bottom button
        document.getElementById('scrollToBottomBtn').addEventListener('click', () => {
            this.scrollToBottom();
        });

        // Clear chat button
        document.getElementById('clearChatBtn').addEventListener('click', () => {
            this.showClearChatConfirmation();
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

        // Add scroll listener to messages container (will be added when messages view is shown)
        this.setupScrollListener();

        // Mobile-specific event handlers
        this.setupMobileHandlers();
    }

    setupMobileHandlers() {
        // Handle orientation changes
        window.addEventListener('orientationchange', () => {
            setTimeout(() => {
                this.scrollToBottom();
                const messageInput = document.getElementById('messageInput');
                if (messageInput && document.activeElement === messageInput) {
                    messageInput.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
                }
            }, 500);
        });

        // Handle viewport resize (keyboard show/hide on mobile)
        let initialViewportHeight = window.innerHeight;
        window.addEventListener('resize', () => {
            const currentHeight = window.innerHeight;
            const heightDifference = initialViewportHeight - currentHeight;
            
            // If height decreased significantly (keyboard opened)
            if (heightDifference > 150 && window.innerWidth <= 768) {
                const chatWindow = document.getElementById('chatWindow');
                if (chatWindow && chatWindow.classList.contains('show')) {
                    // Adjust chat window for keyboard
                    setTimeout(() => {
                        this.scrollToBottom();
                    }, 100);
                }
            }
        });

        // Prevent double-tap zoom on buttons
        document.addEventListener('touchend', (e) => {
            if (e.target.closest('.chat-action-btn, .send-btn, .new-chat-btn, .back-btn')) {
                e.preventDefault();
                e.target.click();
            }
        }, { passive: false });

        // Handle swipe gestures for mobile navigation
        this.setupSwipeGestures();
    }

    setupSwipeGestures() {
        let startX = 0;
        let startY = 0;
        let endX = 0;
        let endY = 0;

        const chatWindow = document.getElementById('chatWindow');
        
        chatWindow.addEventListener('touchstart', (e) => {
            startX = e.touches[0].clientX;
            startY = e.touches[0].clientY;
        }, { passive: true });

        chatWindow.addEventListener('touchend', (e) => {
            endX = e.changedTouches[0].clientX;
            endY = e.changedTouches[0].clientY;
            
            const deltaX = endX - startX;
            const deltaY = endY - startY;
            const minSwipeDistance = 100;
            
            // Only handle horizontal swipes
            if (Math.abs(deltaX) > Math.abs(deltaY) && Math.abs(deltaX) > minSwipeDistance) {
                // Swipe right - go back to conversations (only if in messages view)
                if (deltaX > 0 && document.getElementById('chatMessages').classList.contains('show')) {
                    this.showConversationsList();
                }
            }
        }, { passive: true });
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

        // On mobile, prevent body scroll when chat is open
        if (window.innerWidth <= 768) {
            document.body.style.overflow = 'hidden';
            document.documentElement.style.overflow = 'hidden';
            // Hide AI widget on mobile
            var aiWidget = document.querySelector('.ai-assistant-widget');
            if (aiWidget) aiWidget.style.display = 'none';
        }

        // Load conversations if not loaded
        if (!document.getElementById('conversationsContainer').children.length) {
            this.loadConversations();
        }
    }

    closeChatWindow() {
        const chatWindow = document.getElementById('chatWindow');
        chatWindow.classList.remove('show');

        // Restore body scroll on mobile
        if (window.innerWidth <= 768) {
            document.body.style.overflow = '';
            document.documentElement.style.overflow = '';
            // Restore AI widget on mobile
            var aiWidget = document.querySelector('.ai-assistant-widget');
            if (aiWidget) aiWidget.style.display = '';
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
                console.error('Failed to load conversations:', response.message);
                this.showError(`Failed to load conversations: ${response.message || 'Unknown error'}`);
            }
        } catch (error) {
            console.error('Error loading conversations:', error);
            this.showError(`Failed to load conversations: ${error.message}`);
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
        
        // Show online indicator for direct conversations
        const onlineIndicator = conversation.conversationType === 'Direct' && conversation.isOnline ? 
            '<div class="conversation-online-indicator"></div>' : '';
        
        return `
            <div class="conversation-item" data-conversation-id="${conversation.conversationId}">
                <div class="conversation-avatar">
                    <div class="conversation-avatar-circle">${this.getInitials(conversation.displayName)}</div>
                    ${onlineIndicator}
                </div>
                <div class="conversation-details">
                    <div class="conversation-header">
                        <div class="conversation-name">${this.escapeHtml(conversation.displayName)}</div>
                        <div class="conversation-time">${timeAgo}</div>
                    </div>
                    <div class="conversation-preview">${this.escapeHtml(conversation.lastMessage || 'No messages yet')}</div>
                </div>
                ${unreadBadge}
            </div>
        `;
    }

    async openConversation(conversationId) {
        try {
            this.currentConversationId = conversationId;
            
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
                
                // Store last message ID for polling
                if (response.messages && response.messages.length > 0) {
                    this.lastMessageId = Math.max(...response.messages.map(m => m.messageId));
                }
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
                
                // Update last message ID
                this.lastMessageId = response.messageId;
            } else {
                this.showError('Failed to send message');
            }
            
            // Clear input and reset state
            messageInput.value = '';
            this.autoResizeTextarea(messageInput);
            this.cancelReply();
            
            // Update send button state
            sendBtn.disabled = true;
            
        } catch (error) {
            console.error('Error sending message:', error);
            this.showError('Failed to send message');
        } finally {
            document.getElementById('sendMessageBtn').disabled = false;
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

    handleMessageInput() {
        const messageInput = document.getElementById('messageInput');
        const sendBtn = document.getElementById('sendMessageBtn');
        
        // Update send button state
        sendBtn.disabled = !messageInput.value.trim();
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
            await this.makeRequest('ChatService.aspx/MarkMessagesAsRead', {
                conversationId: conversationId
            });
            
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
        
        // Setup scroll listener when messages view is shown
        this.setupScrollListener();
    }

    setupScrollListener() {
        const messagesContainer = document.getElementById('messagesContainer');
        if (messagesContainer) {
            // Remove existing listener if any
            messagesContainer.removeEventListener('scroll', this.scrollHandler);
            
            // Add new listener
            this.scrollHandler = () => this.checkScrollPosition();
            messagesContainer.addEventListener('scroll', this.scrollHandler);
        }
    }

    updateConversationHeader(conversationId) {
        const conversationItem = document.querySelector(`[data-conversation-id="${conversationId}"]`);
        if (conversationItem) {
            const name = conversationItem.querySelector('.conversation-name').textContent;
            document.getElementById('chatRecipientName').textContent = name;
            document.getElementById('chatHeaderText').textContent = name;
        }
    }

    async showNewChatModal() {
        const modal = document.getElementById('newChatModal');
        modal.classList.add('show');
        
        // On mobile, prevent body scroll when modal is open
        if (window.innerWidth <= 768) {
            document.body.style.overflow = 'hidden';
            document.documentElement.style.overflow = 'hidden';
        }
        
        await this.loadAvailableUsers();
    }

    hideNewChatModal() {
        const modal = document.getElementById('newChatModal');
        modal.classList.remove('show');
        document.getElementById('userSearchInput').value = '';
        
        // Restore body scroll on mobile
        if (window.innerWidth <= 768) {
            document.body.style.overflow = '';
            document.documentElement.style.overflow = '';
        }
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

    // Polling for new messages
    async pollForNewMessages() {
        if (!this.currentConversationId) return;
        
        try {
            const response = await this.makeRequest('ChatService.aspx/GetConversationMessages', {
                conversationId: this.currentConversationId,
                pageSize: 10,
                lastMessageId: this.lastMessageId
            });
            
            if (response.success && response.messages && response.messages.length > 0) {
                // Filter out messages we already have
                const newMessages = response.messages.filter(m => m.messageId > this.lastMessageId);
                
                if (newMessages.length > 0) {
                    // Add new messages to UI
                    newMessages.forEach(message => {
                        this.addMessageToUI(message);
                    });
                    
                    // Update last message ID
                    this.lastMessageId = Math.max(...newMessages.map(m => m.messageId));
                }
            }
        } catch (error) {
            console.error('Error polling for messages:', error);
        }
    }

    setupPeriodicUpdates() {
        // Poll for new messages every 5 seconds
        setInterval(() => {
            this.pollForNewMessages();
        }, 5000);
        
        // Update unread count every 30 seconds
        setInterval(() => {
            this.updateUnreadCount();
        }, 30000);
        
        // Refresh conversations every 2 minutes
        setInterval(() => {
            if (!document.getElementById('conversationsList').classList.contains('hidden')) {
                this.loadConversations();
            }
        }, 120000);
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
        
        // Show error in conversations container if it exists
        const conversationsContainer = document.getElementById('conversationsContainer');
        if (conversationsContainer) {
            conversationsContainer.innerHTML = `
                <div class="chat-empty-state">
                    <i class="bx bx-error"></i>
                    <h4>Error</h4>
                    <p>${message}</p>
                    <button onclick="window.chatSystem.loadConversations()" style="
                        margin-top: 10px; 
                        padding: 8px 16px; 
                        background: var(--chat-primary); 
                        color: white; 
                        border: none; 
                        border-radius: 4px; 
                        cursor: pointer;
                    ">Retry</button>
                </div>
            `;
        }
        
        // Also show toast notification if SweetAlert2 is available
        if (typeof Swal !== 'undefined') {
            Swal.fire({
                title: 'Chat Error',
                text: message,
                icon: 'error',
                toast: true,
                position: 'top-end',
                showConfirmButton: false,
                timer: 5000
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
        if (!dateString || dateString === 'null' || dateString === 'undefined') {
            return 'No date';
        }
        
        try {
            // Handle different date formats that might come from the server
            let date;
            if (typeof dateString === 'string') {
                // Handle .NET JSON date format like "/Date(1751213025970)/"
                if (dateString.includes('/Date(') && dateString.includes(')/')) {
                    const timestamp = parseInt(dateString.match(/\/Date\((\d+)\)\//)[1]);
                    date = new Date(timestamp);
                }
                // Try to parse ISO date
                else if (dateString.includes('T') || dateString.includes('Z')) {
                    date = new Date(dateString);
                } else {
                    // Handle SQL Server datetime format like "2024-01-15 14:30:00"
                    const cleaned = dateString.replace(/\s+/g, ' ').trim();
                    date = new Date(cleaned);
                }
            } else {
                date = new Date(dateString);
            }
            
            // Check if date is valid
            if (isNaN(date.getTime())) {
                console.warn('Invalid date string:', dateString);
                return 'Invalid date';
            }
            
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
        } catch (error) {
            console.error('Error parsing date:', dateString, error);
            return 'Date error';
        }
    }

    formatMessageTime(dateString) {
        if (!dateString || dateString === 'null' || dateString === 'undefined') {
            return '';
        }
        
        try {
            // Handle different date formats that might come from the server
            let date;
            if (typeof dateString === 'string') {
                // Handle .NET JSON date format like "/Date(1751213025970)/"
                if (dateString.includes('/Date(') && dateString.includes(')/')) {
                    const timestamp = parseInt(dateString.match(/\/Date\((\d+)\)\//)[1]);
                    date = new Date(timestamp);
                }
                // Try to parse ISO date
                else if (dateString.includes('T') || dateString.includes('Z')) {
                    date = new Date(dateString);
                } else {
                    // Handle SQL Server datetime format like "2024-01-15 14:30:00"
                    const cleaned = dateString.replace(/\s+/g, ' ').trim();
                    date = new Date(cleaned);
                }
            } else {
                date = new Date(dateString);
            }
            
            // Check if date is valid
            if (isNaN(date.getTime())) {
                console.warn('Invalid message date string:', dateString);
                return 'Invalid time';
            }
            
            const now = new Date();
            const isToday = date.toDateString() === now.toDateString();
            
            if (isToday) {
                return date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
            } else {
                return date.toLocaleDateString([], { month: 'short', day: 'numeric' });
            }
        } catch (error) {
            console.error('Error formatting message time:', dateString, error);
            return 'Time error';
        }
    }

    getCurrentUserCode() {
        return this.currentUserCode;
    }

    scrollToBottom() {
        const container = document.getElementById('messagesContainer');
        if (container) {
            // Smooth scroll to bottom
            container.scrollTo({
                top: container.scrollHeight,
                behavior: 'smooth'
            });
            
            // Hide scroll to bottom button
            this.hideScrollToBottomButton();
        }
    }

    showScrollToBottomButton() {
        const button = document.getElementById('scrollToBottomBtn');
        if (button) {
            button.classList.add('show');
        }
    }

    hideScrollToBottomButton() {
        const button = document.getElementById('scrollToBottomBtn');
        if (button) {
            button.classList.remove('show');
        }
    }

    checkScrollPosition() {
        const container = document.getElementById('messagesContainer');
        if (container) {
            const isNearBottom = container.scrollHeight - container.scrollTop - container.clientHeight < 100;
            
            if (isNearBottom) {
                this.hideScrollToBottomButton();
            } else {
                this.showScrollToBottomButton();
            }
        }
    }

    async showClearChatConfirmation() {
        if (!this.currentConversationId) return;
        
        const result = await Swal.fire({
            title: 'Clear Chat History?',
            text: 'This will permanently delete all messages in this conversation. This action cannot be undone.',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#e74c3c',
            cancelButtonColor: '#6c757d',
            confirmButtonText: 'Yes, Clear Chat',
            cancelButtonText: 'Cancel'
        });

        if (result.isConfirmed) {
            await this.clearChatHistory();
        }
    }

    async clearChatHistory() {
        try {
            const response = await this.makeRequest('ChatService.aspx/ClearChatHistory', {
                conversationId: this.currentConversationId
            });

            if (response.success) {
                // Clear messages from UI
                const container = document.getElementById('messagesContainer');
                container.innerHTML = `
                    <div class="chat-empty-state">
                        <i class="bx bx-message"></i>
                        <h4>Chat Cleared</h4>
                        <p>Start the conversation by sending a message</p>
                    </div>
                `;
                
                // Reset last message ID
                this.lastMessageId = null;
                
                // Update conversation preview
                this.updateConversationPreview(this.currentConversationId, 'Chat history cleared');
                
                Swal.fire({
                    title: 'Chat Cleared!',
                    text: 'All messages have been deleted successfully.',
                    icon: 'success',
                    timer: 2000,
                    showConfirmButton: false
                });
            } else {
                throw new Error(response.message || 'Failed to clear chat');
            }
        } catch (error) {
            console.error('Error clearing chat:', error);
            Swal.fire({
                title: 'Error',
                text: 'Failed to clear chat history. Please try again.',
                icon: 'error'
            });
        }
    }

    autoResizeTextarea(textarea) {
        textarea.style.height = 'auto';
        const maxHeight = window.innerWidth <= 768 ? 120 : 100;
        textarea.style.height = Math.min(textarea.scrollHeight, maxHeight) + 'px';
        
        // On mobile, ensure the input stays visible when keyboard appears
        if (window.innerWidth <= 768) {
            setTimeout(() => {
                textarea.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
            }, 100);
        }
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

    getInitials(name) {
        if (!name) return '?';
        return name.split(' ').map(n => n[0]).join('').toUpperCase().substring(0, 2);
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