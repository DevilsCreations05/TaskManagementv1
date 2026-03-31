const TableModule = (() => {
    const fetchAndRenderTable = (config) => {
        const { fieldIds, apiUrl, tableContainerId, sp_procedure, tableStyles, pageIndex = 0, pageSize = 2 } = config;

        const params = {};
        fieldIds.forEach(id => {
            const element = document.getElementById(id);
            if (element) {
                let paramName = id.replace(/^cphContent_/, '');
                if ($(element).hasClass("select2-filter")) {
                    //params[paramName] = $(element).val();  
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
            data: JSON.stringify({ filters: params, sp_procedure: sp_procedure, pageIndex: pageIndex, pageSize: pageSize }), // Send parameters as JSON
            dataType: "json", // Expect JSON response
            success: (response) => {
                clearAllPopups();
                removeLoading("tableContainer")
                if (response && response.d) {
                    //hideLoader(tableContainerId);
                    const { data, totalRecords } = response.d;
                    if (!data || totalRecords === 0) {
                        $("#cphContent_ancExport").hide();
                    } else {
                        $("#cphContent_ancExport").show();
                    }

                    if (totalRecords === 0) {
                        // If no records, show message in the table container
                        $("#" + tableContainerId).html(`
                    <div class="no-records" style="text-align: center; padding: 20px; font-size: 16px; color: #666;">
                        No Records Found
                    </div>
                `);

                        return;
                    }

                    renderTable(data, tableContainerId, tableStyles); // Pass data to render function
                    //updateRecordCountDisplay(data.length, totalRecords, tableContainerId);
                    updateRecordCountDisplay(pageIndex, pageSize, totalRecords, tableContainerId);
                    renderPagination(totalRecords, pageIndex, pageSize, (newPageIndex) => {
                        fetchAndRenderTable({ ...config, pageIndex: newPageIndex });
                    })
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
            }
        });
    };

    const renderTable = (data, containerId, styles = {}) => {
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