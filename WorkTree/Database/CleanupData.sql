-- ============================================================
-- DATA CLEANUP SCRIPT
-- Clears all employee (except Admin), project, task, chat,
-- devhub, and work status data.
-- KEEPS: Admin employees, Roles, Pages, Permissions,
--        StatusMaster, AdminWorkStatusSettings
-- ============================================================
-- !! BACKUP YOUR DATABASE BEFORE RUNNING THIS SCRIPT !!
-- ============================================================

BEGIN TRANSACTION;
BEGIN TRY

    -- =============================================
    -- 1. DAILY WORK STATUS (child first)
    -- =============================================
    -- tbl_WorkStatusDetails has CASCADE DELETE from tbl_DailyWorkStatus,
    -- but also has FKs to Tasks/Assignments, so delete explicitly first
    DELETE FROM tbl_WorkStatusDetails;
    PRINT 'Cleared tbl_WorkStatusDetails';

    DELETE FROM tbl_DailyWorkStatus;
    PRINT 'Cleared tbl_DailyWorkStatus';

    -- =============================================
    -- 2. TASK APPROVALS
    -- =============================================
    DELETE FROM tbl_TaskApprovals;
    PRINT 'Cleared tbl_TaskApprovals';

    -- =============================================
    -- 3. TASK ASSIGNMENTS
    -- =============================================
    DELETE FROM tbl_TaskAssignments;
    PRINT 'Cleared tbl_TaskAssignments';

    -- =============================================
    -- 4. TASKS
    -- =============================================
    DELETE FROM tbl_Tasks;
    PRINT 'Cleared tbl_Tasks';

    -- =============================================
    -- 5. PROJECT-RELATED
    -- =============================================
    DELETE FROM tbl_ProjectNotes;
    PRINT 'Cleared tbl_ProjectNotes';

    DELETE FROM tbl_ProjectConfig;
    PRINT 'Cleared tbl_ProjectConfig';

    DELETE FROM tbl_ProjectMaster;
    PRINT 'Cleared tbl_ProjectMaster';

    -- =============================================
    -- 6. DEVHUB
    -- =============================================
    DELETE FROM tbl_DevPostLikes;
    PRINT 'Cleared tbl_DevPostLikes';

    DELETE FROM tbl_DevPosts;
    PRINT 'Cleared tbl_DevPosts';

    -- =============================================
    -- 7. CHAT SYSTEM
    -- =============================================
    DELETE FROM tbl_ChatMessages;
    PRINT 'Cleared tbl_ChatMessages';

    DELETE FROM tbl_ChatUnreadCounts;
    PRINT 'Cleared tbl_ChatUnreadCounts';

    DELETE FROM tbl_ChatParticipants;
    PRINT 'Cleared tbl_ChatParticipants';

    DELETE FROM tbl_ChatConversations;
    PRINT 'Cleared tbl_ChatConversations';

    DELETE FROM tbl_ChatOnlineUsers;
    PRINT 'Cleared tbl_ChatOnlineUsers';

    -- =============================================
    -- 8. USER WORK SETTINGS (non-admin)
    -- =============================================
    DELETE FROM tbl_UserWorkSettings
    WHERE EmployeeID NOT IN (
        SELECT ur.EmployeeID FROM tbl_UserRole ur
        INNER JOIN tbl_Roles r ON ur.RoleID = r.RoleID
        WHERE r.RoleName = 'Admin' AND ur.IsActive = 1
    );
    PRINT 'Cleared non-admin tbl_UserWorkSettings';

    -- =============================================
    -- 9. EMPLOYEE POINTS (reset non-admin)
    -- =============================================
    IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('tbl_Employees') AND name = 'TotalPoints')
    BEGIN
        UPDATE tbl_Employees SET TotalPoints = 0
        WHERE EmployeeID NOT IN (
            SELECT ur.EmployeeID FROM tbl_UserRole ur
            INNER JOIN tbl_Roles r ON ur.RoleID = r.RoleID
            WHERE r.RoleName = 'Admin' AND ur.IsActive = 1
        );
        PRINT 'Reset TotalPoints for non-admin employees';
    END

    -- =============================================
    -- 10. USER ROLES (non-admin employees)
    -- =============================================
    DELETE FROM tbl_UserRole
    WHERE EmployeeID NOT IN (
        SELECT ur2.EmployeeID FROM tbl_UserRole ur2
        INNER JOIN tbl_Roles r ON ur2.RoleID = r.RoleID
        WHERE r.RoleName = 'Admin' AND ur2.IsActive = 1
    );
    PRINT 'Cleared non-admin tbl_UserRole entries';

    -- =============================================
    -- 11. EMPLOYEES (non-admin)
    -- =============================================
    DELETE FROM tbl_Employees
    WHERE EmployeeID NOT IN (
        SELECT ur.EmployeeID FROM tbl_UserRole ur
        INNER JOIN tbl_Roles r ON ur.RoleID = r.RoleID
        WHERE r.RoleName = 'Admin' AND ur.IsActive = 1
    );
    PRINT 'Cleared non-admin tbl_Employees';

    -- =============================================
    -- 12. RESEED IDENTITY COLUMNS
    -- =============================================
    DBCC CHECKIDENT ('tbl_Tasks', RESEED, 0);
    DBCC CHECKIDENT ('tbl_TaskAssignments', RESEED, 0);
    DBCC CHECKIDENT ('tbl_TaskApprovals', RESEED, 0);
    DBCC CHECKIDENT ('tbl_ProjectMaster', RESEED, 0);
    DBCC CHECKIDENT ('tbl_DailyWorkStatus', RESEED, 0);
    DBCC CHECKIDENT ('tbl_WorkStatusDetails', RESEED, 0);
    DBCC CHECKIDENT ('tbl_DevPosts', RESEED, 0);
    DBCC CHECKIDENT ('tbl_DevPostLikes', RESEED, 0);
    DBCC CHECKIDENT ('tbl_ChatConversations', RESEED, 0);
    DBCC CHECKIDENT ('tbl_ChatMessages', RESEED, 0);
    PRINT 'Identity columns reseeded';

    -- =============================================
    -- VERIFICATION
    -- =============================================
    PRINT '';
    PRINT '========== VERIFICATION ==========';

    SELECT 'Remaining Employees' AS [Check], COUNT(*) AS [Count] FROM tbl_Employees
    UNION ALL
    SELECT 'Remaining UserRoles', COUNT(*) FROM tbl_UserRole
    UNION ALL
    SELECT 'Tasks (should be 0)', COUNT(*) FROM tbl_Tasks
    UNION ALL
    SELECT 'Projects (should be 0)', COUNT(*) FROM tbl_ProjectMaster
    UNION ALL
    SELECT 'StatusMaster (kept)', COUNT(*) FROM tbl_StatusMaster
    UNION ALL
    SELECT 'Pages (kept)', COUNT(*) FROM tbl_Pages
    UNION ALL
    SELECT 'PagePermissions (kept)', COUNT(*) FROM tbl_PageRolePermissions
    UNION ALL
    SELECT 'Roles (kept)', COUNT(*) FROM tbl_Roles;

    COMMIT TRANSACTION;
    PRINT '';
    PRINT 'DATA CLEANUP COMPLETED SUCCESSFULLY';

END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT 'ERROR - ROLLED BACK: ' + ERROR_MESSAGE();
END CATCH
