<!DOCTYPE html>
<html>
<head>
    <title>Popup Table</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.11.5/css/jquery.dataTables.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/hack-font@3/build/web/hack.css">
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="https://cdn.datatables.net/1.11.5/js/jquery.dataTables.min.js"></script>
    <script src="../Scripts/sweetalert2.min.js"></script>
    
    <style>
        /* Base Styles */
        body {
            color: #33ff33;
            font-family: 'Comic Sans MS', monospace;
            background-color: white;
        }

        /* Table Styles */
        table {
            width: 100%;
            border-collapse: collapse;
            background-color: transparent;
        }

        th, td {
            border: 1px solid #33ff33;
            padding: 10px;
            text-align: left;
            background-color: transparent !important;
        }

        th {
            background: linear-gradient(to right, #222, #111);
            color: #33ff33;
            text-transform: uppercase;
        }

        /* Popup Modal */
        .popup-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.7);
            z-index: 1000;
            justify-content: center;
            align-items: center;
        }

        .popup-content {
            background: black;
            border: 2px solid #33ff33;
            padding: 20px;
            width: 80%;
            max-width: 600px;
            border-radius: 10px;
            text-align: center;
            transform: scale(0.8);
            transition: all 0.3s ease-in-out;
        }

        /* Windows/Desktop Animation */
        .popup-overlay.show .popup-content {
            animation: fadeInZoom 0.5s forwards;
        }

        @keyframes fadeInZoom {
            from {
                opacity: 0;
                transform: scale(0.5);
            }
            to {
                opacity: 1;
                transform: scale(1);
            }
        }

        /* Mobile Animation */
        @media (max-width: 768px) {
            .popup-overlay.show .popup-content {
                animation: slideUp 0.5s forwards;
            }

            @keyframes slideUp {
                from {
                    transform: translateY(100%);
                    opacity: 0;
                }
                to {
                    transform: translateY(0);
                    opacity: 1;
                }
            }
        }

        /* Close Button */
        .close-btn {
            background: #33ff33;
            color: black;
            border: none;
            padding: 10px;
            cursor: pointer;
            font-weight: bold;
            text-transform: uppercase;
            margin-top: 10px;
        }

        .close-btn:hover {
            background: #00cc00;
        }
    </style>
</head>
<body>

    <button onclick="showPopup()">Show Table</button>

    <div class="popup-overlay" id="popup">
        <div class="popup-content">
            <table id="hackerTable" class="display">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>Task</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody></tbody>
            </table>
            <button class="close-btn" onclick="hidePopup()">Close</button>
        </div>
    </div>

    <script>
        $(document).ready(function () {
            let table = initializeDataTable();
            handleSaveButtonClick(table);
        });

        function initializeDataTable() {
            return $('#hackerTable').DataTable({
                ajax: {
                    url: 'WebForm7.aspx/GetTasks',
                    type: 'POST',
                    contentType: 'application/json; charset=utf-8',
                    dataType: 'json',
                    dataSrc: function (json) {
                        return json.d.data;
                    }
                },
                columns: [
                    { data: 'Id' },
                    { data: 'Name', render: makeEditable },
                    { data: 'Task', render: makeEditable },
                    { data: null, render: saveButton }
                ]
            });
        }

        function makeEditable(data, type, row) {
            return `<input type='text' class='edit-input' value='${data}' data-id='${row.Id}' data-field='${type}'>`;
        }

        function saveButton() {
            return `<button type="button" class='save-btn'>Save</button>`;
        }

        function handleSaveButtonClick(table) {
            $('#hackerTable tbody').on('click', '.save-btn', function () {
                let row = $(this).closest('tr');
                let id = row.find('input').data('id');
                let name = row.find("input[data-field='Name']").val();
                let task = row.find("input[data-field='Task']").val();

                updateTask(id, name, task, table);
            });
        }

        function updateTask(id, name, task, table) {
            $.ajax({
                url: 'WebForm7.aspx/UpdateTask',
                type: 'POST',
                contentType: 'application/json',
                data: JSON.stringify({ Id: id, Name: name, Task: task }),
                success: function () {
                    Swal.fire('Success', 'Task updated successfully!', 'success');
                    table.ajax.reload();
                },
                error: function () {
                    Swal.fire('Error', 'Failed to update task', 'error');
                }
            });
        }

        function showPopup() {
            $("#popup").addClass("show").fadeIn();
        }

        function hidePopup() {
            $("#popup").removeClass("show").fadeOut();
        }
    </script>

</body>
</html>
