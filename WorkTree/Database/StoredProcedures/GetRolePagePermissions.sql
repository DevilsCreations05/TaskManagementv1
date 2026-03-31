CREATE PROCEDURE [dbo].[sp_GetRolePagePermissions]
    @RoleID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        ap.PageID,
        ap.PagePath,
        ap.PageName,
        ap.Module,
        CASE WHEN rp.PageID IS NOT NULL THEN 1 ELSE 0 END AS HasAccess
    FROM 
        tbl_AvailablePages ap
    LEFT JOIN 
        tbl_RolePages rp ON ap.PageID = rp.PageID AND rp.RoleID = @RoleID
    WHERE 
        ap.IsActive = 1
    ORDER BY 
        ap.Module, ap.PageName;
END 