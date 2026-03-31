<%@ Page Title="Developer Hub" Language="C#" MasterPageFile="~/MasterPages/MasterPage.Master" AutoEventWireup="true" CodeBehind="DevHub.aspx.cs" Inherits="WorkTree.Pages.DevHub" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="../Libs/fontawesome/css/all.min.css" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
<style>
    /* ============ PAGE LAYOUT ============ */
    .dh-page {
        max-width: 1200px;
        margin: 30px auto;
        padding: 0 20px;
    }

    /* ============ HEADER BAR ============ */
    .dh-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        flex-wrap: wrap;
        gap: 14px;
        margin-bottom: 28px;
    }
    .dh-header h2 {
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        font-size: 1.8rem;
        color: #1a1a1a;
        margin: 0;
        display: flex;
        align-items: center;
        gap: 10px;
    }
    .dh-header h2 i { opacity: 0.5; font-size: 1.4rem; }
    .dh-controls {
        display: flex;
        align-items: center;
        gap: 12px;
        flex-wrap: wrap;
    }
    .dh-search {
        position: relative;
    }
    .dh-search input {
        width: 260px;
        padding: 9px 14px 9px 36px;
        border: 1.5px solid #1a1a1a;
        border-radius: 8px;
        background: #fff;
        font-family: 'Comic Neue', cursive;
        font-size: 0.9rem;
        outline: none;
        transition: box-shadow 0.2s;
        box-sizing: border-box;
    }
    .dh-search input:focus { box-shadow: 3px 3px 0 rgba(26,26,26,0.1); }
    .dh-search i {
        position: absolute;
        left: 12px;
        top: 50%;
        transform: translateY(-50%);
        color: #999;
        font-size: 0.85rem;
    }
    .dh-btn-new {
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        font-size: 0.9rem;
        padding: 9px 22px;
        border: 1.5px solid #1a1a1a;
        border-radius: 8px;
        background: #1a1a1a;
        color: #faf9f6;
        cursor: pointer;
        transition: all 0.2s;
        display: flex;
        align-items: center;
        gap: 6px;
        white-space: nowrap;
    }
    .dh-btn-new:hover {
        background: #faf9f6;
        color: #1a1a1a;
        box-shadow: 3px 3px 0 rgba(26,26,26,0.12);
    }

    /* ============ POST COUNT ============ */
    .dh-meta {
        font-family: 'Comic Neue', cursive;
        color: #888;
        font-size: 0.85rem;
        margin-bottom: 16px;
    }

    /* ============ CARD GRID ============ */
    .dh-grid {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 18px;
        margin-bottom: 28px;
    }

    /* ============ CARD ============ */
    .dh-card {
        background: #fff;
        border: 1.5px solid #d0cdc8;
        border-radius: 10px;
        padding: 16px 16px 12px;
        display: flex;
        flex-direction: column;
        cursor: pointer;
        transition: all 0.22s;
        position: relative;
        height: 260px;
    }
    .dh-card:hover {
        border-color: #1a1a1a;
        box-shadow: 4px 4px 0 rgba(26,26,26,0.09);
        transform: translateY(-2px);
    }
    .dh-card-title {
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        font-size: 1rem;
        color: #1a1a1a;
        margin: 0 0 8px 0;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
        padding-right: 4px;
    }
    .dh-card-body {
        font-family: 'Comic Neue', cursive;
        font-size: 0.85rem;
        color: #444;
        line-height: 1.45;
        flex: 1;
        overflow-y: auto;
        margin-bottom: 10px;
        padding-right: 4px;
        word-break: break-word;
    }
    .dh-card-body::-webkit-scrollbar { width: 4px; }
    .dh-card-body::-webkit-scrollbar-thumb { background: #ccc; border-radius: 4px; }
    .dh-card-footer {
        border-top: 1px solid #eee;
        padding-top: 8px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        flex-shrink: 0;
    }
    .dh-card-author {
        display: flex;
        align-items: center;
        gap: 6px;
    }
    .dh-avatar {
        width: 26px;
        height: 26px;
        border-radius: 50%;
        background: #1a1a1a;
        color: #faf9f6;
        display: flex;
        align-items: center;
        justify-content: center;
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        font-size: 0.7rem;
        flex-shrink: 0;
    }
    .dh-card-info {
        font-family: 'Comic Neue', cursive;
        font-size: 0.75rem;
        color: #888;
        line-height: 1.3;
    }
    .dh-card-info strong {
        color: #1a1a1a;
        font-size: 0.8rem;
    }
    .dh-card-like {
        font-family: 'Comic Neue', cursive;
        font-size: 0.85rem;
        color: #999;
        display: flex;
        align-items: center;
        gap: 4px;
        cursor: pointer;
        transition: color 0.2s;
        padding: 2px 6px;
        border-radius: 4px;
        flex-shrink: 0;
    }
    .dh-card-like:hover { color: #e15759; }
    .dh-card-like.liked { color: #e15759; font-weight: 700; }
    .dh-card-like.liked i { font-weight: 900; }
    .dh-owner-badge {
        position: absolute;
        top: 10px;
        right: 10px;
        font-size: 0.65rem;
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        background: #1a1a1a;
        color: #faf9f6;
        padding: 2px 8px;
        border-radius: 4px;
    }

    /* ============ LOADING ============ */
    .dh-loader {
        text-align: center;
        padding: 60px 0;
        font-family: 'Comic Neue', cursive;
        color: #888;
    }
    .dh-loader i { font-size: 2rem; margin-bottom: 12px; display: block; }

    /* ============ EMPTY STATE ============ */
    .dh-empty {
        text-align: center;
        padding: 60px 20px;
        font-family: 'Comic Neue', cursive;
        color: #999;
    }
    .dh-empty i { font-size: 3rem; margin-bottom: 14px; display: block; opacity: 0.4; }
    .dh-empty p { font-size: 1.1rem; margin: 0; }
    .dh-empty .sub { font-size: 0.85rem; margin-top: 6px; }

    /* ============ PAGINATION ============ */
    .dh-pagination {
        display: flex;
        justify-content: center;
        align-items: center;
        gap: 6px;
        margin-bottom: 40px;
        flex-wrap: wrap;
    }
    .dh-pg-btn {
        font-family: 'Comic Neue', cursive;
        font-weight: 700;
        font-size: 0.85rem;
        width: 36px;
        height: 36px;
        display: flex;
        align-items: center;
        justify-content: center;
        border: 1.5px solid #d0cdc8;
        border-radius: 6px;
        background: #fff;
        color: #1a1a1a;
        cursor: pointer;
        transition: all 0.2s;
    }
    .dh-pg-btn:hover {
        border-color: #1a1a1a;
        box-shadow: 2px 2px 0 rgba(26,26,26,0.08);
    }
    .dh-pg-btn.active {
        background: #1a1a1a;
        color: #faf9f6;
        border-color: #1a1a1a;
    }
    .dh-pg-btn.disabled {
        opacity: 0.3;
        cursor: default;
        pointer-events: none;
    }
    .dh-pg-dots {
        font-family: 'Comic Neue', cursive;
        color: #999;
        padding: 0 4px;
    }

    /* ============ RESPONSIVE ============ */
    @media (max-width: 1024px) {
        .dh-grid { grid-template-columns: repeat(3, 1fr); }
    }
    @media (max-width: 768px) {
        .dh-grid { grid-template-columns: repeat(2, 1fr); }
        .dh-header { flex-direction: column; align-items: flex-start; }
        .dh-search input { width: 220px; }
    }
    @media (max-width: 480px) {
        .dh-grid { grid-template-columns: 1fr; }
        .dh-page { margin: 16px auto; }
        .dh-card { height: 220px; }
    }
</style>

<div class="dh-page">
    <!-- Header -->
    <div class="dh-header">
        <h2><i class="fas fa-code"></i> Developer Hub</h2>
        <div class="dh-controls">
            <div class="dh-search">
                <i class="fas fa-search"></i>
                <input type="text" id="dhSearch" placeholder="Filter by title..." autocomplete="off" />
            </div>
            <button type="button" class="dh-btn-new" id="btnNewPost">
                <i class="fas fa-plus"></i> New Post
            </button>
        </div>
    </div>

    <!-- Meta info -->
    <div class="dh-meta" id="dhMeta"></div>

    <!-- Loading state -->
    <div class="dh-loader" id="dhLoader" style="display:none;">
        <i class="fas fa-circle-notch fa-spin"></i>
        Loading posts...
    </div>

    <!-- Empty state -->
    <div class="dh-empty" id="dhEmpty" style="display:none;">
        <i class="fas fa-comments"></i>
        <p>No posts yet</p>
        <p class="sub">Be the first to share a query, issue, or solution!</p>
    </div>

    <!-- Card grid -->
    <div class="dh-grid" id="dhGrid"></div>

    <!-- Pagination -->
    <div class="dh-pagination" id="dhPagination"></div>
</div>

<script>
$(document).ready(function () {
    var PAGE_SIZE = 20;
    var currentPage = 1;
    var searchTimer = null;

    // =============================================
    // LOAD POSTS
    // =============================================
    function loadPosts(page, search) {
        page = page || 1;
        search = (search !== undefined) ? search : $('#dhSearch').val();

        $('#dhLoader').show();
        $('#dhGrid').empty();
        $('#dhPagination').empty();
        $('#dhEmpty').hide();
        $('#dhMeta').text('');

        $.ajax({
            type: 'POST',
            url: 'DevHub.aspx/GetPosts',
            data: JSON.stringify({ page: page, pageSize: PAGE_SIZE, search: search }),
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            success: function (resp) {
                $('#dhLoader').hide();
                var d = resp.d;
                if (!d.success) {
                    Swal.fire({ icon: 'error', title: 'Error', text: d.message });
                    return;
                }

                currentPage = d.currentPage;

                if (d.posts.length === 0) {
                    $('#dhEmpty').show();
                    if (search) {
                        $('#dhEmpty').find('p:first').text('No posts found');
                        $('#dhEmpty').find('.sub').text('Try a different search term.');
                    } else {
                        $('#dhEmpty').find('p:first').text('No posts yet');
                        $('#dhEmpty').find('.sub').text('Be the first to share a query, issue, or solution!');
                    }
                    return;
                }

                $('#dhMeta').text(d.totalCount + ' post' + (d.totalCount !== 1 ? 's' : '') + (search ? ' matching "' + search + '"' : ''));

                // Render cards
                d.posts.forEach(function (p) {
                    // Cache post data for popup
                    postsCache[p.postId] = p;
                    var initial = p.employeeName.charAt(0).toUpperCase();
                    var card = $(
                        '<div class="dh-card" data-id="' + p.postId + '">' +
                            (p.isOwner ? '<span class="dh-owner-badge">You</span>' : '') +
                            '<div class="dh-card-title" title="' + escHtml(p.title) + '">' + escHtml(p.title) + '</div>' +
                            '<div class="dh-card-body">' + escHtml(p.content).replace(/\n/g, '<br>') + '</div>' +
                            '<div class="dh-card-footer">' +
                                '<div class="dh-card-author">' +
                                    '<div class="dh-avatar">' + initial + '</div>' +
                                    '<div class="dh-card-info"><strong>' + escHtml(p.employeeName) + '</strong><br>' + p.createdDate + '</div>' +
                                '</div>' +
                                '<div class="dh-card-like ' + (p.userLiked ? 'liked' : '') + '" data-id="' + p.postId + '">' +
                                    '<i class="fa' + (p.userLiked ? 's' : 'r') + ' fa-heart"></i> <span>' + p.likeCount + '</span>' +
                                '</div>' +
                            '</div>' +
                        '</div>'
                    );
                    $('#dhGrid').append(card);
                });

                // Render pagination
                if (d.totalPages > 1) {
                    renderPagination(d.currentPage, d.totalPages);
                }

                // GSAP entrance
                if (typeof gsap !== 'undefined') {
                    gsap.from('.dh-card', {
                        opacity: 0, y: 18, duration: 0.35,
                        stagger: 0.04, ease: 'power2.out', clearProps: 'all'
                    });
                }
            },
            error: function () {
                $('#dhLoader').hide();
                Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to load posts.' });
            }
        });
    }

    // =============================================
    // PAGINATION
    // =============================================
    function renderPagination(current, total) {
        var $pg = $('#dhPagination');
        $pg.empty();

        // Prev
        $pg.append('<div class="dh-pg-btn ' + (current === 1 ? 'disabled' : '') + '" data-page="' + (current - 1) + '"><i class="fas fa-chevron-left"></i></div>');

        var pages = getPageRange(current, total);
        pages.forEach(function (p) {
            if (p === '...') {
                $pg.append('<span class="dh-pg-dots">...</span>');
            } else {
                $pg.append('<div class="dh-pg-btn ' + (p === current ? 'active' : '') + '" data-page="' + p + '">' + p + '</div>');
            }
        });

        // Next
        $pg.append('<div class="dh-pg-btn ' + (current === total ? 'disabled' : '') + '" data-page="' + (current + 1) + '"><i class="fas fa-chevron-right"></i></div>');
    }

    function getPageRange(current, total) {
        if (total <= 7) {
            var arr = [];
            for (var i = 1; i <= total; i++) arr.push(i);
            return arr;
        }
        var pages = [1];
        if (current > 3) pages.push('...');
        for (var j = Math.max(2, current - 1); j <= Math.min(total - 1, current + 1); j++) {
            pages.push(j);
        }
        if (current < total - 2) pages.push('...');
        pages.push(total);
        return pages;
    }

    // =============================================
    // VIEW POST POPUP
    // =============================================
    function viewPost(postData) {
        var p = postData;
        var editedTag = p.updatedDate ? '<br><span style="font-size:0.78rem;color:#aaa;">(edited ' + p.updatedDate + ')</span>' : '';
        var ownerBtns = p.isOwner
            ? '<button id="swalEditPost" class="swal2-styled" style="background:#faf9f6;color:#1a1a1a;border:1.5px solid #1a1a1a;border-radius:8px;font-family:Comic Neue,cursive;font-weight:700;padding:8px 20px;margin:0 6px;font-size:0.85rem;"><i class="fas fa-pen"></i> Edit</button>' +
              '<button id="swalDeletePost" class="swal2-styled" style="background:#faf9f6;color:#e15759;border:1.5px solid #e15759;border-radius:8px;font-family:Comic Neue,cursive;font-weight:700;padding:8px 20px;margin:0 6px;font-size:0.85rem;"><i class="fas fa-trash"></i> Delete</button>'
            : '';

        Swal.fire({
            html:
                '<div style="text-align:left;font-family:Comic Neue,cursive;">' +
                    '<h3 style="font-weight:700;font-size:1.3rem;margin:0 0 14px 0;color:#1a1a1a;word-break:break-word;">' + escHtml(p.title) + '</h3>' +
                    '<div style="border-top:1px solid #eee;padding-top:14px;font-size:0.92rem;color:#333;line-height:1.6;max-height:350px;overflow-y:auto;word-break:break-word;white-space:pre-wrap;">' + escHtml(p.content) + '</div>' +
                    '<div style="border-top:1px solid #eee;margin-top:16px;padding-top:12px;display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;">' +
                        '<div style="font-size:0.82rem;color:#888;">' +
                            '<strong style="color:#1a1a1a;">' + escHtml(p.employeeName) + '</strong> &middot; ' + p.createdDate + editedTag +
                        '</div>' +
                        '<div class="dh-card-like ' + (p.userLiked ? 'liked' : '') + '" data-id="' + p.postId + '" style="font-size:1rem;cursor:pointer;">' +
                            '<i class="fa' + (p.userLiked ? 's' : 'r') + ' fa-heart"></i> <span>' + p.likeCount + '</span>' +
                        '</div>' +
                    '</div>' +
                    (ownerBtns ? '<div style="margin-top:14px;text-align:right;">' + ownerBtns + '</div>' : '') +
                '</div>',
            showConfirmButton: false,
            showCloseButton: true,
            width: 580,
            padding: '24px 28px',
            didOpen: function () {
                // Like in popup
                $('.swal2-popup .dh-card-like').off('click').on('click', function (e) {
                    e.stopPropagation();
                    toggleLike(p.postId, $(this));
                });
                // Edit
                $('#swalEditPost').off('click').on('click', function () {
                    Swal.close();
                    showEditForm(p);
                });
                // Delete
                $('#swalDeletePost').off('click').on('click', function () {
                    Swal.close();
                    confirmDelete(p.postId);
                });
            }
        });
    }

    // =============================================
    // CREATE POST
    // =============================================
    function showCreateForm() {
        Swal.fire({
            title: 'New Post',
            html:
                '<div style="text-align:left;font-family:Comic Neue,cursive;">' +
                    '<label style="font-weight:700;font-size:0.9rem;display:block;margin-bottom:4px;">Title</label>' +
                    '<input id="swalTitle" class="swal2-input" style="width:100%;box-sizing:border-box;border:1.5px solid #1a1a1a;border-radius:8px;font-family:Comic Neue,cursive;margin:0 0 14px 0;" placeholder="What\'s the topic?">' +
                    '<label style="font-weight:700;font-size:0.9rem;display:block;margin-bottom:4px;">Details</label>' +
                    '<textarea id="swalContent" class="swal2-textarea" style="width:100%;box-sizing:border-box;border:1.5px solid #1a1a1a;border-radius:8px;font-family:Comic Neue,cursive;min-height:150px;margin:0;resize:vertical;" placeholder="Describe the issue, query, or solution..."></textarea>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: '<i class="fas fa-paper-plane"></i> Post',
            cancelButtonText: 'Cancel',
            width: 520,
            padding: '20px 24px',
            preConfirm: function () {
                var title = $('#swalTitle').val().trim();
                var content = $('#swalContent').val().trim();
                if (!title || !content) {
                    Swal.showValidationMessage('Both title and content are required.');
                    return false;
                }
                return { title: title, content: content };
            }
        }).then(function (result) {
            if (!result.isConfirmed) return;
            $.ajax({
                type: 'POST',
                url: 'DevHub.aspx/CreatePost',
                data: JSON.stringify({ title: result.value.title, content: result.value.content }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (resp) {
                    if (resp.d.success) {
                        Swal.fire({ icon: 'success', title: 'Posted!', text: resp.d.message, timer: 1500, showConfirmButton: false });
                        loadPosts(1);
                    } else {
                        Swal.fire({ icon: 'error', title: 'Error', text: resp.d.message });
                    }
                },
                error: function () {
                    Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to create post.' });
                }
            });
        });
    }

    // =============================================
    // EDIT POST
    // =============================================
    function showEditForm(p) {
        Swal.fire({
            title: 'Edit Post',
            html:
                '<div style="text-align:left;font-family:Comic Neue,cursive;">' +
                    '<label style="font-weight:700;font-size:0.9rem;display:block;margin-bottom:4px;">Title</label>' +
                    '<input id="swalTitle" class="swal2-input" value="' + escAttr(p.title) + '" style="width:100%;box-sizing:border-box;border:1.5px solid #1a1a1a;border-radius:8px;font-family:Comic Neue,cursive;margin:0 0 14px 0;">' +
                    '<label style="font-weight:700;font-size:0.9rem;display:block;margin-bottom:4px;">Details</label>' +
                    '<textarea id="swalContent" class="swal2-textarea" style="width:100%;box-sizing:border-box;border:1.5px solid #1a1a1a;border-radius:8px;font-family:Comic Neue,cursive;min-height:150px;margin:0;resize:vertical;">' + escHtml(p.content) + '</textarea>' +
                '</div>',
            showCancelButton: true,
            confirmButtonText: '<i class="fas fa-save"></i> Save',
            cancelButtonText: 'Cancel',
            width: 520,
            padding: '20px 24px',
            preConfirm: function () {
                var title = $('#swalTitle').val().trim();
                var content = $('#swalContent').val().trim();
                if (!title || !content) {
                    Swal.showValidationMessage('Both title and content are required.');
                    return false;
                }
                return { title: title, content: content };
            }
        }).then(function (result) {
            if (!result.isConfirmed) return;
            $.ajax({
                type: 'POST',
                url: 'DevHub.aspx/UpdatePost',
                data: JSON.stringify({ postId: p.postId, title: result.value.title, content: result.value.content }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (resp) {
                    if (resp.d.success) {
                        Swal.fire({ icon: 'success', title: 'Updated!', text: resp.d.message, timer: 1500, showConfirmButton: false });
                        loadPosts(currentPage);
                    } else {
                        Swal.fire({ icon: 'error', title: 'Error', text: resp.d.message });
                    }
                },
                error: function () {
                    Swal.fire({ icon: 'error', title: 'Error', text: 'Failed to update post.' });
                }
            });
        });
    }

    // =============================================
    // DELETE POST
    // =============================================
    function confirmDelete(postId) {
        Swal.fire({
            title: 'Delete this post?',
            text: 'This action cannot be undone.',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonText: 'Yes, delete',
            cancelButtonText: 'Cancel'
        }).then(function (result) {
            if (!result.isConfirmed) return;
            $.ajax({
                type: 'POST',
                url: 'DevHub.aspx/DeletePost',
                data: JSON.stringify({ postId: postId }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (resp) {
                    if (resp.d.success) {
                        Swal.fire({ icon: 'success', title: 'Deleted', timer: 1200, showConfirmButton: false });
                        loadPosts(currentPage);
                    } else {
                        Swal.fire({ icon: 'error', title: 'Error', text: resp.d.message });
                    }
                }
            });
        });
    }

    // =============================================
    // TOGGLE LIKE
    // =============================================
    function toggleLike(postId, $el) {
        $.ajax({
            type: 'POST',
            url: 'DevHub.aspx/ToggleLike',
            data: JSON.stringify({ postId: postId }),
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            success: function (resp) {
                if (!resp.d.success) return;
                var liked = resp.d.liked;
                var count = resp.d.likeCount;

                // Update all matching like buttons (grid + popup)
                $('.dh-card-like[data-id="' + postId + '"]').each(function () {
                    var $btn = $(this);
                    $btn.toggleClass('liked', liked);
                    $btn.find('i').attr('class', liked ? 'fas fa-heart' : 'far fa-heart');
                    $btn.find('span').text(count);
                });
            }
        });
    }

    // =============================================
    // HELPERS
    // =============================================
    function escHtml(s) {
        var d = document.createElement('div');
        d.appendChild(document.createTextNode(s));
        return d.innerHTML;
    }
    function escAttr(s) {
        return escHtml(s).replace(/"/g, '&quot;');
    }

    // Keep post data for popup - store on grid
    var postsCache = {};

    // =============================================
    // EVENT HANDLERS
    // =============================================

    // Search with debounce
    $('#dhSearch').on('input', function () {
        clearTimeout(searchTimer);
        var val = $(this).val();
        searchTimer = setTimeout(function () {
            loadPosts(1, val);
        }, 400);
    });

    // New post
    $('#btnNewPost').on('click', function () {
        showCreateForm();
    });

    // Card click → view popup
    $(document).on('click', '.dh-card', function (e) {
        // Don't trigger popup when clicking like button
        if ($(e.target).closest('.dh-card-like').length) return;
        var postId = $(this).data('id');
        var postData = postsCache[postId];
        if (!postData) return;
        // Get live like state from the card
        var $card = $(this);
        postData.userLiked = $card.find('.dh-card-like').hasClass('liked');
        postData.likeCount = parseInt($card.find('.dh-card-like span').text()) || 0;
        viewPost(postData);
    });

    // Like click on card
    $(document).on('click', '.dh-card-like', function (e) {
        e.stopPropagation();
        var postId = $(this).data('id');
        toggleLike(postId, $(this));
    });

    // Pagination click
    $(document).on('click', '.dh-pg-btn:not(.disabled):not(.active)', function () {
        var page = parseInt($(this).data('page'));
        if (page > 0) {
            loadPosts(page);
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }
    });

    // =============================================
    // GSAP ENTRANCE
    // =============================================
    if (typeof gsap !== 'undefined') {
        gsap.from('.dh-header', { opacity: 0, y: -20, duration: 0.4, ease: 'power2.out' });
    }

    // Initial load
    loadPosts(1);

});
</script>
</asp:Content>
