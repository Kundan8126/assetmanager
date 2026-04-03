/*
    Seed audit action lookup values used by the Asset Register Audit screen.
    Run this after db/seed_data.sql.
*/

MERGE dbo.LU_MASTER AS target
USING (VALUES
    (21, 'Audit Action')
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
    (211, 21, 'Add', 1),
    (212, 21, 'Update', 2),
    (213, 21, 'Delete', 3)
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
