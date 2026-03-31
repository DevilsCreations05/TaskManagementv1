<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="APITester.aspx.cs" Inherits="WorkTree.Pages.APITester" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>API Tester - Multiplex Field Sales Force</title>
    <link href="../Styles/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="../Libs/fontawesome/css/all.min.css">
    <link href="../Styles/select2.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/select2-bootstrap-5-theme@1.3.0/dist/select2-bootstrap-5-theme.min.css" rel="stylesheet" />
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/bootstrap.min.js"></script>
    <script src="../Scripts/select2.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/crypto-js@4.1.1/crypto-js.min.js"></script>
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            font-family: 'Arial', sans-serif;
        }
        .container {
            max-width: 1400px;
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
        .select2-container--bootstrap-5 .select2-selection {
            border-radius: 10px !important;
            border: 2px solid #e0e0e0 !important;
            padding: 8px !important;
        }
        .select2-container--bootstrap-5.select2-container--focus .select2-selection {
            border-color: #667eea !important;
            box-shadow: 0 0 0 0.2rem rgba(102, 126, 234, 0.25) !important;
        }
        .api-info {
            background: #e8f4fd;
            border-left: 4px solid #667eea;
            padding: 10px 15px;
            margin-top: 10px;
            border-radius: 5px;
            font-size: 14px;
        }
        .api-info strong {
            color: #667eea;
        }
        .btn-group-custom {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }
        .quick-fill-btn {
            background: #6c757d;
            color: white;
            border: none;
            border-radius: 5px;
            padding: 5px 10px;
            font-size: 12px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .quick-fill-btn:hover {
            background: #5a6268;
            transform: translateY(-1px);
        }
        .api-category-badge {
            background: #667eea;
            color: white;
            padding: 2px 8px;
            border-radius: 12px;
            font-size: 11px;
            margin-left: 10px;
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
                <h2 class="text-white text-center mb-4">
                    <i class="fas fa-network-wired"></i> Multiplex API Tester
                </h2>
            </div>
        </div>
        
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
                            <div class="col-md-12">
                                <div class="mb-3">
                                    <label for="apiSelect" class="form-label">Select API Endpoint</label>
                                    <select class="form-select" id="apiSelect" onchange="selectAPI()">
                                        <option value="">Search and select an API...</option>
                                    </select>
                                </div>
                                
                                <div class="api-info" id="apiInfo" style="display: none;">
                                    <strong>Endpoint:</strong> <span id="apiEndpoint"></span><br>
                                    <strong>Method:</strong> <span id="apiMethod"></span><br>
                                    <strong>Description:</strong> <span id="apiDescription"></span>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row mt-3">
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label for="httpMethod" class="form-label">HTTP Method</label>
                                    <select class="form-select" id="httpMethod">
                                        <option value="GET">GET</option>
                                        <option value="POST">POST</option>
                                        <option value="PUT">PUT</option>
                                        <option value="DELETE">DELETE</option>
                                    </select>
                                </div>
                            </div>
                            <div class="col-md-8">
                                <div class="mb-3">
                                    <label for="apiUrl" class="form-label">API URL</label>
                                    <input type="text" class="form-control" id="apiUrl" placeholder="Enter API URL">
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-8">
                                <div class="mb-3">
                                    <label for="requestBody" class="form-label">Request Body (JSON)</label>
                                    <textarea class="form-control" id="requestBody" rows="10" placeholder="Enter JSON request body"></textarea>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label class="form-label">Quick Fill Templates</label>
                                    <div class="d-grid gap-2">
                                        <button type="button" class="quick-fill-btn" onclick="fillPaginationTemplate()">
                                            <i class="fas fa-file-alt"></i> Pagination Template
                                        </button>
                                        <button type="button" class="quick-fill-btn" onclick="fillMasterDataTemplate()">
                                            <i class="fas fa-database"></i> Master Data Template
                                        </button>
                                        <button type="button" class="quick-fill-btn" onclick="fillSalesOrderTemplate()">
                                            <i class="fas fa-shopping-cart"></i> Sales Order Template
                                        </button>
                                        <button type="button" class="quick-fill-btn" onclick="fillFilterTemplate()">
                                            <i class="fas fa-filter"></i> Filter Template
                                        </button>
                                        <button type="button" class="quick-fill-btn" onclick="clearRequestBody()">
                                            <i class="fas fa-eraser"></i> Clear
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="btn-group-custom">
                            <button type="button" class="btn btn-primary" onclick="callAPI()">
                                <i class="fas fa-paper-plane"></i> Call API
                            </button>
                            <button type="button" class="btn btn-outline-secondary" onclick="showLastResponse()" id="showResponseBtn" style="display: none;">
                                <i class="fas fa-eye"></i> View Last Response
                            </button>
                            <button type="button" class="btn btn-outline-info" onclick="downloadResponse()">
                                <i class="fas fa-download"></i> Download Response
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        let bearerToken = '';
        let lastAPIResponse = null;
        const baseURL = 'https://farmely.winitsoftware.com/WINITAPI/api';
        
        // Complete API list from the Multiplex project
        const apiEndpoints = [
            // Authentication APIs
            { value: 'auth-get-token', text: 'Login - Get JWT Token', category: 'Authentication', method: 'POST', endpoint: '/Auth/GetToken', description: 'Login and get JWT token', requestBody: '{\n  "userID": "string",\n  "password": "encrypted_string",\n  "challengeCode": "string",\n  "deviceId": "string"\n}' },
            { value: 'auth-generate-keys', text: 'Generate Public/Private Keys', category: 'Authentication', method: 'GET', endpoint: '/Auth/GenerateKeys', description: 'Generate public and private keys' },
            { value: 'auth-get-encrypted-text', text: 'Get Encrypted Text', category: 'Authentication', method: 'GET', endpoint: '/Auth/GetEncryptedText', description: 'Get encrypted text' },
            { value: 'auth-update-password', text: 'Change Password', category: 'Authentication', method: 'POST', endpoint: '/Auth/UpdateExistingPasswordWithNewPassword', description: 'Change user password', requestBody: '{\n  "userID": "string",\n  "oldPassword": "string",\n  "newPassword": "string"\n}' },
            { value: 'auth-forgot-password', text: 'Forgot Password', category: 'Authentication', method: 'POST', endpoint: '/Auth/VerifyUserIdAndSendRandomPassword', description: 'Send reset password', requestBody: '{\n  "userID": "string",\n  "email": "string"\n}' },
            
            // Mobile Sync APIs
            { value: 'mobile-get-master-data', text: 'Get Master Data', category: 'Mobile Sync', method: 'POST', endpoint: '/Mobile/GetMasterData', description: 'Download all master data for mobile', requestBody: '{\n  "employeeUID": "string",\n  "lastSyncTime": null,\n  "tables": ["employee", "beat", "store", "category", "brand", "sku"]\n}' },
            { value: 'mobile-sync-data', text: 'Sync Data Incrementally', category: 'Mobile Sync', method: 'POST', endpoint: '/Mobile/SyncData', description: 'Sync data incrementally', requestBody: '{\n  "employeeUID": "string",\n  "lastSyncTime": "2024-01-01T00:00:00",\n  "tables": ["store", "sku"]\n}' },
            { value: 'mobile-upload-offline', text: 'Upload Offline Data', category: 'Mobile Sync', method: 'POST', endpoint: '/Mobile/UploadOfflineData', description: 'Upload offline transactions', requestBody: '{\n  "transactions": [],\n  "employeeUID": "string"\n}' },
            
            // Store Management APIs
            { value: 'store-create', text: 'Create Store', category: 'Store Management', method: 'POST', endpoint: '/Store/CreateStore', description: 'Create new store', requestBody: '{\n  "name": "string",\n  "code": "string",\n  "address": "string",\n  "contactPerson": "string",\n  "contactNumber": "string",\n  "email": "string",\n  "latitude": 0,\n  "longitude": 0,\n  "storeType": "string",\n  "creditLimit": 0\n}' },
            { value: 'store-update', text: 'Update Store', category: 'Store Management', method: 'PUT', endpoint: '/Store/UpdateStore', description: 'Update store details', requestBody: '{\n  "uid": "string",\n  "name": "string",\n  "address": "string",\n  "contactPerson": "string",\n  "contactNumber": "string"\n}' },
            { value: 'store-get-by-uid', text: 'Get Store by UID', category: 'Store Management', method: 'GET', endpoint: '/Store/SelectStoreByUID?UID={uid}', description: 'Get store details by UID' },
            { value: 'store-get-all', text: 'Get All Stores', category: 'Store Management', method: 'POST', endpoint: '/Store/SelectAllStore', description: 'Get all stores with pagination', requestBody: '{\n  "pageNumber": 1,\n  "pageSize": 50,\n  "searchTerm": "",\n  "filterCriterias": [],\n  "sortCriterias": []\n}' },
            { value: 'store-get-by-route', text: 'Get Stores by Route', category: 'Store Management', method: 'GET', endpoint: '/Store/GetStoreByRouteUID?RouteUID={routeUID}', description: 'Get stores by route UID' },
            
            // Journey Plan APIs
            { value: 'journey-today-assigned', text: "Today's Journey Plan - Assigned", category: 'Journey Plan', method: 'POST', endpoint: '/UserJourney/SelectTodayJourneyPlanDetails?Type=Assigned', description: 'Get assigned journey plan for today', requestBody: '{\n  "visitDate": "2024-01-01T00:00:00",\n  "jobPositionUID": "string",\n  "orgUID": "string"\n}' },
            { value: 'journey-today-unassigned', text: "Today's Journey Plan - Unassigned", category: 'Journey Plan', method: 'POST', endpoint: '/UserJourney/SelectTodayJourneyPlanDetails?Type=Unassigned', description: 'Get unassigned journey plan', requestBody: '{\n  "visitDate": "2024-01-01T00:00:00",\n  "jobPositionUID": "string",\n  "orgUID": "string"\n}' },
            { value: 'journey-details', text: 'Get Journey Details', category: 'Journey Plan', method: 'GET', endpoint: '/UserJourney/GetUserJourneyDetailsByUID?UID={uid}', description: 'Get journey details by UID' },
            
            // Beat Management APIs
            { value: 'beat-start-day', text: 'Start Day - Create Beat History', category: 'Beat Management', method: 'POST', endpoint: '/BeatHistory/CreateBeatHistory', description: 'Start day and create beat history', requestBody: '{\n  "beatUID": "string",\n  "employeeUID": "string",\n  "startTime": "2024-01-01T08:00:00",\n  "startLatitude": 0,\n  "startLongitude": 0\n}' },
            { value: 'beat-end-day', text: 'End Day - Update Beat History', category: 'Beat Management', method: 'PUT', endpoint: '/BeatHistory/UpdateBeatHistory', description: 'End day and update beat history', requestBody: '{\n  "uid": "string",\n  "endTime": "2024-01-01T18:00:00",\n  "endLatitude": 0,\n  "endLongitude": 0,\n  "totalStoresVisited": 0\n}' },
            
            // Sales Order APIs
            { value: 'sales-order-create', text: 'Create Sales Order', category: 'Sales Order', method: 'POST', endpoint: '/SalesOrder/CreateSalesOrder', description: 'Create new sales order', requestBody: '{\n  "storeUID": "string",\n  "orderDate": "2024-01-01T00:00:00",\n  "deliveryDate": "2024-01-02T00:00:00",\n  "paymentType": "CASH",\n  "orderItems": [\n    {\n      "skuUID": "string",\n      "quantity": 10,\n      "unitPrice": 100,\n      "discount": 0,\n      "tax": 18\n    }\n  ]\n}' },
            { value: 'sales-order-get', text: 'Get Sales Order', category: 'Sales Order', method: 'GET', endpoint: '/SalesOrder/SelectSalesOrderByUID?UID={uid}', description: 'Get sales order by UID' },
            { value: 'sales-order-get-all', text: 'Get All Sales Orders', category: 'Sales Order', method: 'GET', endpoint: '/SalesOrder/SelectSalesOrderDetailsAll', description: 'Get all sales orders' },
            { value: 'sales-order-update-status', text: 'Update Order Status', category: 'Sales Order', method: 'PUT', endpoint: '/SalesOrder/UpdateSalesOrderStatus', description: 'Update sales order status', requestBody: '{\n  "uid": "string",\n  "status": "DELIVERED",\n  "remarks": "string"\n}' },
            
            // Product/SKU APIs
            { value: 'sku-get-all', text: 'Get All SKUs', category: 'Product Management', method: 'POST', endpoint: '/SKU/SelectAllSKUDetails', description: 'Get all products/SKUs', requestBody: '{\n  "pageNumber": 1,\n  "pageSize": 100,\n  "searchTerm": "",\n  "filterCriterias": []\n}' },
            { value: 'sku-get-by-uid', text: 'Get SKU by UID', category: 'Product Management', method: 'GET', endpoint: '/SKU/SelectSKUByUID?UID={uid}', description: 'Get product details by UID' },
            { value: 'sku-price-get', text: 'Get SKU Prices', category: 'Product Management', method: 'POST', endpoint: '/SKUPrice/SelectAllSKUPriceDetails', description: 'Get all SKU prices', requestBody: '{\n  "pageNumber": 1,\n  "pageSize": 50\n}' },
            { value: 'sku-price-by-store', text: 'Get Applicable Prices by Store', category: 'Product Management', method: 'GET', endpoint: '/SKUPrice/GetApplicablePriceListByStoreUID?StoreUID={storeUID}', description: 'Get prices for specific store' },
            
            // Collection/Payment APIs
            { value: 'collection-create-receipt', text: 'Create Receipt', category: 'Collection', method: 'POST', endpoint: '/CollectionModule/CreateReceipt', description: 'Create payment receipt', requestBody: '{\n  "storeUID": "string",\n  "amount": 1000,\n  "paymentMode": "CASH",\n  "referenceNumber": "string",\n  "collectionDate": "2024-01-01T00:00:00"\n}' },
            { value: 'collection-get-invoices', text: 'Get Invoices for Collection', category: 'Collection', method: 'GET', endpoint: '/CollectionModule/GetInvoices?StoreUID={storeUID}', description: 'Get pending invoices for collection' },
            { value: 'collection-account-statement', text: 'Get Account Statement', category: 'Collection', method: 'GET', endpoint: '/CollectionModule/GetAccountStatement?CustomerCode={code}', description: 'Get customer account statement' },
            
            // Return Order APIs
            { value: 'return-create', text: 'Create Return Order', category: 'Return Order', method: 'POST', endpoint: '/ReturnOrder/CreateReturnOrder', description: 'Create return order', requestBody: '{\n  "storeUID": "string",\n  "invoiceUID": "string",\n  "returnDate": "2024-01-01T00:00:00",\n  "returnItems": [\n    {\n      "skuUID": "string",\n      "quantity": 5,\n      "reason": "DAMAGED"\n    }\n  ]\n}' },
            { value: 'return-get-all', text: 'Get All Return Orders', category: 'Return Order', method: 'POST', endpoint: '/ReturnOrder/SelectAllReturnOrderDetails', description: 'Get all return orders', requestBody: '{\n  "pageNumber": 1,\n  "pageSize": 50\n}' },
            
            // Promotion APIs
            { value: 'promotion-get-all', text: 'Get All Promotions', category: 'Promotion', method: 'POST', endpoint: '/Promotion/GetPromotionDetails', description: 'Get all active promotions', requestBody: '{\n  "orgUID": "string",\n  "effectiveDate": "2024-01-01T00:00:00"\n}' },
            { value: 'promotion-validate', text: 'Validate Promotions', category: 'Promotion', method: 'POST', endpoint: '/Promotion/GetPromotionDetailsValidated', description: 'Get validated promotions for order', requestBody: '{\n  "storeUID": "string",\n  "orderItems": [],\n  "orderDate": "2024-01-01T00:00:00"\n}' },
            
            // Employee APIs
            { value: 'emp-get-by-login', text: 'Get Employee by Login ID', category: 'Employee', method: 'GET', endpoint: '/Emp/GetEmpByLoginId?LoginId={loginId}', description: 'Get employee details by login ID' },
            { value: 'emp-get-job-position', text: 'Get Job Position', category: 'Employee', method: 'GET', endpoint: '/JobPosition/SelectJobPositionByEmpUID?EmpUID={empUID}', description: 'Get job position by employee UID' },
            
            // Dashboard APIs
            { value: 'dashboard-sales-performance', text: 'Sales Performance', category: 'Dashboard', method: 'GET', endpoint: '/DashBoard/GetSalesPerformance?Period={period}', description: 'Get sales performance metrics' },
            { value: 'dashboard-target-achievement', text: 'Target vs Achievement', category: 'Dashboard', method: 'GET', endpoint: '/DashBoard/GetTargetVsAchievement', description: 'Get target vs achievement data' },
            
            // Route Management APIs
            { value: 'route-get-all', text: 'Get All Routes', category: 'Route Management', method: 'POST', endpoint: '/Route/SelectAllRouteDetails', description: 'Get all routes', requestBody: '{\n  "pageNumber": 1,\n  "pageSize": 50\n}' },
            { value: 'route-get-by-store', text: 'Get Routes by Store', category: 'Route Management', method: 'GET', endpoint: '/Route/GetRoutesByStoreUID?StoreUID={storeUID}', description: 'Get routes for a store' },
            
            // Stock APIs
            { value: 'stock-get-summary', text: 'Get Stock Summary', category: 'Stock', method: 'GET', endpoint: '/StockUpdater/GetWHStockSummary?WarehouseUID={warehouseUID}', description: 'Get warehouse stock summary' },
            { value: 'stock-load-request', text: 'Get Load Request Data', category: 'Stock', method: 'GET', endpoint: '/WHStock/SelectLoadRequestData?EmployeeUID={empUID}', description: 'Get load request data' },
            
            // Tax APIs
            { value: 'tax-get-all', text: 'Get All Taxes', category: 'Tax', method: 'GET', endpoint: '/Tax/GetTaxDetails', description: 'Get all tax configurations' },
            { value: 'tax-get-by-sku', text: 'Get Tax by SKU', category: 'Tax', method: 'GET', endpoint: '/Tax/GetTaxByUID?UID={uid}', description: 'Get tax details by UID' },
            
            // Custom API
            { value: 'custom', text: 'Custom API Call', category: 'Custom', method: 'GET', endpoint: '', description: 'Make a custom API call' }
        ];

        // Initialize Select2 on page load
        $(document).ready(function() {
            // Initialize Select2 with API endpoints
            $('#apiSelect').select2({
                theme: 'bootstrap-5',
                placeholder: 'Search and select an API endpoint...',
                allowClear: true,
                data: apiEndpoints.map(api => ({
                    id: api.value,
                    text: api.text,
                    category: api.category,
                    method: api.method,
                    endpoint: api.endpoint,
                    description: api.description,
                    requestBody: api.requestBody || ''
                })),
                templateResult: formatApiOption,
                templateSelection: formatApiSelection,
                width: '100%'
            });
        });

        function formatApiOption(api) {
            if (!api.id) return api.text;
            
            const $option = $(
                '<div class="d-flex justify-content-between align-items-center">' +
                    '<div>' +
                        '<strong>' + api.text + '</strong>' +
                        '<span class="api-category-badge">' + api.category + '</span>' +
                        '<br><small class="text-muted">' + api.method + ' ' + api.endpoint + '</small>' +
                    '</div>' +
                '</div>'
            );
            return $option;
        }

        function formatApiSelection(api) {
            if (!api.id) return api.text;
            return api.text + ' (' + api.method + ')';
        }

        function selectAPI() {
            const selectedOption = $('#apiSelect').select2('data')[0];
            if (!selectedOption || !selectedOption.id) return;
            
            const httpMethod = document.getElementById('httpMethod');
            const apiUrl = document.getElementById('apiUrl');
            const requestBody = document.getElementById('requestBody');
            const apiInfo = document.getElementById('apiInfo');
            
            if (selectedOption.id === 'custom') {
                httpMethod.value = 'GET';
                apiUrl.value = '';
                requestBody.value = '';
                apiInfo.style.display = 'none';
            } else {
                httpMethod.value = selectedOption.method;
                apiUrl.value = baseURL + selectedOption.endpoint;
                requestBody.value = selectedOption.requestBody || '';
                
                // Show API info
                document.getElementById('apiEndpoint').textContent = selectedOption.endpoint;
                document.getElementById('apiMethod').textContent = selectedOption.method;
                document.getElementById('apiDescription').textContent = selectedOption.description;
                apiInfo.style.display = 'block';
                
                // Replace placeholders with example values
                if (apiUrl.value.includes('{')) {
                    apiUrl.value = apiUrl.value
                        .replace('{uid}', 'EXAMPLE-UID-001')
                        .replace('{storeUID}', 'STORE-001')
                        .replace('{routeUID}', 'ROUTE-001')
                        .replace('{empUID}', 'EMP-001')
                        .replace('{loginId}', 'admin')
                        .replace('{warehouseUID}', 'WH-001')
                        .replace('{code}', 'CUST-001')
                        .replace('{period}', 'MONTH');
                }
            }
        }

        // Template filling functions
        function fillPaginationTemplate() {
            const template = {
                pageNumber: 1,
                pageSize: 50,
                searchTerm: "",
                filterCriterias: [
                    {
                        fieldName: "IsActive",
                        filterOperator: "Equal",
                        filterValue: "true"
                    }
                ],
                sortCriterias: [
                    {
                        fieldName: "CreatedTime",
                        sortOrder: "DESC"
                    }
                ],
                isCountRequired: true
            };
            document.getElementById('requestBody').value = JSON.stringify(template, null, 2);
        }

        function fillMasterDataTemplate() {
            const template = {
                employeeUID: "string",
                lastSyncTime: null,
                tables: ["employee", "beat", "store", "category", "brand", "sku", "priceList", "promotions"],
                includeDependencies: true,
                compressionEnabled: true
            };
            document.getElementById('requestBody').value = JSON.stringify(template, null, 2);
        }

        function fillSalesOrderTemplate() {
            const template = {
                storeUID: "string",
                orderDate: new Date().toISOString(),
                deliveryDate: new Date(Date.now() + 24*60*60*1000).toISOString(),
                paymentType: "CASH",
                remarks: "Test order",
                orderItems: [
                    {
                        skuUID: "string",
                        skuCode: "SKU001",
                        skuName: "Product Name",
                        quantity: 10,
                        unitPrice: 100.00,
                        discount: 0,
                        discountPercent: 0,
                        tax: 18,
                        taxAmount: 180.00,
                        netAmount: 1180.00
                    }
                ],
                totalAmount: 1000.00,
                totalDiscount: 0,
                totalTax: 180.00,
                netAmount: 1180.00,
                latitude: 0,
                longitude: 0
            };
            document.getElementById('requestBody').value = JSON.stringify(template, null, 2);
        }

        function fillFilterTemplate() {
            const template = {
                filterCriterias: [
                    {
                        fieldName: "Status",
                        filterOperator: "Equal",
                        filterValue: "ACTIVE"
                    },
                    {
                        fieldName: "CreatedTime",
                        filterOperator: "GreaterThanOrEqual",
                        filterValue: new Date(Date.now() - 30*24*60*60*1000).toISOString()
                    }
                ],
                includeDeleted: false
            };
            document.getElementById('requestBody').value = JSON.stringify(template, null, 2);
        }

        function clearRequestBody() {
            document.getElementById('requestBody').value = '';
        }

        // Download response function
        function downloadResponse() {
            if (!lastAPIResponse) {
                showToast('No response available to download', 'warning');
                return;
            }
            
            const responseData = typeof lastAPIResponse.responseData === 'string' 
                ? lastAPIResponse.responseData 
                : JSON.stringify(lastAPIResponse.responseData, null, 2);
            
            const blob = new Blob([responseData], { type: 'application/json' });
            const url = window.URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = `api-response-${new Date().getTime()}.json`;
            document.body.appendChild(a);
            a.click();
            window.URL.revokeObjectURL(url);
            document.body.removeChild(a);
            
            showToast('Response downloaded successfully!', 'success');
        }

        // Keep all the existing functions from the original file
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