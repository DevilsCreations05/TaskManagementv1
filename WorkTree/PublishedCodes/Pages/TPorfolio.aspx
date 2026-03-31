<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="TPorfolio.aspx.cs" Inherits="WorkTree.Pages.TPorfolio" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
     <meta name="viewport" content="width=device-width, initial-scale=1.0">
<link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
<script src="https://unpkg.com/@lottiefiles/lottie-player@latest/dist/lottie-player.js"></script>
<style>
    @keyframes fade-in {
        from { opacity: 0; transform: translateY(20px); }
        to { opacity: 1; transform: translateY(0); }
    }
    .animate-fade-in {
        animation: fade-in 0.8s ease-out forwards;
    }
</style>

</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="max-w-6xl mx-auto p-6 bg-white rounded-xl shadow-lg space-y-6 animate-fade-in" style="margin-top: 80px;">
    <div class="flex flex-col md:flex-row items-center space-y-4 md:space-x-8">
<img id="profilePic"
     class="w-40 h-40 rounded-full shadow-md border-4 border-indigo-500 hover:scale-105 transition-transform duration-300"
     src="../images/DefaultProfile.png"
     onerror="this.onerror=null; this.src='../images/DefaultProfile.png';"
     alt="Profile Picture" />
        <div class="text-center md:text-left">
            <h2 id="employeeName" class="text-3xl font-bold text-gray-800">Devils Domain</h2>
            <p id="role" class="text-lg text-indigo-600">Software Developer</p>
            <p id="department" class="text-sm text-gray-500 mt-1">Department: Dev Team</p>
            <p id="experience" class="text-sm text-gray-500">Experience: 2 Years</p>
        </div>
    </div>

    <div class="grid grid-cols-1 md:grid-cols-3 gap-6 text-center">
        <div class="bg-indigo-100 rounded-xl p-4 shadow hover:shadow-lg transition">
            <h4 class="text-xl font-semibold text-indigo-700">Total Points</h4>
            <p id="totalPoints" class="text-2xl mt-2 text-indigo-900 font-bold">0</p>
        </div>
        <div class="bg-green-100 rounded-xl p-4 shadow hover:shadow-lg transition">
            <h4 class="text-xl font-semibold text-green-700">Tasks Completed</h4>
            <p id="tasksCompleted" class="text-2xl mt-2 text-green-900 font-bold">0</p>
        </div>
        <div class="bg-yellow-100 rounded-xl p-4 shadow hover:shadow-lg transition">
            <h4 class="text-xl font-semibold text-yellow-700">Tasks In Progress</h4>
            <p id="tasksProgress" class="text-2xl mt-2 text-yellow-900 font-bold">0</p>
        </div>
    </div>
</div>
    <div class="m-10 p-6 bg-white rounded-xl shadow-lg animate-fade-in">
    <h3 class="text-2xl font-bold mb-4 text-gray-800">Last 10 Tasks</h3>
    <div class="overflow-x-auto">
        <table class="min-w-full text-sm text-left text-gray-700 border border-gray-200 rounded-lg">
            <thead class="bg-indigo-600 text-white">
                <tr>
                    <th class="px-4 py-2">Task Title</th>
                    <th class="px-4 py-2">Project</th>
                    <th class="px-4 py-2">Due Date</th>
                    <th class="px-4 py-2">Points</th>
                    <th class="px-4 py-2">Status</th>
                </tr>
            </thead>
            <tbody id="recentTasks" class="bg-white">
                <!-- Rows injected by JS -->
            </tbody>
        </table>
    </div>
</div>

    <script src="../Scripts/jquery-3.6.4.min.js"></script>
<script>
    document.addEventListener("DOMContentLoaded", function () {
        $.ajax({
            type: "POST",
            url: "TPorfolio.aspx/GetPortfolioData",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                if (response.d.success) {
                    const data = response.d.profile[0];

                    $("#employeeName").text(data.EmployeeName);
                    $("#role").text(data.Role);
                    $("#department").text("Department: " + data.Department);
                    $("#experience").text("Experience: " + data.Experience);
                    $("#totalPoints").text(data.TotalPoints);
                    $("#tasksCompleted").text(data.TasksCompleted);
                    $("#tasksProgress").text(data.TasksInProgress);
                    $("#profilePic").attr("src", getDriveImageUrl(data.ProfilePicture));

                    const tasks = response.d.tasks;
                    const taskBody = $("#recentTasks").empty();

                    tasks.forEach(task => {
                        const statusColor = task.Status === "Completed" ? "text-green-600" : "text-yellow-600";
                        taskBody.append(`
        <tr class="border-b hover:bg-gray-50 transition">
            <td class="px-4 py-2">${task.TaskTitle}</td>
            <td class="px-4 py-2">${task.ProjectName}</td>
            <td class="px-4 py-2">${new Date(task.DueDate).toLocaleDateString()}</td>
            <td class="px-4 py-2">${task.Points}</td>
            <td class="px-4 py-2 font-semibold ${statusColor}">${task.Status}</td>
        </tr>
    `);
                    });

                } else {
                    alert("Error: " + response.d.error);
                }
            },
            error: function (xhr, status, error) {
                console.error(error);
            }
        });
    });
    function getDriveImageUrl(url) {
        if (!url) return '../images/DefaultProfile.png';

        const match = url.match(/\/d\/([a-zA-Z0-9_-]+)\//);
        if (match && match[1]) {
            return `https://lh3.googleusercontent.com/d/${match[1]}`;
        }

        return '../images/DefaultProfile.png';
    }


</script>


</asp:Content>
