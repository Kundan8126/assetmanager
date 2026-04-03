USE [AssetMangementSusystem_IISPL]
GO
SET NOCOUNT ON;
GO

/*
    Default login:
    User Code : SUPERADMIN
    Password  : Admin@123
*/

IF NOT EXISTS (
    SELECT 1
    FROM dbo.LU_DETAILS
    WHERE LUMasterID = 1
      AND LUID = 1
)
BEGIN
    RAISERROR('Role seed data is missing. Run seed_data.sql first.', 16, 1);
    RETURN;
END
GO

IF EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserCode = 'SUPERADMIN')
BEGIN
    UPDATE dbo.MAS_USERS
    SET
        FullName = 'System Administrator',
        DisplayName = 'System Administrator',
        Mobile = '9999999999',
        Phone = NULL,
        Email = 'superadmin@iispl.local',
        IsActive = 1,
        RoleId = 1,
        [Password] = 'Admin@123',
        IsLoginAllowed = 1,
        UpdatedOn = GETDATE(),
        UpdatedById = UserId
    WHERE UserCode = 'SUPERADMIN';
END
ELSE
BEGIN
    INSERT INTO dbo.MAS_USERS
    (
        UserCode,
        FullName,
        DisplayName,
        Mobile,
        Phone,
        Email,
        IsActive,
        RoleId,
        [Password],
        IsLoginAllowed,
        CreatedOn,
        CreatedById,
        UpdatedOn,
        UpdatedById
    )
    VALUES
    (
        'SUPERADMIN',
        'System Administrator',
        'System Administrator',
        '9999999999',
        NULL,
        'superadmin@iispl.local',
        1,
        1,
        'Admin@123',
        1,
        GETDATE(),
        NULL,
        GETDATE(),
        NULL
    );
END
GO
