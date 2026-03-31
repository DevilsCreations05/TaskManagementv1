<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="Notes.aspx.cs" Inherits="WorkTree.Pages.Notes" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script src="../Scripts/jquery-3.6.4.min.js"></script>
    <script src="../Scripts/sweetalert2.min.js"></script>
    <link rel="stylesheet" href="../Styles/sweetalert2.min.css" />
<meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script type="text/javascript">
        $(document).ready(function () {
            // Load notes on page load
            loadNotes();

            $(document).on('click', '.viewBtn', function (e) {
                e.preventDefault(); // Stop the default form submission or link behavior

                var noteId = $(this).data("id");
                viewEditNote(noteId); // Open the note for editing
            });
            // Function to load notes from the database using AJAX
            function loadNotes() {
                $.ajax({
                    type: "POST",
                    url: "Notes.aspx/GetNotes",  // WebMethod for retrieving notes
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        var notes = response.d; // Assuming it returns an array of notes
                        var tbody = $("#notesTable tbody");
                        tbody.empty();

                        // Loop through the notes and display them in the table
                        notes.forEach(function (note) {
                            var row = "<tr>" +
                                "<td>" + note.Title + "</td>" +
                                "<td>" + note.Content + "</td>" +
                                "<td><button class='btn btn-info btn-sm viewBtn' data-id='" + note.ID + "'>View</button></td>" +
                                "</tr>";
                            tbody.append(row);
                        });

                       
                    }
                });
            }

            function viewEditNote(noteId) {
                $.ajax({
                    type: "POST",
                    url: "Notes.aspx/GetNoteById",  // WebMethod to get a note by its ID
                    data: JSON.stringify({ id: noteId }),
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        var note = response.d;

                        Swal.fire({
                            title: 'View/Edit Note',
                            html:
                                '<input id="editTitle" class="swal2-input" value="' + note.Title + '" placeholder="Title">' +
                                '<textarea id="editContent" class="swal2-textarea" placeholder="Content">' + note.Content + '</textarea>',
                            focusConfirm: false,
                            showCancelButton: true,
                            showDenyButton: true,  // Add a Deny button for deleting the note
                            confirmButtonText: 'Save',
                            cancelButtonText: 'Cancel',
                            denyButtonText: 'Delete',  // Label for delete button
                            preConfirm: () => {
                                return {
                                    ID: note.ID,
                                    Title: document.getElementById('editTitle').value,
                                    Content: document.getElementById('editContent').value
                                };
                            }
                        }).then((result) => {
                            if (result.isConfirmed) {
                                // Send AJAX request to update the note
                                $.ajax({
                                    type: "POST",
                                    url: "Notes.aspx/UpdateNote",  // WebMethod for updating the note
                                    data: JSON.stringify({ updatedNote: result.value }),  // Wrap in an object with the key 'updatedNote'
                                    contentType: "application/json; charset=utf-8",
                                    success: function () {
                                        Swal.fire('Success', 'Note updated successfully', 'success');
                                        loadNotes(); // Reload notes
                                    },
                                    error: function () {
                                        Swal.fire('Error', 'Failed to update the note', 'error');
                                    }
                                });
                            } else if (result.isDenied) {
                                // Show confirmation dialog for deletion
                                Swal.fire({
                                    title: 'Are you sure?',
                                    text: "You won't be able to revert this!",
                                    icon: 'warning',
                                    showCancelButton: true,
                                    confirmButtonText: 'Yes, delete it!',
                                    cancelButtonText: 'No, cancel'
                                }).then((result) => {
                                    if (result.isConfirmed) {
                                        console.log(note.Id);
                                        $.ajax({
                                            type: "POST",
                                            url: "Notes.aspx/DeleteNote",  // WebMethod for deleting the note
                                            data: JSON.stringify({ id: note.ID }),  // Send the note ID for deletion
                                            contentType: "application/json; charset=utf-8",
                                            success: function () {
                                                Swal.fire('Deleted!', 'Note has been deleted.', 'success');
                                                loadNotes(); // Reload notes after deletion
                                            },
                                            error: function () {
                                                Swal.fire('Error', 'Failed to delete the note', 'error');
                                            }
                                        });
                                    }
                                });
                            }
                        });
                    }
                });
            }

            $("#addNewNoteBtn").click(function () {
                Swal.fire({
                    title: 'Add New Note',
                    html:
                        '<input id="newTitle" class="swal2-input" placeholder="Title">' +
                        '<textarea id="newContent" class="swal2-textarea" placeholder="Content"></textarea>',
                    focusConfirm: false,
                    showCancelButton: true,
                    confirmButtonText: 'Add',
                    cancelButtonText: 'Cancel',
                    preConfirm: () => {
                        return {
                            Title: document.getElementById('newTitle').value,
                            Content: document.getElementById('newContent').value
                        };
                    }
                }).then((result) => {
                    if (result.isConfirmed) {
                        // Perform the AJAX request to save the new note
                        $.ajax({
                            type: "POST",
                            url: "Notes.aspx/AddNote",  // WebMethod for adding a new note
                            data: JSON.stringify({ updatedNote: result.value }),
                            contentType: "application/json; charset=utf-8",
                            success: function () {
                                Swal.fire('Success', 'New note added successfully', 'success');
                                loadNotes(); // Reload notes
                            }
                        });
                    }
                });
            });
        });
    </script>
    <style>
        .NotesContainer{
            width:40%;
            margin-top:10%;
            border:1px solid;
            border-radius:5px;
            
        }
        #editContent,#newContent{
            width:80%;
            float:left;
        }
        #addNewNoteBtn{
            float:right;
            margin:5px;
        }
       
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

      <div class="NotesContainer">
          <div>
        <h2>Notes</h2>
        <span class="btn btn-outline-primary" id="addNewNoteBtn">+ Create Note</span>
        
        <table id="notesTable" class="table table-bordered">
            <thead>
                <tr>
                    <th>Title</th>
                    <th>Content</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
            </tbody>
        </table>
    </div>
      </div>

</asp:Content>
