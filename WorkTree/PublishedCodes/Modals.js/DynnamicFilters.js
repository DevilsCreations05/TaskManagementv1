function loadDynamicFilter({ filterName, webMethod, textField, valueField, isMulti = true }) {
    $.ajax({
        type: "POST",
        url: "BaseMethods.aspx/" + webMethod,
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            if (response.d && response.d.success) {
                const options = response.d.data.map(item => {
                    return `<option value="${item[valueField]}">${item[textField]}</option>`;
                }).join('');

                const selectId = filterName.replace(/\s+/g, '');

                const filterHtml = `
                    <div class="dynamic-filter">
                        <label for="${selectId}">${filterName}</label>
                        <select class="select2-filter" id="${selectId}" ${isMulti ? 'multiple' : ''}>
                            ${options}
                        </select>
                    </div>`;

                $('#dynamicFiltersContainer').append(filterHtml);
                $('#' + selectId).select2({ width: '250px', placeholder: 'Select...' });
            } else {
                console.error("Failed to load data:", response.d.error);
            }
        },
        error: function (xhr) {
            console.error("AJAX Error:", xhr.responseText);
        }
    });
}
$(document).ready(function () {
    // Initialize Select2
    $('.select2-filter').select2({
        placeholder: "Select options",
        allowClear: true,
        width: '200px'
    });

    // Start with hidden panel
    $('#filterPanel').addClass('hidden');

    // Toggle filter panel
    $('#toggleFilter').on('click', function () {
        $(this).toggleClass('active');
        toggleFilterPanel();
    });

    // Close panel on Apply Filters
    $('#btnLogFilters').on('click', function () {
        applyFilters(); // Your function
        $('#toggleFilter').removeClass('active');
        closeFilterPanel();
    });

    function toggleFilterPanel() {
        const panel = $('#filterPanel');
        if (panel.hasClass('hidden')) {
            panel.removeClass('hidden').addClass('visible');
        } else {
            panel.removeClass('visible').addClass('hidden');
        }
    }

    function closeFilterPanel() {
        $('#filterPanel').removeClass('visible').addClass('hidden');
    }
});

