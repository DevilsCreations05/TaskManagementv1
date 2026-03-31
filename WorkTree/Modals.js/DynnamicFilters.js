// Dynamic Filters — loads filter dropdowns and manages toggle
function loadDynamicFilter(opts) {
    var filterName = opts.filterName;
    var webMethod = opts.webMethod;
    var textField = opts.textField;
    var valueField = opts.valueField;
    var isMulti = opts.isMulti !== false;

    $.ajax({
        type: "POST",
        url: "BaseMethods.aspx/" + webMethod,
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            if (response.d && response.d.success) {
                var options = '';
                var data = response.d.data || [];
                for (var i = 0; i < data.length; i++) {
                    options += '<option value="' + data[i][valueField] + '">' + data[i][textField] + '</option>';
                }

                var selectId = filterName.replace(/\s+/g, '');
                var html = '<div class="dynamic-filter">' +
                    '<label for="' + selectId + '">' + filterName + '</label>' +
                    '<select class="select2-filter" id="' + selectId + '"' + (isMulti ? ' multiple' : '') + '>' +
                    options +
                    '</select></div>';

                $('#dynamicFiltersContainer').append(html);
                $('#' + selectId).select2({
                    width: '250px',
                    placeholder: 'Select...',
                    allowClear: true
                });
            }
        },
        error: function (xhr) {
            console.error("Filter AJAX Error:", xhr.responseText);
        }
    });
}

// Toggle filter panel — jQuery slideToggle for smooth animation
function toggleFilterPanel() {
    var panel = $('#filterPanel');
    var btn = $('#toggleFilter');
    panel.slideToggle(250, function () {
        btn.toggleClass('active', panel.is(':visible'));
    });
}

function closeFilterPanel() {
    $('#filterPanel').slideUp(200);
    $('#toggleFilter').removeClass('active');
}

// Default toggle binding — pages can override with .off('click') before rebinding
$(document).ready(function () {
    // Bind toggle button
    $('#toggleFilter').on('click', function () {
        toggleFilterPanel();
    });

    // Bind Apply button (if #btnLogFilters exists)
    $('#btnLogFilters').on('click', function () {
        closeFilterPanel();
    });
});
