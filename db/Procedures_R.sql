USE [AssetMangementSusystem_IISPL]
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_ATTACHMENT_CREATE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_ATTACHMENT_CREATE]
    @AssetId BIGINT,
    @AttachmentTypeId INT,
    @OriginalFileName NVARCHAR(260),
    @VerificationLineId BIGINT = NULL,
    @UploadedById INT = NULL,
    @ActionById INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Ext NVARCHAR(20) = NULL;
    DECLARE @DotPos INT = CHARINDEX('.', REVERSE(@OriginalFileName));

    IF @DotPos > 0 AND @DotPos < LEN(@OriginalFileName)
        SET @Ext = RIGHT(@OriginalFileName, @DotPos - 1);

    IF NULLIF(@Ext, '') IS NULL OR @Ext = @OriginalFileName
        SET @Ext = 'bin';

    DECLARE @StoredFileName NVARCHAR(260) =
        LOWER(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', '')) + N'.' + LOWER(@Ext);

    INSERT INTO dbo.ASSET_ATTACHMENTS
    (
        AssetId, AttachmentTypeId,
        OriginalFileName, StoredFileName,
        FilePath, FileSizeBytes,
        VerificationLineId,
        UploadedById, UploadedOn,
        CreatedOn, CreatedById,
        UpdatedOn, UpdatedById
    )
    VALUES
    (
        @AssetId, @AttachmentTypeId,
        @OriginalFileName, @StoredFileName,
        NULL, NULL,
        @VerificationLineId,
        @UploadedById, GETDATE(),
        GETDATE(), @ActionById,
        GETDATE(), @ActionById
    );

    DECLARE @AttachmentId BIGINT = SCOPE_IDENTITY();

    INSERT INTO dbo.AUDIT_ASSET_ATTACHMENTS
    (
        AuditAction, AuditSource, AuditTimestamp, AuditedById,
        AttachmentId, AssetId, AttachmentTypeId,
        OriginalFileName, StoredFileName, FilePath, FileSizeBytes, FileContent,
        VerificationLineId, UploadedById, UploadedOn,
        CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT
        'I', N'PRC_ASSET_ATTACHMENT_CREATE', SYSUTCDATETIME(), @ActionById,
        A.AttachmentId, A.AssetId, A.AttachmentTypeId,
        A.OriginalFileName, A.StoredFileName, A.FilePath, A.FileSizeBytes, A.FileContent,
        A.VerificationLineId, A.UploadedById, A.UploadedOn,
        A.CreatedOn, A.CreatedById, A.UpdatedOn, A.UpdatedById
    FROM dbo.ASSET_ATTACHMENTS A
    WHERE A.AttachmentId = @AttachmentId;

    SELECT
        @AttachmentId AS AttachmentId,
        @AssetId AS AssetId,
        @StoredFileName AS StoredFileName,
        @OriginalFileName AS OriginalFileName;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_ATTACHMENT_DELETE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_ATTACHMENT_DELETE]
(
    @AttachmentId BIGINT,
    @ActionById INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FileName NVARCHAR(260), @FilePath NVARCHAR(600);

    SELECT
        @FileName = OriginalFileName,
        @FilePath = FilePath
    FROM dbo.ASSET_ATTACHMENTS
    WHERE AttachmentId = @AttachmentId;
    INSERT INTO dbo.AUDIT_ASSET_ATTACHMENTS
    (
        AuditAction, AuditSource, AuditTimestamp, AuditedById,
        AttachmentId, AssetId, AttachmentTypeId,
        OriginalFileName, StoredFileName, FilePath, FileSizeBytes, FileContent,
        VerificationLineId, UploadedById, UploadedOn,
        CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT
        'D', N'PRC_ASSET_ATTACHMENT_DELETE', SYSUTCDATETIME(), @ActionById,
        A.AttachmentId, A.AssetId, A.AttachmentTypeId,
        A.OriginalFileName, A.StoredFileName, A.FilePath, A.FileSizeBytes, A.FileContent,
        A.VerificationLineId, A.UploadedById, A.UploadedOn,
        A.CreatedOn, A.CreatedById, A.UpdatedOn, A.UpdatedById
    FROM dbo.ASSET_ATTACHMENTS A
    WHERE A.AttachmentId = @AttachmentId;

	DELETE FROM dbo.ASSET_ATTACHMENTS WHERE AttachmentId = @AttachmentId;
    SELECT @AttachmentId AS AttachmentId, @FileName AS FileName, @FilePath AS FilePath;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_ATTACHMENT_FINALIZE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_ATTACHMENT_FINALIZE]
    @AttachmentId BIGINT,
    @FilePath NVARCHAR(600),
    @FileSizeBytes BIGINT,
    @ActionById INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.ASSET_ATTACHMENTS
    SET
        FilePath = @FilePath,
        FileSizeBytes = @FileSizeBytes,
        UpdatedOn = GETDATE(),
        UpdatedById = @ActionById
    WHERE AttachmentId = @AttachmentId;

    INSERT INTO dbo.AUDIT_ASSET_ATTACHMENTS
    (
        AuditAction, AuditSource, AuditTimestamp, AuditedById,
        AttachmentId, AssetId, AttachmentTypeId,
        OriginalFileName, StoredFileName, FilePath, FileSizeBytes, FileContent,
        VerificationLineId, UploadedById, UploadedOn,
        CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT
        'U', N'PRC_ASSET_ATTACHMENT_FINALIZE', SYSUTCDATETIME(), @ActionById,
        A.AttachmentId, A.AssetId, A.AttachmentTypeId,
        A.OriginalFileName, A.StoredFileName, A.FilePath, A.FileSizeBytes, A.FileContent,
        A.VerificationLineId, A.UploadedById, A.UploadedOn,
        A.CreatedOn, A.CreatedById, A.UpdatedOn, A.UpdatedById
    FROM dbo.ASSET_ATTACHMENTS A
    WHERE A.AttachmentId = @AttachmentId;

    SELECT *
    FROM dbo.VW_ASSET_ATTACHMENTS
    WHERE AttachmentId = @AttachmentId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_ATTACHMENTS_LIST]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_ATTACHMENTS_LIST]
    @AssetId BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.VW_ASSET_ATTACHMENTS
    WHERE AssetId = @AssetId
    ORDER BY AttachmentId DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_DEPRECIATION_BOOKS_GET_BY_ASSETID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_DEPRECIATION_BOOKS_GET_BY_ASSETID]
    @AssetId BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT
        L.EntryId,
        L.RunId,
        R.FinancialYear,
        R.PeriodStart,
        R.PeriodEnd,
        R.RunOn,
        RunBy = U.FullName,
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
        L.CreatedOn
    FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE L
    INNER JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = L.RunId
    LEFT JOIN dbo.MAS_USERS U ON U.UserId = R.RunById
    LEFT JOIN dbo.LU_DETAILS D ON D.LUMasterID = 6 AND D.LUID = TRY_CONVERT(int, L.MethodCode)
    WHERE L.AssetId = @AssetId
      AND R.Status = 3  -- Posted runs only
    ORDER BY R.FinancialYear DESC, R.RunOn DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_DEPRECIATION_TAX_GET_BY_ASSETID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_DEPRECIATION_TAX_GET_BY_ASSETID]
    @AssetId BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @TaxBlockId INT;
    SELECT @TaxBlockId = TaxBlockId 
    FROM dbo.ASSET_REGISTER 
    WHERE AssetId = @AssetId;
    
    IF @TaxBlockId IS NULL
    BEGIN
        SELECT TOP 0
            CAST(NULL AS BIGINT) AS BlockEntryId,
            CAST(NULL AS BIGINT) AS RunId,
            CAST(NULL AS SMALLINT) AS FinancialYear,
            CAST(NULL AS DATE) AS PeriodStart,
            CAST(NULL AS DATE) AS PeriodEnd,
            CAST(NULL AS DATETIME) AS RunOn,
            CAST(NULL AS NVARCHAR(200)) AS RunBy,
            CAST(NULL AS INT) AS TaxBlockId,
            CAST(NULL AS VARCHAR(30)) AS BlockCode,
            CAST(NULL AS NVARCHAR(100)) AS BlockName,
            CAST(NULL AS DECIMAL(9,6)) AS RateAnnual,
            CAST(NULL AS DECIMAL(18,2)) AS OpeningWDV,
            CAST(NULL AS DECIMAL(18,2)) AS AdditionsGE180,
            CAST(NULL AS DECIMAL(18,2)) AS AdditionsLT180,
            CAST(NULL AS DECIMAL(18,2)) AS SaleProceeds,
            CAST(NULL AS DECIMAL(18,2)) AS DepreciationFull,
            CAST(NULL AS DECIMAL(18,2)) AS DepreciationHalf,
            CAST(NULL AS DECIMAL(18,2)) AS TotalDepreciation,
            CAST(NULL AS DECIMAL(18,2)) AS ClosingWDV,
            CAST(NULL AS DATETIME) AS CreatedOn;
        RETURN;
    END
    
    SELECT
        L.BlockEntryId,
        L.RunId,
        R.FinancialYear,
        R.PeriodStart,
        R.PeriodEnd,
        R.RunOn,
        RunBy = U.FullName,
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
        L.CreatedOn
    FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE L
    INNER JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = L.RunId
    LEFT JOIN dbo.MAS_USERS U ON U.UserId = R.RunById
    LEFT JOIN dbo.MAS_TAX_BLOCK B ON B.TaxBlockId = L.TaxBlockId
    WHERE L.TaxBlockId = @TaxBlockId
      AND R.Status = 3  -- Posted runs only
    ORDER BY R.FinancialYear DESC, R.RunOn DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_GET_BY_ID]
(
    @AssetId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 *
    FROM dbo.VW_ASSET_REGISTER
    WHERE AssetId = @AssetId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_GET_MOVEMENT_HISTORY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_GET_MOVEMENT_HISTORY]
    @AssetId            BIGINT,
    @Page               INT = 1,
    @PageSize           INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    
    SELECT 
        m.MovementId,
        m.AssetId,
        m.MovementTypeId,
        mt.LUDesc AS MovementType,
        m.MovementReasonId,
        mr.LUDesc AS MovementReason,
        
        m.FromLocationId,
        fl.LocationName AS FromLocation,
        fl.LocationCode AS FromLocationCode,
        
        m.ToLocationId,
        tl.LocationName AS ToLocation,
        tl.LocationCode AS ToLocationCode,
        
        m.FromCustodianId,
        CASE 
            WHEN m.FromCustodianId IS NOT NULL 
            THEN fc.CustodianName 
            ELSE NULL 
        END AS FromCustodian,
        
        m.ToCustodianId,
        CASE 
            WHEN m.ToCustodianId IS NOT NULL 
            THEN tc.CustodianName 
            ELSE NULL 
        END AS ToCustodian,
        
        m.FromParentAssetId,
        fpa.AssetCode AS FromParentAssetCode,
        m.ToParentAssetId,
        tpa.AssetCode AS ToParentAssetCode,
        
        m.MovementOn,
        m.MovementById,
        mb.FullName AS MovedBy,
        
        m.AuthorizedById,
        ab.FullName AS AuthorizedBy,
        
        m.RefNo,
        m.Remarks,
        m.CreatedOn,
        m.CreatedById,
        
        -- Count for pagination
        COUNT(*) OVER() AS TotalCount
    FROM 
        dbo.ASSET_MOVEMENTS m
        LEFT JOIN dbo.LU_DETAILS mt ON mt.LUID = m.MovementTypeId
        LEFT JOIN dbo.LU_DETAILS mr ON mr.LUID = m.MovementReasonId
        LEFT JOIN dbo.MAS_LOCATIONS fl ON fl.LocationId = m.FromLocationId
        LEFT JOIN dbo.MAS_LOCATIONS tl ON tl.LocationId = m.ToLocationId
        LEFT JOIN dbo.MAS_CUSTODIANS fc ON fc.CustodianId = m.FromCustodianId
        LEFT JOIN dbo.MAS_CUSTODIANS tc ON tc.CustodianId = m.ToCustodianId
        LEFT JOIN dbo.ASSET_REGISTER fpa ON fpa.AssetId = m.FromParentAssetId
        LEFT JOIN dbo.ASSET_REGISTER tpa ON tpa.AssetId = m.ToParentAssetId
        LEFT JOIN dbo.MAS_USERS mb ON mb.UserId = m.MovementById
        LEFT JOIN dbo.MAS_USERS ab ON ab.UserId = m.AuthorizedById
    WHERE 
        m.AssetId = @AssetId
    ORDER BY 
        m.MovementOn DESC, m.MovementId DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_HIERARCHY_UPSERT]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_HIERARCHY_UPSERT]
(
    @AssetId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Hierarchy NVARCHAR(2000);

    ;WITH A AS
    (
        SELECT
            AssetId, ParentAssetId, AssetName,
            CAST(AssetName AS NVARCHAR(2000)) AS Path,
            0 AS Lvl
        FROM dbo.ASSET_REGISTER
        WHERE AssetId = @AssetId

        UNION ALL

        SELECT
            P.AssetId, P.ParentAssetId, P.AssetName,
            CAST(P.AssetName + N' > ' + A.Path AS NVARCHAR(2000)) AS Path,
            A.Lvl + 1
        FROM dbo.ASSET_REGISTER P
        INNER JOIN A ON A.ParentAssetId = P.AssetId
        WHERE A.Lvl < 20
    )
    SELECT TOP (1) @Hierarchy = Path
    FROM A
    ORDER BY Lvl DESC;

    UPDATE dbo.ASSET_REGISTER
    SET AssetParentHierarchy = @Hierarchy
    WHERE AssetId = @AssetId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_MANAGE]
    @AssetId BIGINT = 0,
    @AssetCode VARCHAR(50),
    @ParentAssetId BIGINT = NULL,
    @AssetName NVARCHAR(250),
    @AssetGroupId INT = NULL,
    @LocationId INT = NULL,
    @AssetTypeId INT = NULL,
    @AccountingTreatmentId INT = NULL,
    @AssetDescription NVARCHAR(500) = NULL,
    @IsDepreciable BIT = 1,
    @ReadyToUseDate DATE = NULL,
    @PutToUseDate DATE = NULL,
    @DisposalTypeId INT = NULL,
    @DisposalDate DATE = NULL,
    @DisposalProceeds DECIMAL(18,2) = NULL,
    @PurchaseDate DATE = NULL,
    @VendorId INT = NULL,
    @InvoiceNo NVARCHAR(60) = NULL,
    @InvoiceDate DATE = NULL,
    @GrossBookValue DECIMAL(18,2) = NULL,
    @OwnerId INT = NULL,
    @CustodianId INT = NULL,
    @StatusId INT,
    @Notes NVARCHAR(500) = NULL,
    @BooksMethodId VARCHAR(10) = NULL,
    @BooksUsefulLifeMonths INT = NULL,
    @BooksRateAnnual DECIMAL(9,6) = NULL,
    @BooksProrationModeId TINYINT = 1,
    @BooksResidualValue DECIMAL(18,2) = NULL,
    @BooksResidualPercent DECIMAL(6,3) = NULL,
    @BooksOpeningAsOfDate DATE = NULL,
    @BooksOpeningGrossValue DECIMAL(18,2) = NULL,
    @BooksOpeningAccumDep DECIMAL(18,2) = NULL,
    @BooksLastDepToDate DATE = NULL,
    @BooksLastClosingNV DECIMAL(18,2) = NULL,
    @BooksIsDepBlocked BIT = 0,
    @BooksBlockReason NVARCHAR(200) = NULL,
    @TaxBlockId INT = NULL,
    @TaxCapitalizedCost DECIMAL(18,2) = NULL,
    @ExcludeFromQuickVerification BIT = 0,
    @ExcludeFromComprehensiveVerification BIT = 0,
    @ActionById INT,
	@QRCodeSize INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @AuditAction CHAR(1) = 'U';
    DECLARE @ParentValidationError NVARCHAR(500) = NULL;
    DECLARE @ParentValidationRc INT = 0;

    IF NULLIF(LTRIM(RTRIM(@AssetCode)), '') IS NULL
        THROW 50001, 'AssetCode is required.', 1;

    IF NULLIF(LTRIM(RTRIM(@AssetName)), '') IS NULL
        THROW 50002, 'AssetName is required.', 1;

    IF ISNULL(@StatusId, 0) <= 0
        THROW 50003, 'StatusId is required.', 1;

    IF @PurchaseDate IS NULL
        THROW 50010, 'PurchaseDate is required.', 1;

    IF @GrossBookValue IS NULL OR @GrossBookValue <= 0
        THROW 50011, 'GrossBookValue must be greater than zero.', 1;

    IF @PurchaseDate IS NOT NULL AND @ReadyToUseDate IS NOT NULL AND @ReadyToUseDate < @PurchaseDate
        THROW 50004, 'ReadyToUseDate cannot be before PurchaseDate.', 1;

    IF @PurchaseDate IS NOT NULL AND @PutToUseDate IS NOT NULL AND @PutToUseDate < @PurchaseDate
        THROW 50005, 'PutToUseDate cannot be before PurchaseDate.', 1;

    IF @DisposalDate IS NOT NULL AND @PurchaseDate IS NOT NULL AND @DisposalDate < @PurchaseDate
        THROW 50006, 'DisposalDate cannot be before PurchaseDate.', 1;

    IF EXISTS (SELECT 1 FROM dbo.ASSET_REGISTER WHERE AssetCode = @AssetCode AND AssetId <> ISNULL(@AssetId, 0))
        THROW 50007, 'Duplicate AssetCode.', 1;

    IF @BooksResidualPercent IS NOT NULL AND (@BooksResidualPercent < 0 OR @BooksResidualPercent > 100)
        THROW 50008, 'BooksResidualPercent must be between 0 and 100.', 1;

    SET @BooksMethodId = NULLIF(UPPER(LTRIM(RTRIM(@BooksMethodId))), '');
    IF @BooksMethodId IS NOT NULL
    BEGIN
        IF TRY_CONVERT(int, @BooksMethodId) IS NOT NULL
        BEGIN
            SELECT @BooksMethodId = UPPER(LTRIM(RTRIM(LUDesc)))
            FROM dbo.LU_DETAILS
            WHERE LUMasterID = 6
              AND LUID = TRY_CONVERT(int, @BooksMethodId);
        END

        IF @BooksMethodId NOT IN ('SLM', 'WDV')
            THROW 50009, 'BooksMethodId must be SLM or WDV.', 1;
    END

    IF ISNULL(@ParentAssetId, 0) > 0
    BEGIN
        DECLARE @ParentValidationAssetId BIGINT;
        SET @ParentValidationAssetId = CASE WHEN ISNULL(@AssetId, 0) > 0 THEN @AssetId ELSE -1 END;

        EXEC @ParentValidationRc = dbo.PRC_ASSET_VALIDATE_PARENT_LINK
            @AssetId = @ParentValidationAssetId,
            @NewParentAssetId = @ParentAssetId,
            @ErrorMessage = @ParentValidationError OUTPUT;

        IF @ParentValidationRc <> 0
            THROW 50013, @ParentValidationError, 1;
    END

    BEGIN TRY
        BEGIN TRAN;

        IF @AssetId IS NULL OR @AssetId = 0
        BEGIN
            INSERT INTO dbo.ASSET_REGISTER
            (
                AssetCode, ParentAssetId, AssetName, AssetDescription,
                AssetGroupId, AssetTypeId, AccountingTreatmentId,
                LocationId, OwnerId, CustodianId, VendorId,
                InvoiceNo, InvoiceDate, PurchaseDate, GrossBookValue,
                IsDepreciable, ReadyToUseDate, PutToUseDate,
                DisposalDate, DisposalTypeId, DisposalProceeds,
                StatusId, Notes,
                BooksMethodId, BooksUsefulLifeMonths, BooksRateAnnual, BooksProrationModeId,
                BooksResidualValue, BooksResidualPercent,
                BooksOpeningAsOfDate, BooksOpeningGrossValue, BooksOpeningAccumDep,
                BooksLastDepToDate, BooksLastClosingNV, BooksIsDepBlocked, BooksBlockReason,
                TaxBlockId, TaxCapitalizedCost,
                ExcludeFromQuickVerification, ExcludeFromComprehensiveVerification,QRCodeSize,
                IsDeleted, CreatedOn, CreatedById, UpdatedOn, UpdatedById
            )
            VALUES
            (
                @AssetCode, @ParentAssetId, @AssetName, @AssetDescription,
                @AssetGroupId, @AssetTypeId, @AccountingTreatmentId,
                @LocationId, @OwnerId, @CustodianId, @VendorId,
                @InvoiceNo, @InvoiceDate, @PurchaseDate, @GrossBookValue,
                @IsDepreciable, @ReadyToUseDate, @PutToUseDate,
                @DisposalDate, @DisposalTypeId, @DisposalProceeds,
                @StatusId, @Notes,
                @BooksMethodId, @BooksUsefulLifeMonths, @BooksRateAnnual, ISNULL(@BooksProrationModeId, 1),
                @BooksResidualValue, @BooksResidualPercent,
                @BooksOpeningAsOfDate, @BooksOpeningGrossValue, @BooksOpeningAccumDep,
                @BooksLastDepToDate, @BooksLastClosingNV, ISNULL(@BooksIsDepBlocked, 0), @BooksBlockReason,
                @TaxBlockId, @TaxCapitalizedCost,
                ISNULL(@ExcludeFromQuickVerification, 0), ISNULL(@ExcludeFromComprehensiveVerification, 0),ISNULL(@QRCodeSize,1),
                0, SYSUTCDATETIME(), @ActionById, SYSUTCDATETIME(), @ActionById
            );

            SET @AssetId = SCOPE_IDENTITY();
            SET @AuditAction = 'I';
        END
        ELSE
        BEGIN
            UPDATE dbo.ASSET_REGISTER
            SET
                AssetCode = @AssetCode,
                ParentAssetId = @ParentAssetId,
                AssetName = @AssetName,
                AssetDescription = @AssetDescription,
                AssetGroupId = @AssetGroupId,
                AssetTypeId = @AssetTypeId,
                AccountingTreatmentId = @AccountingTreatmentId,
                LocationId = @LocationId,
                OwnerId = @OwnerId,
                CustodianId = @CustodianId,
                VendorId = @VendorId,
                InvoiceNo = @InvoiceNo,
                InvoiceDate = @InvoiceDate,
                PurchaseDate = @PurchaseDate,
                GrossBookValue = @GrossBookValue,
                IsDepreciable = @IsDepreciable,
                ReadyToUseDate = @ReadyToUseDate,
                PutToUseDate = @PutToUseDate,
                DisposalDate = @DisposalDate,
                DisposalTypeId = @DisposalTypeId,
                DisposalProceeds = @DisposalProceeds,
                StatusId = @StatusId,
                Notes = @Notes,
                BooksMethodId = @BooksMethodId,
                BooksUsefulLifeMonths = @BooksUsefulLifeMonths,
                BooksRateAnnual = @BooksRateAnnual,
                BooksProrationModeId = ISNULL(@BooksProrationModeId, 1),
                BooksResidualValue = @BooksResidualValue,
                BooksResidualPercent = @BooksResidualPercent,
                BooksOpeningAsOfDate = @BooksOpeningAsOfDate,
                BooksOpeningGrossValue = @BooksOpeningGrossValue,
                BooksOpeningAccumDep = @BooksOpeningAccumDep,
                BooksLastDepToDate = @BooksLastDepToDate,
                BooksLastClosingNV = @BooksLastClosingNV,
                BooksIsDepBlocked = ISNULL(@BooksIsDepBlocked, 0),
                BooksBlockReason = @BooksBlockReason,
                TaxBlockId = @TaxBlockId,
                TaxCapitalizedCost = @TaxCapitalizedCost,
                ExcludeFromQuickVerification = ISNULL(@ExcludeFromQuickVerification, 0),
                ExcludeFromComprehensiveVerification = ISNULL(@ExcludeFromComprehensiveVerification, 0),
                QRCodeSize = ISNULL(@QRCodeSize, 0),
				UpdatedOn = SYSUTCDATETIME(),
                UpdatedById = @ActionById
            WHERE AssetId = @AssetId;

            IF @@ROWCOUNT = 0
                THROW 50012, 'Asset not found.', 1;
        END

        EXEC dbo.PRC_ASSET_HIERARCHY_UPSERT @AssetId = @AssetId;

        EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER
            @AssetId = @AssetId,
            @AuditAction = @AuditAction,
            @AuditSource = N'PRC_ASSET_MANAGE',
            @AuditedById = @ActionById;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH

    EXEC dbo.PRC_ASSET_GET_BY_ID @AssetId = @AssetId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_MOVEMENT_GET_BY_ASSETID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_MOVEMENT_GET_BY_ASSETID]
(
    @AssetId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.VW_ASSET_MOVEMENTS
    WHERE AssetId = @AssetId
    ORDER BY MovedOn DESC, MovementId DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_MOVEMENT_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_MOVEMENT_GET_BY_ID]
(
    @MovementId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 *
    FROM dbo.VW_ASSET_MOVEMENTS
    WHERE MovementId = @MovementId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_MOVEMENT_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[PRC_ASSET_MOVEMENT_MANAGE]
    @MovementId         BIGINT = 0,         -- 0 for new, >0 for edit
    @AssetId            BIGINT,
    @AuthorizedById     INT = NULL,
    @FromParentAssetId  BIGINT = NULL,
    @ToParentAssetId    BIGINT = NULL,
    @FromLocationId     INT,
    @ToLocationId       INT,
    @FromCustodianId    INT = NULL,
    @ToCustodianId      INT = NULL,
    @MovementTypeId     INT,
    @MovedOn            DATETIME2 = NULL,
    @MovedById          INT,
    @MovementReasonId   SMALLINT,
    @RefNo              NVARCHAR(60) = NULL,
    @Remarks            NVARCHAR(MAX) = NULL,
    @ActionById         INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;  -- Auto-rollback on error
    
    DECLARE @ErrorMsg NVARCHAR(500);
    DECLARE @CurrentParentAssetId BIGINT;
    DECLARE @CurrentLocationId INT;
    DECLARE @CurrentCustodianId INT;
    DECLARE @ExistingMovementAssetId BIGINT;
    DECLARE @NewMovementId BIGINT;
    DECLARE @SecondMovementId BIGINT;
    DECLARE @IsParentLinkingMovement BIT = 0;
    DECLARE @AssetCode NVARCHAR(30);
    DECLARE @ParentAssetCode NVARCHAR(30);
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- ========== VALIDATION PHASE ==========
        
        -- V1: Asset must exist and not be deleted
        SELECT 
            @AssetCode = AssetCode,
            @CurrentParentAssetId = ParentAssetId,
            @CurrentLocationId = LocationId,
            @CurrentCustodianId = CustodianId
        FROM dbo.ASSET_REGISTER
        WHERE AssetId = @AssetId AND IsDeleted = 0;
        
        IF @AssetCode IS NULL
        BEGIN
            RAISERROR('Asset not found or is deleted.', 16, 1);
        END

        IF @MovementId < 0
        BEGIN
            RAISERROR('Invalid MovementId.', 16, 1);
        END

        IF @MovementId > 0
        BEGIN
            SELECT @ExistingMovementAssetId = AssetId
            FROM dbo.ASSET_MOVEMENTS
            WHERE MovementId = @MovementId;

            IF @ExistingMovementAssetId IS NULL
            BEGIN
                RAISERROR('Movement not found.', 16, 1);
            END

            IF @ExistingMovementAssetId <> @AssetId
            BEGIN
                RAISERROR('Movement does not belong to the selected asset.', 16, 1);
            END
        END
        
        -- V2: Movement Type and Reason must exist
        IF NOT EXISTS (SELECT 1 FROM dbo.LU_DETAILS WHERE LUID = @MovementTypeId)
        BEGIN
            RAISERROR('Invalid Movement Type.', 16, 1);
        END
        
        IF NOT EXISTS (SELECT 1 FROM dbo.LU_DETAILS WHERE LUID = @MovementReasonId)
        BEGIN
            RAISERROR('Invalid Movement Reason.', 16, 1);
        END
        
        -- V3: Validate Movement Type and Reason compatibility
        IF NOT EXISTS (
            SELECT 1 FROM dbo.LU_MAP_MOVEMENT_TYPE_REASONS
            WHERE MovementTypeId = @MovementTypeId 
              AND MovementReasonId = @MovementReasonId
              AND IsActive = 1
        )
        BEGIN
            RAISERROR('Movement Reason is not valid for the selected Movement Type.', 16, 1);
        END
        
        -- V4: Validate locations exist
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_LOCATIONS WHERE LocationId = @FromLocationId)
        BEGIN
            RAISERROR('From Location not found.', 16, 1);
        END
        
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_LOCATIONS WHERE LocationId = @ToLocationId)
        BEGIN
            RAISERROR('To Location not found.', 16, 1);
        END
        
        -- V5: Validate custodians if provided
        IF @FromCustodianId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.MAS_CUSTODIANS WHERE CustodianId = @FromCustodianId)
        BEGIN
            RAISERROR('From Custodian not found.', 16, 1);
        END
        
        IF @ToCustodianId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.MAS_CUSTODIANS WHERE CustodianId = @ToCustodianId)
        BEGIN
            RAISERROR('To Custodian not found.', 16, 1);
        END
        
        -- V6: MovedOn default to current time if not provided
        IF @MovedOn IS NULL
            SET @MovedOn = GETDATE();

        -- V7: Validate AuthorizedBy user exists
        IF @AuthorizedById IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @AuthorizedById)
        BEGIN
            RAISERROR('Authorized By user not found.', 16, 1);
        END
        
        -- V8: Validate MovedBy user exists
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @MovedById)
        BEGIN
            RAISERROR('Moved By user not found.', 16, 1);
        END

        -- V9: Validate ActionBy user exists
        IF @ActionById IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById)
        BEGIN
            RAISERROR('Action By user not found.', 16, 1);
        END
        
        -- ========== BUSINESS RULES PHASE ==========
        -- Business side effects (asset update/cascade) are only applied for new movements.
        IF @MovementId = 0
        BEGIN
            -- Determine if this is a Parent Linking movement (Type 106)
            SET @IsParentLinkingMovement = CASE WHEN @MovementTypeId = 106 THEN 1 ELSE 0 END;
            
            IF @IsParentLinkingMovement = 1
            BEGIN
            -- ========== PARENT LINKING LOGIC ==========
            
            -- BR1.1: Validate movement reason is 165, 166, 167, or 168
            IF @MovementReasonId NOT IN (165, 166, 167, 168)
            BEGIN
                RAISERROR('Invalid Movement Reason for Parent Linking. Must be 165 (Custodian Change), 166 (Link Parent), 167 (Change Parent), or 168 (Unlink Parent).', 16, 1);
            END
            
            -- BR1.2: UNLINK PARENT (Reason 168)
            IF @MovementReasonId = 168
            BEGIN
                -- Asset must have a parent to unlink
                IF @CurrentParentAssetId IS NULL
                BEGIN
                    RAISERROR('Asset does not have a parent to unlink.', 16, 1);
                END
                
                -- Update ASSET_REGISTER: Remove parent
                UPDATE dbo.ASSET_REGISTER
                SET ParentAssetId = NULL,
                    UpdatedOn = GETDATE(),
                    UpdatedById = @ActionById
                WHERE AssetId = @AssetId;
                
                -- Insert audit record for asset
                EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER 
                    @AssetId = @AssetId,
                    @AuditAction = 'U',
                    @AuditSource = 'Asset_Movement',
                    @AuditedById = @ActionById;
                
                -- Set movement parameters
                SET @FromParentAssetId = @CurrentParentAssetId;
                SET @ToParentAssetId = NULL;
                SET @FromLocationId = @CurrentLocationId;
                SET @ToLocationId = @CurrentLocationId;
                SET @FromCustodianId = @CurrentCustodianId;
                SET @ToCustodianId = @CurrentCustodianId;
            END
            
            -- BR1.3: LINK PARENT (Reason 166)
            ELSE IF @MovementReasonId = 166
            BEGIN
                -- Asset must not already have a parent
                IF @CurrentParentAssetId IS NOT NULL
                BEGIN
                    SELECT @ParentAssetCode = AssetCode FROM dbo.ASSET_REGISTER WHERE AssetId = @CurrentParentAssetId;
                    SET @ErrorMsg = 'Asset is already linked to parent [' + @ParentAssetCode + ']. Unlink first or use Change Parent.';
                    RAISERROR(@ErrorMsg, 16, 1);
                END
                
                -- Validate new parent
                EXEC dbo.PRC_ASSET_VALIDATE_PARENT_LINK 
                    @AssetId = @AssetId,
                    @NewParentAssetId = @ToParentAssetId,
                    @ErrorMessage = @ErrorMsg OUTPUT;
                
                IF @ErrorMsg IS NOT NULL
                BEGIN
                    RAISERROR(@ErrorMsg, 16, 1);
                END
                
                -- Update ASSET_REGISTER: Set parent
                UPDATE dbo.ASSET_REGISTER
                SET ParentAssetId = @ToParentAssetId,
                    UpdatedOn = GETDATE(),
                    UpdatedById = @ActionById
                WHERE AssetId = @AssetId;
                
                -- Insert audit record
                EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER 
                    @AssetId = @AssetId,
                    @AuditAction = 'U',
                    @AuditSource = 'Asset_Movement',
                    @AuditedById = @ActionById;
                
                -- Set movement parameters
                SET @FromParentAssetId = NULL;
                SET @FromLocationId = @CurrentLocationId;
                SET @ToLocationId = @CurrentLocationId;
                SET @FromCustodianId = @CurrentCustodianId;
                SET @ToCustodianId = @CurrentCustodianId;
            END
            
            -- BR1.4: CHANGE PARENT (Reason 167) - Creates TWO movement records
            ELSE IF @MovementReasonId = 167
            BEGIN
                -- Asset must have a current parent
                IF @CurrentParentAssetId IS NULL
                BEGIN
                    RAISERROR('Asset does not have a parent to change. Use Link Parent instead.', 16, 1);
                END
                
                -- Validate new parent
                EXEC dbo.PRC_ASSET_VALIDATE_PARENT_LINK 
                    @AssetId = @AssetId,
                    @NewParentAssetId = @ToParentAssetId,
                    @ErrorMessage = @ErrorMsg OUTPUT;
                
                IF @ErrorMsg IS NOT NULL
                BEGIN
                    RAISERROR(@ErrorMsg, 16, 1);
                END
                
                -- Step 1: Create UNLINK movement record
                INSERT INTO dbo.ASSET_MOVEMENTS (
                    AssetId, AuthorizedById,
                    FromParentAssetId, ToParentAssetId,
                    FromLocationId, ToLocationId,
                    FromCustodianId, ToCustodianId,
                    MovementTypeId, MovementOn, MovementById, MovementReasonId,
                    RefNo, Remarks,
                    CreatedOn, CreatedById
                )
                VALUES (
                    @AssetId, @AuthorizedById,
                    @CurrentParentAssetId, NULL,  -- Unlink
                    @CurrentLocationId, @CurrentLocationId,
                    @CurrentCustodianId, @CurrentCustodianId,
                    106, @MovedOn, @MovedById, 168,  -- Reason: Unlink Parent
                    @RefNo, 'Step 1 of Parent Change: ' + ISNULL(@Remarks, ''),
                    GETDATE(), @ActionById
                );
                
                SET @NewMovementId = SCOPE_IDENTITY();
                
                -- Insert audit for first movement
                EXEC dbo.PRC_AUDIT_INSERT_ASSET_MOVEMENT 
                    @MovementId = @NewMovementId,
                    @AuditAction = 'I',
                    @AuditSource = 'Self',
                    @AuditedById = @ActionById;
                
                -- Step 2: Update ASSET_REGISTER
                UPDATE dbo.ASSET_REGISTER
                SET ParentAssetId = @ToParentAssetId,
                    UpdatedOn = GETDATE(),
                    UpdatedById = @ActionById
                WHERE AssetId = @AssetId;
                
                -- Insert audit for asset update
                EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER 
                    @AssetId = @AssetId,
                    @AuditAction = 'U',
                    @AuditSource = 'Asset_Movement',
                    @AuditedById = @ActionById;
                
                -- Step 3: Create LINK movement record
                INSERT INTO dbo.ASSET_MOVEMENTS (
                    AssetId, AuthorizedById,
                    FromParentAssetId, ToParentAssetId,
                    FromLocationId, ToLocationId,
                    FromCustodianId, ToCustodianId,
                    MovementTypeId, MovementOn, MovementById, MovementReasonId,
                    RefNo, Remarks,
                    CreatedOn, CreatedById
                )
                VALUES (
                    @AssetId, @AuthorizedById,
                    NULL, @ToParentAssetId,  -- Link
                    @CurrentLocationId, @CurrentLocationId,
                    @CurrentCustodianId, @CurrentCustodianId,
                    106, @MovedOn, @MovedById, 166,  -- Reason: Link Parent
                    @RefNo, 'Step 2 of Parent Change: ' + ISNULL(@Remarks, ''),
                    GETDATE(), @ActionById
                );
                
                SET @SecondMovementId = SCOPE_IDENTITY();
                
                -- Insert audit for second movement
                EXEC dbo.PRC_AUDIT_INSERT_ASSET_MOVEMENT 
                    @MovementId = @SecondMovementId,
                    @AuditAction = 'I',
                    @AuditSource = 'Self',
                    @AuditedById = @ActionById;
                
                -- Done - skip normal movement creation
                COMMIT TRANSACTION;
                RETURN 0;
            END
            
            -- BR1.5: CUSTODIAN CHANGE (Reason 165)
            ELSE IF @MovementReasonId = 165
            BEGIN
                -- Update ASSET_REGISTER custodian
                UPDATE dbo.ASSET_REGISTER
                SET CustodianId = @ToCustodianId,
                    UpdatedOn = GETDATE(),
                    UpdatedById = @ActionById
                WHERE AssetId = @AssetId;
                
                -- Insert audit
                EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER 
                    @AssetId = @AssetId,
                    @AuditAction = 'U',
                    @AuditSource = 'Asset_Movement',
                    @AuditedById = @ActionById;
                
                -- Set movement parameters
                SET @FromParentAssetId = @CurrentParentAssetId;
                SET @ToParentAssetId = @CurrentParentAssetId;
                SET @FromLocationId = @CurrentLocationId;
                SET @ToLocationId = @CurrentLocationId;
            END
            END
            ELSE
            BEGIN
                -- ========== NORMAL MOVEMENT (Non-Parent-Linking) ==========
                
                -- BR2.1: Asset with ParentAssetId CANNOT change location/custodian
                IF @CurrentParentAssetId IS NOT NULL
                BEGIN
                    IF @FromLocationId != @ToLocationId OR 
                       ISNULL(@FromCustodianId, 0) != ISNULL(@ToCustodianId, 0)
                    BEGIN
                        SELECT @ParentAssetCode = AssetCode FROM dbo.ASSET_REGISTER WHERE AssetId = @CurrentParentAssetId;
                        SET @ErrorMsg = 'Asset is linked to parent [' + @ParentAssetCode + ']. Cannot change location or custodian. Unlink first.';
                        RAISERROR(@ErrorMsg, 16, 1);
                    END
                END
                
                -- BR2.2: Update ASSET_REGISTER with location/custodian changes
                IF @FromLocationId != @ToLocationId OR ISNULL(@FromCustodianId, 0) != ISNULL(@ToCustodianId, 0)
                BEGIN
                    -- Update parent asset
                    UPDATE dbo.ASSET_REGISTER
                    SET LocationId = @ToLocationId,
                        CustodianId = @ToCustodianId,
                        UpdatedOn = GETDATE(),
                        UpdatedById = @ActionById
                    WHERE AssetId = @AssetId;
                    
                    -- Insert audit for parent asset update
                    EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER 
                        @AssetId = @AssetId,
                        @AuditAction = 'U',
                        @AuditSource = 'Asset_Movement',
                        @AuditedById = @ActionById;
                    
                    -- BR2.3: CASCADE to all child assets (if this asset is a parent)
                    -- When parent location/custodian changes, all children inherit the change
                    DECLARE @ChildAssetId BIGINT;
                    DECLARE @ChildAssetCode NVARCHAR(30);
                    DECLARE @ChildCurrentLocationId INT;
                    DECLARE @ChildCurrentCustodianId INT;
                    DECLARE @ChildMovementId BIGINT;
                    
                    DECLARE child_cursor CURSOR LOCAL FAST_FORWARD FOR
                        SELECT AssetId, AssetCode, LocationId, CustodianId
                        FROM dbo.ASSET_REGISTER
                        WHERE ParentAssetId = @AssetId AND IsDeleted = 0;
                    
                    OPEN child_cursor;
                    FETCH NEXT FROM child_cursor INTO @ChildAssetId, @ChildAssetCode, @ChildCurrentLocationId, @ChildCurrentCustodianId;
                    
                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        -- Update child asset location/custodian
                        UPDATE dbo.ASSET_REGISTER
                        SET LocationId = @ToLocationId,
                            CustodianId = @ToCustodianId,
                            UpdatedOn = GETDATE(),
                            UpdatedById = @ActionById
                        WHERE AssetId = @ChildAssetId;
                        
                        -- Insert audit for child asset
                        EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER 
                            @AssetId = @ChildAssetId,
                            @AuditAction = 'U',
                            @AuditSource = 'Asset_Movement_Cascade',
                            @AuditedById = @ActionById;
                        
                        -- Create movement record for child (auto-generated by parent change)
                        INSERT INTO dbo.ASSET_MOVEMENTS (
                            AssetId, AuthorizedById,
                            FromParentAssetId, ToParentAssetId,
                            FromLocationId, ToLocationId,
                            FromCustodianId, ToCustodianId,
                            MovementTypeId, MovementOn, MovementById, MovementReasonId,
                            RefNo, Remarks,
                            CreatedOn, CreatedById
                        )
                        VALUES (
                            @ChildAssetId, @AuthorizedById,
                            @AssetId, @AssetId,  -- Parent stays same
                            @ChildCurrentLocationId, @ToLocationId,
                            @ChildCurrentCustodianId, @ToCustodianId,
                            @MovementTypeId, @MovedOn, @MovedById, @MovementReasonId,
                            @RefNo, 
                            'Auto-moved with parent [' + @AssetCode + ']. ' + ISNULL(@Remarks, ''),
                            GETDATE(), @ActionById
                        );
                        
                        SET @ChildMovementId = SCOPE_IDENTITY();
                        
                        -- Insert audit for child movement
                        EXEC dbo.PRC_AUDIT_INSERT_ASSET_MOVEMENT 
                            @MovementId = @ChildMovementId,
                            @AuditAction = 'I',
                            @AuditSource = 'Asset_Movement_Cascade',
                            @AuditedById = @ActionById;
                        
                        FETCH NEXT FROM child_cursor INTO @ChildAssetId, @ChildAssetCode, @ChildCurrentLocationId, @ChildCurrentCustodianId;
                    END
                    
                    CLOSE child_cursor;
                    DEALLOCATE child_cursor;
                END
            END
        END
        
        -- ========== CREATE MOVEMENT RECORD ==========
        
        IF @MovementId = 0
        BEGIN
            -- INSERT new movement
            INSERT INTO dbo.ASSET_MOVEMENTS (
                AssetId, AuthorizedById,
                FromParentAssetId, ToParentAssetId,
                FromLocationId, ToLocationId,
                FromCustodianId, ToCustodianId,
                MovementTypeId, MovementOn, MovementById, MovementReasonId,
                RefNo, Remarks,
                CreatedOn, CreatedById
            )
            VALUES (
                @AssetId, @AuthorizedById,
                @FromParentAssetId, @ToParentAssetId,
                @FromLocationId, @ToLocationId,
                @FromCustodianId, @ToCustodianId,
                @MovementTypeId, @MovedOn, @MovedById, @MovementReasonId,
                @RefNo, @Remarks,
                GETDATE(), @ActionById
            );
            
            SET @NewMovementId = SCOPE_IDENTITY();
            
            -- Insert audit for movement
            EXEC dbo.PRC_AUDIT_INSERT_ASSET_MOVEMENT 
                @MovementId = @NewMovementId,
                @AuditAction = 'I',
                @AuditSource = 'Self',
                @AuditedById = @ActionById;
        END
        ELSE
        BEGIN
            -- UPDATE existing movement
            UPDATE dbo.ASSET_MOVEMENTS
            SET AuthorizedById = @AuthorizedById,
                FromParentAssetId = @FromParentAssetId,
                ToParentAssetId = @ToParentAssetId,
                FromLocationId = @FromLocationId,
                ToLocationId = @ToLocationId,
                FromCustodianId = @FromCustodianId,
                ToCustodianId = @ToCustodianId,
                MovementTypeId = @MovementTypeId,
                MovementOn = @MovedOn,
                MovementById = @MovedById,
                MovementReasonId = @MovementReasonId,
                RefNo = @RefNo,
                Remarks = @Remarks,
                UpdatedOn = GETDATE(),
                UpdatedById = @ActionById
            WHERE MovementId = @MovementId
              AND AssetId = @AssetId;

            IF @@ROWCOUNT = 0
            BEGIN
                RAISERROR('Movement not found for update.', 16, 1);
            END
            
            -- Insert audit for movement update
            EXEC dbo.PRC_AUDIT_INSERT_ASSET_MOVEMENT 
                @MovementId = @MovementId,
                @AuditAction = 'U',
                @AuditSource = 'Self',
                @AuditedById = @ActionById;
        END
        
        COMMIT TRANSACTION;
        RETURN 0;
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorNumber INT = ERROR_NUMBER();
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        RETURN @ErrorNumber;
    END CATCH
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_MOVEMENT_REASONS_BY_TYPE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/* -------------------------------
   Lookup by movement type
-------------------------------- */
CREATE   PROCEDURE [dbo].[PRC_ASSET_MOVEMENT_REASONS_BY_TYPE]
(
    @MovementTypeId INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @MovementTypeId IS NULL OR @MovementTypeId <= 0
    BEGIN
        SELECT CAST(0 AS INT) AS Value, CAST('Select Movement Reason' AS VARCHAR(100)) AS Text, CAST(0 AS INT) AS SortOrder
        UNION ALL
        SELECT D.LUID AS Value, D.LUDesc AS Text, ISNULL(D.SortOrder, 0) AS SortOrder
        FROM dbo.LU_DETAILS D
        WHERE D.LUMasterID = 16
        ORDER BY SortOrder, Text;
        RETURN;
    END

    SELECT CAST(0 AS INT) AS Value, CAST('Select Movement Reason' AS VARCHAR(100)) AS Text, CAST(0 AS INT) AS SortOrder
    UNION ALL
    SELECT D.LUID AS Value, D.LUDesc AS Text, ISNULL(M.SortOrder, 0) AS SortOrder
    FROM dbo.LU_MAP_MOVEMENT_TYPE_REASONS M
    INNER JOIN dbo.LU_DETAILS D ON D.LUID = M.MovementReasonId
    WHERE M.MovementTypeId = @MovementTypeId
      AND M.IsActive = 1
    ORDER BY SortOrder, Text;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_MOVEMENTS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_MOVEMENTS_PAGE]
(
    @Search NVARCHAR(200) = NULL,
    @AssetId BIGINT = NULL,
    @MovementTypeId INT = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Page INT = 1,
    @PageSize INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page < 1) SET @Page = 1;
    IF (@PageSize < 1) SET @PageSize = 10;
    IF (@PageSize > 200) SET @PageSize = 200;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH Q AS
    (
        SELECT
            V.*,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_MOVEMENTS V
        WHERE
            (@AssetId IS NULL OR V.AssetId = @AssetId)
            AND (@MovementTypeId IS NULL OR @MovementTypeId = 0 OR V.MovementTypeId = @MovementTypeId)
            AND (@FromDate IS NULL OR CAST(V.MovedOn AS DATE) >= @FromDate)
            AND (@ToDate IS NULL OR CAST(V.MovedOn AS DATE) <= @ToDate)
            AND
            (
                @S IS NULL
                OR ISNULL(V.AssetCode, '') LIKE '%' + @S + '%'
                OR ISNULL(V.AssetName, '') LIKE '%' + @S + '%'
                OR ISNULL(V.RefNo, '') LIKE '%' + @S + '%'
                OR ISNULL(V.MovementType, '') LIKE '%' + @S + '%'
                OR ISNULL(V.MovementReason, '') LIKE '%' + @S + '%'
                OR ISNULL(V.FromLocation, '') LIKE '%' + @S + '%'
                OR ISNULL(V.ToLocation, '') LIKE '%' + @S + '%'
                OR ISNULL(V.FromCustodian, '') LIKE '%' + @S + '%'
                OR ISNULL(V.ToCustodian, '') LIKE '%' + @S + '%'
                OR ISNULL(V.AuthorizedBy, '') LIKE '%' + @S + '%'
                OR ISNULL(V.MovedBy, '') LIKE '%' + @S + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY MovedOn DESC, MovementId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_QR_EXPORT]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_QR_EXPORT]
(
    @Search NVARCHAR(200) = NULL,
    @LocationId INT = NULL,
    @AssetTypeId INT = NULL,
    @AssetGroupId INT = NULL,
    @StatusId INT = NULL,
    @SelectedAssetIdsCsv NVARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH Picked AS
    (
        SELECT TRY_CAST(LTRIM(RTRIM(value)) AS BIGINT) AS AssetId
        FROM STRING_SPLIT(ISNULL(@SelectedAssetIdsCsv, ''), ',')
        WHERE ISNULL(@SelectedAssetIdsCsv, '') <> ''
    )
    SELECT
        V.AssetId,
        V.AssetCode,
        V.AssetName,
        V.LocationName,
        V.Status,
        V.AssetType,
        V.AssetGroup,
        CASE WHEN ISNULL(V.QRCodeSize, 0) BETWEEN 1 AND 5 THEN V.QRCodeSize ELSE 1 END AS QRCodeSize
    FROM dbo.VW_ASSET_REGISTER V
    WHERE
        ISNULL(V.IsDeleted, 0) = 0
        AND (@LocationId IS NULL OR @LocationId = 0 OR V.LocationId = @LocationId)
        AND (@AssetTypeId IS NULL OR @AssetTypeId = 0 OR V.AssetTypeId = @AssetTypeId)
        AND (@AssetGroupId IS NULL OR @AssetGroupId = 0 OR V.AssetGroupId = @AssetGroupId)
        AND (@StatusId IS NULL OR @StatusId = 0 OR V.StatusId = @StatusId)
        AND (
            @S IS NULL
            OR ISNULL(V.AssetCode, '') LIKE '%' + @S + '%'
            OR ISNULL(V.AssetName, '') LIKE '%' + @S + '%'
            OR ISNULL(V.LocationName, '') LIKE '%' + @S + '%'
            OR ISNULL(V.AssetType, '') LIKE '%' + @S + '%'
            OR ISNULL(V.AssetGroup, '') LIKE '%' + @S + '%'
        )
        AND (
            ISNULL(@SelectedAssetIdsCsv, '') = ''
            OR EXISTS (SELECT 1 FROM Picked P WHERE P.AssetId = V.AssetId)
        )
    ORDER BY
        CASE WHEN ISNULL(V.QRCodeSize, 0) BETWEEN 1 AND 5 THEN V.QRCodeSize ELSE 1 END,
        V.AssetCode;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_QR_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_QR_PAGE]
(
    @Search NVARCHAR(200) = NULL,
    @LocationId INT = NULL,
    @AssetTypeId INT = NULL,
    @AssetGroupId INT = NULL,
    @StatusId INT = NULL,
    @Page INT = 1,
    @PageSize INT = 25
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page < 1) SET @Page = 1;
    IF (@PageSize < 1) SET @PageSize = 25;
    IF (@PageSize > 500) SET @PageSize = 500;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH Q AS
    (
        SELECT
            V.AssetId,
            V.AssetCode,
            V.AssetName,
            V.LocationName,
            V.Status,
            V.AssetType,
            V.AssetGroup,
            CASE WHEN ISNULL(V.QRCodeSize, 0) BETWEEN 1 AND 5 THEN V.QRCodeSize ELSE 1 END AS QRCodeSize,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_REGISTER V
        WHERE
            ISNULL(V.IsDeleted, 0) = 0
            AND (@LocationId IS NULL OR @LocationId = 0 OR V.LocationId = @LocationId)
            AND (@AssetTypeId IS NULL OR @AssetTypeId = 0 OR V.AssetTypeId = @AssetTypeId)
            AND (@AssetGroupId IS NULL OR @AssetGroupId = 0 OR V.AssetGroupId = @AssetGroupId)
            AND (@StatusId IS NULL OR @StatusId = 0 OR V.StatusId = @StatusId)
            AND (
                @S IS NULL
                OR ISNULL(V.AssetCode, '') LIKE '%' + @S + '%'
                OR ISNULL(V.AssetName, '') LIKE '%' + @S + '%'
                OR ISNULL(V.LocationName, '') LIKE '%' + @S + '%'
                OR ISNULL(V.AssetType, '') LIKE '%' + @S + '%'
                OR ISNULL(V.AssetGroup, '') LIKE '%' + @S + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY AssetCode
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_SOFT_DELETE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_SOFT_DELETE]
(
    @AssetId BIGINT,
    @DeletedReasonId INT,
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.ASSET_REGISTER WHERE AssetId = @AssetId)
        THROW 50020, 'Asset not found.', 1;

    IF EXISTS (SELECT 1 FROM dbo.ASSET_REGISTER WHERE AssetId = @AssetId AND ISNULL(IsDeleted, 0) = 1)
        THROW 50021, 'Asset is already deleted.', 1;

    BEGIN TRY
        BEGIN TRAN;

        UPDATE dbo.ASSET_REGISTER
        SET
            IsDeleted = 1,
            DeletedReasonId = @DeletedReasonId,
            DeletedOn = SYSUTCDATETIME(),
            DeletedById = @ActionById,
            UpdatedOn = SYSUTCDATETIME(),
            UpdatedById = @ActionById
        WHERE AssetId = @AssetId;

        EXEC dbo.PRC_AUDIT_INSERT_ASSET_REGISTER
            @AssetId = @AssetId,
            @AuditAction = 'D',
            @AuditSource = N'PRC_ASSET_SOFT_DELETE',
            @AuditedById = @ActionById;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH

    EXEC dbo.PRC_ASSET_GET_BY_ID @AssetId = @AssetId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENT_CREATE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENT_CREATE]
(
    @ReportId BIGINT,
    @AttachmentTypeId SMALLINT,
    @OriginalFileName NVARCHAR(260),
    @UploadedById INT,
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF (@ReportId IS NULL OR @ReportId <= 0) THROW 52101, 'ReportId is required.', 1;
    IF (@AttachmentTypeId IS NULL OR @AttachmentTypeId <= 0) THROW 52102, 'AttachmentTypeId is required.', 1;
    IF (ISNULL(LTRIM(RTRIM(@OriginalFileName)), '') = '') THROW 52103, 'OriginalFileName is required.', 1;
    IF (@UploadedById IS NULL OR @UploadedById <= 0) THROW 52104, 'UploadedById is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52105, 'ActionById is required.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.ASSET_UNREGISTERED_REPORTS WHERE ReportId = @ReportId)
        THROW 52106, 'Report not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.LU_DETAILS WHERE LUID = @AttachmentTypeId AND LUMasterID = 8)
        THROW 52107, 'Invalid attachment type.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @UploadedById)
        THROW 52108, 'UploadedBy user not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById)
        THROW 52109, 'Action user not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById AND RoleId IN (1, 2, 5, 6))
        THROW 52110, 'Action user is not authorized to manage unregistered report attachments.', 1;

    DECLARE @Now DATETIME = GETDATE();

    DECLARE @Dot INT = CHARINDEX('.', REVERSE(@OriginalFileName));
    DECLARE @Ext NVARCHAR(40) = CASE WHEN @Dot > 0 THEN RIGHT(@OriginalFileName, @Dot - 1) ELSE '' END;

    DECLARE @StoredFileName NVARCHAR(260) =
        CASE WHEN ISNULL(@Ext,'') = ''
             THEN CONVERT(VARCHAR(36), NEWID())
             ELSE CONVERT(VARCHAR(36), NEWID()) + N'.' + @Ext
        END;

    BEGIN TRAN;

    INSERT INTO dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    (
        ReportId, AttachmentTypeId,
        OriginalFileName, StoredFileName,
        UploadedById, UploadedOn,
        CreatedOn, CreatedById,
        UpdatedOn, UpdatedById
    )
    VALUES
    (
        @ReportId, @AttachmentTypeId,
        @OriginalFileName, @StoredFileName,
        @UploadedById, @Now,
        @Now, @ActionById,
        @Now, @ActionById
    );
    DECLARE @AttachmentId BIGINT = SCOPE_IDENTITY();

    INSERT INTO dbo.AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    (
        AuditAction,
        AuditedById,
        AttachmentId,
        ReportId,
        AttachmentTypeId,
        OriginalFileName,
        StoredFileName,
        FilePath,
        FileSizeBytes,
        FileContent,
        UploadedById,
        UploadedOn,
        CreatedOn,
        CreatedById,
        UpdatedOn,
        UpdatedById
    )
    SELECT
        'I',
        @ActionById,
        A.AttachmentId,
        A.ReportId,
        A.AttachmentTypeId,
        A.OriginalFileName,
        A.StoredFileName,
        A.FilePath,
        A.FileSizeBytes,
        A.FileContent,
        A.UploadedById,
        A.UploadedOn,
        A.CreatedOn,
        A.CreatedById,
        A.UpdatedOn,
        A.UpdatedById
    FROM dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS A
    WHERE A.AttachmentId = @AttachmentId;

    COMMIT TRAN;

    SELECT
        @AttachmentId AS AttachmentId,
        @StoredFileName AS StoredFileName;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENT_DELETE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENT_DELETE]
(
    @AttachmentId BIGINT,
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF (@AttachmentId IS NULL OR @AttachmentId <= 0) THROW 52121, 'AttachmentId is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52122, 'ActionById is required.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById)
        THROW 52123, 'Action user not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById AND RoleId IN (1, 2, 5, 6))
        THROW 52124, 'Action user is not authorized to delete unregistered report attachments.', 1;

    DECLARE @FilePath NVARCHAR(500) = NULL;

    SELECT @FilePath = FilePath
    FROM dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    WHERE AttachmentId = @AttachmentId;

    IF (@FilePath IS NULL AND NOT EXISTS (SELECT 1 FROM dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS WHERE AttachmentId = @AttachmentId))
        THROW 52125, 'Attachment not found.', 1;

    BEGIN TRAN;

    INSERT INTO dbo.AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    (
        AuditAction,
        AuditedById,
        AttachmentId,
        ReportId,
        AttachmentTypeId,
        OriginalFileName,
        StoredFileName,
        FilePath,
        FileSizeBytes,
        FileContent,
        UploadedById,
        UploadedOn,
        CreatedOn,
        CreatedById,
        UpdatedOn,
        UpdatedById
    )
    SELECT
        'D',
        @ActionById,
        A.AttachmentId,
        A.ReportId,
        A.AttachmentTypeId,
        A.OriginalFileName,
        A.StoredFileName,
        A.FilePath,
        A.FileSizeBytes,
        A.FileContent,
        A.UploadedById,
        A.UploadedOn,
        A.CreatedOn,
        A.CreatedById,
        A.UpdatedOn,
        A.UpdatedById
    FROM dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS A
    WHERE A.AttachmentId = @AttachmentId;

    DELETE FROM dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    WHERE AttachmentId = @AttachmentId;

    IF @@ROWCOUNT = 0
        THROW 52126, 'Attachment not found.', 1;

    COMMIT TRAN;

    SELECT @FilePath AS FilePath;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENT_FINALIZE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENT_FINALIZE]
(
    @AttachmentId BIGINT,
    @FilePath NVARCHAR(500),
    @FileSizeBytes BIGINT,
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF (@AttachmentId IS NULL OR @AttachmentId <= 0) THROW 52111, 'AttachmentId is required.', 1;
    IF (ISNULL(LTRIM(RTRIM(@FilePath)), '') = '') THROW 52112, 'FilePath is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52113, 'ActionById is required.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById)
        THROW 52114, 'Action user not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById AND RoleId IN (1, 2, 5, 6))
        THROW 52115, 'Action user is not authorized to finalize unregistered report attachments.', 1;

    BEGIN TRAN;

    UPDATE dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    SET
        FilePath = @FilePath,
        FileSizeBytes = @FileSizeBytes,
        UpdatedOn = GETDATE(),
        UpdatedById = @ActionById
    WHERE AttachmentId = @AttachmentId;

    IF @@ROWCOUNT = 0
        THROW 52116, 'Attachment not found.', 1;

    INSERT INTO dbo.AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    (
        AuditAction,
        AuditedById,
        AttachmentId,
        ReportId,
        AttachmentTypeId,
        OriginalFileName,
        StoredFileName,
        FilePath,
        FileSizeBytes,
        FileContent,
        UploadedById,
        UploadedOn,
        CreatedOn,
        CreatedById,
        UpdatedOn,
        UpdatedById
    )
    SELECT
        'U',
        @ActionById,
        A.AttachmentId,
        A.ReportId,
        A.AttachmentTypeId,
        A.OriginalFileName,
        A.StoredFileName,
        A.FilePath,
        A.FileSizeBytes,
        A.FileContent,
        A.UploadedById,
        A.UploadedOn,
        A.CreatedOn,
        A.CreatedById,
        A.UpdatedOn,
        A.UpdatedById
    FROM dbo.ASSET_UNREGISTERED_REPORT_ATTACHMENTS A
    WHERE A.AttachmentId = @AttachmentId;

    COMMIT TRAN;

    SELECT TOP (1)
        AttachmentId, ReportId,
        AttachmentTypeId, AttachmentType,
        OriginalFileName, StoredFileName,
        FilePath, FileSizeBytes,
        UploadedById, UploadedBy, UploadedOn,
        CreatedOn, CreatedById, CreatedBy,
        UpdatedOn, UpdatedById, UpdatedBy
    FROM dbo.VW_ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    WHERE AttachmentId = @AttachmentId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENTS_BY_REPORT_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/* ============================================================
   Attachments - Create/Finalize/List/Delete
   FilePath is used for disk storage (same pattern as assets)
   ============================================================ */

CREATE   PROCEDURE [dbo].[PRC_ASSET_UNREGISTERED_REPORT_ATTACHMENTS_BY_REPORT_ID]
(
    @ReportId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        AttachmentId, ReportId,
        AttachmentTypeId, AttachmentType,
        OriginalFileName, StoredFileName,
        FilePath, FileSizeBytes,
        UploadedById, UploadedBy, UploadedOn,
        CreatedOn, CreatedById, CreatedBy,
        UpdatedOn, UpdatedById, UpdatedBy
    FROM dbo.VW_ASSET_UNREGISTERED_REPORT_ATTACHMENTS
    WHERE ReportId = @ReportId
    ORDER BY AttachmentId DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_UNREGISTERED_REPORT_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_UNREGISTERED_REPORT_GET_BY_ID]
(
    @ReportId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1) *
    FROM dbo.VW_ASSET_UNREGISTERED_REPORTS
    WHERE ReportId = @ReportId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_UNREGISTERED_REPORT_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_UNREGISTERED_REPORT_MANAGE]
(
    @ReportId BIGINT,
    @LocationId INT,
    @ObservedAssetName NVARCHAR(200),
    @ObservedDescription NVARCHAR(500) = NULL,
    @ObserverRemarks NVARCHAR(500) = NULL,
    @ObservedOn DATETIME = NULL,
    @ObserverId INT,
    @ReportStatusId SMALLINT,
    @ResolutionStatusId SMALLINT = NULL,
    @ResolutionNotes NVARCHAR(500) = NULL,
    @ResolvedOn DATETIME = NULL,
    @ResolvedById INT = NULL,
    @LinkedAssetId BIGINT = NULL,
    @CreatedAssetId BIGINT = NULL,
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF (@LocationId IS NULL OR @LocationId <= 0) THROW 52001, 'Location is required.', 1;
    IF (ISNULL(LTRIM(RTRIM(@ObservedAssetName)), '') = '') THROW 52002, 'ObservedAssetName is required.', 1;
    IF (@ObserverId IS NULL OR @ObserverId <= 0) THROW 52003, 'ObserverId is required.', 1;
    IF (@ReportStatusId IS NULL OR @ReportStatusId <= 0) THROW 52004, 'ReportStatusId is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52005, 'ActionById is required.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_LOCATIONS WHERE LocationId = @LocationId)
        THROW 52006, 'Location not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ObserverId)
        THROW 52007, 'Observer user not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.LU_DETAILS WHERE LUID = @ReportStatusId AND LUMasterID = 13)
        THROW 52008, 'Invalid report status.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById)
        THROW 52009, 'Action user not found.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ActionById AND RoleId IN (1, 2, 5, 6))
        THROW 52010, 'Action user is not authorized to manage unregistered reports.', 1;

    IF (ISNULL(@LinkedAssetId, 0) > 0 AND NOT EXISTS (SELECT 1 FROM dbo.ASSET_REGISTER WHERE AssetId = @LinkedAssetId))
        THROW 52014, 'LinkedAssetId is invalid.', 1;

    IF (ISNULL(@CreatedAssetId, 0) > 0 AND NOT EXISTS (SELECT 1 FROM dbo.ASSET_REGISTER WHERE AssetId = @CreatedAssetId))
        THROW 52015, 'CreatedAssetId is invalid.', 1;

    DECLARE @Now DATETIME = GETDATE();

    IF (@ReportStatusId = 113)
    BEGIN
        IF (ISNULL(@ResolutionStatusId, 0) <= 0)
            THROW 52011, 'ResolutionStatusId is required for Resolved status.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.LU_DETAILS WHERE LUID = @ResolutionStatusId AND LUMasterID = 14)
            THROW 52016, 'Invalid resolution status.', 1;

        IF (ISNULL(@ResolvedById, 0) <= 0) SET @ResolvedById = @ActionById;
        IF (@ResolvedOn IS NULL) SET @ResolvedOn = @Now;

        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserId = @ResolvedById)
            THROW 52017, 'ResolvedBy user not found.', 1;
    END
    ELSE
    BEGIN
        SET @ResolutionStatusId = NULL;
        SET @ResolutionNotes = NULL;
        SET @ResolvedOn = NULL;
        SET @ResolvedById = NULL;
    END

    IF (@ReportStatusId = 113 AND @ResolutionStatusId = 115)
    BEGIN
        IF (ISNULL(@CreatedAssetId, 0) <= 0)
            THROW 52012, 'CreatedAssetId is required when ResolutionStatus is Created Asset.', 1;
        SET @LinkedAssetId = NULL;
    END
    ELSE IF (@ReportStatusId = 113 AND @ResolutionStatusId = 116)
    BEGIN
        IF (ISNULL(@LinkedAssetId, 0) <= 0)
            THROW 52013, 'LinkedAssetId is required when ResolutionStatus is Linked Existing.', 1;
        SET @CreatedAssetId = NULL;
    END
    ELSE
    BEGIN
        SET @LinkedAssetId = NULL;
        SET @CreatedAssetId = NULL;
    END

    BEGIN TRAN;

    IF (ISNULL(@ReportId, 0) <= 0)
    BEGIN
        IF (@ObservedOn IS NULL) SET @ObservedOn = @Now;

        INSERT INTO dbo.ASSET_UNREGISTERED_REPORTS
        (
            LocationId,
            ObservedAssetName, ObservedAssetDescription, ObserverRemarks,
            ObserverId, ObservedOn, ReportStatusId,
            ResolutionStatusId, ResolutionNotes, ResolvedOn, ResolvedById,
            LinkedAssetId, CreatedAssetId,
            CreatedOn, CreatedById,
            UpdatedOn, UpdatedById
        )
        VALUES
        (
            @LocationId,
            @ObservedAssetName, @ObservedDescription, @ObserverRemarks,
            @ObserverId, @ObservedOn, @ReportStatusId,
            @ResolutionStatusId, @ResolutionNotes, @ResolvedOn, @ResolvedById,
            @LinkedAssetId, @CreatedAssetId,
            @Now, @ActionById,
            @Now, @ActionById
        );

        SET @ReportId = SCOPE_IDENTITY();

        INSERT INTO dbo.AUDIT_ASSET_UNREGISTERED_REPORTS
        (
            AuditAction,
            AuditedById,
            ReportId,
            LocationId,
            ObservedAssetName,
            ObservedName,
            ObservedAssetDescription,
            ObservedDescription,
            ObserverId,
            ReportedById,
            ObservedOn,
            ReportedOn,
            ObserverRemarks,
            ReportStatusId,
            ResolutionStatusId,
            ResolutionNotes,
            ResolvedOn,
            ResolvedById,
            LinkedAssetId,
            CreatedAssetId,
            CreatedOn,
            CreatedById,
            UpdatedOn,
            UpdatedById
        )
        SELECT
            'I',
            @ActionById,
            R.ReportId,
            R.LocationId,
            R.ObservedAssetName,
            R.ObservedAssetName,
            R.ObservedAssetDescription,
            R.ObservedAssetDescription,
            R.ObserverId,
            R.ObserverId,
            R.ObservedOn,
            R.ObservedOn,
            R.ObserverRemarks,
            R.ReportStatusId,
            R.ResolutionStatusId,
            R.ResolutionNotes,
            R.ResolvedOn,
            R.ResolvedById,
            R.LinkedAssetId,
            R.CreatedAssetId,
            R.CreatedOn,
            R.CreatedById,
            R.UpdatedOn,
            R.UpdatedById
        FROM dbo.ASSET_UNREGISTERED_REPORTS R
        WHERE R.ReportId = @ReportId;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.ASSET_UNREGISTERED_REPORTS WHERE ReportId = @ReportId)
            THROW 52018, 'Report not found.', 1;

        UPDATE dbo.ASSET_UNREGISTERED_REPORTS
        SET
            LocationId = @LocationId,
            ObservedAssetName = @ObservedAssetName,
            ObservedAssetDescription = @ObservedDescription,
            ObserverRemarks = @ObserverRemarks,
            ObserverId = @ObserverId,
            ObservedOn = COALESCE(@ObservedOn, ObservedOn),
            ReportStatusId = @ReportStatusId,
            ResolutionStatusId = @ResolutionStatusId,
            ResolutionNotes = @ResolutionNotes,
            ResolvedOn = @ResolvedOn,
            ResolvedById = @ResolvedById,
            LinkedAssetId = @LinkedAssetId,
            CreatedAssetId = @CreatedAssetId,
            UpdatedOn = @Now,
            UpdatedById = @ActionById
        WHERE ReportId = @ReportId;

        IF @@ROWCOUNT = 0
            THROW 52019, 'Report not found.', 1;

        INSERT INTO dbo.AUDIT_ASSET_UNREGISTERED_REPORTS
        (
            AuditAction,
            AuditedById,
            ReportId,
            LocationId,
            ObservedAssetName,
            ObservedName,
            ObservedAssetDescription,
            ObservedDescription,
            ObserverId,
            ReportedById,
            ObservedOn,
            ReportedOn,
            ObserverRemarks,
            ReportStatusId,
            ResolutionStatusId,
            ResolutionNotes,
            ResolvedOn,
            ResolvedById,
            LinkedAssetId,
            CreatedAssetId,
            CreatedOn,
            CreatedById,
            UpdatedOn,
            UpdatedById
        )
        SELECT
            'U',
            @ActionById,
            R.ReportId,
            R.LocationId,
            R.ObservedAssetName,
            R.ObservedAssetName,
            R.ObservedAssetDescription,
            R.ObservedAssetDescription,
            R.ObserverId,
            R.ObserverId,
            R.ObservedOn,
            R.ObservedOn,
            R.ObserverRemarks,
            R.ReportStatusId,
            R.ResolutionStatusId,
            R.ResolutionNotes,
            R.ResolvedOn,
            R.ResolvedById,
            R.LinkedAssetId,
            R.CreatedAssetId,
            R.CreatedOn,
            R.CreatedById,
            R.UpdatedOn,
            R.UpdatedById
        FROM dbo.ASSET_UNREGISTERED_REPORTS R
        WHERE R.ReportId = @ReportId;
    END

    COMMIT TRAN;

    SELECT TOP (1) *
    FROM dbo.VW_ASSET_UNREGISTERED_REPORTS
    WHERE ReportId = @ReportId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_UNREGISTERED_REPORTS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_UNREGISTERED_REPORTS_PAGE]
(
    @Search NVARCHAR(200) = NULL,
    @LocationId INT = NULL,
    @ReportStatusId SMALLINT = NULL,
    @ResolutionStatusId SMALLINT = NULL,
    @Page INT = 1,
    @PageSize INT = 20
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page < 1) SET @Page = 1;
    IF (@PageSize < 1) SET @PageSize = 20;
    IF (@PageSize > 200) SET @PageSize = 200;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH Q AS
    (
        SELECT
            V.*,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_UNREGISTERED_REPORTS V
        WHERE
            (@LocationId IS NULL OR @LocationId = 0 OR V.LocationId = @LocationId)
            AND (@ReportStatusId IS NULL OR @ReportStatusId = 0 OR V.ReportStatusId = @ReportStatusId)
            AND (@ResolutionStatusId IS NULL OR @ResolutionStatusId = 0 OR V.ResolutionStatusId = @ResolutionStatusId)
            AND
            (
                @S IS NULL
                OR ISNULL(V.ObservedAssetName, '') LIKE '%' + @S + '%'
                OR ISNULL(V.ObservedDescription, '') LIKE '%' + @S + '%'
                OR ISNULL(V.ObserverRemarks, '') LIKE '%' + @S + '%'
                OR ISNULL(V.LocationCode, '') LIKE '%' + @S + '%'
                OR ISNULL(V.LocationName, '') LIKE '%' + @S + '%'
                OR ISNULL(V.Observer, '') LIKE '%' + @S + '%'
                OR ISNULL(V.ReportStatus, '') LIKE '%' + @S + '%'
                OR ISNULL(V.ResolutionStatus, '') LIKE '%' + @S + '%'
                OR ISNULL(V.LinkedAssetCode, '') LIKE '%' + @S + '%'
                OR ISNULL(V.LinkedAssetName, '') LIKE '%' + @S + '%'
                OR ISNULL(V.CreatedAssetCode, '') LIKE '%' + @S + '%'
                OR ISNULL(V.CreatedAssetName, '') LIKE '%' + @S + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY ReportId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VALIDATE_PARENT_LINK]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_VALIDATE_PARENT_LINK]
    @AssetId            BIGINT,
    @NewParentAssetId   BIGINT,
    @ErrorMessage       NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ErrorMessage = NULL;
    
    -- Rule 1: Cannot link to self
    IF @AssetId = @NewParentAssetId
    BEGIN
        SET @ErrorMessage = 'Cannot link asset to itself.';
        RETURN 1;
    END
    
    -- Rule 2: Parent must exist
    IF NOT EXISTS (SELECT 1 FROM dbo.ASSET_REGISTER WHERE AssetId = @NewParentAssetId)
    BEGIN
        SET @ErrorMessage = 'Parent asset does not exist.';
        RETURN 1;
    END
    
    -- Rule 3: Parent must not be deleted
    IF EXISTS (SELECT 1 FROM dbo.ASSET_REGISTER WHERE AssetId = @NewParentAssetId AND IsDeleted = 1)
    BEGIN
        SET @ErrorMessage = 'Parent asset is deleted and cannot be used.';
        RETURN 1;
    END;
    
    -- Rule 4: Check for circular reference (prevent A→B→C→A)
    -- Use recursive CTE to check hierarchy (max 10 levels)
    WITH AssetHierarchy AS (
        -- Start with the proposed parent
        SELECT 
            AssetId,
            ParentAssetId,
            1 AS Level
        FROM dbo.ASSET_REGISTER
        WHERE AssetId = @NewParentAssetId
        
        UNION ALL
        
        -- Recursively get parent's parents
        SELECT 
            ar.AssetId,
            ar.ParentAssetId,
            ah.Level + 1
        FROM dbo.ASSET_REGISTER ar
        INNER JOIN AssetHierarchy ah ON ar.AssetId = ah.ParentAssetId
        WHERE ah.Level < 10  -- Prevent infinite loop
    )
    SELECT TOP 1 @ErrorMessage = 
        'Circular reference detected: This would create an invalid parent-child loop.'
    FROM AssetHierarchy
    WHERE ParentAssetId = @AssetId;
    
    IF @ErrorMessage IS NOT NULL
        RETURN 1;
    
    -- All validations passed
    RETURN 0;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_ADD_SELECTED_ASSETS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =====================================================
-- SP: Add Selected Assets to Verification Drive
-- Inserts multiple assets into ASSET_VERIFICATION_LINES
-- Only for custom drives (131, 132)
-- =====================================================
CREATE PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_ADD_SELECTED_ASSETS]
    @DriveId INT,
    @AssetIds dbo.AssetIdListType READONLY,
    @ActionById INT
AS
BEGIN
    SET NOCOUNT ON;
    
    IF (@ActionById IS NULL OR @ActionById <= 0)
    BEGIN
        RAISERROR('ActionById is required.', 16, 1);
        RETURN;
    END
    
    DECLARE @ActionRoleId INT = NULL;
    SELECT @ActionRoleId = RoleId
    FROM dbo.MAS_USERS
    WHERE UserId = @ActionById;
    
    IF (@ActionRoleId IS NULL OR @ActionRoleId NOT IN (5, 6))
    BEGIN
        RAISERROR('Only Auditor or Audit Manager can manage drive assets.', 16, 1);
        RETURN;
    END
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Get drive info
        DECLARE @DriveTypeId INT;
        DECLARE @DriveStatusId INT;
        SELECT
            @DriveTypeId = DriveTypeId,
            @DriveStatusId = DriveStatusId
        FROM dbo.ASSET_VERIFICATION_DRIVE
        WHERE DriveId = @DriveId;
        
        IF @DriveTypeId IS NULL
        BEGIN
            RAISERROR('Drive not found', 16, 1);
            RETURN;
        END

        IF @DriveStatusId IN (177, 178, 179)
        BEGIN
            RAISERROR('Cannot add assets when drive is Completed, Closed, or Abandoned.', 16, 1);
            RETURN;
        END
        
        -- Only allow for custom drives (131, 132)
        IF @DriveTypeId NOT IN (131, 132)
        BEGIN
            RAISERROR('Asset selection is only allowed for custom drives (Types 131 or 132)', 16, 1);
            RETURN;
        END
        
        -- Insert new lines (skip if already exists)
        DECLARE @InsertedLineIds TABLE (LineId BIGINT PRIMARY KEY);

        INSERT INTO dbo.ASSET_VERIFICATION_LINES
        (
            DriveId,
            AssetId,
            ExpectedStatusId,
            ObservedStatusId,
            ExpectedLocationId,
            ObservedLocationId,
            CreatedOn,
            CreatedById,
            UpdatedOn,
            UpdatedById
        )
        OUTPUT INSERTED.LineId INTO @InsertedLineIds(LineId)
        SELECT 
            @DriveId,
            a.AssetId,
            a.StatusId,
            a.StatusId,
            a.LocationId,
            a.LocationId,
            GETDATE(),
            @ActionById,
            GETDATE(),
            @ActionById
        FROM 
            @AssetIds aid
            INNER JOIN dbo.ASSET_REGISTER a ON a.AssetId = aid.AssetId
            LEFT JOIN dbo.ASSET_VERIFICATION_LINES vl ON vl.DriveId = @DriveId AND vl.AssetId = a.AssetId
        WHERE 
            vl.LineId IS NULL  -- Only insert if not already in drive
            AND a.IsDeleted = 0;
        
        DECLARE @RowsInserted INT = @@ROWCOUNT;

        INSERT INTO dbo.AUDIT_ASSET_VERIFICATION_LINES
        (
            AuditAction, AuditSource, AuditTimestamp, AuditedById,
            LineId, DriveId, AssetId, VerificationMethodId,
            ExpectedStatusId, ObservedStatusId,
            ExpectedLocationId, ObservedLocationId,
            ObservedLocationLatitude, ObservedLocationLongitude,
            AuditStatusId, ConditionStatusId, AuditorNote,
            AuditedOn, AuditorId, VerifiedOn, VerifiedById,
            ReviewedStatusId, ReviewedById, ReviewedOn, ReviewerRemarks,
            Latitude, longitude, CreatedById, CreatedOn, UpdatedById, UpdatedOn
        )
        SELECT
            'I', N'PRC_ASSET_VERIFICATION_ADD_SELECTED_ASSETS', GETDATE(), @ActionById,
            L.LineId, L.DriveId, L.AssetId, L.VerificationMethodId,
            L.ExpectedStatusId, L.ObservedStatusId,
            L.ExpectedLocationId, L.ObservedLocationId,
            L.ObservedLocationLatitude, L.ObservedLocationLongitude,
            L.AuditStatusId, L.ConditionStatusId, L.AuditorNote,
            L.AuditedOn, L.AuditorId, L.AuditedOn, L.AuditorId,
            L.ReviewedStatusId, L.ReviewedById, L.ReviewedOn, L.ReviewerRemarks,
            L.Latitude, L.longitude, L.CreatedById, L.CreatedOn, L.UpdatedById, L.UpdatedOn
        FROM dbo.ASSET_VERIFICATION_LINES L
        INNER JOIN @InsertedLineIds I ON I.LineId = L.LineId;
        
        COMMIT TRANSACTION;
        
        -- Return count of inserted rows
        SELECT @RowsInserted AS RowsInserted;
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_DRIVE_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_DRIVE_GET_BY_ID]
(
    @DriveId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1) *
    FROM dbo.VW_ASSET_VERIFICATION_DRIVES
    WHERE DriveId = @DriveId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MANAGE]
(
    @DriveId INT = 0,
    @DriveName NVARCHAR(150),
    @DriveTypeId SMALLINT,
    @DriveOwnerId INT = NULL,
    @VerificationYear INT = NULL,
    @VerificationMonthId TINYINT = NULL,
    @VerificationQuarterId TINYINT = NULL,
    @VerificationDate DATE = NULL,
    @DriveStatusId INT = NULL,
    @Notes NVARCHAR(1000) = NULL,
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (ISNULL(LTRIM(RTRIM(@DriveName)), '') = '') THROW 52001, 'DriveName is required.', 1;
    IF (@DriveTypeId IS NULL OR @DriveTypeId <= 0) THROW 52002, 'DriveType is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52003, 'ActionById is required.', 1;

    DECLARE @Now DATETIME = GETDATE();
    DECLARE @ActionRoleId INT = NULL;
    DECLARE @CurrentStatusId INT = NULL;
    DECLARE @StartDate DATE = NULL;
    DECLARE @EndDate DATE = NULL;

    SELECT @ActionRoleId = RoleId FROM dbo.MAS_USERS WHERE UserId = @ActionById;
    IF (@ActionRoleId IS NULL OR @ActionRoleId NOT IN (5, 6))
        THROW 52004, 'Only Auditor or Audit Manager can create/update drives.', 1;

    DECLARE @MonthlyTypeId SMALLINT =
    (
        SELECT TOP (1) CONVERT(SMALLINT, LUID)
        FROM dbo.LU_DETAILS
        WHERE LUMasterID = 17 AND LUDesc LIKE 'Monthly%'
    );
    DECLARE @QuarterlyTypeId SMALLINT =
    (
        SELECT TOP (1) CONVERT(SMALLINT, LUID)
        FROM dbo.LU_DETAILS
        WHERE LUMasterID = 17 AND LUDesc LIKE 'Quarterly%'
    );
    DECLARE @SpecificTypeId SMALLINT =
    (
        SELECT TOP (1) CONVERT(SMALLINT, LUID)
        FROM dbo.LU_DETAILS
        WHERE LUMasterID = 17 AND (LUDesc LIKE 'Other%' OR LUDesc LIKE '%Specific Date%')
    );

    IF (@MonthlyTypeId IS NULL) SET @MonthlyTypeId = 129;
    IF (@QuarterlyTypeId IS NULL) SET @QuarterlyTypeId = 130;
    IF (@SpecificTypeId IS NULL) SET @SpecificTypeId = 131;

    IF (@DriveTypeId = @MonthlyTypeId)
    BEGIN
        IF (@VerificationYear IS NULL OR @VerificationYear < 2000 OR @VerificationYear > 2100)
            THROW 52004, 'Verification year is required for monthly drive.', 1;
        IF (@VerificationMonthId IS NULL OR @VerificationMonthId < 1 OR @VerificationMonthId > 12)
            THROW 52005, 'Verification month is required for monthly drive.', 1;

        SET @VerificationQuarterId = NULL;
        SET @VerificationDate = NULL;
        SET @StartDate = DATEFROMPARTS(@VerificationYear, @VerificationMonthId, 1);
        SET @EndDate = EOMONTH(@StartDate);
    END
    ELSE IF (@DriveTypeId = @QuarterlyTypeId)
    BEGIN
        IF (@VerificationYear IS NULL OR @VerificationYear < 2000 OR @VerificationYear > 2100)
            THROW 52006, 'Verification year is required for quarterly drive.', 1;
        IF (@VerificationQuarterId IS NULL OR @VerificationQuarterId < 1 OR @VerificationQuarterId > 4)
            THROW 52007, 'Verification quarter is required for quarterly drive.', 1;

        SET @VerificationMonthId = NULL;
        SET @VerificationDate = NULL;
        SET @StartDate = DATEFROMPARTS(@VerificationYear, ((@VerificationQuarterId - 1) * 3) + 1, 1);
        SET @EndDate = EOMONTH(DATEADD(MONTH, 2, @StartDate));
    END
    ELSE IF (@DriveTypeId = @SpecificTypeId OR @DriveTypeId IN (131, 132))
    BEGIN
        IF (@VerificationDate IS NOT NULL)
            SET @VerificationYear = YEAR(@VerificationDate);
        ELSE
            SET @VerificationYear = NULL;
        SET @VerificationMonthId = NULL;
        SET @VerificationQuarterId = NULL;
    END
    ELSE
    BEGIN
        THROW 52005, 'Invalid drive type.', 1;
    END

    DECLARE @DupDriveId INT = NULL;
    DECLARE @DupStatus NVARCHAR(50) = NULL;

    SELECT TOP (1)
        @DupDriveId = D.DriveId,
        @DupStatus = CONVERT(NVARCHAR(50), D.DriveStatusId)
    FROM dbo.ASSET_VERIFICATION_DRIVE D
    WHERE D.DriveId <> ISNULL(@DriveId, 0)
      AND D.DriveTypeId = @DriveTypeId
      AND (
            ((@DriveTypeId IN (131, 132))
             AND UPPER(LTRIM(RTRIM(ISNULL(D.DriveName, '')))) = UPPER(LTRIM(RTRIM(ISNULL(@DriveName, '')))))
         OR (@DriveTypeId = @MonthlyTypeId
             AND D.VerificationYear = @VerificationYear
             AND D.VerificationMonthId = @VerificationMonthId)
         OR (@DriveTypeId = @QuarterlyTypeId
             AND D.VerificationYear = @VerificationYear
             AND D.VerificationQarterId = @VerificationQuarterId)
         OR (@DriveTypeId = @SpecificTypeId
             AND CAST(D.VerificationDate AS date) = @VerificationDate)
      );

    IF (@DupDriveId IS NOT NULL)
    BEGIN
        DECLARE @DupMsg NVARCHAR(2048) = CONCAT('Drive already exists (DriveId=', @DupDriveId, ', Status=', ISNULL(@DupStatus, '-'), ').');
        THROW 52006, @DupMsg, 1;
    END

    IF (ISNULL(@DriveId, 0) <= 0)
    BEGIN
        SET @DriveStatusId = 175; -- New drives always start as Open

        INSERT INTO dbo.ASSET_VERIFICATION_DRIVE
        (
            DriveName,
            DriveTypeId,
            DriveStatusId,
            DriveOwnerId,
            VerificationYear,
            VerificationMonthId,
            VerificationQarterId,
            VerificationDate,
            VerificationStartDate,
            VerificationEndDate,
            Notes,
            CreatedById,
            CreatedOn,
            UpdatedById,
            UpdatedOn
        )
        VALUES
        (
            @DriveName,
            @DriveTypeId,
            @DriveStatusId,
            @DriveOwnerId,
            @VerificationYear,
            @VerificationMonthId,
            @VerificationQuarterId,
            @VerificationDate,
            NULL,
            NULL,
            @Notes,
            @ActionById,
            @Now,
            @ActionById,
            @Now
        );

        SET @DriveId = SCOPE_IDENTITY();

        DECLARE @IsCustomDrive BIT = CASE WHEN @DriveTypeId IN (131, 132) THEN 1 ELSE 0 END;

        IF (@IsCustomDrive = 0)
        BEGIN
            DECLARE @IsQuick BIT = CASE WHEN @DriveTypeId = @MonthlyTypeId THEN 1 ELSE 0 END;
            DECLARE @InsertedLineIds TABLE (LineId BIGINT PRIMARY KEY);

            DECLARE @ActiveStatusId INT =
            (
                SELECT TOP (1) LUID
                FROM dbo.LU_DETAILS
                WHERE LUMasterID = 5
                  AND LUDesc = 'Active'
            );

            INSERT INTO dbo.ASSET_VERIFICATION_LINES
            (
                DriveId,
                AssetId,
                ExpectedStatusId,
                ObservedStatusId,
                ExpectedLocationId,
                ObservedLocationId,
                CreatedById,
                CreatedOn,
                UpdatedById,
                UpdatedOn
            )
            OUTPUT INSERTED.LineId INTO @InsertedLineIds(LineId)
            SELECT
                @DriveId,
                A.AssetId,
                A.StatusId,
                A.StatusId,
                A.LocationId,
                A.LocationId,
                @ActionById,
                @Now,
                @ActionById,
                @Now
            FROM dbo.ASSET_REGISTER A
            WHERE
                A.IsDeleted = 0
                AND (@ActiveStatusId IS NULL OR A.StatusId = @ActiveStatusId)
                AND (
                    (@IsQuick = 1 AND ISNULL(A.ExcludeFromQuickVerification, 0) = 0)
                    OR
                    (@IsQuick = 0 AND ISNULL(A.ExcludeFromComprehensiveVerification, 0) = 0)
                );

            INSERT INTO dbo.AUDIT_ASSET_VERIFICATION_LINES
            (
                AuditAction, AuditSource, AuditTimestamp, AuditedById,
                LineId, DriveId, AssetId, VerificationMethodId,
                ExpectedStatusId, ObservedStatusId,
                ExpectedLocationId, ObservedLocationId,
                ObservedLocationLatitude, ObservedLocationLongitude,
                AuditStatusId, ConditionStatusId, AuditorNote,
                AuditedOn, AuditorId, VerifiedOn, VerifiedById,
                ReviewedStatusId, ReviewedById, ReviewedOn, ReviewerRemarks,
                Latitude, longitude, CreatedById, CreatedOn, UpdatedById, UpdatedOn
            )
            SELECT
                'I', N'PRC_ASSET_VERIFICATION_DRIVE_MANAGE', GETDATE(), @ActionById,
                L.LineId, L.DriveId, L.AssetId, L.VerificationMethodId,
                L.ExpectedStatusId, L.ObservedStatusId,
                L.ExpectedLocationId, L.ObservedLocationId,
                L.ObservedLocationLatitude, L.ObservedLocationLongitude,
                L.AuditStatusId, L.ConditionStatusId, L.AuditorNote,
                L.AuditedOn, L.AuditorId, L.AuditedOn, L.AuditorId,
                L.ReviewedStatusId, L.ReviewedById, L.ReviewedOn, L.ReviewerRemarks,
                L.Latitude, L.longitude, L.CreatedById, L.CreatedOn, L.UpdatedById, L.UpdatedOn
            FROM dbo.ASSET_VERIFICATION_LINES L
            INNER JOIN @InsertedLineIds I ON I.LineId = L.LineId;
        END

        EXEC dbo.PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE
            @DriveId = @DriveId,
            @AuditAction = 'I',
            @AuditSource = N'PRC_ASSET_VERIFICATION_DRIVE_MANAGE',
            @AuditedById = @ActionById;
    END
    ELSE
    BEGIN
        SELECT @CurrentStatusId = DriveStatusId
        FROM dbo.ASSET_VERIFICATION_DRIVE
        WHERE DriveId = @DriveId;

        IF (@CurrentStatusId IS NULL)
            THROW 52007, 'Drive not found.', 1;

        IF (@CurrentStatusId IN (177, 178, 179))
            THROW 52008, 'Completed/Closed/Abandoned drives cannot be edited.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ASSET_VERIFICATION_LINES WHERE DriveId = @DriveId)
        BEGIN
            DECLARE
                @OldTypeId SMALLINT,
                @OldYear INT,
                @OldMonth TINYINT,
                @OldQuarter TINYINT,
                @OldDate DATE;

            SELECT
                @OldTypeId = DriveTypeId,
                @OldYear = VerificationYear,
                @OldMonth = VerificationMonthId,
                @OldQuarter = VerificationQarterId,
                @OldDate = CAST(VerificationDate AS date)
            FROM dbo.ASSET_VERIFICATION_DRIVE
            WHERE DriveId = @DriveId;

            IF (
                ISNULL(@OldTypeId, -1) <> ISNULL(@DriveTypeId, -1)
                OR ISNULL(@OldYear, -1) <> ISNULL(@VerificationYear, -1)
                OR ISNULL(@OldMonth, -1) <> ISNULL(@VerificationMonthId, -1)
                OR ISNULL(@OldQuarter, -1) <> ISNULL(@VerificationQuarterId, -1)
                OR ISNULL(@OldDate, '19000101') <> ISNULL(@VerificationDate, '19000101')
            )
            BEGIN
                THROW 52009, 'Cannot change drive type/period after verification lines are generated.', 1;
            END
        END

        UPDATE dbo.ASSET_VERIFICATION_DRIVE
        SET
            DriveName = @DriveName,
            DriveTypeId = @DriveTypeId,
            DriveStatusId = @CurrentStatusId,
            DriveOwnerId = @DriveOwnerId,
            VerificationYear = @VerificationYear,
            VerificationMonthId = @VerificationMonthId,
            VerificationQarterId = @VerificationQuarterId,
            VerificationDate = @VerificationDate,
            Notes = @Notes,
            UpdatedById = @ActionById,
            UpdatedOn = @Now
        WHERE DriveId = @DriveId;

        IF (@@ROWCOUNT = 0)
            THROW 52010, 'Drive not found.', 1;

        EXEC dbo.PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE
            @DriveId = @DriveId,
            @AuditAction = 'U',
            @AuditSource = N'PRC_ASSET_VERIFICATION_DRIVE_MANAGE',
            @AuditedById = @ActionById;
    END

    EXEC dbo.PRC_ASSET_VERIFICATION_DRIVE_GET_BY_ID @DriveId = @DriveId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MARK_ABANDONED]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MARK_ABANDONED]
    @DriveId INT,
    @ReviewerRemarks VARCHAR(500),
    @ActionById INT
AS
BEGIN
    SET NOCOUNT ON;

    IF (@DriveId IS NULL OR @DriveId <= 0) THROW 52241, 'DriveId is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52242, 'ActionById is required.', 1;
    IF (ISNULL(LTRIM(RTRIM(@ReviewerRemarks)), '') = '') THROW 52243, 'Reviewer remarks are required.', 1;

    DECLARE @DriveStatusId INT = NULL;
    DECLARE @ActionRoleId INT = NULL;

    SELECT @DriveStatusId = D.DriveStatusId
    FROM dbo.ASSET_VERIFICATION_DRIVE D
    WHERE D.DriveId = @DriveId;

    IF (@DriveStatusId IS NULL) THROW 52244, 'Drive not found.', 1;

    SELECT @ActionRoleId = U.RoleId
    FROM dbo.MAS_USERS U
    WHERE U.UserId = @ActionById;

    IF (@ActionRoleId <> 6)
        THROW 52245, 'Only Audit Manager can abandon a drive.', 1;

    IF (@DriveStatusId = 178)
        THROW 52246, 'Closed drive cannot be abandoned.', 1;

    IF (@DriveStatusId = 179)
        THROW 52247, 'Drive is already abandoned.', 1;

    UPDATE dbo.ASSET_VERIFICATION_DRIVE
    SET
        DriveStatusId = 179,
        DriveReviewerID = @ActionById,
        DriveReviewDate = GETDATE(),
        DriveReviewerRemarks = @ReviewerRemarks,
        UpdatedById = @ActionById,
        UpdatedOn = GETDATE()
    WHERE DriveId = @DriveId;

    EXEC dbo.PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE
        @DriveId = @DriveId,
        @AuditAction = 'U',
        @AuditSource = N'PRC_ASSET_VERIFICATION_DRIVE_MARK_ABANDONED',
        @AuditedById = @ActionById;

    EXEC dbo.PRC_ASSET_VERIFICATION_DRIVE_GET_BY_ID @DriveId = @DriveId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MARK_CLOSED]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MARK_CLOSED]
    @DriveId INT,
    @ReviewerRemarks VARCHAR(500),
    @ActionById INT
AS
BEGIN
    SET NOCOUNT ON;

    IF (@DriveId IS NULL OR @DriveId <= 0) THROW 52221, 'DriveId is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52222, 'ActionById is required.', 1;
    IF (ISNULL(LTRIM(RTRIM(@ReviewerRemarks)), '') = '') THROW 52223, 'Reviewer remarks are required.', 1;

    DECLARE @DriveStatusId INT = NULL;
    DECLARE @ActionRoleId INT = NULL;

    SELECT @DriveStatusId = D.DriveStatusId
    FROM dbo.ASSET_VERIFICATION_DRIVE D
    WHERE D.DriveId = @DriveId;

    IF (@DriveStatusId IS NULL) THROW 52224, 'Drive not found.', 1;

    SELECT @ActionRoleId = U.RoleId
    FROM dbo.MAS_USERS U
    WHERE U.UserId = @ActionById;

    IF (@ActionRoleId <> 6)
        THROW 52225, 'Only Audit Manager can close a drive.', 1;

    IF (@DriveStatusId <> 177)
        THROW 52226, 'Only Completed drives can be closed.', 1;

    UPDATE dbo.ASSET_VERIFICATION_DRIVE
    SET
        DriveStatusId = 178,
        DriveReviewerID = @ActionById,
        DriveReviewDate = GETDATE(),
        DriveReviewerRemarks = @ReviewerRemarks,
        UpdatedById = @ActionById,
        UpdatedOn = GETDATE()
    WHERE DriveId = @DriveId;

    EXEC dbo.PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE
        @DriveId = @DriveId,
        @AuditAction = 'U',
        @AuditSource = N'PRC_ASSET_VERIFICATION_DRIVE_MARK_CLOSED',
        @AuditedById = @ActionById;

    EXEC dbo.PRC_ASSET_VERIFICATION_DRIVE_GET_BY_ID @DriveId = @DriveId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MARK_COMPLETED]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_DRIVE_MARK_COMPLETED]
    @DriveId INT,
    @Remarks NVARCHAR(1000),
    @ActionById INT
AS
BEGIN
    SET NOCOUNT ON;

    IF (@DriveId IS NULL OR @DriveId <= 0) THROW 52201, 'DriveId is required.', 1;
    IF (@ActionById IS NULL OR @ActionById <= 0) THROW 52202, 'ActionById is required.', 1;
    IF (ISNULL(LTRIM(RTRIM(@Remarks)), '') = '') THROW 52203, 'Completion remarks are required.', 1;

    DECLARE @DriveOwnerId INT = NULL;
    DECLARE @DriveStatusId INT = NULL;
    DECLARE @ActionRoleId INT = NULL;
    DECLARE @TotalLines INT = 0;
    DECLARE @VerifiedLines INT = 0;

    SELECT
        @DriveOwnerId = D.DriveOwnerId,
        @DriveStatusId = D.DriveStatusId
    FROM dbo.ASSET_VERIFICATION_DRIVE D
    WHERE D.DriveId = @DriveId;

    IF (@DriveStatusId IS NULL) THROW 52204, 'Drive not found.', 1;

    SELECT @ActionRoleId = U.RoleId
    FROM dbo.MAS_USERS U
    WHERE U.UserId = @ActionById;

    IF (@ActionRoleId IS NULL) THROW 52205, 'Action user not found.', 1;
    IF NOT (@ActionRoleId = 6 OR @DriveOwnerId = @ActionById)
        THROW 52206, 'Only Drive Owner or Audit Manager can complete a drive.', 1;

    IF (@DriveStatusId NOT IN (175, 176))
        THROW 52207, 'Only Open/In-Progress drives can be completed.', 1;

    SELECT
        @TotalLines = COUNT(1),
        @VerifiedLines = SUM(CASE WHEN L.AuditedOn IS NOT NULL THEN 1 ELSE 0 END)
    FROM dbo.ASSET_VERIFICATION_LINES L
    WHERE L.DriveId = @DriveId;

    IF (@TotalLines = 0)
        THROW 52208, 'Drive has no lines. Cannot complete.', 1;

    IF (@VerifiedLines < @TotalLines)
        THROW 52209, 'All assets must be verified before completing the drive.', 1;

    UPDATE dbo.ASSET_VERIFICATION_DRIVE
    SET
        DriveStatusId = 177,
        VerificationEndDate = CAST(GETDATE() AS date),
        Notes = @Remarks,
        UpdatedById = @ActionById,
        UpdatedOn = GETDATE()
    WHERE DriveId = @DriveId;

    EXEC dbo.PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE
        @DriveId = @DriveId,
        @AuditAction = 'U',
        @AuditSource = N'PRC_ASSET_VERIFICATION_DRIVE_MARK_COMPLETED',
        @AuditedById = @ActionById;

    EXEC dbo.PRC_ASSET_VERIFICATION_DRIVE_GET_BY_ID @DriveId = @DriveId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_DRIVES_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_DRIVES_PAGE]
(
    @Search NVARCHAR(200) = NULL,
    @DriveTypeId INT = NULL,
    @DriveStatusId INT = NULL,
    @Page INT = 1,
    @PageSize INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page < 1) SET @Page = 1;
    IF (@PageSize < 1) SET @PageSize = 10;
    IF (@PageSize > 200) SET @PageSize = 200;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            *,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_VERIFICATION_DRIVES
        WHERE
            (@DriveTypeId IS NULL OR @DriveTypeId = 0 OR DriveTypeId = @DriveTypeId)
            AND (@DriveStatusId IS NULL OR @DriveStatusId = 0 OR DriveStatusId = @DriveStatusId)
            AND
            (
                ISNULL(LTRIM(RTRIM(@Search)), '') = ''
                OR ISNULL(DriveName,'') LIKE '%' + @Search + '%'
                OR ISNULL(DriveType,'') LIKE '%' + @Search + '%'
                OR ISNULL(VerificationPeriod,'') LIKE '%' + @Search + '%'
                OR ISNULL(DriveOwner,'') LIKE '%' + @Search + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY DriveId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_GET_DRIVE_ASSET_COUNT]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =====================================================
-- SP: Remove Selected Assets from Verification Drive
-- Removes multiple assets from ASSET_VERIFICATION_LINES
-- Only for custom drives (131, 132)
-- =====================================================


-- =====================================================
-- SP: Get Drive Asset Count
-- Returns count of assets in a verification drive
-- =====================================================
CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_GET_DRIVE_ASSET_COUNT]
    @DriveId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT COUNT(*) AS AssetCount
    FROM dbo.ASSET_VERIFICATION_LINES
    WHERE DriveId = @DriveId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_GET_DRIVE_ASSETS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_GET_DRIVE_ASSETS]
    @DriveId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        vl.LineId,
        vl.AssetId,
        a.AssetCode,
        a.AssetName,
        vl.ExpectedLocationId,
        vl.AuditStatusId,
        vl.ObservedLocationId,
        ag.GroupName AssetGroupName,
        at.LUDesc AssetTypeName,
        ls_exp.LUDesc AS ExpectedStatus,
        l_exp.LocationName AS ExpectedLocation,
        l_obs.LocationName AS ObservedLocation,
        vl.AuditedOn
    FROM 
        dbo.ASSET_VERIFICATION_LINES vl
        INNER JOIN dbo.ASSET_REGISTER a ON a.AssetId = vl.AssetId
        LEFT JOIN dbo.LU_ASSET_GROUPS ag ON a.AssetGroupId = ag.GroupId
        LEFT JOIN dbo.LU_DETAILS at ON a.AssetTypeId = at.LUID
        LEFT JOIN dbo.LU_DETAILS ls_exp ON ls_exp.LUID = vl.ExpectedStatusId
        LEFT JOIN dbo.MAS_LOCATIONS l_exp ON l_exp.LocationId = vl.ExpectedLocationId
        LEFT JOIN dbo.MAS_LOCATIONS l_obs ON l_obs.LocationId = vl.ObservedLocationId
    WHERE 
        vl.DriveId = @DriveId
    ORDER BY 
        a.AssetCode;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_GET_MONTHS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_GET_MONTHS]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        MonthId,
        QuarterId,
        MonthName
    FROM dbo.LU_MONTHS
    ORDER BY MonthId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_GET_QUARTERS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_GET_QUARTERS]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        QuarterId,
        QuarterName = MAX(QuarterName)
    FROM dbo.LU_MONTHS
    WHERE QuarterId IS NOT NULL
    GROUP BY QuarterId
    ORDER BY QuarterId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_GET_SELECTABLE_ASSETS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_GET_SELECTABLE_ASSETS]
    @DriveId INT,
    @AssetGroupId INT = NULL,
    @AssetTypeId INT = NULL,
    @LocationId INT = NULL,
    @VendorId INT = NULL,
    @OwnerId INT = NULL,
    @CustodianId INT = NULL,
    @Search NVARCHAR(200) = NULL,
    @Page INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    
    -- Get all active/existing assets that match the filters
    WITH FilteredAssets AS
    (
        SELECT 
            a.AssetId,
            a.AssetCode,
            a.AssetName,
            ag.GroupName AS AssetGroup,
            at.LUDesc AS AssetType,
            l.LocationName AS Location,
            v.VendorName AS Vendor,
            o.OwnerName AS Owner,
            c.CustodianName AS Custodian,
            a.StatusId,
            ls.LUDesc AS StatusName,
            a.LocationId,
            CASE WHEN vl.LineId IS NOT NULL THEN 1 ELSE 0 END AS IsAlreadyInDrive
        FROM 
            dbo.ASSET_REGISTER a
            LEFT JOIN dbo.LU_ASSET_GROUPS ag ON a.AssetGroupId = ag.GroupId
            LEFT JOIN dbo.LU_DETAILS at ON a.AssetTypeId = at.LUID
            LEFT JOIN dbo.MAS_LOCATIONS l ON a.LocationId = l.LocationId
            LEFT JOIN dbo.MAS_VENDORS v ON a.VendorId = v.VendorId
            LEFT JOIN dbo.MAS_OWNERS o ON a.OwnerId = o.OwnerId
            LEFT JOIN dbo.MAS_CUSTODIANS c ON a.CustodianId = c.CustodianId
            LEFT JOIN dbo.LU_DETAILS ls ON ls.LUID = a.StatusId
            LEFT JOIN dbo.ASSET_VERIFICATION_LINES vl ON vl.DriveId = @DriveId AND vl.AssetId = a.AssetId
        WHERE
            a.IsDeleted = 0
            AND vl.LineId IS NULL  -- EXCLUDE assets already in drive (show only available assets)
            AND (@AssetGroupId IS NULL OR a.AssetGroupId = @AssetGroupId)
            AND (@AssetTypeId IS NULL OR a.AssetTypeId = @AssetTypeId)
            AND (@LocationId IS NULL OR a.LocationId = @LocationId)
            AND (@VendorId IS NULL OR a.VendorId = @VendorId)
            AND (@OwnerId IS NULL OR a.OwnerId = @OwnerId)
            AND (@CustodianId IS NULL OR a.CustodianId = @CustodianId)
            AND (
                @Search IS NULL
                OR a.AssetCode LIKE '%' + @Search + '%'
                OR a.AssetName LIKE '%' + @Search + '%'
            )
    ),
    TotalCount AS
    (
        SELECT COUNT(*) AS Total FROM FilteredAssets
    )
    SELECT 
        fa.*,
        tc.Total AS TotalCount
    FROM 
        FilteredAssets fa
        CROSS JOIN TotalCount tc
    ORDER BY 
        fa.AssetCode
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_LINE_GET_BY_ASSETID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_LINE_GET_BY_ASSETID]
(
    @AssetId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.VW_ASSET_VERIFICATION_LINES
    WHERE AssetId = @AssetId
    ORDER BY AuditedOn DESC, LineId DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_LINE_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_LINE_GET_BY_ID]
(
    @LineId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1) *
    FROM dbo.VW_ASSET_VERIFICATION_LINES
    WHERE LineId = @LineId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_LINE_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_LINE_MANAGE]
(
    @LineId BIGINT,
    @ObservedStatusId INT,
    @ObservedLocationId INT = NULL,
    @ObservedLocationLatitude DECIMAL(9,6) = NULL,
    @ObservedLocationLongitude DECIMAL(9,6) = NULL,
    @VerificationMethodId INT = NULL,
    @AuditStatusId INT = NULL,
    @ConditionStatusId INT = NULL,
    @AuditorNote NVARCHAR(500) = NULL,
    @AuditedOn DATETIME = NULL,
    @AuditorId INT = NULL,
    @ReviewedStatusId INT = NULL,
    @ReviewedById INT = NULL,
    @ReviewedOn DATETIME = NULL,
    @ReviewerRemarks VARCHAR(500) = NULL,
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ActionRoleId INT = NULL;
    SELECT @ActionRoleId = RoleId
    FROM dbo.MAS_USERS
    WHERE UserId = @ActionById;
    IF (@ActionRoleId IS NULL OR @ActionRoleId NOT IN (5, 6))
        THROW 52110, 'Only Auditor or Audit Manager can update verification lines.', 1;

    IF (@LineId IS NULL OR @LineId <= 0) THROW 52111, 'LineId is required.', 1;
    IF (@ObservedStatusId IS NULL OR @ObservedStatusId <= 0) THROW 52112, 'ObservedStatusId is required.', 1;
    IF (@AuditStatusId = 77) SET @AuditStatusId = 76; -- Misplaced is derived from location mismatch.

    DECLARE @AssetId BIGINT = NULL;
    DECLARE @DriveId INT = NULL;
    DECLARE @DriveStatusId INT = NULL;
    SELECT
        @AssetId = L.AssetId,
        @DriveId = L.DriveId,
        @DriveStatusId = D.DriveStatusId
    FROM dbo.ASSET_VERIFICATION_LINES L
    INNER JOIN dbo.ASSET_VERIFICATION_DRIVE D
        ON D.DriveId = L.DriveId
    WHERE L.LineId = @LineId;

    IF (@AssetId IS NULL)
        THROW 52113, 'Line not found.', 1;

    IF (@DriveStatusId IN (177, 178, 179))
        THROW 52114, 'Cannot update lines for Completed/Closed/Abandoned drive.', 1;

    UPDATE dbo.ASSET_VERIFICATION_LINES
    SET
        ObservedStatusId = @ObservedStatusId,
        ObservedLocationId = @ObservedLocationId,
        ObservedLocationLatitude = @ObservedLocationLatitude,
        ObservedLocationLongitude = @ObservedLocationLongitude,
        VerificationMethodId = @VerificationMethodId,
        AuditStatusId = @AuditStatusId,
        ConditionStatusId = @ConditionStatusId,
        AuditorNote = @AuditorNote,
        AuditedOn = @AuditedOn,
        AuditorId = @AuditorId,
        ReviewedStatusId = @ReviewedStatusId,
        ReviewedById = @ReviewedById,
        ReviewedOn = @ReviewedOn,
        ReviewerRemarks = @ReviewerRemarks,
        UpdatedById = @ActionById,
        UpdatedOn = GETDATE()
    WHERE LineId = @LineId;

    EXEC dbo.PRC_AUDIT_INSERT_ASSET_VERIFICATION_LINE
        @LineId = @LineId,
        @AuditAction = 'U',
        @AuditSource = N'PRC_ASSET_VERIFICATION_LINE_MANAGE',
        @AuditedById = @ActionById;

    IF (@AuditedOn IS NOT NULL AND @AuditorId IS NOT NULL)
    BEGIN
        UPDATE dbo.ASSET_VERIFICATION_DRIVE
        SET
            DriveStatusId = CASE WHEN DriveStatusId = 175 THEN 176 ELSE DriveStatusId END,
            VerificationStartDate = CASE WHEN VerificationStartDate IS NULL THEN CAST(@AuditedOn AS date) ELSE VerificationStartDate END,
            UpdatedById = @ActionById,
            UpdatedOn = GETDATE()
        WHERE DriveId = @DriveId
          AND DriveStatusId IN (175, 176);

        IF (@@ROWCOUNT > 0)
        BEGIN
            EXEC dbo.PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE
                @DriveId = @DriveId,
                @AuditAction = 'U',
                @AuditSource = N'PRC_ASSET_VERIFICATION_LINE_MANAGE',
                @AuditedById = @ActionById;
        END

        UPDATE dbo.ASSET_REGISTER
        SET
            LastVerifiedOn = CAST(@AuditedOn AS date),
            LastVerifiedById = @AuditorId,
            UpdatedById = @ActionById,
            UpdatedOn = SYSUTCDATETIME()
        WHERE AssetId = @AssetId;

        INSERT INTO dbo.AUDIT_ASSET_REGISTER
        (
            AuditAction, AuditSource, AuditTimestamp, AuditedById,
            AssetId, AssetCode, ParentAssetId, AssetName, AssetGroupId, LocationId,
            AssetTypeId, AccountingTreatmentId, AssetDescription, IsDepreciable,
            ReadyToUseDate, PutToUseDate, DisposalTypeId, DisposalDate, DisposalProceeds,
            PurchaseDate, VendorId, InvoiceNo, InvoiceDate, GrossBookValue,
            OwnerId, CustodianId, StatusId, Notes,
            BooksMethodId, BooksUsefulLifeMonths, BooksRateAnnual, BooksProrationModeId,
            BooksResidualValue, BooksResidualPercent, BooksOpeningAsOfDate,
            BooksOpeningGrossValue, BooksOpeningAccumDep, BooksLastDepToDate,
            BooksLastClosingNV, BooksIsDepBlocked, BooksBlockReason,
            TaxBlockId, TaxCapitalizedCost,
            ExcludeFromQuickVerification, ExcludeFromComprehensiveVerification,
            LastVerifiedOn, LastVerifiedById,
            IsDeleted, DeletedReasonId, DeletedOn, DeletedById,
            CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'U', N'PRC_ASSET_VERIFICATION_LINE_MANAGE', SYSUTCDATETIME(), @ActionById,
            A.AssetId, A.AssetCode, A.ParentAssetId, A.AssetName, A.AssetGroupId, A.LocationId,
            A.AssetTypeId, A.AccountingTreatmentId, A.AssetDescription, A.IsDepreciable,
            A.ReadyToUseDate, A.PutToUseDate, A.DisposalTypeId, A.DisposalDate, A.DisposalProceeds,
            A.PurchaseDate, A.VendorId, A.InvoiceNo, A.InvoiceDate, A.GrossBookValue,
            A.OwnerId, A.CustodianId, A.StatusId, A.Notes,
            A.BooksMethodId, A.BooksUsefulLifeMonths, A.BooksRateAnnual, A.BooksProrationModeId,
            A.BooksResidualValue, A.BooksResidualPercent, A.BooksOpeningAsOfDate,
            A.BooksOpeningGrossValue, A.BooksOpeningAccumDep, A.BooksLastDepToDate,
            A.BooksLastClosingNV, A.BooksIsDepBlocked, A.BooksBlockReason,
            A.TaxBlockId, A.TaxCapitalizedCost,
            A.ExcludeFromQuickVerification, A.ExcludeFromComprehensiveVerification,
            A.LastVerifiedOn, A.LastVerifiedById,
            A.IsDeleted, A.DeletedReasonId, A.DeletedOn, A.DeletedById,
            A.CreatedOn, A.CreatedById, A.UpdatedOn, A.UpdatedById
        FROM dbo.ASSET_REGISTER A
        WHERE A.AssetId = @AssetId;
    END

    EXEC dbo.PRC_ASSET_VERIFICATION_LINE_GET_BY_ID @LineId = @LineId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_LINES_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_LINES_PAGE]
(
    @DriveId INT,
    @Search NVARCHAR(200) = NULL,
    @Page INT = 1,
    @PageSize INT = 25
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@DriveId IS NULL OR @DriveId <= 0) THROW 52101, 'DriveId is required.', 1;

    IF (@Page < 1) SET @Page = 1;
    IF (@PageSize < 1) SET @PageSize = 25;
    IF (@PageSize > 500) SET @PageSize = 500;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            *,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_VERIFICATION_LINES
        WHERE
            DriveId = @DriveId
            AND (
                ISNULL(LTRIM(RTRIM(@Search)), '') = ''
                OR ISNULL(AssetCode,'') LIKE '%' + @Search + '%'
                OR ISNULL(AssetName,'') LIKE '%' + @Search + '%'
                OR ISNULL(ExpectedLocation,'') LIKE '%' + @Search + '%'
                OR ISNULL(ObservedLocation,'') LIKE '%' + @Search + '%'
                OR ISNULL(Auditor,'') LIKE '%' + @Search + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY AssetName, AssetId
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSET_VERIFICATION_REMOVE_ASSETS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSET_VERIFICATION_REMOVE_ASSETS]
    @DriveId INT,
    @AssetIds dbo.AssetIdListType READONLY,
    @ActionById INT
AS
BEGIN
    SET NOCOUNT ON;
    
    IF (@ActionById IS NULL OR @ActionById <= 0)
    BEGIN
        RAISERROR('ActionById is required.', 16, 1);
        RETURN;
    END
    
    DECLARE @ActionRoleId INT = NULL;
    SELECT @ActionRoleId = RoleId
    FROM dbo.MAS_USERS
    WHERE UserId = @ActionById;
    
    IF (@ActionRoleId IS NULL OR @ActionRoleId NOT IN (5, 6))
    BEGIN
        RAISERROR('Only Auditor or Audit Manager can manage drive assets.', 16, 1);
        RETURN;
    END
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Get drive info
        DECLARE @DriveTypeId INT;
        DECLARE @DriveStatusId INT;
        SELECT
            @DriveTypeId = DriveTypeId,
            @DriveStatusId = DriveStatusId
        FROM dbo.ASSET_VERIFICATION_DRIVE
        WHERE DriveId = @DriveId;
        
        IF @DriveTypeId IS NULL
        BEGIN
            RAISERROR('Drive not found', 16, 1);
            RETURN;
        END

        IF @DriveStatusId IN (177, 178, 179)
        BEGIN
            RAISERROR('Cannot remove assets when drive is Completed, Closed, or Abandoned.', 16, 1);
            RETURN;
        END
        
        -- Only allow for custom drives (131, 132)
        IF @DriveTypeId NOT IN (131, 132)
        BEGIN
            RAISERROR('Asset removal is only allowed for custom drives (Types 131 or 132)', 16, 1);
            RETURN;
        END
        
        DECLARE @DeletedLines TABLE
        (
            LineId BIGINT NOT NULL,
            DriveId INT NOT NULL,
            AssetId BIGINT NOT NULL,
            VerificationMethodId INT NULL,
            ExpectedStatusId INT NOT NULL,
            ObservedStatusId INT NOT NULL,
            ExpectedLocationId INT NULL,
            ObservedLocationId INT NULL,
            ObservedLocationLatitude DECIMAL(9,6) NULL,
            ObservedLocationLongitude DECIMAL(9,6) NULL,
            AuditStatusId INT NULL,
            ConditionStatusId INT NULL,
            AuditorNote NVARCHAR(500) NULL,
            AuditedOn DATETIME NULL,
            AuditorId INT NULL,
            ReviewedStatusId INT NULL,
            ReviewedById INT NULL,
            ReviewedOn DATETIME NULL,
            ReviewerRemarks VARCHAR(500) NULL,
            Latitude DECIMAL(6,6) NULL,
            longitude DECIMAL(6,6) NULL,
            CreatedById INT NULL,
            CreatedOn DATETIME NULL,
            UpdatedById INT NULL,
            UpdatedOn DATETIME NULL
        );

        -- Delete selected assets from verification lines
        DELETE FROM dbo.ASSET_VERIFICATION_LINES
        OUTPUT
            DELETED.LineId,
            DELETED.DriveId,
            DELETED.AssetId,
            DELETED.VerificationMethodId,
            DELETED.ExpectedStatusId,
            DELETED.ObservedStatusId,
            DELETED.ExpectedLocationId,
            DELETED.ObservedLocationId,
            DELETED.ObservedLocationLatitude,
            DELETED.ObservedLocationLongitude,
            DELETED.AuditStatusId,
            DELETED.ConditionStatusId,
            DELETED.AuditorNote,
            DELETED.AuditedOn,
            DELETED.AuditorId,
            DELETED.ReviewedStatusId,
            DELETED.ReviewedById,
            DELETED.ReviewedOn,
            DELETED.ReviewerRemarks,
            DELETED.Latitude,
            DELETED.longitude,
            DELETED.CreatedById,
            DELETED.CreatedOn,
            DELETED.UpdatedById,
            DELETED.UpdatedOn
        INTO @DeletedLines
        WHERE DriveId = @DriveId
          AND AssetId IN (SELECT AssetId FROM @AssetIds);
        
        DECLARE @RowsDeleted INT = @@ROWCOUNT;

        INSERT INTO dbo.AUDIT_ASSET_VERIFICATION_LINES
        (
            AuditAction, AuditSource, AuditTimestamp, AuditedById,
            LineId, DriveId, AssetId, VerificationMethodId,
            ExpectedStatusId, ObservedStatusId,
            ExpectedLocationId, ObservedLocationId,
            ObservedLocationLatitude, ObservedLocationLongitude,
            AuditStatusId, ConditionStatusId, AuditorNote,
            AuditedOn, AuditorId, VerifiedOn, VerifiedById,
            ReviewedStatusId, ReviewedById, ReviewedOn, ReviewerRemarks,
            Latitude, longitude, CreatedById, CreatedOn, UpdatedById, UpdatedOn
        )
        SELECT
            'D', N'PRC_ASSET_VERIFICATION_REMOVE_ASSETS', GETDATE(), @ActionById,
            D.LineId, D.DriveId, D.AssetId, D.VerificationMethodId,
            D.ExpectedStatusId, D.ObservedStatusId,
            D.ExpectedLocationId, D.ObservedLocationId,
            D.ObservedLocationLatitude, D.ObservedLocationLongitude,
            D.AuditStatusId, D.ConditionStatusId, D.AuditorNote,
            D.AuditedOn, D.AuditorId, D.AuditedOn, D.AuditorId,
            D.ReviewedStatusId, D.ReviewedById, D.ReviewedOn, D.ReviewerRemarks,
            D.Latitude, D.longitude, D.CreatedById, D.CreatedOn, D.UpdatedById, D.UpdatedOn
        FROM @DeletedLines D;
        
        COMMIT TRANSACTION;
        
        -- Return count of deleted rows
        SELECT @RowsDeleted AS RowsDeleted;
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSETS_LOOKUP_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ASSETS_LOOKUP_PAGE]
(
    @Search   NVARCHAR(200) = NULL,
    @Page     INT = 1,
    @PageSize INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page < 1) SET @Page = 1;
    IF (@PageSize < 1) SET @PageSize = 10;
    IF (@PageSize > 200) SET @PageSize = 200;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            AssetId,
            AssetCode,
            AssetName,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_REGISTER
        WHERE
            ISNULL(LTRIM(RTRIM(@Search)), '') = ''
            OR ISNULL(AssetCode,'') LIKE '%' + @Search + '%'
            OR ISNULL(AssetName,'') LIKE '%' + @Search + '%'
    )
    SELECT *
    FROM Q
    ORDER BY AssetCode, AssetName
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ASSETS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[PRC_ASSETS_PAGE]
    @Search NVARCHAR(200) = NULL,
    @AssetGroupId INT = NULL,
    @AssetTypeId INT = NULL,
    @StatusId INT = NULL,
    @LocationId INT = NULL,
    @VendorId INT = NULL,
    @OwnerId INT = NULL,
    @CustodianId INT = NULL,
    @IncludeDeleted BIT = 0,
    @Page INT = 1,
    @PageSize INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 SET @PageSize = 10;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH F AS
    (
        SELECT
            AR.AssetId,
            AR.AssetCode,
            AR.AssetName,
            AR.AssetParentHierarchy,
            AR.AssetLocationHierarchy,
            AR.AssetGroupId,
            AR.AssetGroup,
            AR.AssetTypeId,
            AR.AssetType,
            AR.StatusId,
            AR.Status,
            AR.LocationId,
            AR.LocationName AS [Location],
            AR.VendorId,
            AR.VendorName,
            AR.OwnerId,
            AR.OwnerName,
            AR.CustodianId,
            AR.CustodianName,
            AR.IsDeleted,
            AR.DeletedReason,
			ISNULL(AR.QRCodeSize,1) AS QRCodeSize
        FROM dbo.VW_ASSET_REGISTER AR
        WHERE
            (AR.IsDeleted = @IncludeDeleted)
            AND (@AssetGroupId IS NULL OR AR.AssetGroupId = @AssetGroupId)
            AND (@AssetTypeId IS NULL OR AR.AssetTypeId = @AssetTypeId)
            AND (@StatusId IS NULL OR AR.StatusId = @StatusId)
            AND (@LocationId IS NULL OR AR.LocationId = @LocationId)
            AND (@VendorId IS NULL OR AR.VendorId = @VendorId)
            AND (@OwnerId IS NULL OR AR.OwnerId = @OwnerId)
            AND (@CustodianId IS NULL OR AR.CustodianId = @CustodianId)
            AND (
                @S IS NULL
                OR AR.AssetCode LIKE '%' + @S + '%'
                OR AR.AssetName LIKE '%' + @S + '%'
                OR AR.AssetParentHierarchy LIKE '%' + @S + '%'
                OR AR.VendorName LIKE '%' + @S + '%'
                OR AR.OwnerName LIKE '%' + @S + '%'
                OR AR.CustodianName LIKE '%' + @S + '%'
                OR AR.LocationName LIKE '%' + @S + '%'
            )
    )
    SELECT
        *,
        COUNT(1) OVER() AS TotalCount
    FROM F
    ORDER BY AssetId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_ASSET_MOVEMENTS_GET_HISTORY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_AUDIT_ASSET_MOVEMENTS_GET_HISTORY]
    @AssetId            BIGINT = NULL,
    @MovementId         BIGINT = NULL,
    @FromDate           DATETIME2 = NULL,
    @ToDate             DATETIME2 = NULL,
    @ActionType         CHAR(1) = NULL,
    @MovementTypeId     INT = NULL,
    @Page               INT = 1,
    @PageSize           INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    
    SELECT 
        am.AuditId,
        am.AuditAction,
        am.AuditSource,
        am.AuditTimestamp,
        am.AuditedById,
        u.FullName AS AuditedBy,
        
        -- Movement Info
        am.MovementId,
        am.AssetId,
        a.AssetCode,
        a.AssetName,
        
        am.MovementTypeId,
        mt.LUDesc AS MovementType,
        am.MovementReasonId,
        mr.LUDesc AS MovementReason,
        
        am.FromLocationId,
        fl.LocationName AS FromLocation,
        am.ToLocationId,
        tl.LocationName AS ToLocation,
        
        am.FromCustodianId,
        fc.CustodianName AS FromCustodian,
        am.ToCustodianId,
        tc.CustodianName AS ToCustodian,
        
        am.FromParentAssetId,
        am.ToParentAssetId,
        
        am.MovementOn AS MovedOn,
        am.MovementById,
        mb.FullName AS MovedBy,
        
        am.RefNo,
        am.Remarks,
        
        -- Count for pagination
        COUNT(*) OVER() AS TotalCount
    FROM 
        dbo.AUDIT_ASSET_MOVEMENTS am
        LEFT JOIN dbo.MAS_USERS u ON u.UserId = am.AuditedById
        LEFT JOIN dbo.ASSET_REGISTER a ON a.AssetId = am.AssetId
        LEFT JOIN dbo.LU_DETAILS mt ON mt.LUID = am.MovementTypeId AND mt.LUMasterID = 12
        LEFT JOIN dbo.LU_DETAILS mr ON mr.LUID = am.MovementReasonId AND mr.LUMasterID = 16
        LEFT JOIN dbo.MAS_LOCATIONS fl ON fl.LocationId = am.FromLocationId
        LEFT JOIN dbo.MAS_LOCATIONS tl ON tl.LocationId = am.ToLocationId
        LEFT JOIN dbo.MAS_CUSTODIANS fc ON fc.CustodianId = am.FromCustodianId
        LEFT JOIN dbo.MAS_CUSTODIANS tc ON tc.CustodianId = am.ToCustodianId
        LEFT JOIN dbo.MAS_USERS mb ON mb.UserId = am.MovementById
    WHERE 
        (@AssetId IS NULL OR am.AssetId = @AssetId)
        AND (@MovementId IS NULL OR am.MovementId = @MovementId)
        AND (@FromDate IS NULL OR am.AuditTimestamp >= @FromDate)
        AND (@ToDate IS NULL OR am.AuditTimestamp <= @ToDate)
        AND (@ActionType IS NULL OR am.AuditAction = @ActionType)
        AND (@MovementTypeId IS NULL OR am.MovementTypeId = @MovementTypeId)
    ORDER BY 
        am.AuditTimestamp DESC, am.AuditId DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_ASSET_REGISTER_GET_HISTORY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_AUDIT_ASSET_REGISTER_GET_HISTORY]
    @AssetId            BIGINT,
    @FromDate           DATETIME2 = NULL,
    @ToDate             DATETIME2 = NULL,
    @ActionType         CHAR(1) = NULL,         -- Filter by I/U/D/S
    @Source             NVARCHAR(100) = NULL,   -- Filter by source
    @Page               INT = 1,
    @PageSize           INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    
    -- Get audit records with user info
    SELECT 
        ar.AuditId,
        ar.AuditAction,
        ar.AuditSource,
        ar.AuditTimestamp,
        ar.AuditedById,
        u.FullName AS AuditedBy,
        u.UserCode AS AuditedByUsername,
        
        -- Asset Info
        ar.AssetId,
        ar.AssetCode,
        ar.AssetName,
        ar.ParentAssetId,
        ar.LocationId,
        ar.CustodianId,
        ar.StatusId,
        
        -- Location & Custodian Names
        l.LocationName,
        c.CustodianName,
        s.LUDesc AS StatusName,
        
        -- Count for pagination
        COUNT(*) OVER() AS TotalCount
    FROM 
        dbo.AUDIT_ASSET_REGISTER ar
        LEFT JOIN dbo.MAS_USERS u ON u.UserId = ar.AuditedById
        LEFT JOIN dbo.MAS_LOCATIONS l ON l.LocationId = ar.LocationId
        LEFT JOIN dbo.MAS_CUSTODIANS c ON c.CustodianId = ar.CustodianId
        LEFT JOIN dbo.LU_DETAILS s ON s.LUMasterID = 5 AND s.LUID = ar.StatusId
    WHERE 
        ar.AssetId = @AssetId
        AND (@FromDate IS NULL OR ar.AuditTimestamp >= @FromDate)
        AND (@ToDate IS NULL OR ar.AuditTimestamp <= @ToDate)
        AND (@ActionType IS NULL OR ar.AuditAction = @ActionType)
        AND (@Source IS NULL OR ar.AuditSource LIKE '%' + @Source + '%')
    ORDER BY 
        ar.AuditTimestamp DESC, ar.AuditId DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_INSERT_ASSET_MOVEMENT]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_INSERT_ASSET_MOVEMENT]
    @MovementId         BIGINT,
    @AuditAction        CHAR(1),        -- 'I', 'U', 'D'
    @AuditSource        NVARCHAR(100),  -- 'Self', 'Asset_Register_Change', etc.
    @AuditedById        INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Insert complete snapshot of current movement record
    INSERT INTO dbo.AUDIT_ASSET_MOVEMENTS (
        AuditAction, AuditSource, AuditTimestamp, AuditedById,
        MovementId, AssetId, AuthorizedById,
        FromParentAssetId, ToParentAssetId,
        FromLocationId, ToLocationId,
        FromCustodianId, ToCustodianId,
        MovementTypeId, MovementOn, MovementById, MovementReasonId,
        RefNo, Remarks,
        CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT 
        @AuditAction, @AuditSource, GETDATE(), @AuditedById,
        MovementId, AssetId, AuthorizedById,
        FromParentAssetId, ToParentAssetId,
        FromLocationId, ToLocationId,
        FromCustodianId, ToCustodianId,
        MovementTypeId, MovementOn, MovementById, MovementReasonId,
        RefNo, Remarks,
        CreatedOn, CreatedById, UpdatedOn, UpdatedById
    FROM dbo.ASSET_MOVEMENTS
    WHERE MovementId = @MovementId;
    
    RETURN 0;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_INSERT_ASSET_REGISTER]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_INSERT_ASSET_REGISTER]
    @AssetId            BIGINT,
    @AuditAction        CHAR(1),        -- 'I', 'U', 'D', 'S'
    @AuditSource        NVARCHAR(100),  -- 'Self', 'Asset_Movement', etc.
    @AuditedById        INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Insert complete snapshot of current asset state
    INSERT INTO dbo.AUDIT_ASSET_REGISTER (
        AuditAction, AuditSource, AuditTimestamp, AuditedById,
        AssetId, AssetCode, ParentAssetId, AssetName, AssetGroupId, LocationId,
        AssetTypeId, AccountingTreatmentId, AssetDescription, IsDepreciable,
        ReadyToUseDate, PutToUseDate, DisposalTypeId, DisposalDate, DisposalProceeds,
        PurchaseDate, VendorId, InvoiceNo, InvoiceDate, GrossBookValue,
        OwnerId, CustodianId, StatusId, Notes,
        BooksMethodId, BooksUsefulLifeMonths, BooksRateAnnual, BooksProrationModeId,
        BooksResidualValue, BooksResidualPercent, BooksOpeningAsOfDate,
        BooksOpeningGrossValue, BooksOpeningAccumDep, BooksLastDepToDate,
        BooksLastClosingNV, BooksIsDepBlocked, BooksBlockReason,
        TaxBlockId, TaxCapitalizedCost,
        ExcludeFromQuickVerification, ExcludeFromComprehensiveVerification,
        LastVerifiedOn, LastVerifiedById,
        IsDeleted, DeletedReasonId, DeletedOn, DeletedById,
        CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT 
        @AuditAction, @AuditSource, GETDATE(), @AuditedById,
        AssetId, AssetCode, ParentAssetId, AssetName, AssetGroupId, LocationId,
        AssetTypeId, AccountingTreatmentId, AssetDescription, IsDepreciable,
        ReadyToUseDate, PutToUseDate, DisposalTypeId, DisposalDate, DisposalProceeds,
        PurchaseDate, VendorId, InvoiceNo, InvoiceDate, GrossBookValue,
        OwnerId, CustodianId, StatusId, Notes,
        BooksMethodId, BooksUsefulLifeMonths, BooksRateAnnual, BooksProrationModeId,
        BooksResidualValue, BooksResidualPercent, BooksOpeningAsOfDate,
        BooksOpeningGrossValue, BooksOpeningAccumDep, BooksLastDepToDate,
        BooksLastClosingNV, BooksIsDepBlocked, BooksBlockReason,
        TaxBlockId, TaxCapitalizedCost,
        ExcludeFromQuickVerification, ExcludeFromComprehensiveVerification,
        LastVerifiedOn, LastVerifiedById,
        IsDeleted, DeletedReasonId, DeletedOn, DeletedById,
        CreatedOn, CreatedById, UpdatedOn, UpdatedById
    FROM dbo.ASSET_REGISTER
    WHERE AssetId = @AssetId;
    
    RETURN 0;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_AUDIT_INSERT_ASSET_VERIFICATION_DRIVE]
    @DriveId            INT,
    @AuditAction        CHAR(1),        -- 'I', 'U', 'D'
    @AuditSource        NVARCHAR(100),  -- Source procedure/action
    @AuditedById        INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.AUDIT_ASSET_VERIFICATION_DRIVE
    (
        AuditAction, AuditSource, AuditTimestamp, AuditedById,
        DriveId, DriveName, DriveTypeId, DriveStatusId, DriveOwnerId,
        VerificationYear, VerificationMonthId, VerificationQarterId, VerificationDate,
        VerificationStartDate, VerificationEndDate, Notes,
        DriveReviewerID, DriveReviewDate, DriveReviewerRemarks,
        LocationId, ProcessOwnerId,
        CreatedById, CreatedOn, UpdatedById, UpdatedOn
    )
    SELECT
        @AuditAction, @AuditSource, GETDATE(), @AuditedById,
        D.DriveId, D.DriveName, D.DriveTypeId, D.DriveStatusId, D.DriveOwnerId,
        D.VerificationYear, D.VerificationMonthId, D.VerificationQarterId, D.VerificationDate,
        D.VerificationStartDate, D.VerificationEndDate, D.Notes,
        D.DriveReviewerID, D.DriveReviewDate, D.DriveReviewerRemarks,
        Loc.LocationId,
        D.DriveOwnerId,
        D.CreatedById, D.CreatedOn, D.UpdatedById, D.UpdatedOn
    FROM dbo.ASSET_VERIFICATION_DRIVE D
    OUTER APPLY
    (
        SELECT TOP (1)
            L.ExpectedLocationId AS LocationId
        FROM dbo.ASSET_VERIFICATION_LINES L
        WHERE L.DriveId = D.DriveId
          AND L.ExpectedLocationId IS NOT NULL
        GROUP BY L.ExpectedLocationId
        ORDER BY COUNT(1) DESC, L.ExpectedLocationId
    ) Loc
    WHERE D.DriveId = @DriveId;

    RETURN 0;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_INSERT_ASSET_VERIFICATION_LINE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_AUDIT_INSERT_ASSET_VERIFICATION_LINE]
    @LineId             BIGINT,
    @AuditAction        CHAR(1),        -- 'I', 'U', 'D'
    @AuditSource        NVARCHAR(100),  -- Source procedure/action
    @AuditedById        INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.AUDIT_ASSET_VERIFICATION_LINES
    (
        AuditAction, AuditSource, AuditTimestamp, AuditedById,
        LineId, DriveId, AssetId, VerificationMethodId,
        ExpectedStatusId, ObservedStatusId,
        ExpectedLocationId, ObservedLocationId,
        ObservedLocationLatitude, ObservedLocationLongitude,
        AuditStatusId, ConditionStatusId, AuditorNote,
        AuditedOn, AuditorId, VerifiedOn, VerifiedById,
        ReviewedStatusId, ReviewedById, ReviewedOn, ReviewerRemarks,
        Latitude, longitude, CreatedById, CreatedOn, UpdatedById, UpdatedOn
    )
    SELECT
        @AuditAction, @AuditSource, GETDATE(), @AuditedById,
        L.LineId, L.DriveId, L.AssetId, L.VerificationMethodId,
        L.ExpectedStatusId, L.ObservedStatusId,
        L.ExpectedLocationId, L.ObservedLocationId,
        L.ObservedLocationLatitude, L.ObservedLocationLongitude,
        L.AuditStatusId, L.ConditionStatusId, L.AuditorNote,
        L.AuditedOn, L.AuditorId, L.AuditedOn, L.AuditorId,
        L.ReviewedStatusId, L.ReviewedById, L.ReviewedOn, L.ReviewerRemarks,
        L.Latitude, L.longitude, L.CreatedById, L.CreatedOn, L.UpdatedById, L.UpdatedOn
    FROM dbo.ASSET_VERIFICATION_LINES L
    WHERE L.LineId = @LineId;

    RETURN 0;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_ASSET_ATTACHMENTS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_ASSET_ATTACHMENTS]
    @AuditAction   CHAR(1)  = NULL,
    @AssetId       BIGINT   = NULL,
    @AttachmentId  BIGINT   = NULL,
    @UserId        INT      = NULL,
    @DateFrom      DATE     = NULL,
    @DateTo        DATE     = NULL,
    @Page          INT      = 1,
    @PageSize      INT      = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId, A.AuditAction, A.AuditTimestamp, A.AttachmentId, A.AssetId, A.OriginalFileName,
            A.UploadedOn, A.CreatedOn, A.UpdatedOn,
            AR.AssetCode,
            UPL.FullName AS UploadedBy,
            CB.FullName AS CreatedBy,
            UB.FullName AS UpdatedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_ATTACHMENTS A
        LEFT JOIN dbo.ASSET_REGISTER AR ON AR.AssetId = A.AssetId
        LEFT JOIN dbo.MAS_USERS UPL ON UPL.UserId = A.UploadedById
        LEFT JOIN dbo.MAS_USERS CB  ON CB.UserId = A.CreatedById
        LEFT JOIN dbo.MAS_USERS UB  ON UB.UserId = A.UpdatedById
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@AssetId IS NULL OR A.AssetId = @AssetId)
          AND (@AttachmentId IS NULL OR A.AttachmentId = @AttachmentId)
          AND (@UserId IS NULL OR @UserId = 0 OR A.UploadedById = @UserId OR A.CreatedById = @UserId OR A.UpdatedById = @UserId)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT AuditId, AuditAction, AuditTimestamp, AttachmentId, AssetId, AssetCode, OriginalFileName, UploadedBy, UploadedOn, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_ASSET_MOVEMENTS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_ASSET_MOVEMENTS]
    @AuditAction     CHAR(1) = NULL,
    @MovementId      BIGINT  = NULL,
    @AssetId         BIGINT  = NULL,
    @UserId          INT     = NULL,
    @FromLocationId  INT     = NULL,
    @ToLocationId    INT     = NULL,
    @DateFrom        DATE    = NULL,
    @DateTo          DATE    = NULL,
    @Page            INT     = 1,
    @PageSize        INT     = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId, A.AuditAction, A.AuditTimestamp, A.AuditedById, A.MovementId, A.AssetId, A.CreatedOn, A.UpdatedOn,
            AR.AssetCode,
            FL.LocationName AS FromLocation,
            TL.LocationName AS ToLocation,
            AB.FullName AS AuditedBy,
            CB.FullName AS CreatedBy,
            UB.FullName AS UpdatedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_MOVEMENTS A
        LEFT JOIN dbo.ASSET_REGISTER AR ON AR.AssetId = A.AssetId
        LEFT JOIN dbo.MAS_LOCATIONS FL ON FL.LocationId = A.FromLocationId
        LEFT JOIN dbo.MAS_LOCATIONS TL ON TL.LocationId = A.ToLocationId
        LEFT JOIN dbo.MAS_USERS AB ON AB.UserId = A.AuditedById
        LEFT JOIN dbo.MAS_USERS CB ON CB.UserId = A.CreatedById
        LEFT JOIN dbo.MAS_USERS UB ON UB.UserId = A.UpdatedById
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@MovementId IS NULL OR A.MovementId = @MovementId)
          AND (@AssetId IS NULL OR A.AssetId = @AssetId)
          AND (@UserId IS NULL OR @UserId = 0 OR A.AuditedById = @UserId OR A.CreatedById = @UserId OR A.UpdatedById = @UserId)
          AND (@FromLocationId IS NULL OR @FromLocationId = 0 OR A.FromLocationId = @FromLocationId)
          AND (@ToLocationId IS NULL OR @ToLocationId = 0 OR A.ToLocationId = @ToLocationId)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT AuditId, AuditAction, AuditTimestamp, AuditedById, AuditedBy, MovementId, AssetId, AssetCode, FromLocation, ToLocation, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_ASSET_REGISTER]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_ASSET_REGISTER]
    @AuditAction  CHAR(1) = NULL,
    @AssetId      BIGINT  = NULL,
    @UserId       INT     = NULL,
    @DateFrom     DATE    = NULL,
    @DateTo       DATE    = NULL,
    @Page         INT     = 1,
    @PageSize     INT     = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId, A.AuditAction, A.AuditTimestamp, A.AssetId, A.AssetCode, A.AssetName,
            A.CreatedOn, A.CreatedById, A.UpdatedOn, A.UpdatedById,
            CB.FullName AS CreatedBy,
            UB.FullName AS UpdatedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_REGISTER A
        LEFT JOIN dbo.MAS_USERS CB ON CB.UserId = A.CreatedById
        LEFT JOIN dbo.MAS_USERS UB ON UB.UserId = A.UpdatedById
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@AssetId IS NULL OR A.AssetId = @AssetId)
          AND (@UserId IS NULL OR @UserId = 0 OR A.CreatedById = @UserId OR A.UpdatedById = @UserId)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT AuditId, AuditAction, AuditTimestamp, AssetId, AssetCode, AssetName, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_DEPRECIATION_ENTRIES]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_DEPRECIATION_ENTRIES]
    @AuditAction  CHAR(1) = NULL,
    @EntryId      BIGINT  = NULL,
    @RunId        BIGINT  = NULL,
    @AssetId      BIGINT  = NULL,
    @UserId       INT     = NULL,
    @DateFrom     DATE    = NULL,
    @DateTo       DATE    = NULL,
    @Page         INT     = 1,
    @PageSize     INT     = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId, A.AuditAction, A.AuditTimestamp, A.EntryId, A.RunId, A.AssetId, A.CreatedOn, A.UpdatedOn,
            AssetCode = COALESCE(AR.AssetCode, TB.BlockCode),
            CB.FullName AS CreatedBy,
            UB.FullName AS UpdatedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_DEPRECIATION_ENTRIES A
        LEFT JOIN dbo.ASSET_REGISTER AR ON AR.AssetId = A.AssetId
        LEFT JOIN dbo.MAS_TAX_BLOCK TB ON TB.TaxBlockId = A.TaxBlockId
        LEFT JOIN dbo.MAS_USERS CB ON CB.UserId = A.CreatedById
        LEFT JOIN dbo.MAS_USERS UB ON UB.UserId = A.UpdatedById
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@EntryId IS NULL OR A.EntryId = @EntryId)
          AND (@RunId IS NULL OR A.RunId = @RunId)
          AND (@AssetId IS NULL OR A.AssetId = @AssetId)
          AND (@UserId IS NULL OR @UserId = 0 OR A.CreatedById = @UserId OR A.UpdatedById = @UserId)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT AuditId, AuditAction, AuditTimestamp, EntryId, RunId, AssetId, AssetCode, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_DEPRECIATION_RUNS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_DEPRECIATION_RUNS]
    @AuditAction   CHAR(1) = NULL,
    @RunId         BIGINT  = NULL,
    @RunById       INT     = NULL,
    @AuditedById   INT     = NULL,
    @PeriodFrom    DATE    = NULL,
    @PeriodTo      DATE    = NULL,
    @DateFrom      DATE    = NULL,
    @DateTo        DATE    = NULL,
    @Page          INT     = 1,
    @PageSize      INT     = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId, A.AuditAction, A.AuditTimestamp, A.RunId, A.PeriodStart, A.PeriodEnd, A.CreatedOn, A.UpdatedOn,
            RB.FullName AS RunBy,
            AB.FullName AS AuditedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_DEPRECIATION_RUNS A
        LEFT JOIN dbo.MAS_USERS RB ON RB.UserId = A.RunById
        LEFT JOIN dbo.MAS_USERS AB ON AB.UserId = A.AuditedById
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@RunId IS NULL OR A.RunId = @RunId)
          AND (@RunById IS NULL OR @RunById = 0 OR A.RunById = @RunById)
          AND (@AuditedById IS NULL OR @AuditedById = 0 OR A.AuditedById = @AuditedById)
          AND (@PeriodFrom IS NULL OR A.PeriodEnd >= @PeriodFrom)
          AND (@PeriodTo   IS NULL OR A.PeriodStart <= @PeriodTo)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT AuditId, AuditAction, AuditTimestamp, RunId, PeriodStart, PeriodEnd, RunBy, AuditedBy, CreatedOn, UpdatedOn, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_UNREGISTERED_REPORT_ATTACHMENTS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_UNREGISTERED_REPORT_ATTACHMENTS]
    @AuditAction   CHAR(1) = NULL,
    @ReportId      BIGINT  = NULL,
    @AttachmentId  BIGINT  = NULL,
    @UserId        INT     = NULL,
    @DateFrom      DATE    = NULL,
    @DateTo        DATE    = NULL,
    @Page          INT     = 1,
    @PageSize      INT     = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId,
            A.AuditAction,
            A.AuditSource,
            A.AuditTimestamp,
            A.AuditedById,
            AU.FullName AS AuditedBy,
            A.AttachmentId,
            A.ReportId,
            A.OriginalFileName,
            A.UploadedOn,
            A.CreatedOn,
            A.UpdatedOn,
            UPL.FullName AS UploadedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS A
        LEFT JOIN dbo.MAS_USERS AU ON AU.UserId = A.AuditedById
        LEFT JOIN dbo.MAS_USERS UPL ON UPL.UserId = A.UploadedById
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@ReportId IS NULL OR A.ReportId = @ReportId)
          AND (@AttachmentId IS NULL OR A.AttachmentId = @AttachmentId)
          AND (@UserId IS NULL OR @UserId = 0 OR A.UploadedById = @UserId OR A.CreatedById = @UserId OR A.UpdatedById = @UserId)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT 
        AuditId, AuditAction, AuditSource, AuditTimestamp, AuditedBy,
        AttachmentId, ReportId, OriginalFileName, 
        UploadedBy, UploadedOn, CreatedOn, UpdatedOn, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_UNREGISTERED_REPORTS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_UNREGISTERED_REPORTS]
    @AuditAction        CHAR(1)  = NULL,
    @ReportId           BIGINT   = NULL,
    @LocationId         INT      = NULL,
    @ReportedById       INT      = NULL,
    @ReportStatusId     SMALLINT = NULL,
    @ResolutionStatusId SMALLINT = NULL,
    @DateFrom           DATE     = NULL,
    @DateTo             DATE     = NULL,
    @Page               INT      = 1,
    @PageSize           INT      = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId,
            A.AuditAction,
            A.AuditSource,
            A.AuditTimestamp,
            A.AuditedById,
            AU.FullName  AS AuditedBy,
            A.ReportId,
            COALESCE(A.ObservedName, A.ObservedAssetName) AS ObservedName,
            A.CreatedOn,
            A.UpdatedOn,
            L.LocationName,
            RB.FullName AS ReportedBy,
            RS.LUDesc AS ReportStatus,
            RES.LUDesc AS ResolutionStatus,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_UNREGISTERED_REPORTS A
        LEFT JOIN dbo.MAS_USERS AU ON AU.UserId = A.AuditedById
        LEFT JOIN dbo.MAS_LOCATIONS L ON L.LocationId = A.LocationId
        LEFT JOIN dbo.MAS_USERS RB ON RB.UserId = COALESCE(A.ReportedById, A.ObserverId)
        LEFT JOIN dbo.LU_DETAILS RS  ON RS.LUID = A.ReportStatusId
        LEFT JOIN dbo.LU_DETAILS RES ON RES.LUID = A.ResolutionStatusId
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@ReportId IS NULL OR A.ReportId = @ReportId)
          AND (@LocationId IS NULL OR @LocationId = 0 OR A.LocationId = @LocationId)
          AND (@ReportedById IS NULL OR @ReportedById = 0 OR COALESCE(A.ReportedById, A.ObserverId) = @ReportedById)
          AND (@ReportStatusId IS NULL OR @ReportStatusId = 0 OR A.ReportStatusId = @ReportStatusId)
          AND (@ResolutionStatusId IS NULL OR @ResolutionStatusId = 0 OR A.ResolutionStatusId = @ResolutionStatusId)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT 
        AuditId, AuditAction, AuditSource, AuditTimestamp, AuditedBy,
        ReportId, LocationName, ObservedName, ReportedBy, 
        ReportStatus, ResolutionStatus, CreatedOn, UpdatedOn, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_VERIFICATION_DRIVE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_VERIFICATION_DRIVE]
    @AuditAction     CHAR(1)    = NULL,
    @DriveId         INT        = NULL,
    @LocationId      INT        = NULL,
    @ProcessOwnerId  INT        = NULL,
    @DriveStatusId   INT        = NULL,
    @DateFrom        DATE       = NULL,
    @DateTo          DATE       = NULL,
    @Page            INT        = 1,
    @PageSize        INT        = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    DECLARE @StatusId INT = NULLIF(@DriveStatusId, 0);

    ;WITH CTE AS
    (
        SELECT
            A.AuditId,
            A.AuditAction,
            A.AuditTimestamp,
            A.DriveId,
            A.DriveName,
            COALESCE(DS.LUDesc, CONVERT(VARCHAR(20), A.DriveStatusId)) AS DriveStatusId,
            A.CreatedOn,
            A.UpdatedOn,
            L.LocationName,
            PO.FullName AS ProcessOwner,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_VERIFICATION_DRIVE A
        LEFT JOIN dbo.MAS_LOCATIONS L  ON L.LocationId = A.LocationId
        LEFT JOIN dbo.MAS_USERS PO ON PO.UserId = A.ProcessOwnerId
        LEFT JOIN dbo.LU_DETAILS DS ON DS.LUMasterID = 22 AND DS.LUID = A.DriveStatusId
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@DriveId IS NULL OR A.DriveId = @DriveId)
          AND (@LocationId IS NULL OR @LocationId = 0 OR A.LocationId = @LocationId)
          AND (@ProcessOwnerId IS NULL OR @ProcessOwnerId = 0 OR A.ProcessOwnerId = @ProcessOwnerId)
          AND (@StatusId IS NULL OR A.DriveStatusId = @StatusId)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT AuditId, AuditAction, AuditTimestamp, DriveId, DriveName, LocationName, ProcessOwner, DriveStatusId, CreatedOn, UpdatedOn, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_AUDIT_RPT_VERIFICATION_LINES]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_AUDIT_RPT_VERIFICATION_LINES]
    @AuditAction    CHAR(1) = NULL,
    @LineId         BIGINT  = NULL,
    @DriveId        INT     = NULL,
    @AssetId        BIGINT  = NULL,
    @VerifiedById   INT     = NULL,
    @DateFrom       DATE    = NULL,
    @DateTo         DATE    = NULL,
    @Page           INT     = 1,
    @PageSize       INT     = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH CTE AS
    (
        SELECT
            A.AuditId,
            A.AuditAction,
            A.AuditTimestamp,
            A.LineId,
            A.DriveId,
            A.AssetId,
            COALESCE(A.AuditedOn, A.VerifiedOn) AS VerifiedOn,
            A.CreatedOn,
            A.UpdatedOn,
            AR.AssetCode,
            VB.FullName AS VerifiedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.AUDIT_ASSET_VERIFICATION_LINES A
        LEFT JOIN dbo.ASSET_REGISTER AR ON AR.AssetId = A.AssetId
        LEFT JOIN dbo.MAS_USERS VB ON VB.UserId = COALESCE(A.AuditorId, A.VerifiedById)
        WHERE (@AuditAction IS NULL OR A.AuditAction = @AuditAction)
          AND (@LineId IS NULL OR A.LineId = @LineId)
          AND (@DriveId IS NULL OR A.DriveId = @DriveId)
          AND (@AssetId IS NULL OR A.AssetId = @AssetId)
          AND (@VerifiedById IS NULL OR @VerifiedById = 0 OR COALESCE(A.AuditorId, A.VerifiedById) = @VerifiedById OR A.CreatedById = @VerifiedById OR A.UpdatedById = @VerifiedById)
          AND (@DateFrom IS NULL OR CAST(A.AuditTimestamp AS DATE) >= @DateFrom)
          AND (@DateTo   IS NULL OR CAST(A.AuditTimestamp AS DATE) <= @DateTo)
    )
    SELECT AuditId, AuditAction, AuditTimestamp, LineId, DriveId, AssetId, AssetCode, VerifiedBy, VerifiedOn, CreatedOn, UpdatedOn, TotalCount
    FROM CTE
    ORDER BY AuditTimestamp DESC, AuditId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_CUSTODIAN_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_CUSTODIAN_GET_BY_ID]
(
    @CustodianId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        CustodianId,
        CustodianCode,
        CustodianName,
        CustodianTypeId,
        CustodianType,
        Mobile,
        Phone,
        Email,
        IsActive,
        CONVERT(VARCHAR(10), CreatedOn, 103) + ' ' + CONVERT(VARCHAR(8), CreatedOn, 108) AS CreatedOn,
        CreatedById,
        CreatedBy,
        CONVERT(VARCHAR(10), UpdatedOn, 103) + ' ' + CONVERT(VARCHAR(8), UpdatedOn, 108) AS UpdatedOn,
        UpdatedById,
        UpdatedBy
    FROM dbo.VW_CUSTODIANS
    WHERE CustodianId = @CustodianId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_CUSTODIAN_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_CUSTODIAN_MANAGE]
(
    @CustodianId     INT,
    @CustodianCode   NVARCHAR(30),
    @CustodianName   NVARCHAR(150),
    @CustodianTypeId INT,
    @Mobile          VARCHAR(20)   = NULL,
    @Phone           VARCHAR(20)   = NULL,
    @Email           NVARCHAR(150) = NULL,
    @IsActive        BIT,
    @ActionById      INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Now DATETIME = GETDATE();

    SET @CustodianCode = NULLIF(LTRIM(RTRIM(@CustodianCode)), '');
    SET @CustodianName = NULLIF(LTRIM(RTRIM(@CustodianName)), '');
    SET @Email         = NULLIF(LTRIM(RTRIM(@Email)), '');
    SET @Mobile        = NULLIF(LTRIM(RTRIM(@Mobile)), '');
    SET @Phone         = NULLIF(LTRIM(RTRIM(@Phone)), '');

    IF (@CustodianCode IS NULL) THROW 51001, 'CustodianCode is required.', 1;
    IF (@CustodianName IS NULL) THROW 51002, 'CustodianName is required.', 1;
    IF (@CustodianTypeId IS NULL OR @CustodianTypeId <= 0) THROW 51003, 'CustodianType is required.', 1;

    IF EXISTS (SELECT 1 FROM dbo.MAS_CUSTODIANS WHERE CustodianCode = @CustodianCode AND CustodianId <> @CustodianId)
        THROW 51004, 'CustodianCode already exists.', 1;

    IF (@Email IS NOT NULL) AND EXISTS (SELECT 1 FROM dbo.MAS_CUSTODIANS WHERE Email = @Email AND CustodianId <> @CustodianId)
        THROW 51005, 'Email already exists.', 1;

    IF (@CustodianId = 0)
    BEGIN
        INSERT INTO dbo.MAS_CUSTODIANS
        (
            CustodianCode, CustodianName, CustodianTypeId,
            Mobile, Phone, Email,
            IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        VALUES
        (
            @CustodianCode, @CustodianName, @CustodianTypeId,
            @Mobile, @Phone, @Email,
            @IsActive, @Now, @ActionById, @Now, @ActionById
        );

        SET @CustodianId = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_CUSTODIANS WHERE CustodianId = @CustodianId)
            THROW 51006, 'Custodian not found.', 1;

        UPDATE dbo.MAS_CUSTODIANS
        SET
            CustodianCode   = @CustodianCode,
            CustodianName   = @CustodianName,
            CustodianTypeId = @CustodianTypeId,
            Mobile          = @Mobile,
            Phone           = @Phone,
            Email           = @Email,
            IsActive        = @IsActive,
            UpdatedOn       = @Now,
            UpdatedById     = @ActionById
        WHERE CustodianId = @CustodianId;
    END

    EXEC dbo.PRC_CUSTODIAN_GET_BY_ID @CustodianId = @CustodianId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_CUSTODIANS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_CUSTODIANS_PAGE]
(
    @Search          NVARCHAR(200) = NULL,
    @CustodianTypeId INT = NULL,        -- optional filter
    @IncludeInactive BIT = 0,
    @Page            INT = 1,
    @PageSize        INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page IS NULL OR @Page < 1) SET @Page = 1;
    IF (@PageSize IS NULL OR @PageSize < 1) SET @PageSize = 10;
    IF (@PageSize > 200) SET @PageSize = 200;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            CustodianId,
            CustodianCode,
            CustodianName,
            CustodianTypeId,
            CustodianType,
            Mobile,
            Phone,
            Email,
            IsActive,
            CONVERT(VARCHAR(10), CreatedOn, 103) + ' ' + CONVERT(VARCHAR(8), CreatedOn, 108) AS CreatedOn,
            CreatedById,
            CreatedBy,
            CONVERT(VARCHAR(10), UpdatedOn, 103) + ' ' + CONVERT(VARCHAR(8), UpdatedOn, 108) AS UpdatedOn,
            UpdatedById,
            UpdatedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_CUSTODIANS
        WHERE
            (@IncludeInactive = 1 OR IsActive = 1)
            AND (@CustodianTypeId IS NULL OR @CustodianTypeId = 0 OR CustodianTypeId = @CustodianTypeId)
            AND
            (
                ISNULL(LTRIM(RTRIM(@Search)), '') = ''
                OR CustodianCode LIKE '%' + @Search + '%'
                OR CustodianName LIKE '%' + @Search + '%'
                OR Email        LIKE '%' + @Search + '%'
                OR Mobile       LIKE '%' + @Search + '%'
                OR Phone        LIKE '%' + @Search + '%'
                OR CustodianType LIKE '%' + @Search + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY CustodianName
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DASHBOARD_ASSET_MOVEMENTS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DASHBOARD_ASSET_MOVEMENTS]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @Last30 DATE = DATEADD(DAY, -30, @Today);

    ;WITH M AS
    (
        SELECT
            VM.MovementId,
            MoveDate = CAST(VM.MovedOn AS DATE),
            VM.MovementTypeId,
            VM.FromLocationId,
            VM.ToLocationId
        FROM dbo.VW_ASSET_MOVEMENTS VM
        WHERE VM.MovedOn IS NOT NULL
    ),
    T AS
    (
        SELECT
            M.*
        FROM M
    )
    SELECT
        TotalMovements = COUNT(1),
        MovementsLast30Days = COALESCE(SUM(CASE WHEN MoveDate >= @Last30 THEN 1 ELSE 0 END), 0),
        PendingMovements = COALESCE(SUM(CASE WHEN MoveDate > @Today THEN 1 ELSE 0 END), 0),
        CompletedMovements = COALESCE(SUM(CASE WHEN MoveDate <= @Today THEN 1 ELSE 0 END), 0),

        TransfersLast30Days = COALESCE(SUM(
            CASE
                WHEN MoveDate >= @Last30
                     AND MovementTypeId IN (101, 103, 104)
                    THEN 1
                ELSE 0
            END
        ), 0),
        DisposalsLast30Days = COALESCE(SUM(
            CASE
                WHEN MoveDate >= @Last30
                     AND MovementTypeId = 105
                    THEN 1
                ELSE 0
            END
        ), 0),

        MostActiveFromLocation =
        (
            SELECT TOP (1) L.LocationName
            FROM T X
            INNER JOIN dbo.MAS_LOCATIONS L ON L.LocationId = X.FromLocationId
            WHERE X.MoveDate >= @Last30
            GROUP BY L.LocationName
            ORDER BY COUNT(1) DESC, L.LocationName
        ),
        MostActiveFromLocationCount =
        (
            SELECT TOP (1) COUNT(1)
            FROM T X
            WHERE X.MoveDate >= @Last30
              AND X.FromLocationId IS NOT NULL
            GROUP BY X.FromLocationId
            ORDER BY COUNT(1) DESC
        ),
        MostActiveToLocation =
        (
            SELECT TOP (1) L.LocationName
            FROM T X
            INNER JOIN dbo.MAS_LOCATIONS L ON L.LocationId = X.ToLocationId
            WHERE X.MoveDate >= @Last30
            GROUP BY L.LocationName
            ORDER BY COUNT(1) DESC, L.LocationName
        ),
        MostActiveToLocationCount =
        (
            SELECT TOP (1) COUNT(1)
            FROM T X
            WHERE X.MoveDate >= @Last30
              AND X.ToLocationId IS NOT NULL
            GROUP BY X.ToLocationId
            ORDER BY COUNT(1) DESC
        )
    FROM T;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DASHBOARD_DEPRECIATION_BY_GROUP]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DASHBOARD_DEPRECIATION_BY_GROUP]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @DueSoonTo DATE = DATEADD(DAY, 30, @Today);

    SELECT
        AssetGroup = COALESCE(AG.GroupName, CONCAT('Group #', AR.AssetGroupId)),
        TotalAssets = COUNT(1),
        Overdue = SUM(CASE WHEN NextDepDate < @Today THEN 1 ELSE 0 END),
        DueSoon = SUM(CASE WHEN NextDepDate BETWEEN @Today AND @DueSoonTo THEN 1 ELSE 0 END),
        Upcoming = SUM(CASE WHEN NextDepDate > @DueSoonTo THEN 1 ELSE 0 END),
        NeverRun = SUM(CASE WHEN AR.ReadyToUseDate <= @Today AND AR.BooksLastDepToDate IS NULL THEN 1 ELSE 0 END),
        TotalNetValue = CAST(SUM(ISNULL(AR.BooksLastClosingNV, ISNULL(AR.GrossBookValue, 0))) AS DECIMAL(18,2))
    FROM
    (
        SELECT
            A.*,
            NextDepDate = CASE
                            WHEN ISNULL(A.IsDepreciable,0) = 1
                                THEN DATEADD(DAY, 30, CAST(COALESCE(A.BooksLastDepToDate, A.ReadyToUseDate, A.PutToUseDate, A.PurchaseDate) AS date))
                            ELSE NULL
                          END
        FROM dbo.ASSET_REGISTER A
        WHERE ISNULL(A.IsDeleted, 0) = 0
          AND ISNULL(A.IsDepreciable, 0) = 1
    ) AR
    LEFT JOIN dbo.LU_ASSET_GROUPS AG ON AG.GroupId = AR.AssetGroupId
    GROUP BY COALESCE(AG.GroupName, CONCAT('Group #', AR.AssetGroupId))
    ORDER BY Overdue DESC, DueSoon DESC, AssetGroup;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DASHBOARD_RECENT_ACTIVITY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DASHBOARD_RECENT_ACTIVITY]
    @Days INT = 30
AS
BEGIN
    SET NOCOUNT ON;

    IF @Days IS NULL OR @Days < 1 SET @Days = 30;
    DECLARE @Since DATE = DATEADD(DAY, -@Days, CAST(GETDATE() AS DATE));

    ;WITH Dep AS
    (
        SELECT
            ActivityType = CAST('Depreciation' AS VARCHAR(20)),
            Id = CAST(DR.RunId AS BIGINT),
            ActivityDate = CAST(DR.RunOn AS DATETIME),
            AssetCount = CASE
                            WHEN DR.BookCode = 'BOOKS' THEN (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE BL WHERE BL.RunId = DR.RunId)
                            WHEN DR.BookCode = 'TAX' THEN (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE TL WHERE TL.RunId = DR.RunId)
                            ELSE 0
                         END,
            Amount = CAST(ISNULL(DR.TotalDepreciation, 0) AS DECIMAL(18,2)),
            PerformedBy = U.FullName
        FROM dbo.ASSET_DEPRECIATION_RUNS DR
        LEFT JOIN dbo.MAS_USERS U ON U.UserId = DR.RunById
        WHERE DR.RunOn IS NOT NULL
          AND DR.RunOn >= @Since
    ),
    Ver AS
    (
        SELECT
            ActivityType = CAST('Verification' AS VARCHAR(20)),
            Id = CAST(VD.DriveId AS BIGINT),
            ActivityDate = CAST(VD.VerificationStartDate AS DATETIME),
            AssetCount = (SELECT COUNT(1) FROM dbo.ASSET_VERIFICATION_LINES VL WHERE VL.DriveId = VD.DriveId),
            Amount = CAST(NULL AS DECIMAL(18,2)),
            PerformedBy = U.FullName
        FROM dbo.ASSET_VERIFICATION_DRIVE VD
        LEFT JOIN dbo.MAS_USERS U ON U.UserId = COALESCE(VD.DriveOwnerId, VD.CreatedById)
        WHERE VD.VerificationStartDate >= @Since
    )
    SELECT TOP (200)
        ActivityType,
        Id,
        ActivityDate,
        AssetCount = ISNULL(AssetCount, 0),
        Amount,
        PerformedBy
    FROM
    (
        SELECT * FROM Dep
        UNION ALL
        SELECT * FROM Ver
    ) X
    ORDER BY ActivityDate DESC, Id DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DASHBOARD_SUMMARY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DASHBOARD_SUMMARY]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @DueSoonTo DATE = DATEADD(DAY, 30, @Today);

    ;WITH A AS
    (
        SELECT
            AR.AssetId,
            ISNULL(AR.IsDeleted, 0) AS IsDeleted,
            ISNULL(AR.IsDepreciable, 0) AS IsDepreciable,
            ISNULL(AR.ExcludeFromComprehensiveVerification, 0) AS ExcludeFromComprehensiveVerification,
            AR.ReadyToUseDate,
            AR.BooksLastDepToDate,
            AR.LastVerifiedOn,
            ISNULL(AR.GrossBookValue, 0) AS GrossBookValue,
            ISNULL(AR.BooksLastClosingNV, ISNULL(AR.GrossBookValue, 0)) AS NetValue,
            NextDepDate = CASE
                            WHEN ISNULL(AR.IsDepreciable,0) = 1
                                THEN DATEADD(DAY, 30, CAST(COALESCE(AR.BooksLastDepToDate, AR.ReadyToUseDate, AR.PutToUseDate, AR.PurchaseDate) AS date))
                            ELSE NULL
                          END,
            NextVerDate = CASE
                            WHEN ISNULL(AR.ExcludeFromComprehensiveVerification,0) = 0 AND AR.LastVerifiedOn IS NOT NULL
                                THEN DATEADD(DAY, 90, AR.LastVerifiedOn)
                            ELSE NULL
                          END
        FROM dbo.ASSET_REGISTER AR
        WHERE ISNULL(AR.IsDeleted, 0) = 0
    )
    SELECT
        TotalAssets = COUNT(1),
        TotalGrossValue = CAST(ISNULL(SUM(A.GrossBookValue), 0) AS DECIMAL(18,2)),
        TotalNetValue = CAST(ISNULL(SUM(A.NetValue), 0) AS DECIMAL(18,2)),

        DepreciationOverdue = SUM(CASE WHEN A.IsDepreciable = 1 AND A.NextDepDate < @Today THEN 1 ELSE 0 END),
        DepreciationDueSoon = SUM(CASE WHEN A.IsDepreciable = 1 AND A.NextDepDate BETWEEN @Today AND @DueSoonTo THEN 1 ELSE 0 END),
        DepreciationNeverRun = SUM(CASE WHEN A.IsDepreciable = 1 AND A.ReadyToUseDate <= @Today AND A.BooksLastDepToDate IS NULL THEN 1 ELSE 0 END),

        VerificationOverdue = SUM(CASE WHEN A.ExcludeFromComprehensiveVerification = 0 AND A.NextVerDate < @Today THEN 1 ELSE 0 END),
        VerificationDueSoon = SUM(CASE WHEN A.ExcludeFromComprehensiveVerification = 0 AND A.NextVerDate BETWEEN @Today AND @DueSoonTo THEN 1 ELSE 0 END),
        NeverVerified = SUM(CASE WHEN A.ExcludeFromComprehensiveVerification = 0 AND A.LastVerifiedOn IS NULL THEN 1 ELSE 0 END),

        DepreciationRunsLast30Days = (
            SELECT COUNT(1)
            FROM dbo.ASSET_DEPRECIATION_RUNS DR
            WHERE DR.RunOn >= DATEADD(DAY, -30, @Today)
        ),
        VerificationDrivesLast30Days = (
            SELECT COUNT(1)
            FROM dbo.ASSET_VERIFICATION_DRIVE VD
            WHERE VD.VerificationStartDate >= DATEADD(DAY, -30, @Today)
        ),
        UnregisteredOpenReports = (
            SELECT COUNT(1)
            FROM dbo.ASSET_UNREGISTERED_REPORTS UR
            WHERE UR.ReportStatusId IN (111, 112)
        ),
        UnregisteredResolvedReports = (
            SELECT COUNT(1)
            FROM dbo.ASSET_UNREGISTERED_REPORTS UR
            WHERE UR.ReportStatusId = 113
        ),
        UnregisteredReportsLast30Days = (
            SELECT COUNT(1)
            FROM dbo.ASSET_UNREGISTERED_REPORTS UR
            WHERE CAST(UR.CreatedOn AS DATE) >= DATEADD(DAY, -30, @Today)
        )
    FROM A;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DASHBOARD_VERIFICATION_BY_LOCATION]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DASHBOARD_VERIFICATION_BY_LOCATION]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @DueSoonTo DATE = DATEADD(DAY, 30, @Today);

    SELECT
        L.LocationCode,
        L.LocationName,
        TotalAssets = COUNT(1),
        Overdue = SUM(CASE WHEN NextVerDate < @Today THEN 1 ELSE 0 END),
        DueSoon = SUM(CASE WHEN NextVerDate BETWEEN @Today AND @DueSoonTo THEN 1 ELSE 0 END),
        Upcoming = SUM(CASE WHEN NextVerDate > @DueSoonTo THEN 1 ELSE 0 END),
        NeverVerified = SUM(CASE WHEN A.LastVerifiedOn IS NULL THEN 1 ELSE 0 END),
        TotalNetValue = CAST(SUM(ISNULL(A.BooksLastClosingNV, ISNULL(A.GrossBookValue, 0))) AS DECIMAL(18,2))
    FROM
    (
        SELECT
            AR.*,
            NextVerDate = CASE
                            WHEN ISNULL(AR.ExcludeFromComprehensiveVerification,0) = 0 AND AR.LastVerifiedOn IS NOT NULL
                                THEN DATEADD(DAY, 90, AR.LastVerifiedOn)
                            ELSE NULL
                          END
        FROM dbo.ASSET_REGISTER AR
        WHERE ISNULL(AR.IsDeleted, 0) = 0
          AND ISNULL(AR.ExcludeFromComprehensiveVerification, 0) = 0
          AND AR.LocationId IS NOT NULL
    ) A
    INNER JOIN dbo.MAS_LOCATIONS L ON L.LocationId = A.LocationId
    GROUP BY L.LocationCode, L.LocationName
    ORDER BY Overdue DESC, DueSoon DESC, L.LocationName;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_ENTRIES_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_ENTRIES_PAGE]
    @RunId bigint,
    @Search nvarchar(200) = NULL,
    @Page int = 1,
    @PageSize int = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 SET @PageSize = 25;

    DECLARE @BookCode varchar(10);
    DECLARE @s nvarchar(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    SELECT @BookCode = BookCode
    FROM dbo.ASSET_DEPRECIATION_RUNS
    WHERE RunId = @RunId;

    IF @BookCode IS NULL THROW 51000, 'Run not found.', 1;

    IF @BookCode = 'BOOKS'
    BEGIN
        ;WITH Q AS
        (
            SELECT
                RowType = 'BOOKS',
                EntryId = L.EntryId,
                L.RunId,
                L.AssetId,
                A.AssetCode,
                A.AssetName,
                MethodCode = L.MethodCode,
                MethodName = COALESCE(D.LUDesc, L.MethodCode),
                RateAnnual = L.RateAnnual,
                UsefulLifeMonths = L.UsefulLifeMonths,
                StartDateUsed = L.StartDateUsed,
                EndDateUsed = L.EndDateUsed,
                DaysDepreciated = L.DaysDepreciated,
                OpeningNetValue = L.OpeningNetValue,
                DepreciationExpense = L.DepreciationExpense,
                ClosingNetValue = L.ClosingNetValue,
                IsFullyDepAfterRun = L.IsFullyDepAfterRun,
                TaxBlockId = CAST(NULL AS int),
                BlockCode = CAST(NULL AS varchar(30)),
                BlockName = CAST(NULL AS nvarchar(100)),
                OpeningWDV = CAST(NULL AS decimal(18,2)),
                AdditionsGE180 = CAST(NULL AS decimal(18,2)),
                AdditionsLT180 = CAST(NULL AS decimal(18,2)),
                SaleProceeds = CAST(NULL AS decimal(18,2)),
                DepreciationFull = CAST(NULL AS decimal(18,2)),
                DepreciationHalf = CAST(NULL AS decimal(18,2)),
                TotalDepreciation = CAST(NULL AS decimal(18,2)),
                ClosingWDV = CAST(NULL AS decimal(18,2)),
                TotalCount = COUNT(1) OVER (),
                rn = ROW_NUMBER() OVER (ORDER BY A.AssetCode, L.EntryId)
            FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE L
            LEFT JOIN dbo.ASSET_REGISTER A ON A.AssetId = L.AssetId
            LEFT JOIN dbo.LU_DETAILS D ON D.LUMasterID = 6 AND D.LUID = TRY_CONVERT(int, L.MethodCode)
            WHERE L.RunId = @RunId
              AND
              (
                @s IS NULL
                OR ISNULL(A.AssetCode, '') LIKE '%' + @s + '%'
                OR ISNULL(A.AssetName, '') LIKE '%' + @s + '%'
                OR ISNULL(D.LUDesc, '') LIKE '%' + @s + '%'
                OR ISNULL(L.MethodCode, '') LIKE '%' + @s + '%'
              )
        )
        SELECT *
        FROM Q
        WHERE rn BETWEEN ((@Page - 1) * @PageSize + 1) AND (@Page * @PageSize)
        ORDER BY rn;
    END
    ELSE
    BEGIN
        ;WITH Q AS
        (
            SELECT
                RowType = 'TAX',
                EntryId = L.BlockEntryId,
                L.RunId,
                AssetId = CAST(NULL AS bigint),
                AssetCode = CAST(NULL AS varchar(50)),
                AssetName = CAST(NULL AS nvarchar(250)),
                MethodCode = CAST(NULL AS varchar(10)),
                MethodName = CAST(NULL AS nvarchar(100)),
                RateAnnual = B.RateAnnual,
                UsefulLifeMonths = CAST(NULL AS int),
                StartDateUsed = CAST(NULL AS date),
                EndDateUsed = CAST(NULL AS date),
                DaysDepreciated = CAST(NULL AS int),
                OpeningNetValue = CAST(NULL AS decimal(18,2)),
                DepreciationExpense = CAST(NULL AS decimal(18,2)),
                ClosingNetValue = CAST(NULL AS decimal(18,2)),
                IsFullyDepAfterRun = CAST(NULL AS bit),
                L.TaxBlockId,
                B.BlockCode,
                B.BlockName,
                L.OpeningWDV,
                L.AdditionsGE180,
                L.AdditionsLT180,
                L.SaleProceeds,
                L.DepreciationFull,
                L.DepreciationHalf,
                L.TotalDepreciation,
                L.ClosingWDV,
                TotalCount = COUNT(1) OVER (),
                rn = ROW_NUMBER() OVER (ORDER BY B.BlockCode, L.BlockEntryId)
            FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE L
            LEFT JOIN dbo.MAS_TAX_BLOCK B ON B.TaxBlockId = L.TaxBlockId
            WHERE L.RunId = @RunId
              AND (@s IS NULL OR ISNULL(B.BlockCode, '') LIKE '%' + @s + '%' OR ISNULL(B.BlockName, '') LIKE '%' + @s + '%')
        )
        SELECT *
        FROM Q
        WHERE rn BETWEEN ((@Page - 1) * @PageSize + 1) AND (@Page * @PageSize)
        ORDER BY rn;
    END
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_ENTRY_GET_BY_ASSETID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_ENTRY_GET_BY_ASSETID]
(
    @AssetId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @TaxBlockId INT;
    SELECT @TaxBlockId = A.TaxBlockId
    FROM dbo.ASSET_REGISTER A
    WHERE A.AssetId = @AssetId;

    ;WITH Q AS
    (
        SELECT
            EntryId = B.EntryId,
            A.AssetCode,
            A.AssetName,
            DepreciationMethod = COALESCE(D.LUDesc, B.MethodCode),
            DepreciationRateAnnual = B.RateAnnual,
            OpeningNetValueAsOfDate = CAST(B.StartDateUsed AS date),
            B.OpeningNetValue,
            B.DepreciationExpense,
            ClosingNetValueAsOfDate = CAST(B.EndDateUsed AS date),
            B.ClosingNetValue,
            CreatedOn = CAST(B.CreatedOn AS datetime),
            UpdatedOn = CAST(B.CreatedOn AS datetime),
            RUnBy = U.FullName,
            R.PeriodStart,
            R.PeriodEnd,
            R.RunOn
        FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
        INNER JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = B.RunId AND R.Status = 3
        INNER JOIN dbo.ASSET_REGISTER A ON A.AssetId = B.AssetId
        LEFT JOIN dbo.LU_DETAILS D ON D.LUMasterID = 6 AND D.LUID = TRY_CONVERT(int, B.MethodCode)
        LEFT JOIN dbo.MAS_USERS U ON U.UserId = R.RunById
        WHERE B.AssetId = @AssetId

        UNION ALL

        SELECT
            EntryId = T.BlockEntryId,
            A.AssetCode,
            A.AssetName,
            DepreciationMethod = CONCAT('TAX - ', TB.BlockCode),
            DepreciationRateAnnual = TB.RateAnnual,
            OpeningNetValueAsOfDate = CAST(R.PeriodStart AS date),
            OpeningNetValue = T.OpeningWDV,
            DepreciationExpense = T.TotalDepreciation,
            ClosingNetValueAsOfDate = CAST(R.PeriodEnd AS date),
            ClosingNetValue = T.ClosingWDV,
            CreatedOn = CAST(T.CreatedOn AS datetime),
            UpdatedOn = CAST(T.CreatedOn AS datetime),
            RUnBy = U.FullName,
            R.PeriodStart,
            R.PeriodEnd,
            R.RunOn
        FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T
        INNER JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = T.RunId AND R.Status = 3
        INNER JOIN dbo.ASSET_REGISTER A ON A.AssetId = @AssetId
        INNER JOIN dbo.MAS_TAX_BLOCK TB ON TB.TaxBlockId = T.TaxBlockId
        LEFT JOIN dbo.MAS_USERS U ON U.UserId = R.RunById
        WHERE @TaxBlockId IS NOT NULL
          AND T.TaxBlockId = @TaxBlockId
    )
    SELECT *
    FROM Q
    ORDER BY RunOn DESC, EntryId DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_ENTRY_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_ENTRY_GET_BY_ID]
(
    @EntryId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        Q.EntryId,
        Q.RunId,
        Q.AssetId,
        Q.AssetCode,
        Q.AssetName,
        Q.DepreciationMethodId,
        Q.DepreciationMethod,
        Q.DepreciationRateAnnual,
        Q.OpeningNetValueAsOfDate,
        Q.OpeningNetValue,
        Q.DepreciationExpense,
        Q.ClosingNetValueAsOfDate,
        Q.ClosingNetValue,
        Q.CreatedOn,
        Q.CreatedById,
        Q.UpdatedOn,
        Q.UpdatedById
    FROM
    (
        SELECT
            B.EntryId,
            B.RunId,
            B.AssetId,
            A.AssetCode,
            A.AssetName,
            DepreciationMethodId = TRY_CONVERT(int, B.MethodCode),
            DepreciationMethod = COALESCE(D.LUDesc, B.MethodCode),
            DepreciationRateAnnual = B.RateAnnual,
            OpeningNetValueAsOfDate = CAST(B.StartDateUsed AS date),
            B.OpeningNetValue,
            B.DepreciationExpense,
            ClosingNetValueAsOfDate = CAST(B.EndDateUsed AS date),
            B.ClosingNetValue,
            CreatedOn = CAST(B.CreatedOn AS datetime),
            B.CreatedById,
            UpdatedOn = CAST(B.CreatedOn AS datetime),
            UpdatedById = B.CreatedById
        FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
        LEFT JOIN dbo.ASSET_REGISTER A ON A.AssetId = B.AssetId
        LEFT JOIN dbo.LU_DETAILS D ON D.LUMasterID = 6 AND D.LUID = TRY_CONVERT(int, B.MethodCode)
        WHERE B.EntryId = @EntryId

        UNION ALL

        SELECT
            T.BlockEntryId AS EntryId,
            T.RunId,
            CAST(NULL AS bigint) AS AssetId,
            TB.BlockCode AS AssetCode,
            TB.BlockName AS AssetName,
            DepreciationMethodId = CAST(NULL AS int),
            DepreciationMethod = CAST('TAX' AS nvarchar(100)),
            DepreciationRateAnnual = TB.RateAnnual,
            OpeningNetValueAsOfDate = CAST(R.PeriodStart AS date),
            OpeningNetValue = T.OpeningWDV,
            DepreciationExpense = T.TotalDepreciation,
            ClosingNetValueAsOfDate = CAST(R.PeriodEnd AS date),
            ClosingNetValue = T.ClosingWDV,
            CreatedOn = CAST(T.CreatedOn AS datetime),
            T.CreatedById,
            UpdatedOn = CAST(T.CreatedOn AS datetime),
            UpdatedById = T.CreatedById
        FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T
        LEFT JOIN dbo.MAS_TAX_BLOCK TB ON TB.TaxBlockId = T.TaxBlockId
        LEFT JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = T.RunId
        WHERE T.BlockEntryId = @EntryId
    ) Q;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_ENTRY_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_ENTRY_MANAGE]
(
    @EntryId BIGINT,
    @RunId BIGINT,
    @AssetId BIGINT,

    @DepreciationMethodId INT,
    @DepreciationRateAnnual DECIMAL(18,6),

    @OpeningNetValueAsOfDate DATE,
    @OpeningNetValue DECIMAL(18,2),

    @DepreciationExpense DECIMAL(18,2),

    @ClosingNetValueAsOfDate DATE,
    @ClosingNetValue DECIMAL(18,2),

    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;
    THROW 51000, 'Manual depreciation entry maintenance is not supported. Use Depreciation Run Generate/Re-generate.', 1;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_ENTRY_UPDATE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_ENTRY_UPDATE]
(
    @EntryId INT,
    @DepreciationMethodId INT,
    @DepreciationRateAnnual DECIMAL(9,4),
    @OpeningNetValueAsOfDate DATE,
    @OpeningNetValue DECIMAL(18,2),
    @DepreciationExpense DECIMAL(18,2),
    @ClosingNetValueAsOfDate DATE,
    @ClosingNetValue DECIMAL(18,2),
    @ActionById INT
)
AS
BEGIN
    SET NOCOUNT ON;
    THROW 51000, 'Manual depreciation entry update is not supported. Use Depreciation Run Generate/Re-generate.', 1;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_RUN_CANCEL]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_RUN_CANCEL]
    @RunId bigint,
    @ActionById int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Status tinyint;

    BEGIN TRAN;
    SELECT @Status = Status
    FROM dbo.ASSET_DEPRECIATION_RUNS WITH (UPDLOCK, HOLDLOCK)
    WHERE RunId = @RunId;
    IF @Status IS NULL THROW 51000, 'Run not found.', 1;
    IF @Status = 3 THROW 51000, 'Posted run cannot be cancelled.', 1;
    IF @Status = 4 THROW 51000, 'Run is already cancelled.', 1;

    UPDATE R
    SET
        R.Status = 4,
        R.UpdatedOn = SYSUTCDATETIME(),
        R.UpdatedById = @ActionById
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_RUNS
    (
        AuditAction, AuditTimestamp, AuditedById, RunId, BookCode, FinancialYear, PeriodStart, PeriodEnd,
        RunType, Status, TotalDepreciation, RunById, RunOn, CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT
        'U', SYSUTCDATETIME(), @ActionById, R.RunId, R.BookCode, R.FinancialYear, R.PeriodStart, R.PeriodEnd,
        R.RunType, R.Status, R.TotalDepreciation, R.RunById, R.RunOn, R.CreatedOn, R.CreatedById, R.UpdatedOn, R.UpdatedById
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    COMMIT TRAN;

    SELECT
        RunId = R.RunId,
        Status = R.Status,
        StatusText = 'Cancelled',
        TotalDepreciation = ISNULL(R.TotalDepreciation, 0),
        LineCount = CASE WHEN R.BookCode = 'BOOKS'
                         THEN (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE X WHERE X.RunId = R.RunId)
                         ELSE (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE X WHERE X.RunId = R.RunId)
                    END
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_RUN_GENERATE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_RUN_GENERATE]
    @RunId bigint,
    @ActionById int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @BookCode varchar(10), @FinancialYear smallint, @PeriodStart date, @PeriodEnd date, @Status tinyint;

    BEGIN TRAN;
    SELECT
        @BookCode = R.BookCode,
        @FinancialYear = R.FinancialYear,
        @PeriodStart = R.PeriodStart,
        @PeriodEnd = R.PeriodEnd,
        @Status = R.Status
    FROM dbo.ASSET_DEPRECIATION_RUNS R WITH (UPDLOCK, HOLDLOCK)
    WHERE R.RunId = @RunId;

    IF @BookCode IS NULL THROW 51000, 'Run not found.', 1;
    IF @Status IN (3, 4) THROW 51000, 'Posted/Cancelled run cannot be generated.', 1;

    IF @BookCode = 'BOOKS'
    BEGIN
        INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_ENTRIES
        (
            AuditAction, AuditTimestamp, AuditedById, EntryId, RunId, AssetId, TaxBlockId, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'D', SYSUTCDATETIME(), @ActionById, B.EntryId, B.RunId, B.AssetId, NULL, B.CreatedOn, B.CreatedById, B.CreatedOn, B.CreatedById
        FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
        WHERE B.RunId = @RunId;

        DELETE FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE WHERE RunId = @RunId;

        ;WITH Base AS
        (
            SELECT
                A.AssetId,
                MethodCode = CASE
                                WHEN TRY_CONVERT(int, A.BooksMethodId) IS NOT NULL
                                    THEN COALESCE(UPPER(LTRIM(RTRIM(LUM.LUDesc))), UPPER(LTRIM(RTRIM(A.BooksMethodId))))
                                ELSE UPPER(LTRIM(RTRIM(ISNULL(A.BooksMethodId, ''))))
                             END,
                MethodName = CASE
                                WHEN TRY_CONVERT(int, A.BooksMethodId) IS NOT NULL
                                    THEN COALESCE(UPPER(LTRIM(RTRIM(LUM.LUDesc))), UPPER(LTRIM(RTRIM(A.BooksMethodId))))
                                ELSE UPPER(LTRIM(RTRIM(ISNULL(A.BooksMethodId, ''))))
                             END,
                A.BooksUsefulLifeMonths,
                RateAnnual = CAST(COALESCE(A.BooksRateAnnual, CASE WHEN A.BooksUsefulLifeMonths > 0 THEN CAST(12.0 / A.BooksUsefulLifeMonths AS decimal(9, 6)) END) AS decimal(9,6)),
                A.ReadyToUseDate,
                A.DisposalDate,
                NextDepDate = CASE WHEN A.BooksLastDepToDate IS NULL THEN NULL ELSE DATEADD(DAY, 1, A.BooksLastDepToDate) END,
                CostBase = CAST(COALESCE(A.BooksOpeningGrossValue, A.GrossBookValue, 0) AS decimal(18,2)),
                OpeningNetValue = CAST(COALESCE(A.BooksLastClosingNV, CASE WHEN A.BooksOpeningGrossValue IS NOT NULL AND A.BooksOpeningAccumDep IS NOT NULL THEN A.BooksOpeningGrossValue - A.BooksOpeningAccumDep ELSE A.GrossBookValue END, 0) AS decimal(18,2)),
                ResidualValue = CAST(CASE WHEN A.BooksResidualValue IS NOT NULL THEN A.BooksResidualValue WHEN A.BooksResidualPercent IS NOT NULL THEN ROUND(COALESCE(A.BooksOpeningGrossValue, A.GrossBookValue, 0) * A.BooksResidualPercent / 100.0, 2) ELSE 0 END AS decimal(18,2)),
                IsWdv = CASE
                           WHEN
                               (
                                   CASE
                                       WHEN TRY_CONVERT(int, A.BooksMethodId) IS NOT NULL
                                           THEN COALESCE(UPPER(LTRIM(RTRIM(LUM.LUDesc))), UPPER(LTRIM(RTRIM(A.BooksMethodId))))
                                       ELSE UPPER(LTRIM(RTRIM(ISNULL(A.BooksMethodId, ''))))
                                   END
                               ) = 'WDV'
                               OR UPPER(ISNULL(LUM.LUDesc, '')) LIKE '%WDV%'
                           THEN 1 ELSE 0
                        END
            FROM dbo.ASSET_REGISTER A
            LEFT JOIN dbo.LU_DETAILS LUM ON LUM.LUMasterID = 6 AND LUM.LUID = TRY_CONVERT(int, A.BooksMethodId)
            WHERE ISNULL(A.IsDeleted, 0) = 0
              AND ISNULL(A.IsDepreciable, 0) = 1
              AND ISNULL(A.BooksIsDepBlocked, 0) = 0
              AND A.ReadyToUseDate IS NOT NULL
              AND A.ReadyToUseDate <= @PeriodEnd
              AND ISNULL(LTRIM(RTRIM(A.BooksMethodId)), '') <> ''
        ), SpanPrep AS
        (
            SELECT
                B.*,
                StartDateUsed = CASE WHEN B.NextDepDate IS NOT NULL AND B.NextDepDate > CASE WHEN B.ReadyToUseDate > @PeriodStart THEN B.ReadyToUseDate ELSE @PeriodStart END THEN B.NextDepDate ELSE CASE WHEN B.ReadyToUseDate > @PeriodStart THEN B.ReadyToUseDate ELSE @PeriodStart END END,
                EndDateUsed = CASE WHEN B.DisposalDate IS NOT NULL AND B.DisposalDate < @PeriodEnd THEN B.DisposalDate ELSE @PeriodEnd END
            FROM Base B
        ), Calc AS
        (
            SELECT
                S.AssetId,
                S.MethodCode,
                S.BooksUsefulLifeMonths,
                S.RateAnnual,
                S.StartDateUsed,
                S.EndDateUsed,
                DaysDepreciated = DATEDIFF(DAY, S.StartDateUsed, S.EndDateUsed) + 1,
                S.OpeningNetValue,
                S.ResidualValue,
                RawDep = CASE WHEN S.IsWdv = 1
                              THEN CAST(S.OpeningNetValue * S.RateAnnual * (DATEDIFF(DAY, S.StartDateUsed, S.EndDateUsed) + 1) / 365.0 AS decimal(18,6))
                              ELSE CAST(CASE WHEN S.CostBase > S.ResidualValue THEN (S.CostBase - S.ResidualValue) * S.RateAnnual * (DATEDIFF(DAY, S.StartDateUsed, S.EndDateUsed) + 1) / 365.0 ELSE 0 END AS decimal(18,6))
                         END
            FROM SpanPrep S
            WHERE S.StartDateUsed <= S.EndDateUsed
              AND S.RateAnnual IS NOT NULL
              AND S.RateAnnual > 0
              AND S.OpeningNetValue > S.ResidualValue
        )
        INSERT INTO dbo.ASSET_DEPRECIATION_BOOKS_LINE
        (
            RunId, AssetId, MethodCode, UsefulLifeMonths, RateAnnual, StartDateUsed, EndDateUsed, DaysDepreciated,
            OpeningNetValue, DepreciationExpense, ClosingNetValue, IsFullyDepAfterRun, CreatedOn, CreatedById
        )
        SELECT
            @RunId, C.AssetId, C.MethodCode, C.BooksUsefulLifeMonths, C.RateAnnual, C.StartDateUsed, C.EndDateUsed, C.DaysDepreciated, C.OpeningNetValue,
            CAST(ROUND(CASE WHEN C.RawDep < 0 THEN 0 WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue) ELSE C.RawDep END, 2) AS decimal(18,2)),
            CAST(CASE
                    WHEN C.OpeningNetValue - ROUND(CASE WHEN C.RawDep < 0 THEN 0 WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue) ELSE C.RawDep END, 2) < C.ResidualValue
                        THEN C.ResidualValue
                    ELSE C.OpeningNetValue - ROUND(CASE WHEN C.RawDep < 0 THEN 0 WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue) ELSE C.RawDep END, 2)
                 END AS decimal(18,2)),
            CAST(CASE
                    WHEN C.OpeningNetValue - ROUND(CASE WHEN C.RawDep < 0 THEN 0 WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue) ELSE C.RawDep END, 2) <= (C.ResidualValue + 0.01)
                        THEN 1 ELSE 0 END AS bit),
            SYSUTCDATETIME(), @ActionById
        FROM Calc C;

        INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_ENTRIES
        (
            AuditAction, AuditTimestamp, AuditedById, EntryId, RunId, AssetId, TaxBlockId, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'I', SYSUTCDATETIME(), @ActionById, B.EntryId, B.RunId, B.AssetId, NULL, B.CreatedOn, B.CreatedById, B.CreatedOn, B.CreatedById
        FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
        WHERE B.RunId = @RunId;
    END
    ELSE
    BEGIN
        DECLARE @fyStart date = DATEFROMPARTS(@FinancialYear, 4, 1);
        DECLARE @fyEnd date = DATEADD(DAY, -1, DATEADD(YEAR, 1, @fyStart));
        IF @PeriodStart <> @fyStart OR @PeriodEnd <> @fyEnd THROW 51000, 'TAX run must match full FY period (Apr-01 to Mar-31).', 1;

        INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_ENTRIES
        (
            AuditAction, AuditTimestamp, AuditedById, EntryId, RunId, AssetId, TaxBlockId, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'D', SYSUTCDATETIME(), @ActionById, T.BlockEntryId, T.RunId, NULL, T.TaxBlockId, T.CreatedOn, T.CreatedById, T.CreatedOn, T.CreatedById
        FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T
        WHERE T.RunId = @RunId;

        DELETE FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE WHERE RunId = @RunId;

        ;WITH PrevPosted AS
        (
            SELECT
                L.TaxBlockId,
                L.ClosingWDV,
                rn = ROW_NUMBER() OVER (PARTITION BY L.TaxBlockId ORDER BY R.FinancialYear DESC, R.RunId DESC)
            FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE L
            INNER JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = L.RunId
            WHERE R.BookCode = 'TAX'
              AND R.Status = 3
              AND R.FinancialYear < @FinancialYear
        ), Openings AS
        (
            SELECT
                B.TaxBlockId,
                B.RateAnnual,
                OpeningWDV = CAST(COALESCE(P.ClosingWDV, CASE WHEN B.OpeningFinancialYear = @FinancialYear THEN B.OpeningWDV END, 0) AS decimal(18,2))
            FROM dbo.MAS_TAX_BLOCK B
            LEFT JOIN PrevPosted P ON P.TaxBlockId = B.TaxBlockId AND P.rn = 1
        ), AdditionsRaw AS
        (
            SELECT
                A.TaxBlockId,
                A.TaxCapitalizedCost,
                C.IsHalfRate,
                C.IsEligible
            FROM dbo.ASSET_REGISTER A
            CROSS APPLY dbo.fn_tax_180day_classify(A.PutToUseDate, @fyStart, @fyEnd) C
            WHERE A.TaxBlockId IS NOT NULL
              AND ISNULL(A.IsDeleted, 0) = 0
              AND ISNULL(A.IsDepreciable, 0) = 1
              AND ISNULL(A.TaxCapitalizedCost, 0) > 0
              AND A.PutToUseDate IS NOT NULL
              AND A.PutToUseDate >= @fyStart
              AND A.PutToUseDate <= @fyEnd
        ), Additions AS
        (
            SELECT
                AR.TaxBlockId,
                AdditionsGE180 = CAST(SUM(CASE WHEN AR.IsEligible = 1 AND AR.IsHalfRate = 0 THEN AR.TaxCapitalizedCost ELSE 0 END) AS decimal(18,2)),
                AdditionsLT180 = CAST(SUM(CASE WHEN AR.IsEligible = 1 AND AR.IsHalfRate = 1 THEN AR.TaxCapitalizedCost ELSE 0 END) AS decimal(18,2))
            FROM AdditionsRaw AR
            GROUP BY AR.TaxBlockId
        ), Sales AS
        (
            SELECT
                A.TaxBlockId,
                SaleProceeds = CAST(SUM(COALESCE(A.DisposalProceeds, 0)) AS decimal(18,2))
            FROM dbo.ASSET_REGISTER A
            WHERE A.TaxBlockId IS NOT NULL
              AND ISNULL(A.IsDeleted, 0) = 0
              AND A.DisposalDate >= @fyStart
              AND A.DisposalDate <= @fyEnd
            GROUP BY A.TaxBlockId
        ), Final AS
        (
            SELECT
                O.TaxBlockId,
                O.RateAnnual,
                O.OpeningWDV,
                AdditionsGE180 = ISNULL(A.AdditionsGE180, 0),
                AdditionsLT180 = ISNULL(A.AdditionsLT180, 0),
                SaleProceeds = ISNULL(S.SaleProceeds, 0)
            FROM Openings O
            LEFT JOIN Additions A ON A.TaxBlockId = O.TaxBlockId
            LEFT JOIN Sales S ON S.TaxBlockId = O.TaxBlockId
        ), Calc AS
        (
            SELECT
                F.*,
                FullBase = CAST(F.OpeningWDV + F.AdditionsGE180 AS decimal(18,2)),
                SaleToFull = CAST(CASE WHEN F.SaleProceeds <= F.OpeningWDV + F.AdditionsGE180 THEN F.SaleProceeds ELSE F.OpeningWDV + F.AdditionsGE180 END AS decimal(18,2))
            FROM Final F
        ), Calc2 AS
        (
            SELECT
                C.TaxBlockId,
                C.OpeningWDV,
                C.AdditionsGE180,
                C.AdditionsLT180,
                C.SaleProceeds,
                FullBaseAfterSale = CAST(C.FullBase - C.SaleToFull AS decimal(18,2)),
                HalfBaseAfterSale = CAST(CASE
                                           WHEN C.SaleProceeds > C.SaleToFull AND C.AdditionsLT180 > (C.SaleProceeds - C.SaleToFull) THEN C.AdditionsLT180 - (C.SaleProceeds - C.SaleToFull)
                                           WHEN C.SaleProceeds > C.SaleToFull THEN 0
                                           ELSE C.AdditionsLT180
                                        END AS decimal(18,2)),
                C.RateAnnual
            FROM Calc C
        )
        INSERT INTO dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE
        (
            RunId, TaxBlockId, OpeningWDV, AdditionsGE180, AdditionsLT180, SaleProceeds,
            DepreciationFull, DepreciationHalf, TotalDepreciation, ClosingWDV, CreatedOn, CreatedById
        )
        SELECT
            @RunId, C2.TaxBlockId, C2.OpeningWDV, C2.AdditionsGE180, C2.AdditionsLT180, C2.SaleProceeds,
            CAST(ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) AS decimal(18,2)),
            CAST(ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2) AS decimal(18,2)),
            CAST(ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) + ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2) AS decimal(18,2)),
            CAST(CASE
                    WHEN C2.FullBaseAfterSale + C2.HalfBaseAfterSale - (ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) + ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2)) < 0
                        THEN 0
                    ELSE C2.FullBaseAfterSale + C2.HalfBaseAfterSale - (ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) + ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2))
                 END AS decimal(18,2)),
            SYSUTCDATETIME(), @ActionById
        FROM Calc2 C2
        WHERE C2.OpeningWDV <> 0 OR C2.AdditionsGE180 <> 0 OR C2.AdditionsLT180 <> 0 OR C2.SaleProceeds <> 0;

        INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_ENTRIES
        (
            AuditAction, AuditTimestamp, AuditedById, EntryId, RunId, AssetId, TaxBlockId, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'I', SYSUTCDATETIME(), @ActionById, T.BlockEntryId, T.RunId, NULL, T.TaxBlockId, T.CreatedOn, T.CreatedById, T.CreatedOn, T.CreatedById
        FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T
        WHERE T.RunId = @RunId;
    END

    UPDATE R
    SET
        R.Status = 2,
        R.TotalDepreciation = CASE WHEN @BookCode = 'BOOKS'
                                   THEN ISNULL((SELECT SUM(B.DepreciationExpense) FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B WHERE B.RunId = @RunId), 0)
                                   ELSE ISNULL((SELECT SUM(T.TotalDepreciation) FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T WHERE T.RunId = @RunId), 0)
                              END,
        R.UpdatedOn = SYSUTCDATETIME(),
        R.UpdatedById = @ActionById
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_RUNS
    (
        AuditAction, AuditTimestamp, AuditedById, RunId, BookCode, FinancialYear, PeriodStart, PeriodEnd,
        RunType, Status, TotalDepreciation, RunById, RunOn, CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT
        'U', SYSUTCDATETIME(), @ActionById, R.RunId, R.BookCode, R.FinancialYear, R.PeriodStart, R.PeriodEnd,
        R.RunType, R.Status, R.TotalDepreciation, R.RunById, R.RunOn, R.CreatedOn, R.CreatedById, R.UpdatedOn, R.UpdatedById
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    COMMIT TRAN;

    SELECT
        RunId = R.RunId,
        Status = R.Status,
        StatusText = CASE R.Status WHEN 1 THEN 'Draft' WHEN 2 THEN 'Generated' WHEN 3 THEN 'Posted' WHEN 4 THEN 'Cancelled' ELSE CONCAT('Unknown(', R.Status, ')') END,
        TotalDepreciation = ISNULL(R.TotalDepreciation, 0),
        LineCount = CASE WHEN R.BookCode = 'BOOKS'
                         THEN (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE X WHERE X.RunId = R.RunId)
                         ELSE (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE X WHERE X.RunId = R.RunId)
                    END
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_RUN_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_RUN_GET_BY_ID]
    @RunId bigint
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM dbo.VW_DEPRECIATION_RUNS
    WHERE RunId = @RunId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_RUN_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_RUN_MANAGE]
    @RunId         bigint OUTPUT,
    @BookCode      varchar(10),
    @FinancialYear smallint,
    @PeriodStart   date,
    @PeriodEnd     date,
    @RunType       tinyint = 1,
    @ActionById    int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @BookCode = UPPER(LTRIM(RTRIM(@BookCode)));

    BEGIN TRY
        BEGIN TRAN;

        IF @BookCode NOT IN ('BOOKS', 'TAX')
            THROW 51000, 'BookCode must be BOOKS or TAX.', 1;
        IF @RunType NOT IN (1, 2)
            THROW 51000, 'RunType must be 1 (Preview) or 2 (Final).', 1;
        IF @PeriodStart IS NULL OR @PeriodEnd IS NULL OR @PeriodStart > @PeriodEnd
            THROW 51000, 'Invalid period range.', 1;
        IF @FinancialYear IS NULL OR @FinancialYear < 2000 OR @FinancialYear > 2100
            THROW 51000, 'Invalid FinancialYear.', 1;

        IF @BookCode = 'TAX'
        BEGIN
            DECLARE @fyStart date = DATEFROMPARTS(@FinancialYear, 4, 1);
            DECLARE @fyEnd date = DATEADD(DAY, -1, DATEADD(YEAR, 1, @fyStart));
            IF @PeriodStart <> @fyStart OR @PeriodEnd <> @fyEnd
                THROW 51000, 'TAX run must match full FY period (Apr-01 to Mar-31).', 1;
        END

        IF EXISTS
        (
            SELECT 1
            FROM dbo.ASSET_DEPRECIATION_RUNS R WITH (UPDLOCK, HOLDLOCK)
            WHERE R.BookCode = @BookCode
              AND R.PeriodStart = @PeriodStart
              AND R.PeriodEnd = @PeriodEnd
              AND R.Status IN (1, 2, 3)
              AND (@RunId IS NULL OR @RunId = 0 OR R.RunId <> @RunId)
        )
            THROW 51000, 'A run already exists for this period.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.ASSET_DEPRECIATION_RUNS R WITH (UPDLOCK, HOLDLOCK)
            WHERE R.BookCode = @BookCode
              AND R.Status = 3
              AND R.PeriodStart <= @PeriodEnd
              AND R.PeriodEnd >= @PeriodStart
              AND (@RunId IS NULL OR @RunId = 0 OR R.RunId <> @RunId)
        )
            THROW 51000, 'A posted run already exists overlapping this period.', 1;

        IF @RunId IS NULL OR @RunId = 0
        BEGIN
            INSERT INTO dbo.ASSET_DEPRECIATION_RUNS
            (
                BookCode, FinancialYear, PeriodStart, PeriodEnd, RunType, Status, TotalDepreciation,
                CreatedOn, CreatedById, UpdatedOn, UpdatedById
            )
            VALUES
            (
                @BookCode, @FinancialYear, @PeriodStart, @PeriodEnd, @RunType, 1, 0,
                SYSUTCDATETIME(), @ActionById, SYSUTCDATETIME(), @ActionById
            );
            SET @RunId = SCOPE_IDENTITY();
            INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_RUNS
            (
                AuditAction, AuditTimestamp, AuditedById, RunId, BookCode, FinancialYear, PeriodStart, PeriodEnd,
                RunType, Status, TotalDepreciation, RunById, RunOn, CreatedOn, CreatedById, UpdatedOn, UpdatedById
            )
            SELECT
                'I', SYSUTCDATETIME(), @ActionById, R.RunId, R.BookCode, R.FinancialYear, R.PeriodStart, R.PeriodEnd,
                R.RunType, R.Status, R.TotalDepreciation, R.RunById, R.RunOn, R.CreatedOn, R.CreatedById, R.UpdatedOn, R.UpdatedById
            FROM dbo.ASSET_DEPRECIATION_RUNS R
            WHERE R.RunId = @RunId;

            COMMIT TRAN;
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.ASSET_DEPRECIATION_RUNS WITH (UPDLOCK, HOLDLOCK) WHERE RunId = @RunId)
            THROW 51000, 'RunId not found.', 1;
        IF EXISTS (SELECT 1 FROM dbo.ASSET_DEPRECIATION_RUNS WITH (UPDLOCK, HOLDLOCK) WHERE RunId = @RunId AND Status IN (3, 4))
            THROW 51000, 'Posted/Cancelled runs cannot be edited.', 1;

        UPDATE R
        SET
            R.BookCode = @BookCode,
            R.FinancialYear = @FinancialYear,
            R.PeriodStart = @PeriodStart,
            R.PeriodEnd = @PeriodEnd,
            R.RunType = @RunType,
            R.Status = 1,
            R.TotalDepreciation = 0,
            R.UpdatedOn = SYSUTCDATETIME(),
            R.UpdatedById = @ActionById
        FROM dbo.ASSET_DEPRECIATION_RUNS R
        WHERE R.RunId = @RunId;

        INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_ENTRIES
        (
            AuditAction, AuditTimestamp, AuditedById, EntryId, RunId, AssetId, TaxBlockId, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'D', SYSUTCDATETIME(), @ActionById, B.EntryId, B.RunId, B.AssetId, NULL, B.CreatedOn, B.CreatedById, B.CreatedOn, B.CreatedById
        FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
        WHERE B.RunId = @RunId;

        INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_ENTRIES
        (
            AuditAction, AuditTimestamp, AuditedById, EntryId, RunId, AssetId, TaxBlockId, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'D', SYSUTCDATETIME(), @ActionById, T.BlockEntryId, T.RunId, NULL, T.TaxBlockId, T.CreatedOn, T.CreatedById, T.CreatedOn, T.CreatedById
        FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T
        WHERE T.RunId = @RunId;

        DELETE FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE WHERE RunId = @RunId;
        DELETE FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE WHERE RunId = @RunId;

        INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_RUNS
        (
            AuditAction, AuditTimestamp, AuditedById, RunId, BookCode, FinancialYear, PeriodStart, PeriodEnd,
            RunType, Status, TotalDepreciation, RunById, RunOn, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT
            'U', SYSUTCDATETIME(), @ActionById, R.RunId, R.BookCode, R.FinancialYear, R.PeriodStart, R.PeriodEnd,
            R.RunType, R.Status, R.TotalDepreciation, R.RunById, R.RunOn, R.CreatedOn, R.CreatedById, R.UpdatedOn, R.UpdatedById
        FROM dbo.ASSET_DEPRECIATION_RUNS R
        WHERE R.RunId = @RunId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_RUN_POST]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_RUN_POST]
    @RunId bigint,
    @ActionById int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @BookCode varchar(10), @Status tinyint, @RunType tinyint, @PeriodStart date, @PeriodEnd date;

    BEGIN TRAN;
    SELECT
        @BookCode = R.BookCode,
        @Status = R.Status,
        @RunType = R.RunType,
        @PeriodStart = R.PeriodStart,
        @PeriodEnd = R.PeriodEnd
    FROM dbo.ASSET_DEPRECIATION_RUNS R WITH (UPDLOCK, HOLDLOCK)
    WHERE R.RunId = @RunId;

    IF @BookCode IS NULL THROW 51000, 'Run not found.', 1;
    IF @Status <> 2 THROW 51000, 'Only generated runs can be posted.', 1;
    IF @RunType <> 2 THROW 51000, 'Only Final runs can be posted.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.ASSET_DEPRECIATION_RUNS X
        WHERE X.RunId <> @RunId
          AND X.BookCode = @BookCode
          AND X.Status = 3
          AND X.PeriodStart <= @PeriodEnd
          AND X.PeriodEnd >= @PeriodStart
    )
        THROW 51000, 'A posted run already exists overlapping this period.', 1;

    IF @BookCode = 'BOOKS'
    BEGIN
        UPDATE A
        SET
            A.BooksLastDepToDate = L.EndDateUsed,
            A.BooksLastClosingNV = L.ClosingNetValue,
            A.UpdatedOn = SYSUTCDATETIME(),
            A.UpdatedById = @ActionById
        FROM dbo.ASSET_REGISTER A
        INNER JOIN dbo.ASSET_DEPRECIATION_BOOKS_LINE L ON L.AssetId = A.AssetId AND L.RunId = @RunId;

        INSERT INTO dbo.AUDIT_ASSET_REGISTER
        (
            AuditAction, AuditSource, AuditTimestamp, AuditedById,
            AssetId, AssetCode, ParentAssetId, AssetName, AssetGroupId, LocationId,
            AssetTypeId, AccountingTreatmentId, AssetDescription, IsDepreciable,
            ReadyToUseDate, PutToUseDate, DisposalTypeId, DisposalDate, DisposalProceeds,
            PurchaseDate, VendorId, InvoiceNo, InvoiceDate, GrossBookValue,
            OwnerId, CustodianId, StatusId, Notes,
            BooksMethodId, BooksUsefulLifeMonths, BooksRateAnnual, BooksProrationModeId,
            BooksResidualValue, BooksResidualPercent, BooksOpeningAsOfDate,
            BooksOpeningGrossValue, BooksOpeningAccumDep, BooksLastDepToDate,
            BooksLastClosingNV, BooksIsDepBlocked, BooksBlockReason,
            TaxBlockId, TaxCapitalizedCost,
            ExcludeFromQuickVerification, ExcludeFromComprehensiveVerification,
            LastVerifiedOn, LastVerifiedById,
            IsDeleted, DeletedReasonId, DeletedOn, DeletedById,
            CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        SELECT DISTINCT
            'U', N'PRC_DEPRECIATION_RUN_POST', SYSUTCDATETIME(), @ActionById,
            A.AssetId, A.AssetCode, A.ParentAssetId, A.AssetName, A.AssetGroupId, A.LocationId,
            A.AssetTypeId, A.AccountingTreatmentId, A.AssetDescription, A.IsDepreciable,
            A.ReadyToUseDate, A.PutToUseDate, A.DisposalTypeId, A.DisposalDate, A.DisposalProceeds,
            A.PurchaseDate, A.VendorId, A.InvoiceNo, A.InvoiceDate, A.GrossBookValue,
            A.OwnerId, A.CustodianId, A.StatusId, A.Notes,
            A.BooksMethodId, A.BooksUsefulLifeMonths, A.BooksRateAnnual, A.BooksProrationModeId,
            A.BooksResidualValue, A.BooksResidualPercent, A.BooksOpeningAsOfDate,
            A.BooksOpeningGrossValue, A.BooksOpeningAccumDep, A.BooksLastDepToDate,
            A.BooksLastClosingNV, A.BooksIsDepBlocked, A.BooksBlockReason,
            A.TaxBlockId, A.TaxCapitalizedCost,
            A.ExcludeFromQuickVerification, A.ExcludeFromComprehensiveVerification,
            A.LastVerifiedOn, A.LastVerifiedById,
            A.IsDeleted, A.DeletedReasonId, A.DeletedOn, A.DeletedById,
            A.CreatedOn, A.CreatedById, A.UpdatedOn, A.UpdatedById
        FROM dbo.ASSET_REGISTER A
        INNER JOIN dbo.ASSET_DEPRECIATION_BOOKS_LINE L
            ON L.AssetId = A.AssetId
           AND L.RunId = @RunId;
    END

    UPDATE R
    SET
        R.Status = 3,
        R.RunById = @ActionById,
        R.RunOn = SYSUTCDATETIME(),
        R.UpdatedOn = SYSUTCDATETIME(),
        R.UpdatedById = @ActionById
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_RUNS
    (
        AuditAction, AuditTimestamp, AuditedById, RunId, BookCode, FinancialYear, PeriodStart, PeriodEnd,
        RunType, Status, TotalDepreciation, RunById, RunOn, CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT
        'U', SYSUTCDATETIME(), @ActionById, R.RunId, R.BookCode, R.FinancialYear, R.PeriodStart, R.PeriodEnd,
        R.RunType, R.Status, R.TotalDepreciation, R.RunById, R.RunOn, R.CreatedOn, R.CreatedById, R.UpdatedOn, R.UpdatedById
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    INSERT INTO dbo.AUDIT_ASSET_DEPRECIATION_RUNS
    (
        AuditAction, AuditTimestamp, AuditedById, RunId, BookCode, FinancialYear, PeriodStart, PeriodEnd,
        RunType, Status, TotalDepreciation, RunById, RunOn, CreatedOn, CreatedById, UpdatedOn, UpdatedById
    )
    SELECT
        'U', SYSUTCDATETIME(), @ActionById, R.RunId, R.BookCode, R.FinancialYear, R.PeriodStart, R.PeriodEnd,
        R.RunType, R.Status, R.TotalDepreciation, R.RunById, R.RunOn, R.CreatedOn, R.CreatedById, R.UpdatedOn, R.UpdatedById
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    COMMIT TRAN;

    SELECT
        RunId = R.RunId,
        Status = R.Status,
        StatusText = CASE R.Status WHEN 1 THEN 'Draft' WHEN 2 THEN 'Generated' WHEN 3 THEN 'Posted' WHEN 4 THEN 'Cancelled' ELSE CONCAT('Unknown(', R.Status, ')') END,
        TotalDepreciation = ISNULL(R.TotalDepreciation, 0),
        LineCount = CASE WHEN R.BookCode = 'BOOKS'
                         THEN (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE X WHERE X.RunId = R.RunId)
                         ELSE (SELECT COUNT(1) FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE X WHERE X.RunId = R.RunId)
                    END
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_RUN_RECALC_TOTAL]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_RUN_RECALC_TOTAL]
    @RunId INT,
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE R
    SET
        TotalDepreciation = CASE
            WHEN R.BookCode = 'BOOKS'
                THEN ISNULL((SELECT SUM(B.DepreciationExpense) FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B WHERE B.RunId = R.RunId), 0)
            ELSE ISNULL((SELECT SUM(T.TotalDepreciation) FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T WHERE T.RunId = R.RunId), 0)
        END,
        UpdatedOn = SYSUTCDATETIME(),
        UpdatedById = @UserId
    FROM dbo.ASSET_DEPRECIATION_RUNS R
    WHERE R.RunId = @RunId;

    SELECT *
    FROM dbo.VW_DEPRECIATION_RUNS
    WHERE RunId = @RunId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_DEPRECIATION_RUNS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_DEPRECIATION_RUNS_PAGE]
    @Search        nvarchar(200) = NULL,
    @BookCode      varchar(10) = NULL,
    @FinancialYear smallint = NULL,
    @Status        tinyint = NULL,
    @FromDate      date = NULL,
    @ToDate        date = NULL,
    @Page          int = 1,
    @PageSize      int = 10
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 SET @PageSize = 10;

    DECLARE @s nvarchar(200) = NULLIF(LTRIM(RTRIM(@Search)), '');
    DECLARE @b varchar(10) = NULLIF(UPPER(LTRIM(RTRIM(@BookCode))), '');

    ;WITH Q AS
    (
        SELECT
            V.*,
            TotalCount = COUNT(1) OVER (),
            rn = ROW_NUMBER() OVER (ORDER BY V.RunId DESC)
        FROM dbo.VW_DEPRECIATION_RUNS V
        WHERE
            (@b IS NULL OR V.BookCode = @b)
            AND (@FinancialYear IS NULL OR V.FinancialYear = @FinancialYear)
            AND (@Status IS NULL OR V.Status = @Status)
            AND (@FromDate IS NULL OR V.PeriodEnd >= @FromDate)
            AND (@ToDate IS NULL OR V.PeriodStart <= @ToDate)
            AND
            (
                @s IS NULL
                OR CONVERT(nvarchar(30), V.RunId) LIKE '%' + @s + '%'
                OR V.BookCode LIKE '%' + @s + '%'
                OR ISNULL(V.RunBy, '') LIKE '%' + @s + '%'
                OR ISNULL(V.CreatedBy, '') LIKE '%' + @s + '%'
                OR ISNULL(V.AuditedBy, '') LIKE '%' + @s + '%'
            )
    )
    SELECT
        *,
        RunTypeName = RunTypeText,
        StatusName = StatusText
    FROM Q
    WHERE rn BETWEEN ((@Page - 1) * @PageSize + 1) AND (@Page * @PageSize)
    ORDER BY rn;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_ENTITIES_DROPDOWN]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_ENTITIES_DROPDOWN]
(
    @EntityId INT,                          -- 1 Users, 2 Vendors, 3 Owners, 4 Custodians
    @EntityFilterId INT = NULL,             -- RoleId / OwnershipTypeId / CustodianTypeId (depends on entity)
    @Search NVARCHAR(200) = NULL,
    @IncludeInactive BIT = 0,

    @IncludeHeader BIT = 1,
    @HeaderId BIGINT = 0,
    @HeaderVal NVARCHAR(100) = N''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    -- USERS
    IF (@EntityId = 1)
    BEGIN
        ;WITH H AS
        (
            SELECT
                CAST(@HeaderId AS BIGINT) AS Id,
                CAST(@HeaderVal AS NVARCHAR(300)) AS [Text],
                CAST(NULL AS NVARCHAR(60)) AS Code,
                CAST(0 AS INT) AS SortOrder
            WHERE @IncludeHeader = 1
        )
        SELECT * FROM H
        UNION ALL
        SELECT 
            CAST(U.UserId AS BIGINT) AS Id,
            CAST(ISNULL(U.UserCode,'') + N' - ' + ISNULL(NULLIF(U.FullName,''), U.DisplayName) AS NVARCHAR(300)) AS Val,
            CAST(U.UserCode AS NVARCHAR(60)) AS Code,
            CAST(1 AS INT) AS SortOrder
        FROM dbo.MAS_USERS U
        WHERE (@IncludeInactive = 1 OR U.IsActive = 1)
          AND (@EntityFilterId IS NULL OR @EntityFilterId = 0 OR U.RoleId = @EntityFilterId)
          AND (
                @S IS NULL
                OR ISNULL(U.UserCode,'') LIKE N'%' + @S + N'%'
                OR ISNULL(U.FullName,'') LIKE N'%' + @S + N'%'
                OR ISNULL(U.DisplayName,'') LIKE N'%' + @S + N'%'
                OR ISNULL(U.Email,'') LIKE N'%' + @S + N'%'
              )
        ORDER BY SortOrder, [Text];
        RETURN;
    END

    -- VENDORS
    ELSE IF (@EntityId = 2)
    BEGIN
        ;WITH H AS
        (
            SELECT
                CAST(@HeaderId AS BIGINT) AS Id,
                CAST(@HeaderVal AS NVARCHAR(300)) AS [Text],
                CAST(NULL AS NVARCHAR(60)) AS Code,
                CAST(0 AS INT) AS SortOrder
            WHERE @IncludeHeader = 1
        )
        SELECT * FROM H
        UNION ALL
        SELECT 
            CAST(V.VendorId AS BIGINT) AS Id,
            CAST(ISNULL(V.VendorCode,'') + N' - ' + ISNULL(V.VendorName,'') AS NVARCHAR(300)) AS Val,
            CAST(V.VendorCode AS NVARCHAR(60)) AS Code,
            CAST(1 AS INT) AS SortOrder
        FROM dbo.MAS_VENDORS V
        WHERE (@IncludeInactive = 1 OR V.IsActive = 1)
          AND (
                @S IS NULL
                OR ISNULL(V.VendorCode,'') LIKE N'%' + @S + N'%'
                OR ISNULL(V.VendorName,'') LIKE N'%' + @S + N'%'
                OR ISNULL(V.Email,'') LIKE N'%' + @S + N'%'
                OR ISNULL(V.Mobile,'') LIKE N'%' + @S + N'%'
              )
        ORDER BY SortOrder, [Text];
        RETURN;
    END

    -- OWNERS
   ELSE IF (@EntityId = 3)
    BEGIN
        ;WITH H AS
        (
            SELECT
                CAST(@HeaderId AS BIGINT) AS Id,
                CAST(@HeaderVal AS NVARCHAR(300)) AS [Text],
                CAST(NULL AS NVARCHAR(60)) AS Code,
                CAST(0 AS INT) AS SortOrder
            WHERE @IncludeHeader = 1
        )
        SELECT * FROM H
        UNION ALL
        SELECT 
            CAST(O.OwnerId AS BIGINT) AS Id,
            CAST(ISNULL(O.OwnerCode,'') + N' - ' + ISNULL(O.OwnerName,'') AS NVARCHAR(300)) AS Val,
            CAST(O.OwnerCode AS NVARCHAR(60)) AS Code,
            CAST(1 AS INT) AS SortOrder
        FROM dbo.MAS_OWNERS O
        WHERE (@IncludeInactive = 1 OR O.IsActive = 1)
          AND (@EntityFilterId IS NULL OR @EntityFilterId = 0 OR O.OwnershipTypeId = @EntityFilterId)
          AND (
                @S IS NULL
                OR ISNULL(O.OwnerCode,'') LIKE N'%' + @S + N'%'
                OR ISNULL(O.OwnerName,'') LIKE N'%' + @S + N'%'
                OR ISNULL(O.Email,'') LIKE N'%' + @S + N'%'
                OR ISNULL(O.Mobile,'') LIKE N'%' + @S + N'%'
              )
        ORDER BY SortOrder, [Text];
        RETURN;
    END

    -- CUSTODIANS
    ELSE IF (@EntityId = 4)
    BEGIN
        ;WITH H AS
        (
            SELECT
                CAST(@HeaderId AS BIGINT) AS Id,
                CAST(@HeaderVal AS NVARCHAR(300)) AS [Text],
                CAST(NULL AS NVARCHAR(60)) AS Code,
                CAST(0 AS INT) AS SortOrder
            WHERE @IncludeHeader = 1
        )
        SELECT * FROM H
        UNION ALL
        SELECT 
            CAST(C.CustodianId AS BIGINT) AS Id,
            CAST(ISNULL(C.CustodianCode,'') + N' - ' + ISNULL(C.CustodianName,'') AS NVARCHAR(300)) AS Val,
            CAST(C.CustodianCode AS NVARCHAR(60)) AS Code,
            CAST(1 AS INT) AS SortOrder
        FROM dbo.MAS_CUSTODIANS C
        WHERE (@IncludeInactive = 1 OR C.IsActive = 1)
          AND (@EntityFilterId IS NULL OR @EntityFilterId = 0 OR C.CustodianTypeId = @EntityFilterId)
          AND (
                @S IS NULL
                OR ISNULL(C.CustodianCode,'') LIKE N'%' + @S + N'%'
                OR ISNULL(C.CustodianName,'') LIKE N'%' + @S + N'%'
                OR ISNULL(C.Email,'') LIKE N'%' + @S + N'%'
                OR ISNULL(C.Mobile,'') LIKE N'%' + @S + N'%'
              )
        ORDER BY SortOrder, [Text];
        RETURN;
    END
	ELSE IF (@EntityId = 5)
	BEGIN
		;WITH H AS
        (
            SELECT
                CAST(@HeaderId AS BIGINT) AS Id,
                CAST(@HeaderVal AS NVARCHAR(300)) AS [Text],
                CAST(NULL AS NVARCHAR(60)) AS Code,
                CAST(0 AS INT) AS SortOrder
            WHERE @IncludeHeader = 1
        )
        SELECT * FROM H
		UNION ALL
		SELECT
			CAST(GroupId AS INT) AS Id,
			CAST(GroupName AS NVARCHAR(200)) AS Val,
			CAST(NULL AS NVARCHAR(60)) AS Code,
                CAST(1 AS INT) AS SortOrder
		FROM dbo.LU_ASSET_GROUPS
		WHERE IsActive = 1
		ORDER BY SortOrder;

		RETURN;
	END
    -- Unknown EntityId => return only header (optional) or empty
    IF (@IncludeHeader = 1)
    BEGIN
        SELECT
            CAST(@HeaderId AS BIGINT) AS Id,
            CAST(@HeaderVal AS NVARCHAR(300)) AS [Text],
            CAST(NULL AS NVARCHAR(60)) AS Code,
            CAST(0 AS INT) AS SortOrder;
    END
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LOCATION_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_LOCATION_GET_BY_ID]
(
    @LocationId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        LocationId, LocationTypeId, ParentLocationId,
        LocationCode, LocationName, IsActive,
        LocaitonType, ParentLocationCode, ParentLocationName,
        LocationHierarchy
    FROM dbo.VW_LOCATIONS
    WHERE LocationId = @LocationId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LOCATION_HIERARCHY_REBUILD]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_LOCATION_HIERARCHY_REBUILD]
(
    @LocationId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Tree AS
    (
        SELECT
            L.LocationId,
            L.ParentLocationId,
            CAST(
                CASE
                    WHEN L.ParentLocationId IS NULL THEN L.LocationName
                    ELSE P.LocationHierarchy + N' > ' + L.LocationName
                END
            AS NVARCHAR(2000)) AS NewHierarchy
        FROM dbo.MAS_LOCATIONS L
        LEFT JOIN dbo.MAS_LOCATIONS P ON P.LocationId = L.ParentLocationId
        WHERE L.LocationId = @LocationId

        UNION ALL

        -- Descendants: inherit from parent's newly computed hierarchy
        SELECT
            C.LocationId,
            C.ParentLocationId,
            CAST(T.NewHierarchy + N' > ' + C.LocationName AS NVARCHAR(2000)) AS NewHierarchy
        FROM dbo.MAS_LOCATIONS C
        INNER JOIN Tree T ON C.ParentLocationId = T.LocationId
    )
    UPDATE L
    SET LocationHierarchy = T.NewHierarchy
    FROM dbo.MAS_LOCATIONS L
    INNER JOIN Tree T ON L.LocationId = T.LocationId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LOCATION_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_LOCATION_MANAGE]
(
    @LocationId       INT,
    @LocationTypeId   INT,
    @ParentLocationId INT = NULL,     -- allow NULL (root)
    @LocationCode     VARCHAR(30),
    @LocationName     NVARCHAR(200),
    @IsActive         BIT,
    @ActionById       INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Now DATETIME = GETDATE();

    SET @LocationCode = NULLIF(LTRIM(RTRIM(@LocationCode)), '');
    SET @LocationName = NULLIF(LTRIM(RTRIM(@LocationName)), '');

    IF (@LocationCode IS NULL) THROW 53001, 'LocationCode is required.', 1;
    IF (@LocationName IS NULL) THROW 53002, 'LocationName is required.', 1;
    IF (@LocationTypeId IS NULL OR @LocationTypeId <= 0) THROW 53003, 'LocationTypeId is required.', 1;

    IF (@ParentLocationId IS NOT NULL AND @ParentLocationId <= 0) SET @ParentLocationId = NULL;

    IF (@ParentLocationId IS NOT NULL)
    BEGIN
        IF (@ParentLocationId = @LocationId) THROW 53004, 'ParentLocationId cannot be same as LocationId.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_LOCATIONS WHERE LocationId = @ParentLocationId)
            THROW 53005, 'Parent location not found.', 1;
    END

    IF EXISTS (SELECT 1 FROM dbo.MAS_LOCATIONS WHERE LocationCode = @LocationCode AND LocationId <> @LocationId)
        THROW 53007, 'LocationCode already exists.', 1;

    IF (@LocationId = 0)
    BEGIN
        INSERT INTO dbo.MAS_LOCATIONS
        (
            LocationTypeId, ParentLocationId, LocationCode, LocationName,
            IsActive
        )
        VALUES
        (
            @LocationTypeId, @ParentLocationId, @LocationCode, @LocationName,
            @IsActive
        );

        SET @LocationId = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_LOCATIONS WHERE LocationId = @LocationId)
            THROW 53008, 'Location not found.', 1;

        UPDATE dbo.MAS_LOCATIONS
        SET
            LocationTypeId   = @LocationTypeId,
            ParentLocationId = @ParentLocationId,
            LocationCode     = @LocationCode,
            LocationName     = @LocationName,
            IsActive         = @IsActive
        WHERE LocationId = @LocationId;
    END

    EXEC dbo.PRC_LOCATION_HIERARCHY_REBUILD @LocationId = @LocationId;

    EXEC dbo.PRC_LOCATION_GET_BY_ID @LocationId = @LocationId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LOCATION_PARENT_OPTIONS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_LOCATION_PARENT_OPTIONS]
(
    @ExcludeLocationId INT = NULL,
    @IncludeInactive   BIT = 1
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        LocationId AS [Value],
        LocationHierarchy AS [Text]
    FROM dbo.MAS_LOCATIONS
    WHERE
        (@IncludeInactive = 1 OR IsActive = 1)
        AND (@ExcludeLocationId IS NULL OR LocationId <> @ExcludeLocationId)
    ORDER BY LocationHierarchy;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LOCATIONS_DROPDOWN]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_LOCATIONS_DROPDOWN]
(
    @ParentLocationId INT = NULL,
    @LocationTypeId INT = NULL,
    @Search NVARCHAR(200) = NULL,
    @IncludeInactive BIT = 0,

    @IncludeHeader BIT = 1,
    @HeaderId BIGINT = 0,
    @HeaderVal NVARCHAR(100) = N''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH H AS
    (
        SELECT
            CAST(@HeaderId AS BIGINT) AS Id,
            CAST(@HeaderVal AS NVARCHAR(300)) AS Val,
            CAST(NULL AS NVARCHAR(60)) AS Code,
            CAST(0 AS INT) AS SortOrder
        WHERE @IncludeHeader = 1
    )
    SELECT * FROM H
    UNION ALL
    SELECT     CAST(L.LocationId AS BIGINT) AS Id,
        CAST(
            ISNULL(L.LocationCode,'') + N' - ' +
            ISNULL(NULLIF(L.LocationHierarchy,''), L.LocationName)
            AS NVARCHAR(300)
        ) AS Val,
        CAST(L.LocationCode AS NVARCHAR(60)) AS Code,
        CAST(1 AS INT) AS SortOrder
    FROM dbo.MAS_LOCATIONS L
    WHERE (@IncludeInactive = 1 OR L.IsActive = 1)
      AND (@ParentLocationId IS NULL OR L.ParentLocationId = @ParentLocationId)
      AND (@LocationTypeId IS NULL OR @LocationTypeId = 0 OR L.LocationTypeId = @LocationTypeId)
      AND (
            @S IS NULL
            OR ISNULL(L.LocationCode,'') LIKE N'%' + @S + N'%'
            OR ISNULL(L.LocationName,'') LIKE N'%' + @S + N'%'
            OR ISNULL(L.LocationHierarchy,'') LIKE N'%' + @S + N'%'
          )
    ORDER BY SortOrder, Val;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LOCATIONS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_LOCATIONS_PAGE]
(
    @Search          NVARCHAR(200) = NULL,
    @LocationTypeId  INT = NULL,
    @IncludeInactive BIT = 0,
    @Page            INT = 1,
    @PageSize        INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page IS NULL OR @Page < 1) SET @Page = 1;
    IF (@PageSize IS NULL OR @PageSize < 1) SET @PageSize = 10;
    IF (@PageSize > 200) SET @PageSize = 200;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            LocationId, LocationTypeId, ParentLocationId,
            LocationCode, LocationName, IsActive,
            LocaitonType, ParentLocationCode, ParentLocationName,
            LocationHierarchy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_LOCATIONS
        WHERE
            (@IncludeInactive = 1 OR IsActive = 1)
            AND (@LocationTypeId IS NULL OR @LocationTypeId = 0 OR LocationTypeId = @LocationTypeId)
            AND (
                ISNULL(LTRIM(RTRIM(@Search)), '') = ''
                OR LocationCode        LIKE '%' + @Search + '%'
                OR LocationName        LIKE '%' + @Search + '%'
                OR LocaitonType        LIKE '%' + @Search + '%'
                OR ParentLocationCode  LIKE '%' + @Search + '%'
                OR ParentLocationName  LIKE '%' + @Search + '%'
                OR LocationHierarchy   LIKE '%' + @Search + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY LocationHierarchy, LocationName
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LOOKUP_GET]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_LOOKUP_GET]
(
    @LUMasterId INT,
    @UiMode TINYINT = 0,              -- 0=Raw, 1=Select, 2=All, 3=None
    @HeaderText NVARCHAR(100) = NULL  -- e.g. 'Select Role', 'All Roles'
)
AS
BEGIN
    SET NOCOUNT ON;
    IF @LUMasterId IS NULL OR @LUMasterId <= 0
    BEGIN
        SELECT CAST(0 AS INT) AS Value, CAST('' AS NVARCHAR(150)) AS Text, CAST(0 AS INT) AS SortOrder
        WHERE 1 = 0;
        RETURN;
    END

    ;WITH DataRows AS
    (
        SELECT
            Value     = d.LUID,
            [Text]    = d.LUDesc,
            SortOrder = ISNULL(d.SortOrder, 999999)
        FROM dbo.LU_DETAILS d
        WHERE d.LUMasterID = @LUMasterId
          AND NOT (@LUMasterId = 9 AND d.LUID = 77)
    ),
    HeaderRow AS
    (
        SELECT
            Value     = 0,
            [Text]    =
                CASE @UiMode
                    WHEN 1 THEN ISNULL(@HeaderText, N'Select')
                    WHEN 2 THEN ISNULL(@HeaderText, N'All')
                    WHEN 3 THEN ISNULL(@HeaderText, N'None')
                    ELSE NULL
                END,
            SortOrder = -999999
        WHERE @UiMode IN (1,2,3)
    )
    SELECT Value, [Text], SortOrder
    FROM HeaderRow
    WHERE [Text] IS NOT NULL

    UNION ALL

    SELECT Value, [Text], SortOrder
    FROM DataRows

    ORDER BY SortOrder, [Text];
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_LU_AUDIT_STATUS_RESOLVE_FOUND]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_LU_AUDIT_STATUS_RESOLVE_FOUND]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1) LUID
    FROM dbo.LU_DETAILS
    WHERE LUMasterID = 9
    ORDER BY
        CASE
            WHEN LUDesc LIKE '%Verif%' THEN 1
            WHEN LUDesc LIKE '%Found%' THEN 2
            WHEN LUDesc LIKE '%OK%' THEN 3
            ELSE 4
        END,
        SortOrder;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_OWNERSHIP_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_OWNERSHIP_GET_BY_ID]
(
    @OwnerId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        OwnerId,
        OwnerCode,
        OwnerName,
        OwnershipTypeId,
        OwnersipType,
        Mobile,
        Phone,
        Email,
        IsActive,
        CONVERT(VARCHAR(10), CreatedOn, 103) + ' ' + CONVERT(VARCHAR(8), CreatedOn, 108) AS CreatedOn,
        CreatedById,
        CreatedBy,
        CONVERT(VARCHAR(10), UpdatedOn, 103) + ' ' + CONVERT(VARCHAR(8), UpdatedOn, 108) AS UpdatedOn,
        UpdatedBy
    FROM dbo.VW_OWNERSHIPS
    WHERE OwnerId = @OwnerId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_OWNERSHIP_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_OWNERSHIP_MANAGE]
(
    @OwnerId          INT,
    @OwnerCode        NVARCHAR(30),
    @OwnerName        NVARCHAR(150),
    @OwnershipTypeId  INT,
    @Mobile           VARCHAR(20)   = NULL,
    @Phone            VARCHAR(20)   = NULL,
    @Email            NVARCHAR(150) = NULL,
    @IsActive         BIT,
    @ActionById       INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Now DATETIME = GETDATE();

    SET @OwnerCode = NULLIF(LTRIM(RTRIM(@OwnerCode)), '');
    SET @OwnerName = NULLIF(LTRIM(RTRIM(@OwnerName)), '');
    SET @Email     = NULLIF(LTRIM(RTRIM(@Email)), '');
    SET @Mobile    = NULLIF(LTRIM(RTRIM(@Mobile)), '');
    SET @Phone     = NULLIF(LTRIM(RTRIM(@Phone)), '');

    IF (@OwnerCode IS NULL) THROW 52001, 'OwnerCode is required.', 1;
    IF (@OwnerName IS NULL) THROW 52002, 'OwnerName is required.', 1;
    IF (@OwnershipTypeId IS NULL OR @OwnershipTypeId <= 0) THROW 52003, 'Ownership Type is required.', 1;

    IF EXISTS (SELECT 1 FROM dbo.MAS_OWNERS WHERE OwnerCode = @OwnerCode AND OwnerId <> @OwnerId)
        THROW 52004, 'OwnerCode already exists.', 1;

    IF (@Email IS NOT NULL) AND EXISTS (SELECT 1 FROM dbo.MAS_OWNERS WHERE Email = @Email AND OwnerId <> @OwnerId)
        THROW 52005, 'Email already exists.', 1;

    IF (@OwnerId = 0)
    BEGIN
        INSERT INTO dbo.MAS_OWNERS
        (
            OwnerCode, OwnerName, OwnershipTypeId,
            Mobile, Phone, Email,
            IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        VALUES
        (
            @OwnerCode, @OwnerName, @OwnershipTypeId,
            @Mobile, @Phone, @Email,
            @IsActive, @Now, @ActionById, @Now, @ActionById
        );

        SET @OwnerId = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_OWNERS WHERE OwnerId = @OwnerId)
            THROW 52006, 'Ownership record not found.', 1;

        UPDATE dbo.MAS_OWNERS
        SET
            OwnerCode        = @OwnerCode,
            OwnerName        = @OwnerName,
            OwnershipTypeId  = @OwnershipTypeId,
            Mobile           = @Mobile,
            Phone            = @Phone,
            Email            = @Email,
            IsActive         = @IsActive,
            UpdatedOn        = @Now,
            UpdatedById      = @ActionById
        WHERE OwnerId = @OwnerId;
    END

    EXEC dbo.PRC_OWNERSHIP_GET_BY_ID @OwnerId = @OwnerId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_OWNERSHIPS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_OWNERSHIPS_PAGE]
(
    @Search           NVARCHAR(200) = NULL,
    @OwnershipTypeId  INT = NULL,        -- optional filter
    @IncludeInactive  BIT = 0,
    @Page             INT = 1,
    @PageSize         INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page IS NULL OR @Page < 1) SET @Page = 1;
    IF (@PageSize IS NULL OR @PageSize < 1) SET @PageSize = 10;
    IF (@PageSize > 200) SET @PageSize = 200;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            OwnerId,
            OwnerCode,
            OwnerName,
            OwnershipTypeId,
            OwnersipType,
            Mobile,
            Phone,
            Email,
            IsActive,
            CONVERT(VARCHAR(10), CreatedOn, 103) + ' ' + CONVERT(VARCHAR(8), CreatedOn, 108) AS CreatedOn,
            CreatedById,
            CreatedBy,
            CONVERT(VARCHAR(10), UpdatedOn, 103) + ' ' + CONVERT(VARCHAR(8), UpdatedOn, 108) AS UpdatedOn,
            UpdatedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_OWNERSHIPS
        WHERE
            (@IncludeInactive = 1 OR IsActive = 1)
            AND (@OwnershipTypeId IS NULL OR @OwnershipTypeId = 0 OR OwnershipTypeId = @OwnershipTypeId)
            AND
            (
                ISNULL(LTRIM(RTRIM(@Search)), '') = ''
                OR OwnerCode     LIKE '%' + @Search + '%'
                OR OwnerName     LIKE '%' + @Search + '%'
                OR Email         LIKE '%' + @Search + '%'
                OR Mobile        LIKE '%' + @Search + '%'
                OR Phone         LIKE '%' + @Search + '%'
                OR OwnersipType  LIKE '%' + @Search + '%'
            )
    )
    SELECT *
    FROM Q
    ORDER BY OwnerName
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_ASSET_BY_CUSTODIAN]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_ASSET_BY_CUSTODIAN]
    @CustodianId  INT = NULL,
    @LocationId   INT = NULL,
    @StatusId     INT = NULL,
    @Page         INT = 1,
    @PageSize     INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            AR.CustodianId,
            AR.CustodianCode,
            AR.CustodianName,
            AR.LocationName,
            COUNT(1) AS AssetCount,
            SUM(ISNULL(AR.GrossBookValue, 0)) AS TotalGrossBookValue,
            SUM(ISNULL(AR.BooksLastClosingNV, AR.GrossBookValue)) AS TotalClosingNetValue
        FROM dbo.VW_ASSET_REGISTER AR
        WHERE
            ISNULL(AR.IsDeleted, 0) = 0
            AND (@CustodianId IS NULL OR @CustodianId = 0 OR AR.CustodianId = @CustodianId)
            AND (@LocationId IS NULL OR @LocationId = 0 OR AR.CurrentLocationId = @LocationId)
            AND (@StatusId IS NULL OR @StatusId = 0 OR AR.CurrentStatusId = @StatusId)
        GROUP BY AR.CustodianId, AR.CustodianCode, AR.CustodianName, AR.LocationName
    )
    SELECT *, COUNT(1) OVER() AS TotalCount
    FROM Q
    ORDER BY CustodianName
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_ASSET_BY_LOCATION]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_ASSET_BY_LOCATION]
    @LocationId      INT = NULL,
    @AsOfDateFrom    DATE = NULL,
    @AsOfDateTo      DATE = NULL,
    @AssetGroupId    INT = NULL,
    @StatusId        INT = NULL,
    @Page            INT = 1,
    @PageSize        INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            A.LocationId,
            L.LocationCode,
            L.LocationName,
            L.LocationHierarchy AS LocationHierarchy,
            COUNT(1) AS AssetCount,
            SUM(ISNULL(A.GrossBookValue, 0)) AS TotalGrossBookValue,
            SUM(ISNULL(A.BooksLastClosingNV, A.GrossBookValue)) AS TotalClosingNetValue
        FROM dbo.ASSET_REGISTER A
        LEFT JOIN dbo.MAS_LOCATIONS L ON L.LocationId = A.LocationId
        WHERE
            ISNULL(A.IsDeleted, 0) = 0
            AND (@LocationId IS NULL OR @LocationId = 0 OR A.LocationId = @LocationId)
            AND (@AssetGroupId IS NULL OR @AssetGroupId = 0 OR A.AssetGroupId = @AssetGroupId)
            AND (@StatusId IS NULL OR @StatusId = 0 OR A.StatusId = @StatusId)
            AND (@AsOfDateFrom IS NULL OR A.CreatedOn >= CAST(@AsOfDateFrom AS DATETIME2(0)))
            AND (@AsOfDateTo IS NULL OR A.CreatedOn < DATEADD(DAY, 1, CAST(@AsOfDateTo AS DATETIME2(0))))
        GROUP BY A.LocationId, L.LocationCode, L.LocationName, L.LocationHierarchy
    )
    SELECT *, COUNT(1) OVER() AS TotalCount
    FROM Q
    ORDER BY LocationName
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_ASSET_BY_VENDOR]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_ASSET_BY_VENDOR]
    @VendorId          INT = NULL,
    @PurchaseDateFrom  DATE = NULL,
    @PurchaseDateTo    DATE = NULL,
    @Page              INT = 1,
    @PageSize          INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH F AS
    (
        SELECT
            A.AssetId,
            A.AssetCode,
            A.AssetName,
            A.AssetParentHierarchy AS AssetHierarchy,
            A.AssetGroupId,
            AG.GroupName AS AssetGroup,
            A.AssetTypeId,
            AT.LUDesc AS AssetType,
            A.StatusId AS CurrentStatusId,
            ST.LUDesc AS AlertStatus,
            A.LocationId AS CurrentLocationId,
            L.LocationName AS [Location],
            A.VendorId,
            V.VendorName,
            A.OwnerId,
            O.OwnerName,
            A.CustodianId,
            C.CustodianName,
            A.IsDeleted,
            DR.LUDesc AS DeletedReason
        FROM dbo.ASSET_REGISTER A
        LEFT JOIN dbo.LU_ASSET_GROUPS AG ON AG.GroupId = A.AssetGroupId
        LEFT JOIN dbo.LU_DETAILS AT ON AT.LUID = A.AssetTypeId
        LEFT JOIN dbo.LU_DETAILS ST ON ST.LUID = A.StatusId
        LEFT JOIN dbo.MAS_LOCATIONS L ON L.LocationId = A.LocationId
        LEFT JOIN dbo.MAS_VENDORS V ON V.VendorId = A.VendorId
        LEFT JOIN dbo.MAS_OWNERS O ON O.OwnerId = A.OwnerId
        LEFT JOIN dbo.MAS_CUSTODIANS C ON C.CustodianId = A.CustodianId
        LEFT JOIN dbo.LU_DETAILS DR ON DR.LUID = A.DeletedReasonId
        WHERE
            ISNULL(A.IsDeleted, 0) = 0
            AND (@VendorId IS NULL OR @VendorId = 0 OR A.VendorId = @VendorId)
            AND (@PurchaseDateFrom IS NULL OR A.PurchaseDate >= @PurchaseDateFrom)
            AND (@PurchaseDateTo IS NULL OR A.PurchaseDate <= @PurchaseDateTo)
    )
    SELECT *, COUNT(1) OVER() AS TotalCount
    FROM F
    ORDER BY AssetId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_ASSET_MOVEMENT_HISTORY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_RPT_ASSET_MOVEMENT_HISTORY]
    @AssetId         BIGINT = NULL,
    @AssetCode       NVARCHAR(50) = NULL,
    @FromLocationId  INT = NULL,
    @ToLocationId    INT = NULL,
    @MovementTypeId  INT = NULL,
    @DateFrom        DATE = NULL,
    @DateTo          DATE = NULL,
    @Page            INT = 1,
    @PageSize        INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            M.MovementId,
            M.AssetId,
            M.AssetCode,
            M.AssetName,
            M.MovementType,
            M.MovementReason,
            M.MovedOn,
            M.FromLocation,
            M.ToLocation,
            M.FromCustodian,
            M.ToCustodian,
            M.RefNo,
            M.Remarks,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_MOVEMENTS M
        WHERE
            (@AssetId IS NULL OR @AssetId = 0 OR M.AssetId = @AssetId)
            AND (@AssetCode IS NULL OR LTRIM(RTRIM(@AssetCode)) = '' OR M.AssetCode LIKE '%' + @AssetCode + '%')
            AND (@FromLocationId IS NULL OR @FromLocationId = 0 OR M.FromLocationId = @FromLocationId)
            AND (@ToLocationId IS NULL OR @ToLocationId = 0 OR M.ToLocationId = @ToLocationId)
            AND (@MovementTypeId IS NULL OR @MovementTypeId = 0 OR M.MovementTypeId = @MovementTypeId)
            AND (@DateFrom IS NULL OR CAST(M.MovedOn AS DATE) >= @DateFrom)
            AND (@DateTo IS NULL OR CAST(M.MovedOn AS DATE) <= @DateTo)
    )
    SELECT *
    FROM Q
    ORDER BY MovedOn DESC, MovementId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_DEPRECIATION_RUN_DETAIL]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_DEPRECIATION_RUN_DETAIL]
    @RunId      BIGINT = NULL,
    @Search     NVARCHAR(200) = NULL,
    @Page       INT = 1,
    @PageSize   INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    DECLARE @S NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH Q AS
    (
        SELECT
            EntryId = B.EntryId,
            RunId = B.RunId,
            AssetId = B.AssetId,
            A.AssetCode,
            A.AssetName,
            DepreciationMethod = COALESCE(D.LUDesc, B.MethodCode),
            DepreciationRateAnnual = B.RateAnnual,
            OpeningNetValueAsOfDate = CAST(B.StartDateUsed AS date),
            B.OpeningNetValue,
            B.DepreciationExpense,
            ClosingNetValueAsOfDate = CAST(B.EndDateUsed AS date),
            B.ClosingNetValue
        FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
        INNER JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = B.RunId
        LEFT JOIN dbo.ASSET_REGISTER A ON A.AssetId = B.AssetId
        LEFT JOIN dbo.LU_DETAILS D ON D.LUMasterID = 6 AND D.LUID = TRY_CONVERT(int, B.MethodCode)
        WHERE (@RunId IS NULL OR @RunId = 0 OR B.RunId = @RunId)
          AND (
                @S IS NULL
                OR ISNULL(A.AssetCode, '') LIKE '%' + @S + '%'
                OR ISNULL(A.AssetName, '') LIKE '%' + @S + '%'
                OR ISNULL(D.LUDesc, '') LIKE '%' + @S + '%'
              )

        UNION ALL

        SELECT
            EntryId = T.BlockEntryId,
            RunId = T.RunId,
            AssetId = CAST(0 AS bigint),
            AssetCode = TB.BlockCode,
            AssetName = TB.BlockName,
            DepreciationMethod = CAST('TAX BLOCK' AS nvarchar(100)),
            DepreciationRateAnnual = TB.RateAnnual,
            OpeningNetValueAsOfDate = CAST(R.PeriodStart AS date),
            OpeningNetValue = T.OpeningWDV,
            DepreciationExpense = T.TotalDepreciation,
            ClosingNetValueAsOfDate = CAST(R.PeriodEnd AS date),
            ClosingNetValue = T.ClosingWDV
        FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T
        INNER JOIN dbo.ASSET_DEPRECIATION_RUNS R ON R.RunId = T.RunId
        LEFT JOIN dbo.MAS_TAX_BLOCK TB ON TB.TaxBlockId = T.TaxBlockId
        WHERE (@RunId IS NULL OR @RunId = 0 OR T.RunId = @RunId)
          AND (
                @S IS NULL
                OR ISNULL(TB.BlockCode, '') LIKE '%' + @S + '%'
                OR ISNULL(TB.BlockName, '') LIKE '%' + @S + '%'
              )
    )
    SELECT
        EntryId,
        RunId,
        AssetId,
        AssetCode,
        AssetName,
        DepreciationMethod,
        DepreciationRateAnnual,
        OpeningNetValueAsOfDate,
        OpeningNetValue,
        DepreciationExpense,
        ClosingNetValueAsOfDate,
        ClosingNetValue,
        TotalCount = COUNT(1) OVER()
    FROM Q
    ORDER BY RunId DESC, EntryId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_DEPRECIATION_RUN_DUE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_DEPRECIATION_RUN_DUE]
    @AsOfDate DATE = NULL,
    @AssetGroupId INT = NULL,
    @StatusFilter VARCHAR(20) = 'ALL',
    @Page INT = 1,
    @PageSize INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @AsOfDate IS NULL SET @AsOfDate = CAST(GETDATE() AS DATE);
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH B AS
    (
        SELECT
            A.AssetId,
            A.AssetCode,
            A.AssetName,
            A.AssetParentHierarchy AS AssetHierarchy,
            AG.GroupName AS AssetGroup,
            AT.LUDesc AS AssetType,
            ST.LUDesc AS CurrentStatus,
            L.LocationCode,
            L.LocationName AS CurrentLocation,
            CAST(30 AS INT) AS DepreciationRunFrequency,
            DATEADD(DAY, 30, CAST(COALESCE(A.BooksLastDepToDate, A.ReadyToUseDate, A.PutToUseDate, A.PurchaseDate) AS DATE)) AS NextDepreciationRunDate,
            CAST(A.BooksLastDepToDate AS DATETIME) AS LastDepreciationRunDate,
            A.GrossBookValue,
            COALESCE(A.BooksLastClosingNV, A.GrossBookValue) AS ClosingNetValue,
            V.VendorName,
            O.OwnerName,
            C.CustodianName
        FROM dbo.ASSET_REGISTER A
        LEFT JOIN dbo.LU_ASSET_GROUPS AG ON AG.GroupId = A.AssetGroupId
        LEFT JOIN dbo.LU_DETAILS AT ON AT.LUID = A.AssetTypeId
        LEFT JOIN dbo.LU_DETAILS ST ON ST.LUID = A.StatusId
        LEFT JOIN dbo.MAS_LOCATIONS L ON L.LocationId = A.LocationId
        LEFT JOIN dbo.MAS_VENDORS V ON V.VendorId = A.VendorId
        LEFT JOIN dbo.MAS_OWNERS O ON O.OwnerId = A.OwnerId
        LEFT JOIN dbo.MAS_CUSTODIANS C ON C.CustodianId = A.CustodianId
        WHERE ISNULL(A.IsDeleted, 0) = 0
          AND ISNULL(A.IsDepreciable, 0) = 1
          AND (@AssetGroupId IS NULL OR A.AssetGroupId = @AssetGroupId)
    )
    SELECT
        AssetId,
        AssetCode,
        AssetName,
        AssetHierarchy,
        AssetGroup,
        AssetType,
        CurrentStatus,
        LocationCode,
        CurrentLocation,
        DepreciationRunFrequency,
        NextDepreciationRunDate,
        DATEDIFF(DAY, @AsOfDate, NextDepreciationRunDate) AS DaysUntilDue,
        CASE
            WHEN NextDepreciationRunDate < @AsOfDate THEN 'OVERDUE'
            WHEN NextDepreciationRunDate <= DATEADD(DAY, 30, @AsOfDate) THEN 'DUE_SOON'
            ELSE 'UPCOMING'
        END AS DueStatus,
        LastDepreciationRunDate,
        CASE WHEN LastDepreciationRunDate IS NULL THEN NULL ELSE DATEDIFF(DAY, LastDepreciationRunDate, @AsOfDate) END AS DaysSinceLastRun,
        GrossBookValue,
        ClosingNetValue,
        VendorName,
        OwnerName,
        CustodianName,
        TotalCount = COUNT(1) OVER()
    FROM B
    WHERE
        @StatusFilter = 'ALL'
        OR (@StatusFilter = 'OVERDUE' AND NextDepreciationRunDate < @AsOfDate)
        OR (@StatusFilter = 'DUE_SOON' AND NextDepreciationRunDate BETWEEN @AsOfDate AND DATEADD(DAY, 30, @AsOfDate))
    ORDER BY
        CASE WHEN NextDepreciationRunDate < @AsOfDate THEN 1 ELSE 2 END,
        NextDepreciationRunDate,
        AssetCode
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_DEPRECIATION_SUMMARY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_DEPRECIATION_SUMMARY]
    @AssetGroupId   INT = NULL,
    @PeriodStart    DATE = NULL,
    @PeriodEnd      DATE = NULL,
    @Page           INT = 1,
    @PageSize       INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            R.RunId,
            AssetGroup = CASE
                            WHEN R.BookCode = 'BOOKS'
                                THEN COALESCE(CASE WHEN BL.DistinctGroups = 1 THEN BL.SingleGroup ELSE N'Mixed' END, N'Unknown')
                            ELSE N'TAX BLOCKS'
                         END,
            R.PeriodStart,
            R.PeriodEnd,
            TotalDepreciation = ISNULL(R.TotalDepreciation, 0),
            AssetCount = CAST(CASE WHEN R.BookCode = 'BOOKS' THEN ISNULL(BL.AssetCount, 0) ELSE ISNULL(TL.BlockCount, 0) END AS int)
        FROM dbo.ASSET_DEPRECIATION_RUNS R
        OUTER APPLY
        (
            SELECT
                AssetCount = COUNT_BIG(1),
                DistinctGroups = COUNT(DISTINCT ISNULL(CAST(AR.AssetGroupId AS nvarchar(20)), 'NULL')),
                SingleGroup = MAX(AG.GroupName)
            FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
            LEFT JOIN dbo.ASSET_REGISTER AR ON AR.AssetId = B.AssetId
            LEFT JOIN dbo.LU_ASSET_GROUPS AG ON AG.GroupId = AR.AssetGroupId
            WHERE B.RunId = R.RunId
        ) BL
        OUTER APPLY
        (
            SELECT BlockCount = COUNT_BIG(1)
            FROM dbo.ASSET_DEPRECIATION_TAX_BLOCK_LINE T
            WHERE T.RunId = R.RunId
        ) TL
        WHERE
            (@PeriodStart IS NULL OR R.PeriodEnd >= @PeriodStart)
            AND (@PeriodEnd IS NULL OR R.PeriodStart <= @PeriodEnd)
            AND (
                @AssetGroupId IS NULL
                OR @AssetGroupId = 0
                OR (
                    R.BookCode = 'BOOKS'
                    AND EXISTS
                    (
                        SELECT 1
                        FROM dbo.ASSET_DEPRECIATION_BOOKS_LINE B
                        INNER JOIN dbo.ASSET_REGISTER AR ON AR.AssetId = B.AssetId
                        WHERE B.RunId = R.RunId
                          AND AR.AssetGroupId = @AssetGroupId
                    )
                )
            )
    )
    SELECT *, COUNT(1) OVER() AS TotalCount
    FROM Q
    ORDER BY RunId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_FIXED_ASSET_REGISTER]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_FIXED_ASSET_REGISTER]
    @LocationId       INT = NULL,
    @AssetGroupId     INT = NULL,
    @AssetTypeId      INT = NULL,
    @StatusId         INT = NULL,
    @AsOfDateFrom     DATE = NULL,
    @AsOfDateTo       DATE = NULL,
    @CustodianId      INT = NULL,
    @OwnerId          INT = NULL,
    @ShowOnlyDeleted  BIT = 0,
    @Page             INT = 1,
    @PageSize         INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH F AS
    (
        SELECT
            A.AssetId,
            A.AssetCode,
            A.AssetName,
            A.AssetParentHierarchy AS AssetHierarchy,
            A.AssetGroupId,
            AG.GroupName AS AssetGroup,
            A.AssetTypeId,
            AT.LUDesc AS AssetType,
            A.StatusId AS CurrentStatusId,
            ST.LUDesc AS AlertStatus,
            A.LocationId AS CurrentLocationId,
            L.LocationName AS [Location],
            A.VendorId,
            V.VendorName,
            A.OwnerId,
            O.OwnerName,
            A.CustodianId,
            C.CustodianName,
            A.IsDeleted,
            DR.LUDesc AS DeletedReason,
            A.CreatedOn
        FROM dbo.ASSET_REGISTER A
        LEFT JOIN dbo.LU_ASSET_GROUPS AG ON AG.GroupId = A.AssetGroupId
        LEFT JOIN dbo.LU_DETAILS AT ON AT.LUID = A.AssetTypeId
        LEFT JOIN dbo.LU_DETAILS ST ON ST.LUID = A.StatusId
        LEFT JOIN dbo.MAS_LOCATIONS L ON L.LocationId = A.LocationId
        LEFT JOIN dbo.MAS_VENDORS V ON V.VendorId = A.VendorId
        LEFT JOIN dbo.MAS_OWNERS O ON O.OwnerId = A.OwnerId
        LEFT JOIN dbo.MAS_CUSTODIANS C ON C.CustodianId = A.CustodianId
        LEFT JOIN dbo.LU_DETAILS DR ON DR.LUID = A.DeletedReasonId
        WHERE
            ((@ShowOnlyDeleted = 1 AND ISNULL(A.IsDeleted, 0) = 1)
             OR (@ShowOnlyDeleted = 0 AND ISNULL(A.IsDeleted, 0) = 0))
            AND (@LocationId IS NULL OR @LocationId = 0 OR A.LocationId = @LocationId)
            AND (@AssetGroupId IS NULL OR @AssetGroupId = 0 OR A.AssetGroupId = @AssetGroupId)
            AND (@AssetTypeId IS NULL OR @AssetTypeId = 0 OR A.AssetTypeId = @AssetTypeId)
            AND (@StatusId IS NULL OR @StatusId = 0 OR A.StatusId = @StatusId)
            AND (@CustodianId IS NULL OR @CustodianId = 0 OR A.CustodianId = @CustodianId)
            AND (@OwnerId IS NULL OR @OwnerId = 0 OR A.OwnerId = @OwnerId)
            AND (@AsOfDateFrom IS NULL OR A.CreatedOn >= CAST(@AsOfDateFrom AS DATETIME2(0)))
            AND (@AsOfDateTo IS NULL OR A.CreatedOn < DATEADD(DAY, 1, CAST(@AsOfDateTo AS DATETIME2(0))))
    )
    SELECT *, COUNT(1) OVER() AS TotalCount
    FROM F
    ORDER BY AssetId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_UNREGISTERED_ASSETS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_UNREGISTERED_ASSETS]
    @LocationId          INT = NULL,
    @ReportStatusId      SMALLINT = NULL,
    @ResolutionStatusId  SMALLINT = NULL,
    @ReportedDateFrom    DATE = NULL,
    @ReportedDateTo      DATE = NULL,
    @Page                INT = 1,
    @PageSize            INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH Q AS
    (
        SELECT
            V.ReportId,
            V.LocationName,
            V.ObservedName,
            V.ObservedDescription,
            V.ReportStatus,
            V.ResolutionStatus,
            V.ReportedOn,
            V.ReportedBy,
            V.ResolvedOn,
            V.ResolvedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_ASSET_UNREGISTERED_REPORTS V
        WHERE
            (@LocationId IS NULL OR @LocationId = 0 OR V.LocationId = @LocationId)
            AND (@ReportStatusId IS NULL OR @ReportStatusId = 0 OR V.ReportStatusId = @ReportStatusId)
            AND (@ResolutionStatusId IS NULL OR @ResolutionStatusId = 0 OR V.ResolutionStatusId = @ResolutionStatusId)
            AND (@ReportedDateFrom IS NULL OR CAST(V.ReportedOn AS DATE) >= @ReportedDateFrom)
            AND (@ReportedDateTo IS NULL OR CAST(V.ReportedOn AS DATE) <= @ReportedDateTo)
    )
    SELECT ReportId, LocationName, ObservedName, ObservedDescription, ReportStatus, ResolutionStatus,
           ReportedOn, ReportedBy, ResolvedOn, ResolvedBy, TotalCount
    FROM Q
    ORDER BY ReportId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_VERIFICATION_DRIVE_DUE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_RPT_VERIFICATION_DRIVE_DUE]
    @AsOfDate DATE = NULL,
    @LocationId INT = NULL,
    @AssetGroupId INT = NULL,
    @StatusFilter VARCHAR(20) = 'ALL',
    @Page INT = 1,
    @PageSize INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @AsOfDate IS NULL SET @AsOfDate = CAST(GETDATE() AS DATE);
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH B AS
    (
        SELECT
            A.AssetId,
            A.AssetCode,
            A.AssetName,
            A.AssetParentHierarchy AS AssetHierarchy,
            AG.GroupName AS AssetGroup,
            AT.LUDesc AS AssetType,
            ST.LUDesc AS CurrentStatus,
            L.LocationCode,
            L.LocationName AS CurrentLocation,
            CAST(90 AS INT) AS VerificationDriveFrequency,
            DATEADD(DAY, 90, CAST(COALESCE(A.LastVerifiedOn, A.ReadyToUseDate, A.PurchaseDate) AS DATE)) AS NextVerificationDriveDate,
            CAST(A.LastVerifiedOn AS DATETIME) AS LastVerifiedOn,
            A.LastVerifiedById,
            UV.FullName AS LastVerifiedBy,
            A.GrossBookValue,
            COALESCE(A.BooksLastClosingNV, A.GrossBookValue) AS ClosingNetValue,
            V.VendorName,
            O.OwnerName,
            C.CustodianName
        FROM dbo.ASSET_REGISTER A
        LEFT JOIN dbo.LU_ASSET_GROUPS AG ON AG.GroupId = A.AssetGroupId
        LEFT JOIN dbo.LU_DETAILS AT ON AT.LUID = A.AssetTypeId
        LEFT JOIN dbo.LU_DETAILS ST ON ST.LUID = A.StatusId
        LEFT JOIN dbo.MAS_LOCATIONS L ON L.LocationId = A.LocationId
        LEFT JOIN dbo.MAS_USERS UV ON UV.UserId = A.LastVerifiedById
        LEFT JOIN dbo.MAS_VENDORS V ON V.VendorId = A.VendorId
        LEFT JOIN dbo.MAS_OWNERS O ON O.OwnerId = A.OwnerId
        LEFT JOIN dbo.MAS_CUSTODIANS C ON C.CustodianId = A.CustodianId
        WHERE ISNULL(A.IsDeleted, 0) = 0
          AND ISNULL(A.ExcludeFromComprehensiveVerification, 0) = 0
          AND (@LocationId IS NULL OR A.LocationId = @LocationId)
          AND (@AssetGroupId IS NULL OR A.AssetGroupId = @AssetGroupId)
    )
    SELECT
        AssetId,
        AssetCode,
        AssetName,
        AssetHierarchy,
        AssetGroup,
        AssetType,
        CurrentStatus,
        LocationCode,
        CurrentLocation,
        VerificationDriveFrequency,
        NextVerificationDriveDate,
        DATEDIFF(DAY, @AsOfDate, NextVerificationDriveDate) AS DaysUntilDue,
        CASE
            WHEN NextVerificationDriveDate < @AsOfDate THEN 'OVERDUE'
            WHEN NextVerificationDriveDate <= DATEADD(DAY, 30, @AsOfDate) THEN 'DUE_SOON'
            ELSE 'UPCOMING'
        END AS DueStatus,
        LastVerifiedOn,
        LastVerifiedById,
        LastVerifiedBy,
        CASE WHEN LastVerifiedOn IS NULL THEN NULL ELSE DATEDIFF(DAY, LastVerifiedOn, @AsOfDate) END AS DaysSinceLastVerification,
        GrossBookValue,
        ClosingNetValue,
        VendorName,
        OwnerName,
        CustodianName,
        TotalCount = COUNT(1) OVER()
    FROM B
    WHERE
        @StatusFilter = 'ALL'
        OR (@StatusFilter = 'OVERDUE' AND NextVerificationDriveDate < @AsOfDate)
        OR (@StatusFilter = 'DUE_SOON' AND NextVerificationDriveDate BETWEEN @AsOfDate AND DATEADD(DAY, 30, @AsOfDate))
    ORDER BY
        CASE WHEN NextVerificationDriveDate < @AsOfDate THEN 1 ELSE 2 END,
        NextVerificationDriveDate,
        AssetCode
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_RPT_VERIFICATION_SUMMARY]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_RPT_VERIFICATION_SUMMARY]
    @DriveId       INT = NULL,
    @LocationId    INT = NULL,
    @DriveStatusId INT = NULL,
    @DateFrom      DATE = NULL,
    @DateTo        DATE = NULL,
    @Page          INT = 1,
    @PageSize      INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    IF @Page < 1 SET @Page = 1;
    IF @PageSize < 1 OR @PageSize > 500 SET @PageSize = 25;
    DECLARE @Offset INT = (@Page - 1) * @PageSize;
    DECLARE @StatusId INT = NULLIF(@DriveStatusId, 0);

    ;WITH LineAgg AS
    (
        SELECT
            Ln.DriveId,
            TotalLines = COUNT(1),
            VerifiedCount = SUM(CASE WHEN Ln.AuditedOn IS NOT NULL THEN 1 ELSE 0 END),
            DistinctLocationCount = COUNT(DISTINCT CASE WHEN Ln.ExpectedLocationId IS NOT NULL THEN Ln.ExpectedLocationId END),
            SingleLocationName = MAX(Loc.LocationName),
            HasRequestedLocation = MAX(CASE WHEN @LocationId IS NULL OR @LocationId = 0 OR Ln.ExpectedLocationId = @LocationId THEN 1 ELSE 0 END)
        FROM dbo.ASSET_VERIFICATION_LINES Ln
        LEFT JOIN dbo.MAS_LOCATIONS Loc ON Loc.LocationId = Ln.ExpectedLocationId
        GROUP BY Ln.DriveId
    ),
    S AS
    (
        SELECT
            V.DriveId,
            V.DriveName,
            LocationName =
                CASE
                    WHEN ISNULL(A.DistinctLocationCount, 0) = 0 THEN NULL
                    WHEN A.DistinctLocationCount = 1 THEN A.SingleLocationName
                    ELSE N'Multiple'
                END,
            DriveStatusId = COALESCE(DS.LUDesc, CONVERT(VARCHAR(20), V.DriveStatusId)),
            V.VerificationStartDate,
            V.VerificationEndDate,
            TotalLines = ISNULL(A.TotalLines, 0),
            VerifiedCount = ISNULL(A.VerifiedCount, 0)
        FROM dbo.ASSET_VERIFICATION_DRIVE V
        LEFT JOIN LineAgg A ON A.DriveId = V.DriveId
        LEFT JOIN dbo.LU_DETAILS DS
            ON DS.LUMasterID = 22
           AND DS.LUID = V.DriveStatusId
        WHERE
            (@DriveId IS NULL OR @DriveId = 0 OR V.DriveId = @DriveId)
            AND (@StatusId IS NULL OR V.DriveStatusId = @StatusId)
            AND (@DateFrom IS NULL OR V.VerificationStartDate >= @DateFrom)
            AND (@DateTo IS NULL OR V.VerificationEndDate <= @DateTo)
            AND (@LocationId IS NULL OR @LocationId = 0 OR ISNULL(A.HasRequestedLocation, 0) = 1)
    )
    SELECT
        DriveId,
        DriveName,
        LocationName,
        DriveStatusId,
        VerificationStartDate,
        VerificationEndDate,
        TotalLines,
        VerifiedCount,
        COUNT(1) OVER() AS TotalCount
    FROM S
    ORDER BY DriveId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_TAX_BLOCK_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_TAX_BLOCK_GET_BY_ID]
(
    @TaxBlockId INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM dbo.MAS_TAX_BLOCK
    WHERE TaxBlockId = @TaxBlockId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_TAX_BLOCK_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_TAX_BLOCK_MANAGE]
    @TaxBlockId            INT = 0,
    @BlockCode             VARCHAR(30),
    @BlockName             NVARCHAR(100),
    @RateAnnual            DECIMAL(9,6),
    @OpeningFinancialYear  SMALLINT = NULL,
    @OpeningAsOfDate       DATE = NULL,
    @OpeningWDV            DECIMAL(18,2) = NULL,
    @ActionById            INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @BlockCode = LTRIM(RTRIM(@BlockCode));
    SET @BlockName = LTRIM(RTRIM(@BlockName));

    IF (@BlockCode IS NULL OR @BlockCode = '')
        THROW 50010, 'Block Code is required.', 1;

    IF (@BlockName IS NULL OR @BlockName = '')
        THROW 50010, 'Block Name is required.', 1;

    IF (@RateAnnual <= 0)
        THROW 50010, 'Rate Annual must be greater than 0.', 1;

    IF (
        (@OpeningFinancialYear IS NULL AND @OpeningAsOfDate IS NULL AND @OpeningWDV IS NULL)
        OR
        (@OpeningFinancialYear IS NOT NULL AND @OpeningAsOfDate IS NOT NULL AND @OpeningWDV IS NOT NULL AND @OpeningWDV >= 0)
    )
    BEGIN
		SELECT 1
        -- valid
    END
    ELSE
    BEGIN
        THROW 50010, 'Opening Financial Year, Opening As-Of Date and Opening WDV must be provided together (WDV >= 0).', 1;
    END

    IF @TaxBlockId IS NULL OR @TaxBlockId <= 0
    BEGIN
        INSERT INTO dbo.MAS_TAX_BLOCK
        (
            BlockCode,
            BlockName,
            RateAnnual,
            OpeningFinancialYear,
            OpeningAsOfDate,
            OpeningWDV
        )
        VALUES
        (
            @BlockCode,
            @BlockName,
            @RateAnnual,
            @OpeningFinancialYear,
            @OpeningAsOfDate,
            @OpeningWDV
        );
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_TAX_BLOCK WHERE TaxBlockId = @TaxBlockId)
            THROW 50010, 'Tax Block not found.', 1;

        UPDATE dbo.MAS_TAX_BLOCK
        SET
            BlockCode = @BlockCode,
            BlockName = @BlockName,
            RateAnnual = @RateAnnual,
            OpeningFinancialYear = @OpeningFinancialYear,
            OpeningAsOfDate = @OpeningAsOfDate,
            OpeningWDV = @OpeningWDV
        WHERE TaxBlockId = @TaxBlockId;
    END

    SELECT
        t.TaxBlockId,
        t.BlockCode,
        t.BlockName,
        t.RateAnnual,
        t.OpeningFinancialYear,
        t.OpeningAsOfDate,
        t.OpeningWDV,
        CONVERT(VARCHAR(19), t.CreatedOn, 120) AS CreatedOn
    FROM dbo.MAS_TAX_BLOCK t
    WHERE t.TaxBlockId = COALESCE(NULLIF(@TaxBlockId, 0), SCOPE_IDENTITY());
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_TAX_BLOCKS_LIST]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_TAX_BLOCKS_LIST]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TaxBlockId, BlockCode, BlockName, RateAnnual, OpeningFinancialYear, OpeningAsOfDate, OpeningWDV, CreatedOn
    FROM dbo.MAS_TAX_BLOCK
    ORDER BY BlockCode;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_TAX_BLOCKS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_TAX_BLOCKS_PAGE]
    @Search   NVARCHAR(200) = NULL,
    @Page     INT = 1,
    @PageSize INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    IF @Page <= 0 SET @Page = 1;
    IF @PageSize <= 0 SET @PageSize = 10;

    DECLARE @q NVARCHAR(200) = NULLIF(LTRIM(RTRIM(@Search)), '');

    ;WITH src AS
    (
        SELECT
            t.TaxBlockId,
            t.BlockCode,
            t.BlockName,
            t.RateAnnual,
            t.OpeningFinancialYear,
            t.OpeningAsOfDate,
            t.OpeningWDV,
            CONVERT(VARCHAR(19), t.CreatedOn, 120) AS CreatedOn
        FROM dbo.MAS_TAX_BLOCK t
        WHERE
            @q IS NULL
            OR t.BlockCode LIKE '%' + @q + '%'
            OR t.BlockName LIKE '%' + @q + '%'
    ),
    pg AS
    (
        SELECT
            s.*,
            COUNT(1) OVER() AS TotalCount,
            ROW_NUMBER() OVER(ORDER BY s.BlockCode ASC, s.TaxBlockId ASC) AS rn
        FROM src s
    )
    SELECT
        TaxBlockId,
        BlockCode,
        BlockName,
        RateAnnual,
        OpeningFinancialYear,
        OpeningAsOfDate,
        OpeningWDV,
        CreatedOn,
        TotalCount
    FROM pg
    WHERE rn BETWEEN ((@Page - 1) * @PageSize + 1) AND (@Page * @PageSize)
    ORDER BY rn;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_USER_DELETE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_USER_DELETE]
(
    @UserId int,
    @ActionById int
)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE USERS
    SET IsActive = 0,
        UpdatedOn = GETDATE(),
        UpdatedById = @ActionById
    WHERE UserId = @UserId;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
/****** Object:  StoredProcedure [dbo].[PRC_USER_EMAIL_EXISTS]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_USER_EMAIL_EXISTS]
    @Email NVARCHAR(150),
    @ExcludeUserId INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1) 1
    FROM dbo.MAS_USERS
    WHERE LTRIM(RTRIM(Email)) = LTRIM(RTRIM(@Email))
      AND UserId <> @ExcludeUserId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_USER_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_USER_GET_BY_ID]
(
    @UserId int
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  UserId, UserCode, FullName, DisplayName, RoleId, Role, Mobile, Phone, Email,
            IsActive,
            ActiveStatus,
            IsLoginAllowed,
            LoginAllowedStatus,
             CONVERT(varchar(10), CreatedOn, 103) + ' ' +  CONVERT(varchar(8),  CreatedOn, 108)  CreatedOn, CreatedById, CreatedBy,
             CONVERT(varchar(10), UpdatedOn, 103) + ' ' +  CONVERT(varchar(8),  UpdatedOn, 108)  UpdatedOn, UpdatedById, UpdatedBy
    FROM VW_USERS
    WHERE UserId = @UserId;
END;
GO
/****** Object:  StoredProcedure [dbo].[PRC_USER_LOGIN]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

    CREATE   PROCEDURE [dbo].[PRC_USER_LOGIN]
    (
        @UserCode   NVARCHAR(50),
        @Password   NVARCHAR(200),
        @ClientIp   NVARCHAR(45)  = NULL,
        @UserAgent  NVARCHAR(400) = NULL
    )
    AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @UserId INT = NULL;
        DECLARE @RoleId INT = NULL;
        DECLARE @FullName NVARCHAR(200) = NULL;

        SELECT TOP (1) @UserId = UserId, @FullName = FullName,@RoleId = RoleId
        FROM dbo.MAS_USERS
        WHERE UserCode = @UserCode
          AND ISNULL(IsActive, 1) = 1
          AND ISNULL(IsLoginAllowed, 1) = 1
          AND ISNULL([Password], '') = @Password;

        IF @UserId IS NULL
        BEGIN
            SELECT CAST(0 AS BIT) AS IsSuccess, CAST(NULL AS UNIQUEIDENTIFIER) AS SessionId, CAST(NULL AS INT) AS UserId,
                   @UserCode AS UserCode, CAST(NULL AS NVARCHAR(200)) AS FullName, N'Invalid user or password.' AS ErrorMessage;
            RETURN;
        END;

        DECLARE @SessionId UNIQUEIDENTIFIER = NEWID();
        INSERT dbo.USER_SESSIONS (SessionId, UserId, StartedOn, EndedOn, EndReason, ClientIp, UserAgent)
        VALUES (@SessionId, @UserId, SYSUTCDATETIME(), NULL, NULL, @ClientIp, @UserAgent);

        SELECT CAST(1 AS BIT) AS IsSuccess, @SessionId AS SessionId, @UserId AS UserId, @UserCode AS UserCode,@RoleId AS RoleId,
               @FullName AS FullName, CAST(NULL AS NVARCHAR(200)) AS ErrorMessage;
    END
    
GO
/****** Object:  StoredProcedure [dbo].[PRC_USER_LOGOUT]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_USER_LOGOUT]
(
    @SessionId UNIQUEIDENTIFIER,
    @EndReason NVARCHAR(50) = N'LOGOUT'
)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.USER_SESSIONS
    SET
        EndedOn = SYSUTCDATETIME(),
        EndReason = @EndReason
    WHERE SessionId = @SessionId
      AND EndedOn IS NULL;

    SELECT @@ROWCOUNT AS RowsAffected;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_USER_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

    CREATE   PROCEDURE [dbo].[PRC_USER_MANAGE]
    (
        @UserId int,
        @UserCode varchar(30),
        @DisplayName nvarchar(150),
        @FullName nvarchar(100),
        @Mobile varchar(20) = NULL,
        @Phone varchar(20) = NULL,
        @Email nvarchar(150) = NULL,
        @IsActive bit,
        @RoleId int,
        @Password varchar(50) = NULL,
        @IsLoginAllowed bit,
        @ActionById int
    )
    AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @Now DATETIME = GETDATE();
        DECLARE @ExistingUserId int;

        SET @UserCode = NULLIF(LTRIM(RTRIM(@UserCode)), '');
        SET @DisplayName = NULLIF(LTRIM(RTRIM(@DisplayName)), '');
        SET @FullName = NULLIF(LTRIM(RTRIM(@FullName)), '');
        SET @Mobile = NULLIF(LTRIM(RTRIM(@Mobile)), '');
        SET @Phone = NULLIF(LTRIM(RTRIM(@Phone)), '');
        SET @Email = NULLIF(LTRIM(RTRIM(@Email)), '');

        IF @UserCode IS NULL THROW 50010, 'User Code is required.', 1;
        IF @DisplayName IS NULL THROW 50010, 'Display Name is required.', 1;
        IF @FullName IS NULL THROW 50010, 'Full Name is required.', 1;
        IF @RoleId IS NULL OR @RoleId <= 0 THROW 50010, 'Role is required.', 1;
        IF @ActionById IS NULL OR @ActionById <= 0 THROW 50010, 'ActionById is required.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.LU_DETAILS WHERE LUID = @RoleId AND LUMasterId = 1)
            THROW 50010, 'Invalid Role selected.', 1;

        IF EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE UserCode = @UserCode AND UserId <> @UserId)
            THROW 50010, 'User Code already exists.', 1;

        IF @Email IS NOT NULL
           AND EXISTS (SELECT 1 FROM dbo.MAS_USERS WHERE LTRIM(RTRIM(Email)) = @Email AND UserId <> @UserId)
            THROW 50010, 'Email already exists.', 1;

        SELECT @ExistingUserId = UserId FROM dbo.MAS_USERS WHERE UserId = @UserId;

        IF @UserId = 0
        BEGIN
            IF NULLIF(LTRIM(RTRIM(ISNULL(@Password,''))), '') IS NULL
                THROW 50010, 'Password is required for new user.', 1;

            INSERT INTO dbo.MAS_USERS
            (
                UserCode, FullName, DisplayName, Mobile, Phone, Email,
                IsActive, RoleId, [Password], IsLoginAllowed,
                CreatedOn, CreatedById, UpdatedOn, UpdatedById
            )
            VALUES
            (
                @UserCode, @FullName, @DisplayName, @Mobile, @Phone, @Email,
                @IsActive, @RoleId, @Password, @IsLoginAllowed,
                @Now, @ActionById, @Now, @ActionById
            );
            SET @UserId = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            IF @ExistingUserId IS NULL
                THROW 50010, 'User not found.', 1;

            UPDATE dbo.MAS_USERS
            SET
                UserCode = @UserCode,
                FullName = @FullName,
                DisplayName = @DisplayName,
                Mobile = @Mobile,
                Phone = @Phone,
                Email = @Email,
                IsActive = @IsActive,
                RoleId = @RoleId,
                UpdatedOn = @Now,
                [Password] = CASE WHEN NULLIF(LTRIM(RTRIM(@Password)), '') IS NULL THEN [Password] ELSE @Password END,
                IsLoginAllowed = @IsLoginAllowed,
                UpdatedById = @ActionById
            WHERE UserId = @UserId;
        END

        SELECT UserId, UserCode, FullName, DisplayName, RoleId, Role, Mobile, Phone, Email,
               IsActive, (CASE IsActive WHEN 1 THEN 'Active' ELSE 'Inactive' END) AS ActiveStatus,
               IsLoginAllowed, (CASE IsLoginAllowed WHEN 1 THEN 'Active' ELSE 'Inactive' END) AS LoginAllowedStatus,
               CONVERT(varchar(10), CreatedOn, 103) + ' ' + CONVERT(varchar(8), CreatedOn, 108) AS CreatedOn, CreatedById, CreatedBy,
               CONVERT(varchar(10), UpdatedOn, 103) + ' ' + CONVERT(varchar(8), UpdatedOn, 108) AS UpdatedOn, UpdatedById, UpdatedBy
        FROM dbo.VW_USERS
        WHERE UserId = @UserId;
    END
    
GO
/****** Object:  StoredProcedure [dbo].[PRC_USER_SESSION_VALIDATE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

    CREATE   PROCEDURE [dbo].[PRC_USER_SESSION_VALIDATE]
    (
        @SessionId UNIQUEIDENTIFIER
    )
    AS
    BEGIN
        SET NOCOUNT ON;
        SELECT s.SessionId, u.UserId, u.UserCode, u.FullName, RoleId
        FROM dbo.USER_SESSIONS s
        INNER JOIN dbo.MAS_USERS u ON u.UserId = s.UserId
        WHERE s.SessionId = @SessionId
          AND s.EndedOn IS NULL
          AND ISNULL(u.IsActive, 1) = 1
          AND ISNULL(u.IsLoginAllowed, 1) = 1;
    END
    
GO
/****** Object:  StoredProcedure [dbo].[PRC_USERS_GET]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

    CREATE   PROCEDURE [dbo].[PRC_USERS_GET]
    (
        @Search          NVARCHAR(200) = NULL,
        @IncludeInactive BIT           = 0,
        @Page            INT           = 1,
        @PageSize        INT           = 10
    )
    AS
    BEGIN
        SET NOCOUNT ON;
        IF @Page IS NULL OR @Page < 1 SET @Page = 1;
        IF @PageSize IS NULL OR @PageSize < 1 SET @PageSize = 10;
        IF @PageSize > 200 SET @PageSize = 200;
        DECLARE @Offset INT = (@Page - 1) * @PageSize;

        ;WITH cteUsers AS
        (
            SELECT
                UserId, UserCode, FullName, DisplayName, Email, IsActive, RoleId, Role, IsLoginAllowed, Mobile, Phone,
                (CASE IsActive WHEN 1 THEN 'Active' ELSE 'Inactive' END) AS ActiveStatus,
                (CASE IsLoginAllowed WHEN 1 THEN 'Active' ELSE 'Inactive' END) AS LoginAllowedStatus,
                CreatedOn, CreatedById, CreatedBy, UpdatedOn, UpdatedById, UpdatedBy
            FROM dbo.VW_USERS
            WHERE (@IncludeInactive = 1 OR IsActive = 1)
              AND (@Search IS NULL OR LTRIM(RTRIM(@Search)) = ''
                  OR UserCode LIKE '%' + @Search + '%'
                  OR DisplayName LIKE '%' + @Search + '%'
                  OR FullName LIKE '%' + @Search + '%'
                  OR Email LIKE '%' + @Search + '%'
                  OR Role LIKE '%' + @Search + '%')
        )
        SELECT
            TotalCount = COUNT(1) OVER(),
            UserId, UserCode, FullName, DisplayName, Email, IsActive, RoleId, Role, IsLoginAllowed, Mobile, Phone,
            ActiveStatus, LoginAllowedStatus, CreatedOn, CreatedById, CreatedBy, UpdatedOn, UpdatedById, UpdatedBy
        FROM cteUsers
        ORDER BY UserId DESC
        OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
    END
    
GO
/****** Object:  StoredProcedure [dbo].[PRC_VENDOR_GET_BY_ID]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_VENDOR_GET_BY_ID]
(
    @VendorId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        VendorId,
        VendorCode,
        VendorName,
        Mobile,
        Phone,
        Email,
        Address,
        IsActive,
        CONVERT(VARCHAR(10), CreatedOn, 103) + ' ' + CONVERT(VARCHAR(8), CreatedOn, 108) AS CreatedOn,
        CreatedById,
        CreatedBy,
        CONVERT(VARCHAR(10), UpdatedOn, 103) + ' ' + CONVERT(VARCHAR(8), UpdatedOn, 108) AS UpdatedOn,
        UpdatedById,
        UpdatedBy
    FROM dbo.VW_VENDORS
    WHERE VendorId = @VendorId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_VENDOR_MANAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_VENDOR_MANAGE]
(
    @VendorId    INT,
    @VendorCode  NVARCHAR(30),
    @VendorName  NVARCHAR(200),
    @Mobile      NVARCHAR(30)  = NULL,
    @Phone       NVARCHAR(30)  = NULL,
    @Email       NVARCHAR(150) = NULL,
    @Address     NVARCHAR(400) = NULL,
    @IsActive    BIT,
    @ActionById  INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Now DATETIME = GETDATE();

    SET @VendorCode = NULLIF(LTRIM(RTRIM(@VendorCode)), '');
    SET @VendorName = NULLIF(LTRIM(RTRIM(@VendorName)), '');
    SET @Email      = NULLIF(LTRIM(RTRIM(@Email)), '');
    SET @Mobile     = NULLIF(LTRIM(RTRIM(@Mobile)), '');
    SET @Phone      = NULLIF(LTRIM(RTRIM(@Phone)), '');
    SET @Address    = NULLIF(LTRIM(RTRIM(@Address)), '');

    IF (@VendorCode IS NULL) THROW 50001, 'VendorCode is required.', 1;
    IF (@VendorName IS NULL) THROW 50002, 'VendorName is required.', 1;

    IF EXISTS (SELECT 1 FROM dbo.MAS_VENDORS WHERE VendorCode = @VendorCode AND VendorId <> @VendorId)
        THROW 50003, 'VendorCode already exists.', 1;

    IF (@Email IS NOT NULL) AND EXISTS (SELECT 1 FROM dbo.MAS_VENDORS WHERE Email = @Email AND VendorId <> @VendorId)
        THROW 50004, 'Email already exists.', 1;

    IF (@VendorId = 0)
    BEGIN
        INSERT INTO dbo.MAS_VENDORS
        (
            VendorCode, VendorName, Mobile, Phone, Email, Address,
            IsActive, CreatedOn, CreatedById, UpdatedOn, UpdatedById
        )
        VALUES
        (
            @VendorCode, @VendorName, @Mobile, @Phone, @Email, @Address,
            @IsActive, @Now, @ActionById, @Now, @ActionById
        );

        SET @VendorId = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.MAS_VENDORS WHERE VendorId = @VendorId)
            THROW 50005, 'Vendor not found.', 1;

        UPDATE dbo.MAS_VENDORS
        SET
            VendorCode  = @VendorCode,
            VendorName  = @VendorName,
            Mobile      = @Mobile,
            Phone       = @Phone,
            Email       = @Email,
            Address     = @Address,
            IsActive    = @IsActive,
            UpdatedOn   = @Now,
            UpdatedById = @ActionById
        WHERE VendorId = @VendorId;
    END

    EXEC dbo.PRC_VENDOR_GET_BY_ID @VendorId = @VendorId;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_VENDORS_PAGE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[PRC_VENDORS_PAGE]
(
    @Search          NVARCHAR(200) = NULL,
    @IncludeInactive BIT = 0,
    @Page            INT = 1,
    @PageSize        INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    IF (@Page IS NULL OR @Page < 1) SET @Page = 1;
    IF (@PageSize IS NULL OR @PageSize < 1) SET @PageSize = 10;

    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    ;WITH ctsVendors AS
    (
        SELECT
            VendorId,
            VendorCode,
            VendorName,
            Mobile,
            Phone,
            Email,
            Address,
            IsActive,
            CONVERT(VARCHAR(10), CreatedOn, 103) + ' ' + CONVERT(VARCHAR(8), CreatedOn, 108) AS CreatedOn,
            CreatedById,
            CreatedBy,
            CONVERT(VARCHAR(10), UpdatedOn, 103) + ' ' + CONVERT(VARCHAR(8), UpdatedOn, 108) AS UpdatedOn,
            UpdatedById,
            UpdatedBy,
            COUNT(1) OVER() AS TotalCount
        FROM dbo.VW_VENDORS
        WHERE
            (@IncludeInactive = 1 OR IsActive = 1)
            AND
            (
                ISNULL(LTRIM(RTRIM(@Search)), '') = ''
                OR VendorCode LIKE '%' + @Search + '%'
                OR VendorName LIKE '%' + @Search + '%'
                OR Email      LIKE '%' + @Search + '%'
                OR Mobile     LIKE '%' + @Search + '%'
                OR Phone      LIKE '%' + @Search + '%'
            )
    )
    SELECT *
    FROM ctsVendors
    ORDER BY VendorName
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_VERIFICATION_DRIVES_GET_ACTIVE]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_VERIFICATION_DRIVES_GET_ACTIVE]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        D.DriveId,
        D.DriveName,
        D.DriveStatusId,
        D.DriveTypeId,
        DT.LUDesc AS DriveType,
        -- Format verification period based on drive type
        CASE
            WHEN D.VerificationMonthId IS NOT NULL THEN 
                CONCAT(ISNULL(M.MonthName,''), ' ', D.VerificationYear)
            WHEN D.VerificationQarterId IS NOT NULL THEN 
                CONCAT('Q', D.VerificationQarterId, ' ', D.VerificationYear)
            WHEN D.VerificationDate IS NOT NULL THEN 
                CONVERT(varchar(11), CAST(D.VerificationDate AS date), 106)
            ELSE '-'
        END AS VerificationPeriod,
        AssetCount = ISNULL(C.AssetCount, 0),
        VerifiedCount = ISNULL(C.VerifiedCount, 0)
    FROM dbo.ASSET_VERIFICATION_DRIVE D
    LEFT JOIN dbo.LU_DETAILS DT ON DT.LUID = D.DriveTypeId
    LEFT JOIN dbo.LU_MONTHS M ON M.MonthId = D.VerificationMonthId
    OUTER APPLY
    (
        SELECT
            AssetCount = COUNT(1),
            VerifiedCount = SUM(CASE WHEN L.AuditedOn IS NOT NULL THEN 1 ELSE 0 END)
        FROM dbo.ASSET_VERIFICATION_LINES L
        WHERE L.DriveId = D.DriveId
    ) C
    WHERE D.DriveStatusId IN (175, 176)  -- Open or In Progress
    ORDER BY D.DriveId DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[PRC_VERIFICATION_LINE_GET_BY_DRIVE_ASSET]    Script Date: 24/03/2026 4:54:44 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PRC_VERIFICATION_LINE_GET_BY_DRIVE_ASSET]
    @DriveId INT,
    @AssetCode VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        L.LineId,
        L.DriveId,
        D.DriveStatusId,
        L.AssetId,
        A.AssetCode,
        A.AssetName,
        L.ExpectedStatusId,
        L.ExpectedLocationId,
        L.AuditStatusId,
        L.AuditedOn
    FROM dbo.ASSET_VERIFICATION_LINES L
    INNER JOIN dbo.ASSET_VERIFICATION_DRIVE D ON D.DriveId = L.DriveId
    INNER JOIN dbo.ASSET_REGISTER A ON A.AssetId = L.AssetId
    WHERE L.DriveId = @DriveId
      AND A.AssetCode = @AssetCode;
END
GO
