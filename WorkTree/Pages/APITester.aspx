<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="APITester.aspx.cs" Inherits="WorkTree.Pages.APITester" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>API Tester</title>
    <link href="../Styles/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="../Libs/fontawesome/css/all.min.css">
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/bootstrap.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/crypto-js@4.1.1/crypto-js.min.js"></script>
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            font-family: 'Arial', sans-serif;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        .card {
            background: rgba(255, 255, 255, 0.95);
            border-radius: 15px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            margin-bottom: 20px;
        }
        .card-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 15px 15px 0 0;
            padding: 15px 20px;
        }
        .form-control, .form-select {
            border-radius: 10px;
            border: 2px solid #e0e0e0;
            transition: all 0.3s ease;
        }
        .form-control:focus, .form-select:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 0.2rem rgba(102, 126, 234, 0.25);
        }
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border: none;
            border-radius: 10px;
            padding: 10px 20px;
            transition: all 0.3s ease;
        }
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.3);
        }
        .token-display {
            background: #f8f9fa;
            border: 2px dashed #667eea;
            border-radius: 10px;
            padding: 15px;
            word-break: break-all;
            font-family: monospace;
        }
        .api-section {
            display: none;
        }
        .api-section.active {
            display: block;
        }
        .response-area {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 15px;
            font-family: monospace;
            white-space: pre-wrap;
            max-height: 400px;
            overflow-y: auto;
        }
        .status-badge {
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }
        .status-success {
            background: #d4edda;
            color: #155724;
        }
        .status-error {
            background: #f8d7da;
            color: #721c24;
        }
        .copy-btn {
            position: absolute;
            top: 10px;
            right: 10px;
            background: #667eea;
            color: white;
            border: none;
            border-radius: 5px;
            padding: 5px 10px;
            cursor: pointer;
            font-size: 12px;
        }
        .copy-btn:hover {
            background: #5a67d8;
        }
        .position-relative {
            position: relative;
        }
        .toast-container {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1055;
        }
        .toast {
            min-width: 300px;
        }
        .toast-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        .toast-header.error {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
        }
        .toast-header.success {
            background: linear-gradient(135deg, #28a745 0%, #218838 100%);
        }
        .toast-header.warning {
            background: linear-gradient(135deg, #ffc107 0%, #e0a800 100%);
            color: #212529;
        }
    </style>
</head>
<body>
    <!-- Toast Container -->
    <div class="toast-container" id="toastContainer">
    </div>
    <div class="container">
        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h3><i class="fas fa-key"></i> API Authentication</h3>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" id="useExistingToken" onchange="toggleAuthMethod()">
                                        <label class="form-check-label" for="useExistingToken">
                                            I already have a bearer token
                                        </label>
                                    </div>
                                </div>
                                
                                <div id="authenticationSection">
                                    <div class="mb-3">
                                        <label for="userID" class="form-label">User ID</label>
                                        <input type="text" class="form-control" id="userID" placeholder="Enter User ID">
                                    </div>
                                    <div class="mb-3">
                                        <label for="password" class="form-label">Password</label>
                                        <input type="password" class="form-control" id="password" placeholder="Enter Password">
                                    </div>
                                    <div class="mb-3">
                                        <label for="deviceId" class="form-label">Device ID</label>
                                        <input type="text" class="form-control" id="deviceId" placeholder="Enter Device ID" value="WEB_DEVICE_001">
                                    </div>
                                    <button type="button" class="btn btn-primary" onclick="authenticate()">
                                        <i class="fas fa-sign-in-alt"></i> Get Token
                                    </button>
                                </div>
                                
                                <div id="manualTokenSection" style="display: none;">
                                    <div class="mb-3">
                                        <label for="manualToken" class="form-label">Bearer Token</label>
                                        <textarea class="form-control" id="manualToken" rows="4" placeholder="Paste your bearer token here..."></textarea>
                                    </div>
                                    <button type="button" class="btn btn-success" onclick="useManualToken()">
                                        <i class="fas fa-check"></i> Use This Token
                                    </button>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label">Bearer Token</label>
                                    <div class="position-relative">
                                        <div class="token-display" id="tokenDisplay">
                                            Token will appear here after authentication
                                        </div>
                                        <button type="button" class="copy-btn" onclick="copyToken()" style="display: none;" id="copyBtn">
                                            <i class="fas fa-copy"></i> Copy
                                        </button>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Status</label>
                                    <div id="authStatus">
                                        <span class="status-badge">Not Authenticated</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row api-section" id="apiSection">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h3><i class="fas fa-cogs"></i> API Testing</h3>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="apiSelect" class="form-label">Select API</label>
                                    <select class="form-select" id="apiSelect" onchange="selectAPI()">
                                        <option value="">Choose an API...</option>
                                        <optgroup label="Journey Plan APIs">
                                            <option value="journeyplan">Today's Journey Plan - Assigned</option>
                                            <option value="journeyplan_unassigned">Today's Journey Plan - Unassigned</option>
                                        </optgroup>
                                        <optgroup label="User & Employee APIs">
                                            <option value="getempbyloginid">Get Employee by Login ID</option>
                                            <option value="selectjobpositionbyempuid">Select Job Position by Emp UID</option>
                                            <option value="selectrolesbyuid">Select Roles by UID</option>
                                        </optgroup>
                                        <optgroup label="Organization APIs">
                                            <option value="getorgcurrencylist">Get Org Currency List</option>
                                            <option value="getorghierarchy">Get Org Hierarchy Parent UIDs</option>
                                            <option value="getdivisionsbyasm">Get Divisions by ASM Emp UID</option>
                                        </optgroup>
                                        <optgroup label="Other APIs">
                                            <option value="gettaxmaster">Get Tax Master</option>
                                            <option value="beathistory">Beat History - Get Details</option>
                                            <option value="storehistory">Store History - Get Details</option>
                                        </optgroup>
                                        <option value="custom">Custom API Call</option>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label for="httpMethod" class="form-label">HTTP Method</label>
                                    <select class="form-select" id="httpMethod">
                                        <option value="GET">GET</option>
                                        <option value="POST">POST</option>
                                        <option value="PUT">PUT</option>
                                        <option value="DELETE">DELETE</option>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label for="apiUrl" class="form-label">API URL</label>
                                    <input type="text" class="form-control" id="apiUrl" placeholder="Enter API URL">
                                </div>
                            </div>
                            <div class="col-md-8">
                                <div class="mb-3">
                                    <label for="requestBody" class="form-label">Request Body (JSON)</label>
                                    <textarea class="form-control" id="requestBody" rows="6" placeholder="Enter JSON request body"></textarea>
                                </div>
                                <div class="d-flex gap-2">
                                    <button type="button" class="btn btn-primary" onclick="callAPI()">
                                        <i class="fas fa-paper-plane"></i> Call API
                                    </button>
                                    <button type="button" class="btn btn-outline-secondary" onclick="showLastResponse()" id="showResponseBtn" style="display: none;">
                                        <i class="fas fa-eye"></i> View Last Response
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        let bearerToken = '';
        let lastAPIResponse = null;
        const baseURL = 'https://farmely-dev.winitsoftware.com/WINITAPI/api';

        function showFullResponse(responseData) {
            const modal = document.createElement('div');
            modal.className = 'modal fade';
            modal.id = 'responseModal';
            modal.innerHTML = `
                <div class="modal-dialog modal-lg">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h5 class="modal-title">Full Response</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <div class="modal-body">
                            <pre style="background: #f8f9fa; padding: 15px; border-radius: 5px; overflow-x: auto;">${JSON.stringify(responseData, null, 2)}</pre>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-primary" onclick="copyResponseToClipboard(${JSON.stringify(responseData).replace(/"/g, '&quot;')})">
                                <i class="fas fa-copy"></i> Copy Response
                            </button>
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                        </div>
                    </div>
                </div>
            `;
            
            document.body.appendChild(modal);
            const bsModal = new bootstrap.Modal(modal);
            bsModal.show();
            
            modal.addEventListener('hidden.bs.modal', () => {
                modal.remove();
            });
        }

        function copyResponseToClipboard(responseData) {
            navigator.clipboard.writeText(JSON.stringify(responseData, null, 2)).then(() => {
                showToast('Response copied to clipboard!', 'success');
            }).catch(err => {
                showToast('Failed to copy response to clipboard', 'error');
            });
        }

        function toggleAuthMethod() {
            const useExistingToken = document.getElementById('useExistingToken').checked;
            const authSection = document.getElementById('authenticationSection');
            const manualSection = document.getElementById('manualTokenSection');
            
            if (useExistingToken) {
                authSection.style.display = 'none';
                manualSection.style.display = 'block';
            } else {
                authSection.style.display = 'block';
                manualSection.style.display = 'none';
            }
        }

        function useManualToken() {
            const manualToken = document.getElementById('manualToken').value.trim();
            
            if (!manualToken) {
                showToast('Please enter a bearer token', 'warning');
                return;
            }
            
            // Validate token format (basic JWT validation)
            if (!manualToken.startsWith('eyJ')) {
                showToast('Invalid token format. Bearer token should start with "eyJ"', 'warning');
                return;
            }
            
            bearerToken = manualToken;
            document.getElementById('tokenDisplay').innerHTML = `
                <div style="word-break: break-all; font-family: monospace; margin-bottom: 10px;">
                    ${bearerToken}
                </div>
                <div style="margin-top: 10px; padding: 10px; background: #f0f8ff; border-radius: 5px; font-size: 12px;">
                    <strong>Manual Token:</strong> Token set manually by user
                </div>
            `;
            document.getElementById('copyBtn').style.display = 'block';
            document.getElementById('authStatus').innerHTML = '<span class="status-badge status-success">Token Set Manually</span>';
            document.getElementById('apiSection').classList.add('active');
            showToast('Bearer token set successfully! You can now use the API testing section.', 'success');
        }

        function showAPIResponse(responseData, requestData, status, statusText, timestamp) {
            const modal = document.createElement('div');
            modal.className = 'modal fade';
            modal.id = 'apiResponseModal';
            modal.innerHTML = `
                <div class="modal-dialog modal-xl">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h5 class="modal-title">
                                <i class="fas fa-exchange-alt"></i> API Request & Response
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <div class="modal-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <h6><i class="fas fa-arrow-up"></i> Request Details</h6>
                                    <div class="mb-2">
                                        <strong>Method:</strong> ${requestData.method}
                                    </div>
                                    <div class="mb-2">
                                        <strong>URL:</strong> <small>${requestData.url}</small>
                                    </div>
                                    <div class="mb-2">
                                        <strong>Timestamp:</strong> ${timestamp}
                                    </div>
                                    <div class="mb-3">
                                        <strong>Request Body:</strong>
                                        <pre style="background: #f8f9fa; padding: 10px; border-radius: 5px; max-height: 200px; overflow-y: auto; font-size: 12px;">${requestData.body || 'No request body'}</pre>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <h6><i class="fas fa-arrow-down"></i> Response Details</h6>
                                    <div class="mb-2">
                                        <strong>Status:</strong> 
                                        <span class="badge ${status >= 200 && status < 300 ? 'bg-success' : 'bg-danger'}">${status} ${statusText}</span>
                                    </div>
                                    <div class="mb-3">
                                        <strong>Response Body:</strong>
                                        <pre style="background: #f8f9fa; padding: 10px; border-radius: 5px; max-height: 300px; overflow-y: auto; font-size: 12px;">${typeof responseData === 'string' ? responseData : JSON.stringify(responseData, null, 2)}</pre>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-primary" onclick="copyAPIResponse()">
                                <i class="fas fa-copy"></i> Copy Response
                            </button>
                            <button type="button" class="btn btn-outline-primary" onclick="copyAPIRequest()">
                                <i class="fas fa-copy"></i> Copy Request
                            </button>
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                        </div>
                    </div>
                </div>
            `;
            
            document.body.appendChild(modal);
            const bsModal = new bootstrap.Modal(modal);
            bsModal.show();
            
            modal.addEventListener('hidden.bs.modal', () => {
                modal.remove();
            });
        }

        function showLastResponse() {
            if (lastAPIResponse) {
                showAPIResponse(
                    lastAPIResponse.responseData,
                    lastAPIResponse.requestData,
                    lastAPIResponse.status,
                    lastAPIResponse.statusText,
                    lastAPIResponse.timestamp
                );
            } else {
                showToast('No previous API response available', 'info');
            }
        }

        function copyAPIResponse() {
            if (lastAPIResponse) {
                const responseText = typeof lastAPIResponse.responseData === 'string' 
                    ? lastAPIResponse.responseData 
                    : JSON.stringify(lastAPIResponse.responseData, null, 2);
                navigator.clipboard.writeText(responseText).then(() => {
                    showToast('Response copied to clipboard!', 'success');
                }).catch(err => {
                    showToast('Failed to copy response to clipboard', 'error');
                });
            }
        }

        function copyAPIRequest() {
            if (lastAPIResponse) {
                const requestText = `Method: ${lastAPIResponse.requestData.method}\nURL: ${lastAPIResponse.requestData.url}\nBody: ${lastAPIResponse.requestData.body || 'No body'}`;
                navigator.clipboard.writeText(requestText).then(() => {
                    showToast('Request details copied to clipboard!', 'success');
                }).catch(err => {
                    showToast('Failed to copy request to clipboard', 'error');
                });
            }
        }

        function showAuthResponse() {
            if (window.lastAuthResponse) {
                showAPIResponse(
                    window.lastAuthResponse.responseData,
                    window.lastAuthResponse.requestData,
                    window.lastAuthResponse.status,
                    window.lastAuthResponse.statusText,
                    window.lastAuthResponse.timestamp
                );
            } else {
                showToast('No authentication response available', 'info');
            }
        }

        function showToast(message, type = 'info', title = '') {
            const toastId = 'toast-' + Date.now();
            const iconClass = {
                success: 'fas fa-check-circle',
                error: 'fas fa-exclamation-circle',
                warning: 'fas fa-exclamation-triangle',
                info: 'fas fa-info-circle'
            }[type];

            const toastTitle = title || {
                success: 'Success',
                error: 'Error',
                warning: 'Warning',
                info: 'Info'
            }[type];

            const toastHtml = `
                <div class="toast" role="alert" aria-live="assertive" aria-atomic="true" id="${toastId}">
                    <div class="toast-header ${type}">
                        <i class="${iconClass} me-2"></i>
                        <strong class="me-auto">${toastTitle}</strong>
                        <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
                    </div>
                    <div class="toast-body">
                        ${message}
                    </div>
                </div>
            `;

            document.getElementById('toastContainer').insertAdjacentHTML('beforeend', toastHtml);
            
            const toastElement = document.getElementById(toastId);
            const bsToast = new bootstrap.Toast(toastElement, {
                autohide: true,
                delay: type === 'error' ? 6000 : 4000
            });
            
            bsToast.show();
            
            toastElement.addEventListener('hidden.bs.toast', () => {
                toastElement.remove();
            });
        }

        function generateChallengeCode() {
            const now = new Date();
            const year = now.getUTCFullYear();
            const month = String(now.getUTCMonth() + 1).padStart(2, '0');
            const day = String(now.getUTCDate()).padStart(2, '0');
            const hours = String(now.getUTCHours()).padStart(2, '0');
            const minutes = String(now.getUTCMinutes()).padStart(2, '0');
            const seconds = String(now.getUTCSeconds()).padStart(2, '0');
            
            return `${year}${month}${day}${hours}${minutes}${seconds}`;
        }

        function encryptPasswordWithChallenge(password, challenge) {
            const passwordWithChallenge = password + challenge;
            const hash = CryptoJS.SHA256(passwordWithChallenge);
            return CryptoJS.enc.Base64.stringify(hash);
        }

        async function authenticate() {
            const userID = document.getElementById('userID').value;
            const password = document.getElementById('password').value;
            const deviceId = document.getElementById('deviceId').value;

            if (!userID || !password || !deviceId) {
                showToast('Please fill in all required fields', 'warning');
                return;
            }

            const challengeCode = generateChallengeCode();
            const encryptedPassword = encryptPasswordWithChallenge(password, challengeCode);

            const requestBody = {
                userID: userID,
                password: encryptedPassword,
                challengeCode: challengeCode,
                deviceId: deviceId
            };

            showToast('Authenticating...', 'info');

            try {
                const response = await fetch(`${baseURL}/Auth/GetToken`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(requestBody)
                });

                let data;
                const contentType = response.headers.get('content-type');
                
                if (contentType && contentType.includes('application/json')) {
                    data = await response.json();
                } else {
                    const textResponse = await response.text();
                    data = { message: textResponse };
                }
                
                if (response.ok) {
                    // Try to find token in various possible response formats
                    let token = data.token || data.access_token || data.accessToken || data.authToken || data.bearerToken;
                    
                    // Check for nested token in Data object
                    if (!token && data.Data) {
                        token = data.Data.Token || data.Data.token || data.Data.access_token || data.Data.accessToken;
                    }
                    
                    if (token) {
                        bearerToken = token;
                        
                        // Extract user details
                        let userDetails = '';
                        if (data.Data && data.Data.AuthMaster) {
                            const emp = data.Data.AuthMaster.Emp;
                            const jobPosition = data.Data.AuthMaster.JobPosition;
                            const role = data.Data.AuthMaster.Role;
                            
                            userDetails = `
                                <div style="margin-top: 10px; padding: 10px; background: #f0f8ff; border-radius: 5px; font-size: 12px;">
                                    <strong>User Details:</strong><br>
                                    <strong>Name:</strong> ${emp?.Name || 'N/A'}<br>
                                    <strong>Login ID:</strong> ${emp?.LoginId || 'N/A'}<br>
                                    <strong>Role:</strong> ${role?.RoleNameEn || 'N/A'}<br>
                                    <strong>Department:</strong> ${jobPosition?.Department || 'N/A'}<br>
                                    <strong>Organization:</strong> ${jobPosition?.OrgUID || 'N/A'}
                                </div>
                            `;
                        }
                        
                        document.getElementById('tokenDisplay').innerHTML = `
                            <div style="word-break: break-all; font-family: monospace; margin-bottom: 10px;">
                                ${bearerToken}
                            </div>
                            ${userDetails}
                            <div style="margin-top: 10px;">
                                <button type="button" class="btn btn-outline-info btn-sm" onclick="showAuthResponse()">
                                    <i class="fas fa-eye"></i> View Full Auth Response
                                </button>
                            </div>
                        `;
                        
                        // Store the authentication response
                        window.lastAuthResponse = {
                            responseData: data,
                            requestData: {
                                method: 'POST',
                                url: `${baseURL}/Auth/GetToken`,
                                body: JSON.stringify(requestBody)
                            },
                            status: response.status,
                            statusText: response.statusText,
                            timestamp: new Date().toLocaleString()
                        };
                        
                        document.getElementById('copyBtn').style.display = 'block';
                        document.getElementById('authStatus').innerHTML = '<span class="status-badge status-success">Authenticated</span>';
                        document.getElementById('apiSection').classList.add('active');
                        showToast('Authentication successful! You can now use the API testing section.', 'success');
                    } else {
                        // HTTP 200 but no token found
                        document.getElementById('authStatus').innerHTML = '<span class="status-badge status-error">Authentication Failed</span>';
                        document.getElementById('tokenDisplay').innerHTML = `
                            HTTP 200 but no token found 
                            <span style="color: #007bff; cursor: pointer; text-decoration: underline; font-size: 12px;" 
                                  onclick="showFullResponse(${JSON.stringify(data).replace(/"/g, '&quot;')})">
                                (View full response)
                            </span>
                        `;
                        showToast('Authentication returned HTTP 200 but no token was found in the response', 'error');
                    }
                } else {
                    document.getElementById('authStatus').innerHTML = '<span class="status-badge status-error">Authentication Failed</span>';
                    document.getElementById('tokenDisplay').innerHTML = `
                        Authentication failed 
                        <div style="margin-top: 10px;">
                            <button type="button" class="btn btn-outline-danger btn-sm" onclick="showAuthResponse()">
                                <i class="fas fa-eye"></i> View Auth Response
                            </button>
                        </div>
                    `;
                    
                    // Store the failed authentication response
                    window.lastAuthResponse = {
                        responseData: data,
                        requestData: {
                            method: 'POST',
                            url: `${baseURL}/Auth/GetToken`,
                            body: JSON.stringify(requestBody)
                        },
                        status: response.status,
                        statusText: response.statusText,
                        timestamp: new Date().toLocaleString()
                    };
                    
                    let errorMessage = 'Authentication failed';
                    if (data.message) {
                        errorMessage += ': ' + data.message;
                    } else if (data.error) {
                        errorMessage += ': ' + data.error;
                    } else if (data.errors) {
                        errorMessage += ': ' + JSON.stringify(data.errors);
                    } else if (response.status === 401) {
                        errorMessage += ': Invalid credentials';
                    } else if (response.status === 403) {
                        errorMessage += ': Access denied';
                    } else if (response.status === 500) {
                        errorMessage += ': Server error';
                    } else {
                        errorMessage += ': HTTP ' + response.status + ' ' + response.statusText;
                    }
                    
                    showToast(errorMessage, 'error');
                }
            } catch (error) {
                document.getElementById('authStatus').innerHTML = '<span class="status-badge status-error">Error</span>';
                document.getElementById('tokenDisplay').innerHTML = `
                    Connection error 
                    <div style="margin-top: 10px;">
                        <button type="button" class="btn btn-outline-danger btn-sm" onclick="showAuthResponse()">
                            <i class="fas fa-eye"></i> View Error Details
                        </button>
                    </div>
                `;
                
                // Store the connection error
                window.lastAuthResponse = {
                    responseData: { error: error.message, name: error.name },
                    requestData: {
                        method: 'POST',
                        url: `${baseURL}/Auth/GetToken`,
                        body: JSON.stringify(requestBody)
                    },
                    status: 0,
                    statusText: 'Connection Error',
                    timestamp: new Date().toLocaleString()
                };
                
                let errorMessage = 'Connection error';
                if (error.name === 'TypeError' && error.message.includes('fetch')) {
                    errorMessage += ': Unable to connect to the server. Please check your internet connection and try again.';
                } else if (error.name === 'AbortError') {
                    errorMessage += ': Request timed out';
                } else {
                    errorMessage += ': ' + error.message;
                }
                
                showToast(errorMessage, 'error');
            }
        }

        function copyToken() {
            navigator.clipboard.writeText(bearerToken).then(() => {
                const copyBtn = document.getElementById('copyBtn');
                const originalText = copyBtn.innerHTML;
                copyBtn.innerHTML = '<i class="fas fa-check"></i> Copied!';
                setTimeout(() => {
                    copyBtn.innerHTML = originalText;
                }, 2000);
                showToast('Token copied to clipboard!', 'success');
            }).catch(err => {
                showToast('Failed to copy token to clipboard', 'error');
            });
        }

        function selectAPI() {
            const apiSelect = document.getElementById('apiSelect');
            const selectedAPI = apiSelect.value;
            const httpMethod = document.getElementById('httpMethod');
            const apiUrl = document.getElementById('apiUrl');
            const requestBody = document.getElementById('requestBody');

            switch(selectedAPI) {
                case 'journeyplan':
                    httpMethod.value = 'POST';
                    apiUrl.value = `${baseURL}/UserJourney/SelectTodayJourneyPlanDetails?Type=Assigned&VisitDate=${new Date().toISOString()}&JobPositionUID=ADMIN&OrgUID=Farmley`;
                    requestBody.value = JSON.stringify({}, null, 2);
                    break;
                case 'journeyplan_unassigned':
                    httpMethod.value = 'POST';
                    apiUrl.value = `${baseURL}/UserJourney/SelectTodayJourneyPlanDetails?Type=Unassigned&VisitDate=${new Date().toISOString()}&JobPositionUID=ADMIN&OrgUID=Farmley`;
                    requestBody.value = JSON.stringify({}, null, 2);
                    break;
                case 'getempbyloginid':
                    httpMethod.value = 'GET';
                    apiUrl.value = `${baseURL}/Employee/GetEmpByLoginId?LoginId=admin`;
                    requestBody.value = '';
                    break;
                case 'selectjobpositionbyempuid':
                    httpMethod.value = 'GET';
                    apiUrl.value = `${baseURL}/JobPosition/SelectJobPositionByEmpUID?EmpUID=ADMIN`;
                    requestBody.value = '';
                    break;
                case 'selectrolesbyuid':
                    httpMethod.value = 'GET';
                    apiUrl.value = `${baseURL}/UserRole/SelectRolesByUID?UID=Admin`;
                    requestBody.value = '';
                    break;
                case 'getorgcurrencylist':
                    httpMethod.value = 'GET';
                    apiUrl.value = `${baseURL}/Organization/GetOrgCurrencyListBySelectedOrg?OrgUID=Farmley`;
                    requestBody.value = '';
                    break;
                case 'getorghierarchy':
                    httpMethod.value = 'GET';
                    apiUrl.value = `${baseURL}/Organization/GetOrgHierarchyParentUIDsByOrgUID?OrgUID=Farmley`;
                    requestBody.value = '';
                    break;
                case 'getdivisionsbyasm':
                    httpMethod.value = 'GET';
                    apiUrl.value = `${baseURL}/Division/GetDivisionsByAsmEmpUID?AsmEmpUID=ADMIN`;
                    requestBody.value = '';
                    break;
                case 'gettaxmaster':
                    httpMethod.value = 'POST';
                    apiUrl.value = `${baseURL}/Tax/GetTaxMaster`;
                    requestBody.value = JSON.stringify({
                        "sortCriterias": [],
                        "pageNumber": 1,
                        "pageSize": 10,
                        "filterCriterias": [],
                        "isCountRequired": true
                    }, null, 2);
                    break;
                case 'beathistory':
                    httpMethod.value = 'POST';
                    apiUrl.value = `${baseURL}/BeatHistory/GetBeatHistoryDetails`;
                    requestBody.value = JSON.stringify({
                        "pageNumber": 1,
                        "pageSize": 10,
                        "searchTerm": ""
                    }, null, 2);
                    break;
                case 'storehistory':
                    httpMethod.value = 'POST';
                    apiUrl.value = `${baseURL}/StoreHistory/GetStoreHistoryDetails`;
                    requestBody.value = JSON.stringify({
                        "pageNumber": 1,
                        "pageSize": 10,
                        "searchTerm": ""
                    }, null, 2);
                    break;
                case 'custom':
                    httpMethod.value = 'GET';
                    apiUrl.value = '';
                    requestBody.value = '';
                    break;
                default:
                    httpMethod.value = 'GET';
                    apiUrl.value = '';
                    requestBody.value = '';
            }
        }

        async function callAPI() {
            if (!bearerToken) {
                showToast('Please authenticate first to get a bearer token', 'warning');
                return;
            }

            const method = document.getElementById('httpMethod').value;
            const url = document.getElementById('apiUrl').value;
            const body = document.getElementById('requestBody').value;

            if (!url) {
                showToast('Please enter API URL', 'warning');
                return;
            }

            const headers = {
                'Authorization': `Bearer ${bearerToken}`,
                'Content-Type': 'application/json'
            };

            const requestOptions = {
                method: method,
                headers: headers
            };

            if (method !== 'GET' && body) {
                try {
                    JSON.parse(body);
                    requestOptions.body = body;
                } catch (error) {
                    showToast('Invalid JSON in request body. Please check your JSON syntax.', 'error');
                    return;
                }
            }

            showToast('Calling API...', 'info');

            try {
                const response = await fetch(url, requestOptions);
                let responseData;
                
                const contentType = response.headers.get('content-type');
                if (contentType && contentType.includes('application/json')) {
                    responseData = await response.json();
                } else {
                    responseData = await response.text();
                }
                
                // Store the response for later viewing
                lastAPIResponse = {
                    responseData: responseData,
                    requestData: {
                        method: method,
                        url: url,
                        body: body
                    },
                    status: response.status,
                    statusText: response.statusText,
                    timestamp: new Date().toLocaleString()
                };
                
                // Show the "View Last Response" button
                document.getElementById('showResponseBtn').style.display = 'inline-block';
                
                // Show response popup immediately
                showAPIResponse(
                    responseData,
                    lastAPIResponse.requestData,
                    response.status,
                    response.statusText,
                    lastAPIResponse.timestamp
                );

                if (response.ok) {
                    showToast('API call successful! Response shown in popup.', 'success');
                } else {
                    showToast(`API call failed: ${response.status} ${response.statusText}`, 'error');
                }
            } catch (error) {
                // Store error response
                lastAPIResponse = {
                    responseData: { error: error.message },
                    requestData: {
                        method: method,
                        url: url,
                        body: body
                    },
                    status: 0,
                    statusText: 'Network Error',
                    timestamp: new Date().toLocaleString()
                };
                
                // Show the "View Last Response" button
                document.getElementById('showResponseBtn').style.display = 'inline-block';
                
                // Show error popup
                showAPIResponse(
                    { error: error.message },
                    lastAPIResponse.requestData,
                    0,
                    'Network Error',
                    lastAPIResponse.timestamp
                );
                
                let errorMessage = 'API call failed';
                if (error.name === 'TypeError' && error.message.includes('fetch')) {
                    errorMessage += ': Unable to connect to the server';
                } else if (error.name === 'AbortError') {
                    errorMessage += ': Request timed out';
                } else {
                    errorMessage += ': ' + error.message;
                }
                
                showToast(errorMessage, 'error');
            }
        }
    </script>
</body>
</html>