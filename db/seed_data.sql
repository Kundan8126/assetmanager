USE [AssetMangementSusystem_IISPL]
GO
SET NOCOUNT ON;
GO

/*
    Master data mapped from the existing SQL structure and the reference images folder.
    Run this before seed_default_user.sql.
*/

MERGE dbo.LU_MASTER AS target
USING (VALUES
    (1,  'Role'),
    (2,  'Ownership Type'),
    (3,  'Accounting Treatment'),
    (4,  'Asset Type'),
    (5,  'Asset Status'),
    (6,  'Depreciation Method'),
    (7,  'Disposal Type'),
    (8,  'Attachment Type'),
    (9,  'Audit Status'),
    (10, 'Condition Status'),
    (11, 'Location Type'),
    (12, 'Movement Type'),
    (13, 'Unregistered Report Status'),
    (14, 'Unregistered Resolution Status'),
    (15, 'Custodian Type'),
    (16, 'Movement Reason'),
    (17, 'Verification Drive Type'),
    (18, 'Depreciation Run Status'),
    (19, 'Review Status'),
    (20, 'Verification Method'),
    (22, 'Verification Drive Status')
) AS source (LUMasterID, LUMasterDesc)
ON target.LUMasterID = source.LUMasterID
WHEN MATCHED THEN
    UPDATE SET LUMasterDesc = source.LUMasterDesc
WHEN NOT MATCHED THEN
    INSERT (LUMasterID, LUMasterDesc)
    VALUES (source.LUMasterID, source.LUMasterDesc);
GO

MERGE dbo.LU_DETAILS AS target
USING (VALUES
    (1,   1,  'Super Admin', 1),
    (2,   1,  'Admin', 2),
    (3,   1,  'IT-Admin', 3),
    (4,   1,  'Accounts', 4),
    (5,   1,  'Auditor', 5),
    (6,   1,  'Audit Manager', 6),

    (11,  2,  'Owned', 1),
    (12,  2,  'Leased', 2),
    (13,  2,  'Rented', 3),
    (14,  2,  'Customer', 4),

    (21,  3,  'Capitalized', 1),
    (22,  3,  'Expensed', 2),

    (31,  4,  'Real', 1),
    (32,  4,  'Virtual', 2),

    (41,  5,  'Active', 1),
    (42,  5,  'In-Use', 2),
    (43,  5,  'In-Store', 3),
    (44,  5,  'Under Repair', 4),
    (45,  5,  'Retired', 5),
    (46,  5,  'Disposed', 6),

    (51,  6,  'SLM', 1),
    (52,  6,  'WDV', 2),

    (61,  7,  'Sale', 1),
    (62,  7,  'Scrapped', 2),
    (63,  7,  'Return to Vendor', 3),
    (64,  7,  'Write Off', 4),

    (71,  8,  'Invoice', 1),
    (72,  8,  'Purchase Order', 2),
    (73,  8,  'Warranty Card', 3),
    (74,  8,  'Photograph', 4),
    (75,  8,  'Verification Evidence', 5),

    (76,  9,  'Verified Found', 1),
    (77,  9,  'Not Found', 2),
    (78,  9,  'Resolved', 3),
    (79,  9,  'Exception Logged', 4),

    (81, 10,  'Excellent', 1),
    (82, 10,  'Good', 2),
    (83, 10,  'Fair', 3),
    (84, 10,  'Damaged', 4),
    (85, 10,  'Scrap', 5),

    (91, 11,  'Plant', 1),
    (92, 11,  'Store Room', 2),
    (93, 11,  'Building', 3),
    (94, 11,  'Parking', 4),
    (95, 11,  'Tool Room', 5),
    (96, 11,  'Office', 6),

    (101, 12, 'Internal Transfer', 1),
    (102, 12, 'External Repair/Maintenance', 2),
    (103, 12, 'Site-to-Site', 3),
    (104, 12, 'Stock Movement', 4),
    (105, 12, 'Disposal/Retirement', 5),
    (106, 12, 'Asset Linking Change', 6),

    (111, 13, 'New', 1),
    (112, 13, 'In-Review', 2),
    (113, 13, 'Resolved', 3),
    (114, 13, 'Rejected', 4),

    (115, 14, 'Created Asset', 1),
    (116, 14, 'Linked Existing', 2),
    (117, 14, 'Not Fixed Assets', 3),
    (118, 14, 'Duplicate', 4),

    (121, 15, 'Internal', 1),
    (122, 15, 'External', 2),

    (151, 16, 'Transfer', 1),
    (152, 16, 'Send to Repair', 2),
    (153, 16, 'Returned From Repair', 3),
    (154, 16, 'Replaced', 4),
    (155, 16, 'Asset Returned to Vendor', 5),
    (156, 16, 'Returned To Stock', 6),
    (157, 16, 'Dispose/Retire', 7),
    (158, 16, 'Return from Repair', 8),
    (165, 16, 'Custodian Change', 9),
    (166, 16, 'Link Parent', 10),
    (167, 16, 'Change Parent', 11),
    (168, 16, 'Unlink Parent', 12),

    (129, 17, 'Monthly Quick Verification (All Assets)', 1),
    (130, 17, 'Quarterly Detailed Verification (All Assets)', 2),
    (131, 17, 'Custom Quick Verification (Selected Assets)', 3),
    (132, 17, 'Custom Detailed Verification (Selected Assets)', 4),

    (181, 18, 'Draft', 1),
    (182, 18, 'Generated', 2),
    (183, 18, 'Posted', 3),
    (184, 18, 'Cancelled', 4),

    (141, 19, 'Pending Review', 1),
    (142, 19, 'Reviewed', 2),
    (143, 19, 'Approved', 3),

    (201, 20, 'QR Scan', 1),
    (202, 20, 'Manual', 2),
    (203, 20, 'Hybrid', 3),

    (175, 22, 'Open', 1),
    (176, 22, 'In-Progress', 2),
    (177, 22, 'Completed', 3),
    (178, 22, 'Closed', 4),
    (179, 22, 'Abandoned', 5)
) AS source (LUID, LUMasterID, LUDesc, SortOrder)
ON target.LUID = source.LUID
WHEN MATCHED THEN
    UPDATE SET
        LUMasterID = source.LUMasterID,
        LUDesc = source.LUDesc,
        SortOrder = source.SortOrder
WHEN NOT MATCHED THEN
    INSERT (LUID, LUMasterID, LUDesc, SortOrder)
    VALUES (source.LUID, source.LUMasterID, source.LUDesc, source.SortOrder);
GO

MERGE dbo.LU_MONTHS AS target
USING (VALUES
    (1,  1, 'January',   'Q1'),
    (2,  1, 'February',  'Q1'),
    (3,  1, 'March',     'Q1'),
    (4,  2, 'April',     'Q2'),
    (5,  2, 'May',       'Q2'),
    (6,  2, 'June',      'Q2'),
    (7,  3, 'July',      'Q3'),
    (8,  3, 'August',    'Q3'),
    (9,  3, 'September', 'Q3'),
    (10, 4, 'October',   'Q4'),
    (11, 4, 'November',  'Q4'),
    (12, 4, 'December',  'Q4')
) AS source (MonthId, QuarterId, MonthName, QuarterName)
ON target.MonthId = source.MonthId
WHEN MATCHED THEN
    UPDATE SET
        QuarterId = source.QuarterId,
        MonthName = source.MonthName,
        QuarterName = source.QuarterName
WHEN NOT MATCHED THEN
    INSERT (MonthId, QuarterId, MonthName, QuarterName)
    VALUES (source.MonthId, source.QuarterId, source.MonthName, source.QuarterName);
GO

MERGE dbo.LU_MAP_MOVEMENT_TYPE_REASONS AS target
USING (VALUES
    (101, 151, 1, 1),
    (101, 165, 1, 2),
    (102, 152, 1, 1),
    (102, 153, 1, 2),
    (102, 154, 1, 3),
    (102, 155, 1, 4),
    (102, 158, 1, 5),
    (103, 151, 1, 1),
    (104, 156, 1, 1),
    (105, 157, 1, 1),
    (106, 165, 1, 1),
    (106, 166, 1, 2),
    (106, 167, 1, 3),
    (106, 168, 1, 4)
) AS source (MovementTypeId, MovementReasonId, IsActive, SortOrder)
ON target.MovementTypeId = source.MovementTypeId
AND target.MovementReasonId = source.MovementReasonId
WHEN MATCHED THEN
    UPDATE SET
        IsActive = source.IsActive,
        SortOrder = source.SortOrder,
        CreatedOn = ISNULL(target.CreatedOn, SYSUTCDATETIME())
WHEN NOT MATCHED THEN
    INSERT (MovementTypeId, MovementReasonId, IsActive, SortOrder, CreatedOn)
    VALUES (source.MovementTypeId, source.MovementReasonId, source.IsActive, source.SortOrder, SYSUTCDATETIME());
GO

SET IDENTITY_INSERT dbo.LU_ASSET_GROUPS ON;
MERGE dbo.LU_ASSET_GROUPS AS target
USING (VALUES
    (1,  'MACH',     'Machinery',      NULL, 1),
    (2,  'ITEQ',     'IT Equipment',   NULL, 1),
    (3,  'CPUCAB',   'CPU Cabinet',    2,    1),
    (4,  'MBRD',     'Mother Board',   2,    1),
    (5,  'RAM',      'Ram',            2,    1),
    (6,  'SSD',      'SSD',            2,    1),
    (7,  'HDD',      'HDD',            2,    1),
    (8,  'GPU',      'Graphics Card',  2,    1),
    (9,  'MON',      'Monitor',        2,    1),
    (10, 'KBD',      'Keyboard',       2,    1),
    (11, 'MOUSE',    'Mouse',          2,    1),
    (12, 'PENTAB',   'Pen Tab',        2,    1),
    (13, 'HEADPHONE','Head Phone',     2,    1),
    (14, 'SPKR',     'Speaker',        2,    1)
) AS source (GroupId, GroupCode, GroupName, ParentGroupId, IsActive)
ON target.GroupId = source.GroupId
WHEN MATCHED THEN
    UPDATE SET
        GroupCode = source.GroupCode,
        GroupName = source.GroupName,
        ParentGroupId = source.ParentGroupId,
        IsActive = source.IsActive
WHEN NOT MATCHED THEN
    INSERT (GroupId, GroupCode, GroupName, ParentGroupId, IsActive)
    VALUES (source.GroupId, source.GroupCode, source.GroupName, source.ParentGroupId, source.IsActive);
SET IDENTITY_INSERT dbo.LU_ASSET_GROUPS OFF;
GO

SET IDENTITY_INSERT dbo.MAS_LOCATIONS ON;
MERGE dbo.MAS_LOCATIONS AS target
USING (VALUES
    (1, 96, NULL, 'IISPL_MAIN', 'IISPL Main Office',              1, 'IISPL Main Office'),
    (2, 96, 1,    'JINGLETOON', 'Jingle Toons Office',            1, 'IISPL Main Office > Jingle Toons Office'),
    (3, 96, 1,    'IISPL_IT',   'IISPL Development Office',       1, 'IISPL Main Office > IISPL Development Office'),
    (4, 96, 1,    'INTERN_CB',  'Internship Area',                1, 'IISPL Main Office > Internship Area'),
    (5, 96, 1,    'RECEPTION',  'Reception And Waiting Room',     1, 'IISPL Main Office > Reception And Waiting Room'),
    (6, 96, 1,    'MD_CB',      'MD Cabin',                       1, 'IISPL Main Office > MD Cabin'),
    (7, 96, 1,    'PM_CB',      'Project Manager Cabin',          1, 'IISPL Main Office > Project Manager Cabin'),
    (8, 96, 2,    'ACCOUNTS',   'Accounts Cabin',                 1, 'IISPL Main Office > Jingle Toons Office > Accounts Cabin'),
    (9, 96, 2,    'ADMIN',      'Admin Cabin',                    1, 'IISPL Main Office > Jingle Toons Office > Admin Cabin'),
    (10,94, 1,    'OUTDR001',   'Out Door Front',                 1, 'IISPL Main Office > Out Door Front')
) AS source (LocationId, LocationTypeId, ParentLocationId, LocationCode, LocationName, IsActive, LocationHierarchy)
ON target.LocationId = source.LocationId
WHEN MATCHED THEN
    UPDATE SET
        LocationTypeId = source.LocationTypeId,
        ParentLocationId = source.ParentLocationId,
        LocationCode = source.LocationCode,
        LocationName = source.LocationName,
        IsActive = source.IsActive,
        LocationHierarchy = source.LocationHierarchy
WHEN NOT MATCHED THEN
    INSERT (LocationId, LocationTypeId, ParentLocationId, LocationCode, LocationName, IsActive, LocationHierarchy)
    VALUES (source.LocationId, source.LocationTypeId, source.ParentLocationId, source.LocationCode, source.LocationName, source.IsActive, source.LocationHierarchy);
SET IDENTITY_INSERT dbo.MAS_LOCATIONS OFF;
GO

SET IDENTITY_INSERT dbo.MAS_OWNERS ON;
MERGE dbo.MAS_OWNERS AS target
USING (VALUES
    (1, 'OWN-IISPL',    'IISPL Owned Assets',      11, '9876543210', NULL, 'assets@iispl.local',    1, GETDATE(), NULL, GETDATE(), NULL),
    (2, 'OWN-CUST',     'Customer Managed Assets', 14, '9876543211', NULL, 'customer@iispl.local',  1, GETDATE(), NULL, GETDATE(), NULL),
    (3, 'OWN-LEASE',    'Leased IT Pool',          12, '9876543212', NULL, 'lease@iispl.local',     1, GETDATE(), NULL, GETDATE(), NULL),
    (4, 'OWN-RENT',     'Rental Support Assets',   13, '9876543213', NULL, 'rental@iispl.local',    1, GETDATE(), NULL, GETDATE(), NULL)
) AS source (OwnerId, OwnerCode, OwnerName, OwnershipTypeId, Mobile, Phone, Email, IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById)
ON target.OwnerId = source.OwnerId
WHEN MATCHED THEN
    UPDATE SET
        OwnerCode = source.OwnerCode,
        OwnerName = source.OwnerName,
        OwnershipTypeId = source.OwnershipTypeId,
        Mobile = source.Mobile,
        Phone = source.Phone,
        Email = source.Email,
        IsActive = source.IsActive,
        CreatedOn = source.CreatedOn,
        CreatedById = source.CreatedById,
        UpdatedOn = source.UpdatedOn,
        UpdatedById = source.UpdatedById
WHEN NOT MATCHED THEN
    INSERT (OwnerId, OwnerCode, OwnerName, OwnershipTypeId, Mobile, Phone, Email, IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById)
    VALUES (source.OwnerId, source.OwnerCode, source.OwnerName, source.OwnershipTypeId, source.Mobile, source.Phone, source.Email, source.IsActive, source.CreatedOn, source.CreatedById, source.UpdatedOn, source.UpdatedById);
SET IDENTITY_INSERT dbo.MAS_OWNERS OFF;
GO

SET IDENTITY_INSERT dbo.MAS_CUSTODIANS ON;
MERGE dbo.MAS_CUSTODIANS AS target
USING (VALUES
    (1, 'CUST-IT',      'IT Department',     121, '9123456780', NULL, 'it@iispl.local',        1, GETDATE(), NULL, GETDATE(), NULL),
    (2, 'CUST-ACC',     'Accounts Team',     121, '9123456781', NULL, 'accounts@iispl.local',  1, GETDATE(), NULL, GETDATE(), NULL),
    (3, 'CUST-ADMIN',   'Admin Desk',        121, '9123456782', NULL, 'admin@iispl.local',     1, GETDATE(), NULL, GETDATE(), NULL),
    (4, 'CUST-EXT-SVC', 'Service Partner',   122, '9123456783', NULL, 'service@vendor.local',  1, GETDATE(), NULL, GETDATE(), NULL)
) AS source (CustodianId, CustodianCode, CustodianName, CustodianTypeId, Mobile, Phone, Email, IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById)
ON target.CustodianId = source.CustodianId
WHEN MATCHED THEN
    UPDATE SET
        CustodianCode = source.CustodianCode,
        CustodianName = source.CustodianName,
        CustodianTypeId = source.CustodianTypeId,
        Mobile = source.Mobile,
        Phone = source.Phone,
        Email = source.Email,
        IsActive = source.IsActive,
        CreatedOn = source.CreatedOn,
        CreatedById = source.CreatedById,
        UpdatedOn = source.UpdatedOn,
        UpdatedById = source.UpdatedById
WHEN NOT MATCHED THEN
    INSERT (CustodianId, CustodianCode, CustodianName, CustodianTypeId, Mobile, Phone, Email, IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById)
    VALUES (source.CustodianId, source.CustodianCode, source.CustodianName, source.CustodianTypeId, source.Mobile, source.Phone, source.Email, source.IsActive, source.CreatedOn, source.CreatedById, source.UpdatedOn, source.UpdatedById);
SET IDENTITY_INSERT dbo.MAS_CUSTODIANS OFF;
GO

SET IDENTITY_INSERT dbo.MAS_VENDORS ON;
MERGE dbo.MAS_VENDORS AS target
USING (VALUES
    (1, 'VEND-DELL',   'Dell Technologies',  '9000000001', NULL, 'sales@dell.local',   'Bengaluru Procurement Hub', 1, GETDATE(), NULL, GETDATE(), NULL),
    (2, 'VEND-HP',     'HP India',           '9000000002', NULL, 'sales@hp.local',     'Noida Procurement Hub',     1, GETDATE(), NULL, GETDATE(), NULL),
    (3, 'VEND-LEN',    'Lenovo India',       '9000000003', NULL, 'sales@lenovo.local', 'Mumbai Procurement Hub',    1, GETDATE(), NULL, GETDATE(), NULL),
    (4, 'VEND-CANON',  'Canon India',        '9000000004', NULL, 'sales@canon.local',  'Chennai Procurement Hub',   1, GETDATE(), NULL, GETDATE(), NULL)
) AS source (VendorId, VendorCode, VendorName, Mobile, Phone, Email, Address, IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById)
ON target.VendorId = source.VendorId
WHEN MATCHED THEN
    UPDATE SET
        VendorCode = source.VendorCode,
        VendorName = source.VendorName,
        Mobile = source.Mobile,
        Phone = source.Phone,
        Email = source.Email,
        Address = source.Address,
        IsActive = source.IsActive,
        CreatedOn = source.CreatedOn,
        CreatedById = source.CreatedById,
        UpdatedOn = source.UpdatedOn,
        UpdatedById = source.UpdatedById
WHEN NOT MATCHED THEN
    INSERT (VendorId, VendorCode, VendorName, Mobile, Phone, Email, Address, IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById)
    VALUES (source.VendorId, source.VendorCode, source.VendorName, source.Mobile, source.Phone, source.Email, source.Address, source.IsActive, source.CreatedOn, source.CreatedById, source.UpdatedOn, source.UpdatedById);
SET IDENTITY_INSERT dbo.MAS_VENDORS OFF;
GO

SET IDENTITY_INSERT dbo.MAS_TAX_BLOCK ON;
MERGE dbo.MAS_TAX_BLOCK AS target
USING (VALUES
    (1, 'TB-COMP',  'Computers and Peripherals', CAST(40.000000 AS DECIMAL(9,6)), CAST(2025 AS SMALLINT), CAST('2025-04-01' AS DATE), CAST(0.00 AS DECIMAL(18,2)), SYSUTCDATETIME()),
    (2, 'TB-MACH',  'Machinery',                 CAST(15.000000 AS DECIMAL(9,6)), CAST(2025 AS SMALLINT), CAST('2025-04-01' AS DATE), CAST(0.00 AS DECIMAL(18,2)), SYSUTCDATETIME()),
    (3, 'TB-FURN',  'Furniture and Fixtures',    CAST(10.000000 AS DECIMAL(9,6)), CAST(2025 AS SMALLINT), CAST('2025-04-01' AS DATE), CAST(0.00 AS DECIMAL(18,2)), SYSUTCDATETIME()),
    (4, 'TB-OFFEQ', 'Office Equipment',          CAST(15.000000 AS DECIMAL(9,6)), CAST(2025 AS SMALLINT), CAST('2025-04-01' AS DATE), CAST(0.00 AS DECIMAL(18,2)), SYSUTCDATETIME())
) AS source (TaxBlockId, BlockCode, BlockName, RateAnnual, OpeningFinancialYear, OpeningAsOfDate, OpeningWDV, CreatedOn)
ON target.TaxBlockId = source.TaxBlockId
WHEN MATCHED THEN
    UPDATE SET
        BlockCode = source.BlockCode,
        BlockName = source.BlockName,
        RateAnnual = source.RateAnnual,
        OpeningFinancialYear = source.OpeningFinancialYear,
        OpeningAsOfDate = source.OpeningAsOfDate,
        OpeningWDV = source.OpeningWDV,
        CreatedOn = source.CreatedOn
WHEN NOT MATCHED THEN
    INSERT (TaxBlockId, BlockCode, BlockName, RateAnnual, OpeningFinancialYear, OpeningAsOfDate, OpeningWDV, CreatedOn)
    VALUES (source.TaxBlockId, source.BlockCode, source.BlockName, source.RateAnnual, source.OpeningFinancialYear, source.OpeningAsOfDate, source.OpeningWDV, source.CreatedOn);
SET IDENTITY_INSERT dbo.MAS_TAX_BLOCK OFF;
GO

