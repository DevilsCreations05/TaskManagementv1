<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="ControlHub.aspx.cs" Inherits="WorkTree.Pages.ControlHub" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
     <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
    <link rel="stylesheet" href="../Styles/flatpickr.min.css" />
    <script src="../Scripts/flatpickr.min.js"></script>
    <script src="../Scripts/sweetalert2.min.js"></script>
    <style>
        .relative {
            width: 100%;
            position: absolute;
            margin-top: 2%;
            height: calc(100vh - 100px);
        }

        .nav-button {
            top: 50% !important;
            transform: translateY(-50%);
            height: 40px;
            width: 40px;
            border-radius: 9999px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.2);
            transition: all 0.3s ease;
        }

        .body-spacer {
            margin-top: 5%;
        }

        .error-popup {
            background-color: #ffdddd;
            position: relative;
            border: 1px solid red;
            padding: 10px;
            margin: 10px 0;
            border-radius: 5px;
            z-index: 999;
        }

            .error-popup strong {
                color: red;
            }

        /* Full width container */
        #controlHubWrapper {
            width: 100% !important;
            max-width: 100% !important;
            padding: 0 15px;
        }

        .full-width-panel {
            width: 100% !important;
            max-width: 100% !important;
        }

        /* Ensure table data takes full width */
        #tableContent {
            width: 100%;
        }

        #tableContent .overflow-x-auto {
            width: 100%;
        }

        #tableContent table {
            width: 100%;
        }

        /* Panel padding adjustments */
        #tablePanel, #formPanel {
            padding: 20px 30px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
   <div class="body-spacer" style="margin-top:4%"><hr /></div>
<div id="controlHubWrapper" class="w-full h-[calc(100vh-80px)] overflow-hidden relative group">
    <div class="relative h-full">
        <!-- Previous Button -->
        <div onclick="slideToPrevious()"
            class="nav-button left-0 absolute top-0 bottom-0 w-12 bg-gray-800 bg-opacity-20 hover:bg-opacity-50 text-white flex items-center justify-center cursor-pointer z-10 transition-opacity opacity-0 group-hover:opacity-100">
            <svg xmlns="http://www.w3.org/2000/svg"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
                class="w-6 h-6">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                    d="M15 19l-7-7 7-7" />
            </svg>
        </div>

        <!-- Next Button -->
        <div onclick="slideToNext()"
            class="nav-button right-0 absolute top-0 bottom-0 w-12 bg-gray-800 bg-opacity-20 hover:bg-opacity-50 text-white flex items-center justify-center cursor-pointer z-10 transition-opacity opacity-0 group-hover:opacity-100">
            <svg xmlns="http://www.w3.org/2000/svg"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
                class="w-6 h-6">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                    d="M9 5l7 7-7 7" />
            </svg>
        </div>
    </div>

    <!-- Main Panel Container -->
    <div class="w-full h-full flex justify-center items-start overflow-hidden px-4">
        <div class="w-full bg-white rounded-xl shadow-md overflow-hidden h-full">
            <div id="panelSlider" class="flex w-[300%] transition-transform duration-500 ease-in-out h-full">
                <!-- Panel 1: Master Cards -->
                <div class="w-full h-full overflow-y-auto p-6 flex-shrink-0 bg-white">
                    <h2 class="text-2xl font-semibold text-gray-800 mb-6">Master Tables</h2>
                    <div class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
                        <asp:Repeater ID="rptMasterCards" runat="server">
                            <ItemTemplate>
                                <div onclick="openTablePanel('<%# Eval("TableName") %>')" 
                                     class="bg-white border border-gray-200 rounded-lg p-4 shadow-sm hover:bg-gray-50 cursor-pointer z-10">
                                    <div class="text-lg font-medium text-gray-900 mb-1">
                                        <%# Eval("TableName").ToString().Replace("tbl_", "").Replace("_", " ") %>
                                    </div>
                                    <div class="text-sm text-gray-500">
                                        <%# Eval("TableName") %>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>

                <!-- Panel 2: Table Data -->
                <div id="tablePanel" class="w-full h-full overflow-y-auto p-6 flex-shrink-0 bg-white">
                    <div class="flex items-center justify-between mb-4">
                        <h2 class="text-xl font-semibold text-gray-800" id="tableTitle">Table Data</h2>
                        <button type="button" onclick="openFormPanel()"
                            class="inline-flex items-center gap-2 bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 shadow-sm">
                            <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" fill="none"
                                viewBox="0 0 24 24" stroke="currentColor">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                    d="M12 4v16m8-8H4" />
                            </svg>
                            Add New
                        </button>
                    </div>
                    <div class="mb-3">
                        <input type="text" id="tableSearchInput" placeholder="Search table..."
                               class="w-full border border-gray-300 rounded px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                               oninput="filterTableRows()" />
                    </div>
                    <div id="tableContent"></div>
                </div>

                <!-- Panel 3: Add/Edit Form -->
                <div id="formPanel" class="w-full h-full overflow-y-auto p-6 flex-shrink-0 bg-white">
                    <h2 class="text-xl font-semibold text-gray-800 mb-4" id="formTitle">Add/Edit</h2>
                    <div id="formContent" class="mb-6"></div>
                </div>
            </div>
        </div>
    </div>
</div>


    <script type="text/javascript">


        let currentPanel = 0;
        let currentTableName = "";
        function slideToPanel(index) {
            document.getElementById("panelSlider").style.transform = `translateX(-${index * 100}%)`;
            currentPanel = index;
        }

        function openTablePanel(tableName) {
            currentTableName = tableName;
            const friendlyName = tableName.replace("tbl_", "").replace("_", " ");
            document.getElementById("tableContent").innerHTML = "";
            document.getElementById("tableTitle").innerText = friendlyName;

            // AJAX: Fetch table data
            fetch("ControlHub.aspx/GetTableData", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ tableName: tableName })
            })
                .then(res => res.json())
                .then(data => {
                    slideToPanel(1);
                    if (data.d.error) {
                        displayErrorMessage(data.d.error);
                    } else {
                        if (!data.d || !Array.isArray(data.d) || data.d.length === 0) {
                            document.getElementById("tableContent").innerHTML = `
            <p class="text-red-600">No data found in this table.</p>`;
                            return;
                        }
                        slideToPanel(1);     // go to table view
                        renderTable(data.d); // render the table, not the form
                    }
                })
                .catch(err => {
                    console.error("Error loading table:", err);
                });
        }

        function isDotNetDate(value) {
            return typeof value === "string" && /^\/Date\(\d+\)\/$/.test(value);
        }

        function formatDotNetDate(value) {
            const timestamp = parseInt(value.replace(/\/Date\((\d+)\)\//, "$1"));
            const date = new Date(timestamp);
            return date.toLocaleDateString(); // or toLocaleString() for full date & time
        }

        function renderTable(rows) {
            if (!rows || rows.length === 0) {
                document.getElementById("tableContent").innerHTML = "<p class='text-gray-500'>No records found.</p>";
                return;
            }

            let headers = Object.keys(rows[0]);
            const primaryKey = headers[0]; // First column is treated as Primary Key

            let thead = headers.map(h => `<th class="px-4 py-2 border">${h}</th>`).join("");
            let tbody = rows.map(row => {
                const rowId = row[primaryKey]; // Get the value of the primary key
                return `<tr class="cursor-pointer hover:bg-gray-100" onclick="openEditForm('${rowId}', '${primaryKey}')">
                    ${headers.map(h => {
                    let cell = row[h];
                    if (isDotNetDate(cell)) {
                        cell = formatDotNetDate(cell);
                    }
                    return `<td class="px-4 py-2 border">${cell}</td>`;
                }).join("")}
                </tr>`;
            }).join("");

            const tableHtml = `
        <div class="overflow-x-auto">
            <table id="chDataTable" class="min-w-full text-sm text-left border border-collapse bg-white shadow rounded">
                <thead class="bg-gray-100 text-gray-700">
                    <tr>${thead}</tr>
                </thead>
                <tbody>${tbody}</tbody>
            </table>
        </div>
    `;

            document.getElementById("tableContent").innerHTML = tableHtml;
            document.getElementById("tableSearchInput").value = "";
        }

        function filterTableRows() {
            const query = document.getElementById("tableSearchInput").value.toLowerCase();
            const table = document.getElementById("chDataTable");
            if (!table) return;
            const rows = table.querySelectorAll("tbody tr");
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(query) ? "" : "none";
            });
        }

        function displayErrorMessage(message) {
            // Remove any existing error messages first
            const existingError = document.querySelector('.error-popup');
            if (existingError) {
                existingError.remove();
            }

            // Create a new error message container
            const errorContainer = document.createElement('div');
            errorContainer.classList.add('error-popup');
            errorContainer.style.border = "1px solid red";
            errorContainer.style.backgroundColor = "#ffdddd";
            errorContainer.style.padding = "10px";
            errorContainer.style.margin = "10px 0";
            errorContainer.style.borderRadius = "5px";
            errorContainer.style.transition = "opacity 1s ease";
            errorContainer.innerHTML = `<strong>Error:</strong> ${message}`;

            // Append the new error message to the body
            document.body.appendChild(errorContainer);

            // Fade out after 3 seconds
            setTimeout(() => {
                errorContainer.style.opacity = 0;
            }, 3000);

            // Remove the element after 4 seconds
            setTimeout(() => {
                errorContainer.remove();
            }, 4000);
        }

        function goBack(toPanel) {
            slideToPanel(toPanel);
        }
        function slideToPrevious() {
            if (currentPanel > 0) {
                slideToPanel(currentPanel - 1);
            }
        }

        function slideToNext() {
            if (currentPanel < 2) {
                slideToPanel(currentPanel + 1);
            }
        }
        window.addEventListener('load', () => {
            slideToPanel(0); // Ensure the slider is explicitly set to panel 0 on load
        });

        function openEditForm(id) {
            fetch("ControlHub.aspx/GetRowForEdit", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ tableName: currentTableName, rowId: id })
            })
                .then(res => res.json())
                .then(data => {
                    const { fields, rowData } = data.d;
                    if (data.d.error) {
                        displayErrorMessage(data.error);
                    } else {
                        renderForm(fields, rowData);
                        document.getElementById("formTitle").innerText = "Edit Record";
                        slideToPanel(2);
                    }
                })
                .catch(err => {
                    console.error("Error loading row:", err);
                });
        }
     



        function openFormPanel() {
            fetch("ControlHub.aspx/GetRowForEdit", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ tableName: currentTableName, rowId: -1 }) // null or empty string for new
            })
                .then(res => res.json())
                .then(data => {
                    if (data.d.error) {
                        displayErrorMessage(data.d.error);
                    } else {
                        const { fields, rowData } = data.d;
                        renderForm(fields, rowData || {}); // rowData may be null for new
                        document.getElementById("formTitle").innerText = "Add New";
                        slideToPanel(2);
                    }
                })
                .catch(err => {
                    console.error("Error loading form for Add:", err);
                });
        }



        function renderForm(fields, rowData) {
            const primaryKeyField = fields.find(f => f.IsIdentity);
            let hiddenPrimaryKeyInput = "";

            if (primaryKeyField) {
                const key = primaryKeyField.ColumnName;
                let value = rowData[key] || "-1";
                hiddenPrimaryKeyInput = `<input type="hidden" name="${key}" value="${value}" />`;
            }

            const inputFields = fields
                .filter(f => !f.IsIdentity)
                .map(f => {
                    const name = f.ColumnName;
                    let value = rowData[name] || "";

                    if (isDotNetDate(value)) {
                        const dateObj = new Date(parseInt(value.match(/\d+/)[0]));
                        value = dateObj.toISOString().split("T")[0];
                    }

                    const type = getInputType(f.DataType, name);

                    if ((name.toLowerCase() === "projectname" || name.toLowerCase() === "projectid") && currentTableName.toLowerCase() !== "tbl_projectmaster") {
                        return `
        <div class="col-span-1 mb-4">
            <label class="block text-gray-700 font-medium mb-1">${name}</label>
            <select name="${name}" class="w-full border rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500" id="projectDropdown_${name}">
                <option value="">Loading projects...</option>
            </select>
        </div>
    `;
                    } else if (name.toLowerCase() === "role" || name.toLowerCase().includes("role")) {
                        return `
        <div class="col-span-1 mb-4">
            <label class="block text-gray-700 font-medium mb-1">${name}</label>
            <select name="${name}" class="w-full border rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500" id="roleDropdown_${name}">
                <option value="">Loading roles...</option>
            </select>
        </div>
    `;
                    } else if (name.toLowerCase() === "isactive") {
                        return `
        <div class="col-span-1 mb-4">
            <label class="block text-gray-700 font-medium mb-1">${name}</label>
            <select name="${name}" class="w-full border rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500">
                <option value="1" ${value === "1" ? "selected" : ""}>True</option>
                <option value="0" ${value === "0" ? "selected" : ""}>False</option>
            </select>
        </div>
    `;
                    }
                    else if (name.toLowerCase() === "status") {
                        return `
            <div class="col-span-1 mb-4">
                <label class="block text-gray-700 font-medium mb-1">${name}</label>
                <select name="${name}" class="w-full border rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500">
                    <option value="1" ${value === "1" ? "selected" : ""}>Active</option>
                    <option value="0" ${value === "0" ? "selected" : ""}>Inactive</option>
                </select>
            </div>
        `;
                    }
                    else {
                        return `
        <div class="col-span-1 mb-4">
            <label class="block text-gray-700 font-medium mb-1">${name}</label>
            <input type="${type === 'date' ? 'text' : type}" 
                   name="${name}" 
                   value="${value}" 
                   class="w-full border rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                   ${type === 'date' ? 'data-datepicker="true"' : ''} />
        </div>
    `;
                    }

                }).join("");

            const formHtml = `
    <div id="editForm">
        ${hiddenPrimaryKeyInput}
        <div class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-4">
            ${inputFields}
        </div>

        <div class="flex flex-wrap justify-end gap-4 mt-6 pb-4">
            <button id="saveBtn" type="button"
                    class="inline-flex items-center gap-2 bg-green-600 text-white px-4 py-2 rounded hover:bg-green-700 shadow">
                <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" fill="none"
                    viewBox="0 0 24 24" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                        d="M5 13l4 4L19 7" />
                </svg>
                Save
            </button>

            <button type="button"
                    class="bg-gray-600 text-white px-4 py-2 rounded hover:bg-gray-700 shadow"
                    onclick="goBack(1)">
                Back to Table
            </button>
        </div>
    </div>
`;

            document.getElementById("formContent").innerHTML = formHtml;

            if (fields.some(f => f.ColumnName.toLowerCase().includes("role"))) {
                fetch("ControlHub.aspx/GetAllRoles", {
                    method: "POST",
                    headers: { "Content-Type": "application/json" },
                    body: JSON.stringify({})
                })
                    .then(res => res.json())
                    .then(result => {
                        const roles = result.d;
                        const roleDropdowns = document.querySelectorAll("[id^='roleDropdown_']");
                        roleDropdowns.forEach(dropdown => {
                            dropdown.innerHTML = roles.map(r =>
                                `<option value="${r.RoleID}" ${rowData[dropdown.name] == r.RoleID ? "selected" : ""}>${r.RoleName}</option>`
                            ).join("");
                        });
                    })
                    .catch(err => {
                        console.error("Failed to load roles:", err);
                    });
            }

            if (currentTableName.toLowerCase() !== "tbl_projectmaster" && fields.some(f => f.ColumnName.toLowerCase() === "projectname" || f.ColumnName.toLowerCase() === "projectid")) {
                fetch("ControlHub.aspx/GetActiveProjects", {
                    method: "POST",
                    headers: { "Content-Type": "application/json" },
                    body: JSON.stringify({})
                })
                    .then(res => res.json())
                    .then(result => {
                        if (result.d && result.d.success) {
                            const projects = result.d.data;
                            const projDropdowns = document.querySelectorAll("[id^='projectDropdown_']");
                            projDropdowns.forEach(dropdown => {
                                const fieldName = dropdown.name;
                                const currentVal = rowData[fieldName] != null ? String(rowData[fieldName]) : "";
                                dropdown.innerHTML = '<option value="">-- Select Project --</option>' +
                                    projects.map(p => {
                                        const optVal = String(p.ProjectID);
                                        return `<option value="${optVal}" ${currentVal === optVal ? "selected" : ""}>${p.ProjectName} (ID: ${p.ProjectID})</option>`;
                                    }).join("");
                            });
                        } else {
                            console.error("GetActiveProjects returned:", result.d);
                        }
                    })
                    .catch(err => {
                        console.error("Failed to load projects:", err);
                    });
            }


            setTimeout(() => {
                const saveBtn = document.getElementById("saveBtn");
                if (!saveBtn) {
                    console.error("❌ Save button not found.");
                    return;
                }

                saveBtn.addEventListener("click", saveFormData);

                if (typeof flatpickr === "function") {
                    flatpickr("input[data-datepicker='true']", {
                        dateFormat: "Y-m-d",
                        altInput: true,
                        altFormat: "F j, Y",
                        allowInput: true
                    });
                }
            }, 0);



        }



        function getInputType(dataType, columnName) {
            const lower = (dataType || "").toLowerCase();
            if (lower.includes("date")) return "date";
            if (lower.includes("int") || lower.includes("decimal") || lower === "number") return "number";
            if (columnName.toLowerCase().includes("password")) return "password";
            return "text";
        }

        function saveFormData() {
            const container = document.getElementById("editForm");
            if (!container) {
                console.error("Form container not found.");
                return;
            }

            const inputs = container.querySelectorAll("input, select, textarea");
            const rowData = {};

            inputs.forEach(input => {
                const name = input.name;
                let value = input.value;

                // Optional: Handle checkbox and radio
                if (input.type === "checkbox") {
                    value = input.checked;
                }

                rowData[name] = value;
            });

            fetch("ControlHub.aspx/SaveRowData", {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({
                    tableName: currentTableName,
                    rowData: rowData
                })
            })
                .then(res => res.json())
                .then(data => {
                    if (data.d.success) {
                        alert("Saved successfully!");
                        slideToPanel(1);
                        openTablePanel(currentTableName); // Refresh table
                    } else {
                        displayErrorMessage(data.d.error || "Unknown error occurred.");
                    }
                })
                .catch(err => {
                    console.error("Error saving data:", err);
                    displayErrorMessage("An unexpected error occurred.");
                });
        }



        function isValidDate(value) {
            return /^\d{4}-\d{2}-\d{2}$/.test(value);
        }

        // Optional: Extract primary key from hidden input or elsewhere
        function getPrimaryKeyFromForm() {
            const form = document.getElementById("editForm");
            const inputs = form.querySelectorAll("input");
            for (let input of inputs) {
                if (input.name.toLowerCase().includes("id") && !input.closest("div").classList.contains("mb-4")) {
                    return { name: input.name, value: input.value };
                }
            }
            return { name: "", value: "" };
        }



    </script>
</asp:Content>
