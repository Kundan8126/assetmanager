USE [AssetMangementSusystem_IISPL]
GO
/****** Object:  View [dbo].[VW_CUSTODIANS]    Script Date: 24/03/2026 4:53:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[VW_CUSTODIANS]
AS
SELECT dbo.MAS_CUSTODIANS.CustodianId, dbo.MAS_CUSTODIANS.CustodianCode, dbo.MAS_CUSTODIANS.CustodianName, dbo.MAS_CUSTODIANS.CustodianTypeId, dbo.MAS_CUSTODIANS.Mobile, dbo.MAS_CUSTODIANS.Phone, 
                  dbo.MAS_CUSTODIANS.Email, dbo.MAS_CUSTODIANS.IsActive, dbo.MAS_CUSTODIANS.CreatedOn, dbo.MAS_CUSTODIANS.CreatedById, dbo.MAS_CUSTODIANS.UpdatedOn, dbo.MAS_CUSTODIANS.UpdatedById, 
                  tblCustodianTypes.LUDesc AS CustodianType, tblCreatedBy.FullName AS CreatedBy, tblUpdatedBy.FullName AS UpdatedBy
FROM     dbo.LU_DETAILS AS tblCustodianTypes INNER JOIN
                  dbo.MAS_CUSTODIANS ON tblCustodianTypes.LUID = dbo.MAS_CUSTODIANS.CustodianTypeId LEFT OUTER JOIN
                  dbo.MAS_USERS AS tblUpdatedBy ON dbo.MAS_CUSTODIANS.UpdatedById = tblUpdatedBy.UserId LEFT OUTER JOIN
                  dbo.MAS_USERS AS tblCreatedBy ON dbo.MAS_CUSTODIANS.CreatedById = tblCreatedBy.UserId
GO
/****** Object:  View [dbo].[VW_OWNERSHIPS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[VW_OWNERSHIPS]
AS
SELECT dbo.MAS_OWNERS.OwnerId, dbo.MAS_OWNERS.OwnerCode, dbo.MAS_OWNERS.OwnerName, dbo.MAS_OWNERS.OwnershipTypeId, dbo.MAS_OWNERS.Mobile, dbo.MAS_OWNERS.Phone, 
                  dbo.MAS_OWNERS.Email, dbo.MAS_OWNERS.IsActive, dbo.MAS_OWNERS.CreatedOn, dbo.MAS_OWNERS.CreatedById, dbo.MAS_OWNERS.UpdatedOn, tblOwnershipTypes.LUDesc AS OwnersipType, 
                  tblUpdatedBy.FullName AS UpdatedBy, tblCreatedBy.FullName AS CreatedBy
FROM     dbo.MAS_USERS AS tblCreatedBy RIGHT OUTER JOIN
                  dbo.LU_DETAILS AS tblOwnershipTypes INNER JOIN
                  dbo.MAS_OWNERS ON tblOwnershipTypes.LUID = dbo.MAS_OWNERS.OwnershipTypeId LEFT OUTER JOIN
                  dbo.MAS_USERS AS tblUpdatedBy ON dbo.MAS_OWNERS.UpdatedById = tblUpdatedBy.UserId ON tblCreatedBy.UserId = dbo.MAS_OWNERS.CreatedById
GO
/****** Object:  View [dbo].[VW_ASSET_REGISTER]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[VW_ASSET_REGISTER]
AS
SELECT AR.AssetId, AR.AssetCode, AR.ParentAssetId, AR.AssetName, AR.AssetDescription, AR.AssetGroupId, AG.GroupCode, AG.GroupName AS AssetGroup, AR.AssetTypeId, AT.LUDesc AS AssetType, AR.AccountingTreatmentId, 
                  AC.LUDesc AS AccountingTreatment, AR.LocationId, L.LocationCode, L.LocationName, AR.OwnerId, O.OwnerCode, O.OwnerName, AR.CustodianId, C.CustodianCode, C.CustodianName, AR.VendorId, V.VendorCode, V.VendorName, 
                  AR.InvoiceNo, AR.InvoiceDate, AR.PurchaseDate, AR.GrossBookValue, AR.IsDepreciable, AR.ReadyToUseDate, AR.PutToUseDate, AR.DisposalDate, AR.DisposalTypeId, DT.LUDesc AS DisposalType, AR.DisposalProceeds, AR.StatusId, 
                  ST.LUDesc AS Status, AR.LastVerifiedOn, AR.LastVerifiedById, VB.UserCode AS LastVerifiedByCode, VB.FullName AS LastVerifiedBy, AR.Notes, AR.BooksMethodId, AR.BooksUsefulLifeMonths, AR.BooksRateAnnual, 
                  AR.BooksProrationModeId, AR.BooksResidualValue, AR.BooksResidualPercent, AR.BooksOpeningAsOfDate, AR.BooksOpeningGrossValue, AR.BooksOpeningAccumDep, AR.BooksLastDepToDate, AR.BooksLastClosingNV, 
                  AR.BooksIsDepBlocked, AR.BooksBlockReason, AR.TaxBlockId, TB.BlockCode AS TaxBlockCode, TB.BlockName AS TaxBlockName, AR.TaxCapitalizedCost, AR.IsDeleted, AR.DeletedReasonId, DR.LUDesc AS DeletedReason, 
                  AR.ExcludeFromQuickVerification, AR.ExcludeFromComprehensiveVerification, AR.AssetParentHierarchy, AR.AssetLocationHierarchy, AR.CreatedOn, AR.CreatedById, CB.UserCode AS CreatedByCode, CB.FullName AS CreatedBy, 
                  AR.UpdatedOn, AR.UpdatedById, UB.UserCode AS UpdatedByCode, UB.FullName AS UpdatedBy, AR.LocationId AS CurrentLocationId, AR.StatusId AS CurrentStatusId, AR.Notes AS Remarks, 
                  AR.AssetParentHierarchy AS AssetHierarchy, ST.LUDesc AS AlertStatus, AR.QRCodeSize, AR.DeletedOn, AR.DeletedById
FROM     dbo.ASSET_REGISTER AS AR LEFT OUTER JOIN
                  dbo.ASSET_REGISTER AS P ON P.AssetId = AR.ParentAssetId LEFT OUTER JOIN
                  dbo.LU_ASSET_GROUPS AS AG ON AG.GroupId = AR.AssetGroupId LEFT OUTER JOIN
                  dbo.LU_DETAILS AS AT ON AT.LUID = AR.AssetTypeId LEFT OUTER JOIN
                  dbo.LU_DETAILS AS DR ON DR.LUID = AR.DeletedReasonId LEFT OUTER JOIN
                  dbo.LU_DETAILS AS AC ON AC.LUID = AR.AccountingTreatmentId LEFT OUTER JOIN
                  dbo.LU_DETAILS AS ST ON ST.LUID = AR.StatusId LEFT OUTER JOIN
                  dbo.LU_DETAILS AS DT ON DT.LUID = AR.DisposalTypeId LEFT OUTER JOIN
                  dbo.MAS_LOCATIONS AS L ON L.LocationId = AR.LocationId LEFT OUTER JOIN
                  dbo.VW_OWNERSHIPS AS O ON O.OwnerId = AR.OwnerId LEFT OUTER JOIN
                  dbo.VW_CUSTODIANS AS C ON C.CustodianId = AR.CustodianId LEFT OUTER JOIN
                  dbo.MAS_VENDORS AS V ON V.VendorId = AR.VendorId LEFT OUTER JOIN
                  dbo.MAS_USERS AS VB ON VB.UserId = AR.LastVerifiedById LEFT OUTER JOIN
                  dbo.MAS_USERS AS CB ON CB.UserId = AR.CreatedById LEFT OUTER JOIN
                  dbo.MAS_USERS AS UB ON UB.UserId = AR.UpdatedById LEFT OUTER JOIN
                  dbo.MAS_TAX_BLOCK AS TB ON TB.TaxBlockId = AR.TaxBlockId
GO
/****** Object:  View [dbo].[VW_ASSET_ATTACHMENTS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[VW_ASSET_ATTACHMENTS]
AS
SELECT
    A.AttachmentId,
    A.AssetId,
    A.AttachmentTypeId,

    AT.LUDesc AS AttachmentType,

    A.OriginalFileName,
    A.StoredFileName,
    A.FilePath,
    A.FileSizeBytes,

    A.FileContent,
    A.VerificationLineId,

    A.UploadedById,
    A.UploadedOn,

    A.CreatedOn,
    A.CreatedById,
    CB.UserCode AS CreatedByCode,
    CB.FullName AS CreatedBy,

    A.UpdatedOn,
    A.UpdatedById,
    UB2.UserCode AS UpdatedByCode,
    UB2.FullName AS UpdatedBy,

    UB.UserCode AS UploadedByCode,
    UB.FullName AS UploadedBy
FROM dbo.ASSET_ATTACHMENTS A
LEFT JOIN dbo.LU_DETAILS AT ON AT.LUID = A.AttachmentTypeId
LEFT JOIN dbo.MAS_USERS UB ON UB.UserId = A.UploadedById
LEFT JOIN dbo.MAS_USERS CB ON CB.UserId = A.CreatedById
LEFT JOIN dbo.MAS_USERS UB2 ON UB2.UserId = A.UpdatedById;
GO
/****** Object:  View [dbo].[VW_ASSET_MOVEMENTS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-------------------------------- */
CREATE   VIEW [dbo].[VW_ASSET_MOVEMENTS]
AS
SELECT
    M.MovementId,
    M.AssetId,
    A.AssetCode,
    A.AssetName,

    M.AuthorizedById,
    M.FromParentAssetId,
    M.ToParentAssetId,
    M.FromLocationId,
    M.ToLocationId,
    M.FromCustodianId,
    M.ToCustodianId,
    M.MovementTypeId,
    M.MovementOn AS MovedOn,
    M.MovementById AS MovedById,
    M.MovementReasonId,
    M.RefNo,
    M.Remarks,
    M.CreatedOn,
    M.CreatedById,
    M.UpdatedOn,
    M.UpdatedById,

    MR.LUDesc AS MovementReason,
    MT.LUDesc AS MovementType,

    FP.AssetCode AS FromParentAssetCode,
    FP.AssetName AS FromParentAssetName,
    TP.AssetCode AS ToParentAssetCode,
    TP.AssetName AS ToParentAssetName,

    FL.LocationCode AS FromLocationCode,
    FL.LocationName AS FromLocation,
    TL.LocationCode AS ToLocationCode,
    TL.LocationName AS ToLocation,

    FC.CustodianCode AS FromCustodianCode,
    FC.CustodianName AS FromCustodian,
    TC.CustodianCode AS ToCustodianCode,
    TC.CustodianName AS ToCustodian,

    AU.UserCode AS AuthorizedByCode,
    AU.FullName AS AuthorizedBy,

    MB.UserCode AS MovedByCode,
    MB.FullName AS MovedBy,

    CB.UserCode AS CreatedByCode,
    CB.FullName AS CreatedBy,

    UB.UserCode AS UpdatedByCode,
    UB.FullName AS UpdatedBy
FROM dbo.ASSET_MOVEMENTS M
LEFT JOIN dbo.ASSET_REGISTER A ON A.AssetId = M.AssetId
LEFT JOIN dbo.ASSET_REGISTER FP ON FP.AssetId = M.FromParentAssetId
LEFT JOIN dbo.ASSET_REGISTER TP ON TP.AssetId = M.ToParentAssetId
LEFT JOIN dbo.LU_DETAILS MR ON MR.LUID = M.MovementReasonId
LEFT JOIN dbo.LU_DETAILS MT ON MT.LUID = M.MovementTypeId
LEFT JOIN dbo.MAS_LOCATIONS FL ON FL.LocationId = M.FromLocationId
LEFT JOIN dbo.MAS_LOCATIONS TL ON TL.LocationId = M.ToLocationId
LEFT JOIN dbo.MAS_CUSTODIANS FC ON FC.CustodianId = M.FromCustodianId
LEFT JOIN dbo.MAS_CUSTODIANS TC ON TC.CustodianId = M.ToCustodianId
LEFT JOIN dbo.MAS_USERS AU ON AU.UserId = M.AuthorizedById
LEFT JOIN dbo.MAS_USERS MB ON MB.UserId = M.MovementById
LEFT JOIN dbo.MAS_USERS CB ON CB.UserId = M.CreatedById
LEFT JOIN dbo.MAS_USERS UB ON UB.UserId = M.UpdatedById;
GO
/****** Object:  View [dbo].[VW_ASSET_UNREGISTERED_REPORT_ATTACHMENTS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[VW_ASSET_UNREGISTERED_REPORT_ATTACHMENTS]
AS
SELECT
    A.AttachmentId,
    A.ReportId,
    A.AttachmentTypeId,

    AT.LUDesc AS AttachmentType,

    A.OriginalFileName,
    A.StoredFileName,
    A.FilePath,
    A.FileSizeBytes,

    A.FileContent,

    A.UploadedById,
    A.UploadedOn,

    A.CreatedOn,
    A.CreatedById,
    CB.FullName AS CreatedByCode,
    CB.FullName  AS CreatedBy,

    A.UpdatedOn,
    A.UpdatedById,
    UB2.FullName AS UpdatedByCode,
    UB2.FullName  AS UpdatedBy,

    UB.FullName AS UploadedByCode,
    UB.FullName AS UploadedBy
FROM dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS A
LEFT JOIN dbo.LU_DETAILS AT ON AT.LUID = A.AttachmentTypeId
LEFT JOIN dbo.MAS_USERS UB ON UB.UserId = A.UploadedById
LEFT JOIN dbo.MAS_USERS CB ON CB.UserId = A.CreatedById
LEFT JOIN dbo.MAS_USERS UB2 ON UB2.UserId = A.UpdatedById;
GO
/****** Object:  View [dbo].[VW_ASSET_UNREGISTERED_REPORTS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[VW_ASSET_UNREGISTERED_REPORTS]
AS
SELECT
    R.ReportId,
    R.LocationId,
    L.LocationCode,
    L.LocationName,

    R.ObservedAssetName,
    R.ObservedAssetName AS ObservedName,
    R.ObservedAssetDescription AS ObservedDescription,
    R.ObserverRemarks,

    R.ObserverId,
    R.ObserverId AS ReportedById,
    OU.FullName AS ObserverCode,
    OU.FullName AS Observer,
    OU.FullName AS ReportedByCode,
    OU.FullName AS ReportedBy,

    R.ObservedOn,
    R.ObservedOn AS ReportedOn,

    R.ReportStatusId,
    RS.LUDesc AS ReportStatus,

    R.ResolutionStatusId,
    RES.LUDesc AS ResolutionStatus,
    R.ResolutionNotes,
    R.ResolvedOn,
    R.ResolvedById,
    RU.FullName AS ResolvedByCode,
    RU.FullName AS ResolvedBy,

    R.LinkedAssetId,
    LA.AssetCode AS LinkedAssetCode,
    LA.AssetName AS LinkedAssetName,

    R.CreatedAssetId,
    CA.AssetCode AS CreatedAssetCode,
    CA.AssetName AS CreatedAssetName,

    R.CreatedOn,
    R.CreatedById,
    CBU.FullName AS CreatedByCode,
    CBU.FullName AS CreatedBy,

    R.UpdatedOn,
    R.UpdatedById,
    UBU.FullName AS UpdatedByCode,
    UBU.FullName AS UpdatedBy
FROM dbo.ASSET_UNREGISTERED_REPORTS R
LEFT JOIN dbo.MAS_LOCATIONS L ON L.LocationId = R.LocationId
LEFT JOIN dbo.LU_DETAILS RS ON RS.LUID = R.ReportStatusId
LEFT JOIN dbo.LU_DETAILS RES ON RES.LUID = R.ResolutionStatusId
LEFT JOIN dbo.MAS_USERS OU ON OU.UserId = R.ObserverId
LEFT JOIN dbo.MAS_USERS RU ON RU.UserId = R.ResolvedById
LEFT JOIN dbo.ASSET_REGISTER LA ON LA.AssetId = R.LinkedAssetId
LEFT JOIN dbo.ASSET_REGISTER CA ON CA.AssetId = R.CreatedAssetId
LEFT JOIN dbo.MAS_USERS CBU ON CBU.UserId = R.CreatedById
LEFT JOIN dbo.MAS_USERS UBU ON UBU.UserId = R.UpdatedById;
GO
/****** Object:  View [dbo].[VW_ASSET_VERIFICATION_DRIVES]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Fix: Add DriveStatus lookup to VW_ASSET_VERIFICATION_DRIVES
-- This adds the missing LEFT JOIN to populate DriveStatus column

CREATE   VIEW [dbo].[VW_ASSET_VERIFICATION_DRIVES]
AS
SELECT
    D.DriveId,
    D.DriveName,
    D.DriveTypeId,
    DT.LUDesc AS DriveType,
    D.DriveStatusId,
    DS.LUDesc AS DriveStatus,  -- ADDED: DriveStatus text
    D.DriveOwnerId,
    U.UserCode AS DriveOwnerCode,
    U.FullName AS DriveOwner,
    D.VerificationYear,
    D.VerificationMonthId,
    M.MonthName AS VerificationMonth,
    D.VerificationQarterId,
    Q.QuarterName AS VerificationQuarter,
    CAST(D.VerificationDate AS date) AS VerificationDate,
    D.VerificationStartDate,
    D.VerificationEndDate,
    D.DriveReviewerID,
    RV.UserCode AS DriveReviewerCode,
    RV.FullName AS DriveReviewer,
    D.DriveReviewDate,
    D.DriveReviewerRemarks,
    CASE
        WHEN D.VerificationMonthId IS NOT NULL THEN CONCAT(ISNULL(M.MonthName, ''), ' ', D.VerificationYear)
        WHEN D.VerificationQarterId IS NOT NULL THEN CONCAT('Q', D.VerificationQarterId, ' ', D.VerificationYear)
        WHEN D.VerificationDate IS NOT NULL THEN CONVERT(varchar(11), CAST(D.VerificationDate AS date), 106)
        ELSE '-'
    END AS VerificationPeriod,
    D.Notes,
    D.CreatedById,
    CB.UserCode AS CreatedByCode,
    CB.FullName AS CreatedBy,
    D.CreatedOn,
    D.UpdatedById,
    UB.UserCode AS UpdatedByCode,
    UB.FullName AS UpdatedBy,
    D.UpdatedOn,
    C.AssetCount,
    C.VerifiedCount
FROM dbo.ASSET_VERIFICATION_DRIVE D
LEFT JOIN dbo.LU_DETAILS DT
    ON DT.LUID = D.DriveTypeId
    AND DT.LUMasterID = 17  -- Drive Type lookup
LEFT JOIN dbo.LU_DETAILS DS  -- ADDED: Drive Status lookup
    ON DS.LUID = D.DriveStatusId
    AND DS.LUMasterID = 22  -- Drive Status lookup (LUMasterID = 22)
LEFT JOIN dbo.MAS_USERS U
    ON U.UserId = D.DriveOwnerId
LEFT JOIN dbo.LU_MONTHS M
    ON M.MonthId = D.VerificationMonthId
LEFT JOIN (
    SELECT QuarterId, MAX(QuarterName) AS QuarterName
    FROM dbo.LU_MONTHS
    WHERE QuarterId IS NOT NULL
    GROUP BY QuarterId
) Q
    ON Q.QuarterId = D.VerificationQarterId
LEFT JOIN dbo.MAS_USERS CB
    ON CB.UserId = D.CreatedById
LEFT JOIN dbo.MAS_USERS UB
    ON UB.UserId = D.UpdatedById
LEFT JOIN dbo.MAS_USERS RV
    ON RV.UserId = D.DriveReviewerID
OUTER APPLY
(
    SELECT
        AssetCount = COUNT(1),
        VerifiedCount = SUM(CASE WHEN L.AuditedOn IS NOT NULL THEN 1 ELSE 0 END)
    FROM dbo.ASSET_VERIFICATION_LINES L
    WHERE L.DriveId = D.DriveId
) C;
GO
/****** Object:  View [dbo].[VW_ASSET_VERIFICATION_LINES]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[VW_ASSET_VERIFICATION_LINES]
AS
SELECT
    L.LineId,
    L.DriveId,
    D.DriveName,
    D.DriveTypeId,
    DT.LUDesc AS DriveType,
    D.DriveStatusId,
    D.VerificationYear,
    D.VerificationMonthId,
    M.MonthName AS VerificationMonth,
    D.VerificationQarterId,
    Q.QuarterName AS VerificationQuarter,
    CAST(D.VerificationDate AS date) AS VerificationDate,
    D.VerificationStartDate,
    D.VerificationEndDate,
    D.DriveOwnerId AS ProcessOwnerId,
    PO.UserCode AS ProcessOwnerCode,
    PO.FullName AS ProcessOwner,

    L.AssetId,
    A.AssetCode,
    A.AssetName,

    L.VerificationMethodId,
    VM.LUDesc AS VerificationMethod,
    L.ExpectedStatusId,
    ES.LUDesc AS ExpectedStatus,
    L.ObservedStatusId,
    OS.LUDesc AS ObservedStatus,

    L.ExpectedLocationId,
    EL.LocationCode AS ExpectedLocationCode,
    EL.LocationName AS ExpectedLocation,
    L.ObservedLocationId,
    OL.LocationCode AS ObservedLocationCode,
    OL.LocationName AS ObservedLocation,
    L.ObservedLocationLatitude,
    L.ObservedLocationLongitude,

    L.AuditStatusId,
    AST.LUDesc AS AuditStatus,
    L.ConditionStatusId,
    CST.LUDesc AS ConditionStatus,
    L.AuditorNote,
    L.AuditedOn,
    L.AuditorId,
    AU.UserCode AS AuditorCode,
    AU.FullName AS Auditor,

    L.ReviewedStatusId,
    RST.LUDesc AS ReviewedStatus,
    L.ReviewedById,
    RU.UserCode AS ReviewedByCode,
    RU.FullName AS ReviewedBy,
    L.ReviewedOn,
    L.ReviewerRemarks,

    L.CreatedById,
    CB.UserCode AS CreatedByCode,
    CB.FullName AS CreatedBy,
    L.CreatedOn,
    L.UpdatedById,
    UB.UserCode AS UpdatedByCode,
    UB.FullName AS UpdatedBy,
    L.UpdatedOn
FROM dbo.ASSET_VERIFICATION_LINES L
INNER JOIN dbo.ASSET_VERIFICATION_DRIVE D
    ON D.DriveId = L.DriveId
INNER JOIN dbo.ASSET_REGISTER A
    ON A.AssetId = L.AssetId
LEFT JOIN dbo.LU_DETAILS DT
    ON DT.LUID = D.DriveTypeId
    AND DT.LUMasterID = 17
LEFT JOIN dbo.LU_MONTHS M
    ON M.MonthId = D.VerificationMonthId
LEFT JOIN (
    SELECT QuarterId, MAX(QuarterName) AS QuarterName
    FROM dbo.LU_MONTHS
    WHERE QuarterId IS NOT NULL
    GROUP BY QuarterId
) Q
    ON Q.QuarterId = D.VerificationQarterId
LEFT JOIN dbo.LU_DETAILS ES
    ON ES.LUID = L.ExpectedStatusId
LEFT JOIN dbo.LU_DETAILS OS
    ON OS.LUID = L.ObservedStatusId
LEFT JOIN dbo.LU_DETAILS VM
    ON VM.LUID = L.VerificationMethodId
   AND VM.LUMasterID = 20
LEFT JOIN dbo.MAS_LOCATIONS EL
    ON EL.LocationId = L.ExpectedLocationId
LEFT JOIN dbo.MAS_LOCATIONS OL
    ON OL.LocationId = L.ObservedLocationId
LEFT JOIN dbo.LU_DETAILS AST
    ON AST.LUID = L.AuditStatusId
LEFT JOIN dbo.LU_DETAILS CST
    ON CST.LUID = L.ConditionStatusId
LEFT JOIN dbo.MAS_USERS AU
    ON AU.UserId = L.AuditorId
LEFT JOIN dbo.LU_DETAILS RST
    ON RST.LUID = L.ReviewedStatusId
LEFT JOIN dbo.MAS_USERS RU
    ON RU.UserId = L.ReviewedById
LEFT JOIN dbo.MAS_USERS PO
    ON PO.UserId = D.DriveOwnerId
LEFT JOIN dbo.MAS_USERS CB
    ON CB.UserId = L.CreatedById
LEFT JOIN dbo.MAS_USERS UB
    ON UB.UserId = L.UpdatedById;
GO
/****** Object:  View [dbo].[VW_DEPRECIATION_BOOKS_LINES]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[VW_DEPRECIATION_BOOKS_LINES]
AS
SELECT
    L.EntryId,
    L.RunId,
    L.AssetId,
    A.AssetCode,
    A.AssetName,
    L.MethodCode,
    MethodName = COALESCE(D.LUDesc, L.MethodCode),
    L.UsefulLifeMonths,
    L.RateAnnual,
    L.StartDateUsed,
    L.EndDateUsed,
    L.DaysDepreciated,
    L.OpeningNetValue,
    L.DepreciationExpense,
    L.ClosingNetValue,
    L.IsFullyDepAfterRun,
    L.CreatedOn,
    L.CreatedById,
    CreatedByCode = U.UserCode,
    CreatedBy = U.FullName
FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE L
LEFT JOIN dbo.ASSET_REGISTER A ON A.AssetId = L.AssetId
LEFT JOIN dbo.LU_DETAILS D ON D.LUMasterID = 6 AND D.LUID = TRY_CONVERT(int, L.MethodCode)
LEFT JOIN dbo.MAS_USERS U ON U.UserId = L.CreatedById;
GO
/****** Object:  View [dbo].[VW_DEPRECIATION_RUNS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[VW_DEPRECIATION_RUNS]
AS
SELECT
    R.RunId,
    R.BookCode,
    R.FinancialYear,
    R.PeriodStart,
    R.PeriodEnd,
    R.RunType,
    RunTypeText = CASE R.RunType WHEN 1 THEN 'Preview' WHEN 2 THEN 'Final' ELSE CONCAT('Unknown(', R.RunType, ')') END,
    R.Status,
    StatusText = CASE R.Status WHEN 1 THEN 'Draft' WHEN 2 THEN 'Generated' WHEN 3 THEN 'Posted' WHEN 4 THEN 'Cancelled' ELSE CONCAT('Unknown(', R.Status, ')') END,
    TotalDepreciation = ISNULL(R.TotalDepreciation, 0),
    LineCount = CASE
        WHEN R.BookCode = 'BOOKS' THEN ISNULL(BL.LineCount, 0)
        WHEN R.BookCode = 'TAX' THEN ISNULL(TL.LineCount, 0)
        ELSE 0
    END,
    R.RunById,
    RunByCode = U1.UserCode,
    RunBy = U1.FullName,
    R.RunOn,
    R.AuditedById,
    AuditedByCode = U2.UserCode,
    AuditedBy = U2.FullName,
    R.AuditedOn,
    R.CreatedOn,
    R.CreatedById,
    CreatedByCode = U3.UserCode,
    CreatedBy = U3.FullName,
    R.UpdatedOn,
    R.UpdatedById,
    UpdatedByCode = U4.UserCode,
    UpdatedBy = U4.FullName
FROM dbo.ASSET_DEPRECIATION_RUNS R
LEFT JOIN dbo.MAS_USERS U1 ON R.RunById = U1.UserId
LEFT JOIN dbo.MAS_USERS U2 ON R.AuditedById = U2.UserId
LEFT JOIN dbo.MAS_USERS U3 ON R.CreatedById = U3.UserId
LEFT JOIN dbo.MAS_USERS U4 ON R.UpdatedById = U4.UserId
OUTER APPLY
(
    SELECT COUNT_BIG(1) AS LineCount
    FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE X
    WHERE X.RunId = R.RunId
) BL
OUTER APPLY
(
    SELECT COUNT_BIG(1) AS LineCount
    FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE X
    WHERE X.RunId = R.RunId
) TL;
GO
/****** Object:  View [dbo].[VW_DEPRECIATION_TAX_BLOCK_LINES]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[VW_DEPRECIATION_TAX_BLOCK_LINES]
AS
SELECT
    L.BlockEntryId,
    L.RunId,
    L.TaxBlockId,
    B.BlockCode,
    B.BlockName,
    B.RateAnnual,
    L.OpeningWDV,
    L.AdditionsGE180,
    L.AdditionsLT180,
    L.SaleProceeds,
    L.DepreciationFull,
    L.DepreciationHalf,
    L.TotalDepreciation,
    L.ClosingWDV,
    L.CreatedOn,
    L.CreatedById,
    CreatedByCode = U.UserCode,
    CreatedBy = U.FullName
FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE L
LEFT JOIN dbo.MAS_TAX_BLOCK B ON B.TaxBlockId = L.TaxBlockId
LEFT JOIN dbo.MAS_USERS U ON U.UserId = L.CreatedById;
GO
/****** Object:  View [dbo].[VW_LOCATIONS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[VW_LOCATIONS]
AS
SELECT
    L.LocationId,
    L.LocationTypeId,
    L.ParentLocationId,
    L.LocationCode,
    L.LocationName,
    L.IsActive,
    T.LUDesc AS LocaitonType,                -- keep your column spelling
    P.LocationCode AS ParentLocationCode,
    P.LocationName AS ParentLocationName,
    L.LocationHierarchy
FROM dbo.MAS_LOCATIONS L
INNER JOIN dbo.LU_DETAILS T ON L.LocationTypeId = T.LUID
LEFT JOIN dbo.MAS_LOCATIONS P ON L.ParentLocationId = P.LocationId;
GO
/****** Object:  View [dbo].[VW_USERS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[VW_USERS]
AS
SELECT dbo.MAS_USERS.UserId, dbo.MAS_USERS.UserCode, dbo.MAS_USERS.FullName, dbo.MAS_USERS.DisplayName, dbo.MAS_USERS.Email, dbo.MAS_USERS.IsActive, dbo.MAS_USERS.RoleId, dbo.MAS_USERS.Password, 
                  dbo.MAS_USERS.IsLoginAllowed, dbo.MAS_USERS.CreatedOn, tblCreatedBy.UserId AS CreatedById, tblCreatedBy.FullName AS CreatedBy, tblUpdatedBy.UserId AS UpdatedById, tblUpdatedBy.FullName AS UpdatedBy, 
                  dbo.LU_DETAILS.LUDesc AS Role, dbo.MAS_USERS.UpdatedOn, dbo.MAS_USERS.Mobile, dbo.MAS_USERS.Phone, (CASE MAS_USERS.IsActive WHEN 1 THEN 'Active' ELSE 'Inactive' END) AS ActiveStatus, 
                  (CASE MAS_USERS.IsLoginAllowed WHEN 1 THEN 'Yes' ELSE 'No' END) AS LoginAllowedStatus
FROM     dbo.MAS_USERS INNER JOIN
                  dbo.LU_DETAILS ON dbo.MAS_USERS.RoleId = dbo.LU_DETAILS.LUID LEFT OUTER JOIN
                  dbo.MAS_USERS AS tblCreatedBy ON dbo.MAS_USERS.CreatedById = tblCreatedBy.UserId LEFT OUTER JOIN
                  dbo.MAS_USERS AS tblUpdatedBy ON dbo.MAS_USERS.UpdatedById = tblUpdatedBy.UserId
GO
/****** Object:  View [dbo].[VW_VENDORS]    Script Date: 24/03/2026 4:53:52 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[VW_VENDORS]
AS
SELECT dbo.MAS_VENDORS.VendorId, dbo.MAS_VENDORS.VendorCode, dbo.MAS_VENDORS.VendorName, dbo.MAS_VENDORS.Mobile, dbo.MAS_VENDORS.Phone, dbo.MAS_VENDORS.Email, dbo.MAS_VENDORS.Address, 
                  dbo.MAS_VENDORS.IsActive, dbo.MAS_VENDORS.CreatedOn, dbo.MAS_VENDORS.CreatedById, dbo.MAS_VENDORS.UpdatedOn, dbo.MAS_VENDORS.UpdatedById, tblUpdatedBy.FullName AS UpdatedBy, 
                  tblCreatedBy.FullName AS CreatedBy
FROM     dbo.MAS_VENDORS LEFT OUTER JOIN
                  dbo.MAS_USERS AS tblUpdatedBy ON dbo.MAS_VENDORS.UpdatedById = tblUpdatedBy.UserId LEFT OUTER JOIN
                  dbo.MAS_USERS AS tblCreatedBy ON dbo.MAS_VENDORS.CreatedById = tblCreatedBy.UserId
GO
