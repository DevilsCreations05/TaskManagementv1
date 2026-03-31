const TableModule2 = (() => {
    let isRendering = false; // Add flag to prevent multiple renders

    const fetchAndRenderTable = (config) => {
        if (isRendering) return; // Prevent multiple simultaneous renders
        isRendering = true;

        const { fieldIds, apiUrl, tableContainerId, sp_procedure, tableStyles, pageIndex = 0, pageSize = 2, rowActions = [] } = config;

        const params = {};
        fieldIds.forEach(id => {
            const element = document.getElementById(id);
            if (element) {
                let paramName = id.replace(/^cphContent_/, '');
                if ($(element).hasClass("select2-filter")) {
                    const val = $(element).val();
                    params[paramName] = Array.isArray(val) ? val.join(',') : val;
                } else {
                    params[paramName] = element.value;
                }
            }
        });
        showLoading("tableContainer");

        $.ajax({
            url: apiUrl,
            type: "POST",
            contentType: "application/json; charset=utf-8",
            data: JSON.stringify({ filters: params, sp_procedure: sp_procedure, pageIndex: pageIndex, pageSize: pageSize }),
            dataType: "json",
            success: (response) => {
                clearAllPopups();
                removeLoading("tableContainer")
                if (response && response.d) {
                    const { data, totalRecords } = response.d;
                    
                    // Clear the container first
                    $("#" + tableContainerId).empty();
                    
                    if (!data || totalRecords === 0) {
                        $("#cphContent_ancExport").hide();
                        $("#" + tableContainerId).html(`
                            <div class="no-records-container">
                                <div class="no-records-icon">
                                    <i class="bx bx-search-alt"></i>
                                </div>
                                <div class="no-records-message">
                                    No Records Found
                                </div>
                                <div class="no-records-submessage">
                                    Try adjusting your filters or search criteria
                                </div>
                            </div>
                        `);

                        // Show custom toast notification
                        showToast('No Records Found', 'No data matches your current filters.');
                    } else {
                        $("#cphContent_ancExport").show();
                        renderTable(data, tableContainerId, tableStyles, rowActions);
                        updateRecordCountDisplay(pageIndex, pageSize, totalRecords, tableContainerId);
                        
                        // Modify pagination to use setTimeout
                        renderPagination(totalRecords, pageIndex, pageSize, (newPageIndex) => {
                            setTimeout(() => {
                                fetchAndRenderTable({ ...config, pageIndex: newPageIndex });
                            }, 0);
                        });
                    }
                }
                else {
                    Swal.fire({
                        icon: 'warning',
                        title: 'Server Error',
                        text: 'No data received from the server.',
                        confirmButtonText: 'OK'
                    });
                }
            },
            error: (xhr, status, error) => {
                Swal.fire({
                    icon: 'warning',
                    title: 'Error fetching data:',
                    text: 'Connection got interrupted. Please try again.',
                    confirmButtonText: 'OK'
                });
            },
            complete: () => {
                isRendering = false; // Reset the flag when done
            }
        });
    };

    const renderTable = (data, containerId, styles = {}, rowActions = []) => {
        const container = document.getElementById(containerId);
        if (!container) {
            console.error(`Container with ID '${containerId}' not found.`);
            return;
        }

        container.innerHTML = ""; // Clear previous content

        const wrapper = document.createElement("div");
        wrapper.classList.add("table-wrapper");

        const table = document.createElement("table");
        table.classList.add("custom-table");

        // Create a popup div
        const popup = document.createElement("div");
        popup.classList.add("popup-tooltip");
        popup.style.display = "none";
        document.body.appendChild(popup);

        // Add header row
        if (data.length > 0) {
            const headerRow = document.createElement("tr");
            const keys = Object.keys(data[0]).slice(1); // Skip the first column
            keys.forEach((key, index) => {
                const th = document.createElement("th");
                th.innerText = key;
                th.classList.add("table-header");
                th.style.backgroundColor = styles.headerBackgroundColor;
                th.style.color = styles.headerTextColor;
                th.style.textAlign = index === keys.length - 1 ? "right" : "left"; // Align last column to right
                headerRow.appendChild(th);
            });
            if (rowActions.length > 0) {
                const actionTh = document.createElement("th");
                actionTh.textContent = "Actions";
                actionTh.classList.add("table-header");
                actionTh.style.backgroundColor = styles.headerBackgroundColor;
                actionTh.style.color = styles.headerTextColor;
                headerRow.appendChild(actionTh);
            }

            table.appendChild(headerRow);
        }

        data.forEach((row, rowIndex) => {
            const dataRow = document.createElement("tr");
            dataRow.classList.add("animated-row");
            dataRow.style.animationDelay = `${rowIndex * 0.1}s`;

            const entries = Object.entries(row).slice(1); // Skip the first column
            entries.forEach(([key, value], index) => {
                const td = document.createElement("td");
                if (typeof value === 'string' && /^\/Date\(\d+\)\/$/.test(value)) {
                    const timestamp = parseInt(value.replace(/\/Date\((\d+)\)\//, '$1'));
                    const date = new Date(timestamp);
                    value = date.toLocaleDateString(); // or use toLocaleString() if time is also needed
                }

                td.innerText = value;
                td.classList.add("table-cell");
                td.style.textAlign = index === entries.length - 1 ? "right" : "left"; // Align last column to right

                // Show popup on mouse enter
                td.addEventListener("mouseenter", (event) => {
                    popup.innerText = value;
                    popup.style.display = "block";
                    popup.style.left = `${event.pageX + 10}px`;
                    popup.style.top = `${event.pageY + 10}px`;
                });

                // Hide popup on mouse leave
                td.addEventListener("mouseleave", () => {
                    popup.style.display = "none";
                });

                // Update position on mouse move
                td.addEventListener("mousemove", (event) => {
                    popup.style.left = `${event.pageX + 10}px`;
                    popup.style.top = `${event.pageY + 10}px`;
                });

                dataRow.appendChild(td);
            });

            if (rowActions.length > 0) {
                const actionTd = document.createElement("td");

                rowActions.forEach(action => {
                    const btn = document.createElement("button");
                    btn.textContent = action.label;
                    btn.className = "action-btn";
                    btn.type = "button";
                    btn.style.backgroundColor = styles.headerBackgroundColor;

                    // Prepare dynamic call
                    btn.onclick = () => {
                        const dynamicParams = action.paramNames.map(p => row[p]);
                        const staticParams = action.staticParams || {};
                        const fn = window[action.functionName];
                        if (typeof fn === "function") {
                            fn(...dynamicParams, staticParams);
                        } else {
                            console.warn(`Function ${action.functionName} is not defined.`);
                        }
                    };

                    actionTd.appendChild(btn);
                });

                dataRow.appendChild(actionTd);
            }
            table.appendChild(dataRow);
        });


        wrapper.appendChild(table);
        container.appendChild(wrapper);
    };




    const updateRecordCountDisplay = (pageIndex, pageSize, totalRecords, tableContainerId) => {
        let recordCountContainer = document.getElementById("recordCount");

        if (!recordCountContainer) {
            recordCountContainer = document.createElement("div");
            recordCountContainer.id = "recordCount";
            recordCountContainer.style.textAlign = "right";
            recordCountContainer.style.fontSize = "14px";
            recordCountContainer.style.marginBottom = "10px";
            recordCountContainer.style.marginRight = "40px";
            recordCountContainer.style.color = "#555";
            recordCountContainer.style.fontWeight = "bold";

            const tableContainer = document.getElementById(tableContainerId);
            if (tableContainer) {
                tableContainer.prepend(recordCountContainer); // Add at the top
            }
        }

        const startRecord = pageIndex * pageSize + 1;
        let endRecord = startRecord + pageSize - 1;

        if (endRecord > totalRecords) {
            endRecord = totalRecords;
        }
        if (totalRecords == 0) {
            startRecord = totalRecords;
        }

        recordCountContainer.innerText = `Showing ${startRecord} to ${endRecord} of ${totalRecords} records`;
    };

    const renderPagination = (totalRecords, currentPage, pageSize, onPageChange) => {
        const container = document.getElementById("tableContainer");
        if (!container) return;

        // Clear existing pagination before rendering new one
        let existingPagination = document.querySelector(".pagination-container");
        if (existingPagination) {
            existingPagination.remove();
        }

        const paginationContainer = document.createElement("div");
        paginationContainer.classList.add("pagination-container");

        const totalPages = Math.ceil(totalRecords / pageSize);
        if (totalPages <= 1) return; // No pagination needed if only one page

        const createButton = (text, pageIndex, isDisabled = false, isActive = false) => {
            const button = document.createElement("span");
            button.innerText = text;
            button.classList.add("pagination-button");

            //if (isDisabled) button.classList.add("disabled");
            if (isActive) button.classList.add("active");

            if (!isDisabled) {
                button.addEventListener("click", () => {
                    onPageChange(pageIndex); // Fetch data for new page
                });
            }

            return button;
        };

        // First & Previous buttons
        if (currentPage > 0) {
            paginationContainer.appendChild(createButton("First", 0));
            paginationContainer.appendChild(createButton("«", currentPage - 1));
        }

        let startPage = Math.max(0, currentPage - 2);
        let endPage = Math.min(totalPages - 1, currentPage + 2);

        if (startPage > 1) {
            paginationContainer.appendChild(createButton("1", 0));
            if (startPage > 2) {
                paginationContainer.appendChild(createButton("...", null, true));
            }
        }

        for (let i = startPage; i <= endPage; i++) {
            paginationContainer.appendChild(createButton(i + 1, i, false, i === currentPage));
        }

        if (endPage < totalPages - 2) {
            paginationContainer.appendChild(createButton("...", null, true));
            paginationContainer.appendChild(createButton(totalPages, totalPages - 1));
        }

        // Next & Last buttons
        if (currentPage < totalPages - 1) {
            paginationContainer.appendChild(createButton("»", currentPage + 1));
            paginationContainer.appendChild(createButton("Last", totalPages - 1));
        }

        // Append to container
        container.appendChild(paginationContainer);
    };




    return { fetchAndRenderTable };
})();




function showLoading(containerId) {
    let container = document.getElementById(containerId);
    if (!container) return;

    // Remove existing loader
    removeLoading(containerId);

    // Create loader div
    let loader = document.createElement("div");
    loader.className = "fancy-loader";
    loader.id = containerId + "_loader";

    loader.innerHTML = `
        <div class="dots">
            <div></div>
            <div></div>
            <div></div>
        </div>
        <div class="loader-text">Loading data...</div>
    `;

    container.style.position = "relative";
    container.appendChild(loader);
    loader.style.display = "flex";
}

function removeLoading(containerId) {
    let loader = document.getElementById(containerId + "_loader");
    if (loader) loader.remove();
}


function clearAllPopups() {
    document.querySelectorAll(".popup-tooltip").forEach(popup => popup.remove());
}

// Add custom toast notification function
function showToast(title, message) {
    // Remove any existing toasts
    const existingToast = document.querySelector('.custom-toast');
    if (existingToast) {
        existingToast.remove();
    }

    // Create toast element
    const toast = document.createElement('div');
    toast.className = 'custom-toast';
    toast.innerHTML = `
        <div class="toast-content">
            <i class="bx bx-info-circle"></i>
            <div class="toast-message">
                <div class="toast-title">${title}</div>
                <div class="toast-text">${message}</div>
            </div>
        </div>
        <div class="toast-progress"></div>
    `;

    // Add toast to the page
    document.body.appendChild(toast);

    // Trigger animation
    setTimeout(() => {
        toast.classList.add('show');
    }, 100);

    // Remove toast after 3 seconds
    setTimeout(() => {
        toast.classList.remove('show');
        setTimeout(() => {
            toast.remove();
        }, 300);
    }, 3000);
}

// Add styles for no records message and toast
const style = document.createElement('style');
style.textContent = `
    .no-records-container {
        text-align: center;
        padding: 40px 20px;
        background: #f8f9fa;
        border-radius: 8px;
        box-shadow: 0 2px 4px rgba(0,0,0,0.05);
        margin: 20px auto;
        max-width: 400px;
    }

    .no-records-icon {
        font-size: 48px;
        color: #6c757d;
        margin-bottom: 16px;
    }

    .no-records-message {
        font-size: 20px;
        font-weight: 600;
        color: #343a40;
        margin-bottom: 8px;
    }

    .no-records-submessage {
        font-size: 14px;
        color: #6c757d;
    }

    .custom-toast {
        position: fixed;
        top: 20px;
        right: 20px;
        background: white;
        border-radius: 8px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        padding: 16px;
        min-width: 300px;
        max-width: 400px;
        transform: translateX(120%);
        transition: transform 0.3s ease-in-out;
        z-index: 9999;
    }

    .custom-toast.show {
        transform: translateX(0);
    }

    .toast-content {
        display: flex;
        align-items: flex-start;
        gap: 12px;
    }

    .toast-content i {
        font-size: 24px;
        color: #4070f4;
        flex-shrink: 0;
    }

    .toast-message {
        flex: 1;
    }

    .toast-title {
        font-weight: 600;
        color: #343a40;
        margin-bottom: 4px;
    }

    .toast-text {
        color: #6c757d;
        font-size: 14px;
    }

    .toast-progress {
        position: absolute;
        bottom: 0;
        left: 0;
        height: 3px;
        background: #4070f4;
        width: 100%;
        animation: progress 3s linear forwards;
    }

    @keyframes progress {
        from { width: 100%; }
        to { width: 0%; }
    }
`;
document.head.appendChild(style);