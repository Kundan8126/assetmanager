USE [AssetMangementSusystem_IISPL]
GO
/****** Object:  Table [dbo].[ASSET_ATTACHMENTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_ATTACHMENTS](
	[AttachmentId] [bigint] IDENTITY(1,1) NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[AttachmentTypeId] [int] NOT NULL,
	[OriginalFileName] [nvarchar](260) NOT NULL,
	[FilePath] [nvarchar](500) NULL,
	[FileContent] [nvarchar](max) NULL,
	[VerificationLineId] [bigint] NULL,
	[UploadedById] [int] NOT NULL,
	[UploadedOn] [datetime] NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
	[StoredFileName] [nvarchar](260) NULL,
	[FileSizeBytes] [bigint] NULL,
 CONSTRAINT [PK__AssetAtt__442C64BEA5710860] PRIMARY KEY CLUSTERED 
(
	[AttachmentId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_DEPRECIATION_BOOKS_LINE]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE](
	[EntryId] [bigint] IDENTITY(1,1) NOT NULL,
	[RunId] [bigint] NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[MethodCode] [varchar](10) NOT NULL,
	[UsefulLifeMonths] [int] NULL,
	[RateAnnual] [decimal](9, 6) NULL,
	[StartDateUsed] [date] NOT NULL,
	[EndDateUsed] [date] NOT NULL,
	[DaysDepreciated] [int] NOT NULL,
	[OpeningNetValue] [decimal](18, 2) NOT NULL,
	[DepreciationExpense] [decimal](18, 2) NOT NULL,
	[ClosingNetValue] [decimal](18, 2) NOT NULL,
	[IsFullyDepAfterRun] [bit] NOT NULL,
	[CreatedOn] [datetime2](0) NOT NULL,
	[CreatedById] [int] NULL,
 CONSTRAINT [PK_DEPR_RUN_BOOKS_LINE] PRIMARY KEY CLUSTERED 
(
	[EntryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_DEPRECIATION_RUNS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_DEPRECIATION_RUNS](
	[RunId] [bigint] IDENTITY(1,1) NOT NULL,
	[BookCode] [varchar](10) NOT NULL,
	[FinancialYear] [smallint] NOT NULL,
	[PeriodStart] [date] NOT NULL,
	[PeriodEnd] [date] NOT NULL,
	[RunType] [tinyint] NOT NULL,
	[Status] [tinyint] NOT NULL,
	[TotalDepreciation] [decimal](18, 2) NULL,
	[RunById] [int] NULL,
	[RunOn] [datetime2](0) NULL,
	[AuditedById] [int] NULL,
	[AuditedOn] [datetime2](0) NULL,
	[CreatedOn] [datetime2](0) NOT NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime2](0) NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_DEPR_RUN] PRIMARY KEY CLUSTERED 
(
	[RunId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE](
	[BlockEntryId] [bigint] IDENTITY(1,1) NOT NULL,
	[RunId] [bigint] NOT NULL,
	[TaxBlockId] [int] NOT NULL,
	[OpeningWDV] [decimal](18, 2) NOT NULL,
	[AdditionsGE180] [decimal](18, 2) NOT NULL,
	[AdditionsLT180] [decimal](18, 2) NOT NULL,
	[SaleProceeds] [decimal](18, 2) NOT NULL,
	[DepreciationFull] [decimal](18, 2) NOT NULL,
	[DepreciationHalf] [decimal](18, 2) NOT NULL,
	[TotalDepreciation] [decimal](18, 2) NOT NULL,
	[ClosingWDV] [decimal](18, 2) NOT NULL,
	[CreatedOn] [datetime2](0) NOT NULL,
	[CreatedById] [int] NULL,
 CONSTRAINT [PK_DEPR_RUN_TAX_BLOCK_LINE] PRIMARY KEY CLUSTERED 
(
	[BlockEntryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_MOVEMENTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_MOVEMENTS](
	[MovementId] [bigint] IDENTITY(1,1) NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[MovementTypeId] [int] NOT NULL,
	[MovementReasonId] [int] NOT NULL,
	[AuthorizedById] [int] NOT NULL,
	[FromParentAssetId] [bigint] NULL,
	[ToParentAssetId] [bigint] NULL,
	[FromLocationId] [int] NOT NULL,
	[ToLocationId] [int] NOT NULL,
	[FromCustodianId] [int] NULL,
	[ToCustodianId] [int] NULL,
	[MovementOn] [datetime] NULL,
	[MovementById] [int] NOT NULL,
	[Remarks] [nvarchar](max) NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
	[RefNo] [nvarchar](60) NULL,
 CONSTRAINT [PK__ASSET_MO__D18224464F814C03] PRIMARY KEY CLUSTERED 
(
	[MovementId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_REGISTER]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_REGISTER](
	[AssetId] [bigint] IDENTITY(1,1) NOT NULL,
	[AssetCode] [varchar](50) NOT NULL,
	[ParentAssetId] [bigint] NULL,
	[AssetName] [nvarchar](250) NOT NULL,
	[AssetDescription] [nvarchar](500) NULL,
	[AssetGroupId] [int] NULL,
	[AssetTypeId] [int] NULL,
	[AccountingTreatmentId] [int] NULL,
	[LocationId] [int] NULL,
	[OwnerId] [int] NULL,
	[CustodianId] [int] NULL,
	[VendorId] [int] NULL,
	[InvoiceNo] [nvarchar](60) NULL,
	[InvoiceDate] [date] NULL,
	[PurchaseDate] [date] NOT NULL,
	[GrossBookValue] [decimal](18, 2) NOT NULL,
	[IsDepreciable] [bit] NOT NULL,
	[ReadyToUseDate] [date] NULL,
	[PutToUseDate] [date] NULL,
	[DisposalDate] [date] NULL,
	[DisposalTypeId] [int] NULL,
	[DisposalProceeds] [decimal](18, 2) NULL,
	[StatusId] [int] NOT NULL,
	[LastVerifiedOn] [date] NULL,
	[LastVerifiedById] [int] NULL,
	[Notes] [nvarchar](500) NULL,
	[BooksMethodId] [varchar](10) NULL,
	[BooksUsefulLifeMonths] [int] NULL,
	[BooksRateAnnual] [decimal](9, 6) NULL,
	[BooksProrationModeId] [tinyint] NOT NULL,
	[BooksResidualValue] [decimal](18, 2) NULL,
	[BooksResidualPercent] [decimal](6, 3) NULL,
	[BooksOpeningAsOfDate] [date] NULL,
	[BooksOpeningGrossValue] [decimal](18, 2) NULL,
	[BooksOpeningAccumDep] [decimal](18, 2) NULL,
	[BooksLastDepToDate] [date] NULL,
	[BooksLastClosingNV] [decimal](18, 2) NULL,
	[BooksIsDepBlocked] [bit] NOT NULL,
	[BooksBlockReason] [nvarchar](200) NULL,
	[TaxBlockId] [int] NULL,
	[TaxCapitalizedCost] [decimal](18, 2) NULL,
	[IsDeleted] [bit] NOT NULL,
	[DeletedReasonId] [int] NULL,
	[DeletedOn] [datetime] NULL,
	[DeletedById] [int] NULL,
	[CreatedOn] [datetime2](0) NOT NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime2](0) NULL,
	[UpdatedById] [int] NULL,
	[ExcludeFromQuickVerification] [bit] NULL,
	[ExcludeFromComprehensiveVerification] [bit] NULL,
	[AssetParentHierarchy] [nvarchar](500) NULL,
	[AssetLocationHierarchy] [nvarchar](500) NULL,
	[QRCodeSize] [tinyint] NULL,
 CONSTRAINT [PK_ASSET] PRIMARY KEY CLUSTERED 
(
	[AssetId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_ASSET_AssetCode] UNIQUE NONCLUSTERED 
(
	[AssetCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS](
	[AttachmentId] [bigint] IDENTITY(1,1) NOT NULL,
	[ReportId] [bigint] NOT NULL,
	[AttachmentTypeId] [int] NOT NULL,
	[OriginalFileName] [nvarchar](260) NOT NULL,
	[FilePath] [nvarchar](500) NULL,
	[FileContent] [varbinary](max) NULL,
	[UploadedById] [int] NOT NULL,
	[UploadedOn] [datetime] NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
	[StoredFileName] [nvarchar](260) NULL,
	[FileSizeBytes] [bigint] NULL,
 CONSTRAINT [PK_ASSET_UNREGISTERED_REPORT_ATTACHMENTS] PRIMARY KEY CLUSTERED 
(
	[AttachmentId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_UNREGISTERED_REPORTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_UNREGISTERED_REPORTS](
	[ReportId] [bigint] IDENTITY(1,1) NOT NULL,
	[LocationId] [int] NULL,
	[ObservedAssetName] [nvarchar](200) NOT NULL,
	[ObservedAssetDescription] [nvarchar](500) NULL,
	[ObserverId] [int] NOT NULL,
	[ObservedOn] [datetime] NULL,
	[ObserverRemarks] [nvarchar](500) NULL,
	[ReportStatusId] [int] NOT NULL,
	[ResolutionStatusId] [int] NULL,
	[ResolutionNotes] [nvarchar](500) NULL,
	[ResolvedOn] [datetime] NULL,
	[ResolvedById] [int] NULL,
	[LinkedAssetId] [bigint] NULL,
	[CreatedAssetId] [bigint] NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK__ASSET_UN__D5BD48059E0782DB] PRIMARY KEY CLUSTERED 
(
	[ReportId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_VERIFICATION_DRIVE]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_VERIFICATION_DRIVE](
	[DriveId] [int] IDENTITY(1,1) NOT NULL,
	[DriveName] [nvarchar](150) NOT NULL,
	[DriveTypeId] [smallint] NULL,
	[DriveStatusId] [int] NOT NULL,
	[DriveOwnerId] [int] NULL,
	[VerificationYear] [int] NULL,
	[VerificationMonthId] [tinyint] NULL,
	[VerificationQarterId] [tinyint] NULL,
	[VerificationDate] [datetime] NULL,
	[VerificationStartDate] [date] NULL,
	[VerificationEndDate] [date] NULL,
	[Notes] [nvarchar](1000) NULL,
	[CreatedById] [int] NULL,
	[CreatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[DriveReviewerID] [int] NULL,
	[DriveReviewDate] [datetime] NULL,
	[DriveReviewerRemarks] [varchar](500) NULL,
 CONSTRAINT [PK__ASSET_VE__C9F4929077965CF7] PRIMARY KEY CLUSTERED 
(
	[DriveId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_VERIFICATION_LINES]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_VERIFICATION_LINES](
	[LineId] [bigint] IDENTITY(1,1) NOT NULL,
	[DriveId] [int] NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[VerificationMethodId] [int] NULL,
	[ExpectedStatusId] [int] NOT NULL,
	[ObservedStatusId] [int] NOT NULL,
	[ExpectedLocationId] [int] NULL,
	[ObservedLocationId] [int] NULL,
	[ObservedLocationLatitude] [decimal](9, 6) NULL,
	[ObservedLocationLongitude] [decimal](9, 6) NULL,
	[AuditStatusId] [int] NULL,
	[ConditionStatusId] [int] NULL,
	[AuditorNote] [nvarchar](500) NULL,
	[AuditedOn] [datetime] NULL,
	[AuditorId] [int] NULL,
	[ReviewedStatusId] [int] NULL,
	[ReviewedById] [int] NULL,
	[ReviewedOn] [datetime] NULL,
	[ReviewerRemarks] [varchar](500) NULL,
	[Latitude] [decimal](6, 6) NULL,
	[longitude] [decimal](6, 6) NULL,
	[CreatedById] [int] NULL,
	[CreatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
 CONSTRAINT [PK__ASSET_VE__2EAE65295988F7E9] PRIMARY KEY CLUSTERED 
(
	[LineId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_AVL_Drive_Asset] UNIQUE NONCLUSTERED 
(
	[DriveId] ASC,
	[AssetId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_ATTACHMENTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_ATTACHMENTS](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditSource] [nvarchar](100) NOT NULL,
	[AuditTimestamp] [datetime2](3) NOT NULL,
	[AuditedById] [int] NULL,
	[AttachmentId] [bigint] NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[AttachmentTypeId] [int] NOT NULL,
	[OriginalFileName] [nvarchar](260) NOT NULL,
	[StoredFileName] [nvarchar](260) NULL,
	[FilePath] [nvarchar](500) NULL,
	[FileSizeBytes] [bigint] NULL,
	[FileContent] [nvarchar](max) NULL,
	[VerificationLineId] [bigint] NULL,
	[UploadedById] [int] NOT NULL,
	[UploadedOn] [datetime] NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_AUDIT_ASSET_ATTACHMENTS] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_DEPRECIATION_ENTRIES]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO 
CREATE TABLE [dbo].[AUDIT_ASSET_DEPRECIATION_ENTRIES](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditTimestamp] [datetime2](0) NOT NULL,
	[AuditedById] [int] NULL,
	[EntryId] [bigint] NULL,
	[RunId] [bigint] NULL,
	[AssetId] [bigint] NULL,
	[TaxBlockId] [int] NULL,
	[CreatedOn] [datetime2](0) NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime2](0) NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_AUDIT_DEPR_ENTRIES] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]	
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_DEPRECIATION_RUNS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_DEPRECIATION_RUNS](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditTimestamp] [datetime2](0) NOT NULL,
	[AuditedById] [int] NULL,
	[RunId] [bigint] NULL,
	[BookCode] [varchar](10) NULL,
	[FinancialYear] [smallint] NULL,
	[PeriodStart] [date] NULL,
	[PeriodEnd] [date] NULL,
	[RunType] [tinyint] NULL,
	[Status] [tinyint] NULL,
	[TotalDepreciation] [decimal](18, 2) NULL,
	[RunById] [int] NULL,
	[RunOn] [datetime2](0) NULL,
	[CreatedOn] [datetime2](0) NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime2](0) NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_AUDIT_DEPR_RUNS] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_MOVEMENTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_MOVEMENTS](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditSource] [nvarchar](100) NOT NULL,
	[AuditTimestamp] [datetime2](3) NOT NULL,
	[AuditedById] [int] NOT NULL,
	[MovementId] [bigint] NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[AuthorizedById] [int] NULL,
	[FromParentAssetId] [bigint] NULL,
	[ToParentAssetId] [bigint] NULL,
	[FromLocationId] [int] NOT NULL,
	[ToLocationId] [int] NOT NULL,
	[FromCustodianId] [int] NULL,
	[ToCustodianId] [int] NULL,
	[MovementTypeId] [int] NOT NULL,
	[MovementOn] [datetime2](3) NOT NULL,
	[MovementById] [int] NOT NULL,
	[MovementReasonId] [int] NOT NULL,
	[RefNo] [nvarchar](60) NULL,
	[Remarks] [nvarchar](max) NULL,
	[CreatedOn] [datetime2](3) NOT NULL,
	[CreatedById] [int] NOT NULL,
	[UpdatedOn] [datetime2](3) NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_AUDIT_ASSET_MOVEMENTS] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_REGISTER]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_REGISTER](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditSource] [nvarchar](100) NOT NULL,
	[AuditTimestamp] [datetime2](3) NOT NULL,
	[AuditedById] [int] NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[AssetCode] [nvarchar](30) NOT NULL,
	[ParentAssetId] [bigint] NULL,
	[AssetName] [nvarchar](200) NOT NULL,
	[AssetGroupId] [int] NOT NULL,
	[LocationId] [int] NOT NULL,
	[AssetTypeId] [int] NOT NULL,
	[AccountingTreatmentId] [int] NOT NULL,
	[AssetDescription] [nvarchar](max) NULL,
	[IsDepreciable] [bit] NOT NULL,
	[ReadyToUseDate] [date] NULL,
	[PutToUseDate] [date] NULL,
	[DisposalTypeId] [int] NULL,
	[DisposalDate] [date] NULL,
	[DisposalProceeds] [decimal](18, 2) NULL,
	[PurchaseDate] [date] NULL,
	[VendorId] [int] NULL,
	[InvoiceNo] [nvarchar](60) NULL,
	[InvoiceDate] [date] NULL,
	[GrossBookValue] [decimal](18, 2) NULL,
	[OwnerId] [int] NULL,
	[CustodianId] [int] NULL,
	[StatusId] [int] NOT NULL,
	[Notes] [nvarchar](max) NULL,
	[BooksMethodId] [nvarchar](10) NULL,
	[BooksUsefulLifeMonths] [int] NULL,
	[BooksRateAnnual] [decimal](10, 4) NULL,
	[BooksProrationModeId] [int] NOT NULL,
	[BooksResidualValue] [decimal](18, 2) NULL,
	[BooksResidualPercent] [decimal](10, 4) NULL,
	[BooksOpeningAsOfDate] [date] NULL,
	[BooksOpeningGrossValue] [decimal](18, 2) NULL,
	[BooksOpeningAccumDep] [decimal](18, 2) NULL,
	[BooksLastDepToDate] [date] NULL,
	[BooksLastClosingNV] [decimal](18, 2) NULL,
	[BooksIsDepBlocked] [bit] NOT NULL,
	[BooksBlockReason] [nvarchar](200) NULL,
	[TaxBlockId] [int] NULL,
	[TaxCapitalizedCost] [decimal](18, 2) NULL,
	[ExcludeFromQuickVerification] [bit] NOT NULL,
	[ExcludeFromComprehensiveVerification] [bit] NOT NULL,
	[LastVerifiedOn] [datetime2](3) NULL,
	[LastVerifiedById] [int] NULL,
	[IsDeleted] [bit] NOT NULL,
	[DeletedReasonID] [int] NULL,
	[DeletedOn] [datetime2](3) NULL,
	[DeletedById] [int] NULL,
	[CreatedOn] [datetime2](3) NOT NULL,
	[CreatedById] [int] NOT NULL,
	[UpdatedOn] [datetime2](3) NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_AUDIT_ASSET_REGISTER] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditSource] [nvarchar](100) NOT NULL,
	[AuditTimestamp] [datetime2](3) NOT NULL,
	[AuditedById] [int] NOT NULL,
	[AttachmentId] [bigint] NOT NULL,
	[ReportId] [bigint] NOT NULL,
	[AttachmentTypeId] [int] NOT NULL,
	[OriginalFileName] [nvarchar](260) NOT NULL,
	[StoredFileName] [nvarchar](260) NULL,
	[FilePath] [nvarchar](500) NULL,
	[FileSizeBytes] [bigint] NULL,
	[FileContent] [varbinary](max) NULL,
	[UploadedById] [int] NOT NULL,
	[UploadedOn] [datetime] NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_UNREGISTERED_REPORTS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_UNREGISTERED_REPORTS](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditSource] [nvarchar](100) NOT NULL,
	[AuditTimestamp] [datetime2](3) NOT NULL,
	[AuditedById] [int] NOT NULL,
	[ReportId] [bigint] NOT NULL,
	[LocationId] [int] NULL,
	[ObservedAssetName] [nvarchar](200) NOT NULL,
	[ObservedName] [nvarchar](200) NULL,
	[ObservedAssetDescription] [nvarchar](500) NULL,
	[ObservedDescription] [nvarchar](500) NULL,
	[ObserverId] [int] NOT NULL,
	[ReportedById] [int] NULL,
	[ObservedOn] [datetime] NULL,
	[ReportedOn] [datetime] NULL,
	[ObserverRemarks] [nvarchar](500) NULL,
	[ReportStatusId] [int] NOT NULL,
	[ResolutionStatusId] [int] NULL,
	[ResolutionNotes] [nvarchar](500) NULL,
	[ResolvedOn] [datetime] NULL,
	[ResolvedById] [int] NULL,
	[LinkedAssetId] [bigint] NULL,
	[CreatedAssetId] [bigint] NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_AUDIT_ASSET_UNREGISTERED_REPORTS] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_VERIFICATION_DRIVE]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_VERIFICATION_DRIVE](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditSource] [nvarchar](100) NOT NULL,
	[AuditTimestamp] [datetime2](3) NOT NULL,
	[AuditedById] [int] NOT NULL,
	[DriveId] [int] NOT NULL,
	[DriveName] [nvarchar](150) NOT NULL,
	[DriveTypeId] [smallint] NULL,
	[DriveStatusId] [int] NOT NULL,
	[DriveOwnerId] [int] NULL,
	[VerificationYear] [int] NULL,
	[VerificationMonthId] [tinyint] NULL,
	[VerificationQarterId] [tinyint] NULL,
	[VerificationDate] [datetime] NULL,
	[VerificationStartDate] [date] NULL,
	[VerificationEndDate] [date] NULL,
	[Notes] [nvarchar](1000) NULL,
	[DriveReviewerID] [int] NULL,
	[DriveReviewDate] [datetime] NULL,
	[DriveReviewerRemarks] [varchar](500) NULL,
	[LocationId] [int] NULL,
	[ProcessOwnerId] [int] NULL,
	[CreatedById] [int] NULL,
	[CreatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
 CONSTRAINT [PK_AUDIT_ASSET_VERIFICATION_DRIVE] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_ASSET_VERIFICATION_LINES]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_ASSET_VERIFICATION_LINES](
	[AuditId] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditAction] [char](1) NOT NULL,
	[AuditSource] [nvarchar](100) NOT NULL,
	[AuditTimestamp] [datetime2](3) NOT NULL,
	[AuditedById] [int] NOT NULL,
	[LineId] [bigint] NOT NULL,
	[DriveId] [int] NOT NULL,
	[AssetId] [bigint] NOT NULL,
	[VerificationMethodId] [int] NULL,
	[ExpectedStatusId] [int] NOT NULL,
	[ObservedStatusId] [int] NOT NULL,
	[ExpectedLocationId] [int] NULL,
	[ObservedLocationId] [int] NULL,
	[ObservedLocationLatitude] [decimal](9, 6) NULL,
	[ObservedLocationLongitude] [decimal](9, 6) NULL,
	[AuditStatusId] [int] NULL,
	[ConditionStatusId] [int] NULL,
	[AuditorNote] [nvarchar](500) NULL,
	[AuditedOn] [datetime] NULL,
	[AuditorId] [int] NULL,
	[VerifiedOn] [datetime] NULL,
	[VerifiedById] [int] NULL,
	[ReviewedStatusId] [int] NULL,
	[ReviewedById] [int] NULL,
	[ReviewedOn] [datetime] NULL,
	[ReviewerRemarks] [varchar](500) NULL,
	[Latitude] [decimal](6, 6) NULL,
	[longitude] [decimal](6, 6) NULL,
	[CreatedById] [int] NULL,
	[CreatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
 CONSTRAINT [PK_AUDIT_ASSET_VERIFICATION_LINES] PRIMARY KEY CLUSTERED 
(
	[AuditId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LU_ASSET_GROUPS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LU_ASSET_GROUPS](
	[GroupId] [int] IDENTITY(1,1) NOT NULL,
	[GroupCode] [varchar](30) NOT NULL,
	[GroupName] [nvarchar](150) NOT NULL,
	[ParentGroupId] [int] NULL,
	[IsActive] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[GroupId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[GroupCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[GroupCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LU_DETAILS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LU_DETAILS](
	[LUID] [int] NOT NULL,
	[LUMasterID] [tinyint] NOT NULL,
	[LUDesc] [varchar](50) NOT NULL,
	[SortOrder] [tinyint] NOT NULL,
 CONSTRAINT [PK_LU_DETAILS] PRIMARY KEY CLUSTERED 
(
	[LUID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS](
	[MovementTypeId] [int] NOT NULL,
	[MovementReasonId] [int] NOT NULL,
	[IsActive] [bit] NOT NULL,
	[SortOrder] [int] NOT NULL,
	[CreatedOn] [datetime2](0) NULL,
 CONSTRAINT [PK_MAP_MOVEMENT_TYPE_REASON] PRIMARY KEY CLUSTERED 
(
	[MovementTypeId] ASC,
	[MovementReasonId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LU_MASTER]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LU_MASTER](
	[LUMasterID] [tinyint] NOT NULL,
	[LUMasterDesc] [varchar](50) NOT NULL,
 CONSTRAINT [PK_LU_MASTER] PRIMARY KEY CLUSTERED 
(
	[LUMasterID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LU_MONTHS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LU_MONTHS](
	[MonthId] [tinyint] NOT NULL,
	[QuarterId] [tinyint] NULL,
	[MonthName] [varchar](50) NULL,
	[QuarterName] [varchar](50) NULL,
 CONSTRAINT [PK_LU_MONTHS] PRIMARY KEY CLUSTERED 
(
	[MonthId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MAS_CUSTODIANS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MAS_CUSTODIANS](
	[CustodianId] [int] IDENTITY(1,1) NOT NULL,
	[CustodianCode] [varchar](30) NOT NULL,
	[CustodianName] [varchar](150) NOT NULL,
	[CustodianTypeId] [int] NOT NULL,
	[Mobile] [varchar](20) NULL,
	[Phone] [varchar](20) NULL,
	[Email] [nvarchar](150) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_MAS_CUSTODIANS] PRIMARY KEY CLUSTERED 
(
	[CustodianId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_MAS_CUSTODIANS_CustodianCode] UNIQUE NONCLUSTERED 
(
	[CustodianCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MAS_LOCATIONS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MAS_LOCATIONS](
	[LocationId] [int] IDENTITY(1,1) NOT NULL,
	[LocationTypeId] [int] NULL,
	[ParentLocationId] [int] NULL,
	[LocationCode] [varchar](30) NOT NULL,
	[LocationName] [nvarchar](200) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[LocationHierarchy] [varchar](max) NULL,
 CONSTRAINT [PK__MAS_LOCA__E7FEA497D8C34250] PRIMARY KEY CLUSTERED 
(
	[LocationId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_MAS_LOCATIONS_LocationCode] UNIQUE NONCLUSTERED 
(
	[LocationCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MAS_OWNERS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MAS_OWNERS](
	[OwnerId] [int] IDENTITY(1,1) NOT NULL,
	[OwnerCode] [varchar](30) NOT NULL,
	[OwnerName] [varchar](150) NOT NULL,
	[OwnershipTypeId] [int] NOT NULL,
	[Mobile] [varchar](20) NULL,
	[Phone] [varchar](20) NULL,
	[Email] [nvarchar](150) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK_MAS_OWNERS] PRIMARY KEY CLUSTERED 
(
	[OwnerId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_MAS_OWNERS_OwnerCode] UNIQUE NONCLUSTERED 
(
	[OwnerCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MAS_TAX_BLOCK]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MAS_TAX_BLOCK](
	[TaxBlockId] [int] IDENTITY(1,1) NOT NULL,
	[BlockCode] [varchar](30) NOT NULL,
	[BlockName] [nvarchar](100) NOT NULL,
	[RateAnnual] [decimal](9, 6) NOT NULL,
	[OpeningFinancialYear] [smallint] NULL,
	[OpeningAsOfDate] [date] NULL,
	[OpeningWDV] [decimal](18, 2) NULL,
	[CreatedOn] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_TAX_BLOCK] PRIMARY KEY CLUSTERED 
(
	[TaxBlockId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_TAX_BLOCK_BlockCode] UNIQUE NONCLUSTERED 
(
	[BlockCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MAS_USERS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MAS_USERS](
	[UserId] [int] IDENTITY(1,1) NOT NULL,
	[UserCode] [varchar](30) NOT NULL,
	[FullName] [varchar](100) NOT NULL,
	[DisplayName] [nvarchar](150) NOT NULL,
	[Mobile] [varchar](50) NULL,
	[Phone] [varchar](50) NULL,
	[Email] [nvarchar](150) NULL,
	[IsActive] [bit] NOT NULL,
	[RoleId] [int] NOT NULL,
	[Password] [varchar](50) NULL,
	[IsLoginAllowed] [bit] NOT NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK__Users__1788CC4C865FD181] PRIMARY KEY CLUSTERED 
(
	[UserId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ__Users__1DF52D0C8B15914E] UNIQUE NONCLUSTERED 
(
	[UserCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MAS_VENDORS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MAS_VENDORS](
	[VendorId] [int] IDENTITY(1,1) NOT NULL,
	[VendorCode] [varchar](50) NOT NULL,
	[VendorName] [nvarchar](200) NOT NULL,
	[Mobile] [nvarchar](30) NULL,
	[Phone] [nvarchar](30) NULL,
	[Email] [varchar](500) NULL,
	[Address] [nvarchar](400) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedOn] [datetime] NULL,
	[CreatedById] [int] NULL,
	[UpdatedOn] [datetime] NULL,
	[UpdatedById] [int] NULL,
 CONSTRAINT [PK__Vendors__FC8618F3EAE84283] PRIMARY KEY CLUSTERED 
(
	[VendorId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_MAS_VENDORS_VendorCode] UNIQUE NONCLUSTERED 
(
	[VendorCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[USER_SESSIONS]    Script Date: 24/03/2026 4:52:48 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[USER_SESSIONS](
	[SessionId] [uniqueidentifier] NOT NULL,
	[UserId] [int] NOT NULL,
	[StartedOn] [datetime2](0) NOT NULL,
	[EndedOn] [datetime2](0) NULL,
	[EndReason] [nvarchar](50) NULL,
	[ClientIp] [nvarchar](45) NULL,
	[UserAgent] [nvarchar](400) NULL,
 CONSTRAINT [PK_USER_SESSIONS] PRIMARY KEY CLUSTERED 
(
	[SessionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[ASSET_ATTACHMENTS] ADD  CONSTRAINT [DF__AssetAtta__Uploa__44FF419A]  DEFAULT (getdate()) FOR [UploadedOn]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE] ADD  CONSTRAINT [DF_BOOKS_IsFull]  DEFAULT ((0)) FOR [IsFullyDepAfterRun]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE] ADD  CONSTRAINT [DF_BOOKS_LineCreatedOn]  DEFAULT (sysutcdatetime()) FOR [CreatedOn]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_RUNS] ADD  CONSTRAINT [DF_DEPR_RUN_RunType]  DEFAULT ((2)) FOR [RunType]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_RUNS] ADD  CONSTRAINT [DF_DEPR_RUN_Status]  DEFAULT ((2)) FOR [Status]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_RUNS] ADD  CONSTRAINT [DF_DEPR_RUN_CreatedOn]  DEFAULT (sysutcdatetime()) FOR [CreatedOn]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] ADD  CONSTRAINT [DF_TAX_AddGE180]  DEFAULT ((0)) FOR [AdditionsGE180]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] ADD  CONSTRAINT [DF_TAX_AddLT180]  DEFAULT ((0)) FOR [AdditionsLT180]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] ADD  CONSTRAINT [DF_TAX_Sale]  DEFAULT ((0)) FOR [SaleProceeds]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] ADD  CONSTRAINT [DF_TAX_DepFull]  DEFAULT ((0)) FOR [DepreciationFull]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] ADD  CONSTRAINT [DF_TAX_DepHalf]  DEFAULT ((0)) FOR [DepreciationHalf]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] ADD  CONSTRAINT [DF_TAX_LineCreatedOn]  DEFAULT (sysutcdatetime()) FOR [CreatedOn]
GO
ALTER TABLE [dbo].[ASSET_REGISTER] ADD  CONSTRAINT [DF_ASSET_IsDepreciable]  DEFAULT ((1)) FOR [IsDepreciable]
GO
ALTER TABLE [dbo].[ASSET_REGISTER] ADD  CONSTRAINT [DF_ASSET_BooksProration]  DEFAULT ((1)) FOR [BooksProrationModeId]
GO
ALTER TABLE [dbo].[ASSET_REGISTER] ADD  CONSTRAINT [DF_ASSET_BooksBlocked]  DEFAULT ((0)) FOR [BooksIsDepBlocked]
GO
ALTER TABLE [dbo].[ASSET_REGISTER] ADD  CONSTRAINT [DF_ASSET_IsDeleted]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dbo].[ASSET_REGISTER] ADD  CONSTRAINT [DF_ASSET_CreatedOn]  DEFAULT (sysutcdatetime()) FOR [CreatedOn]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_ATTACHMENTS] ADD  CONSTRAINT [DF_AUDIT_AA_AuditSource]  DEFAULT ('Self') FOR [AuditSource]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_ATTACHMENTS] ADD  CONSTRAINT [DF_AUDIT_AA_AuditTimestamp]  DEFAULT (getdate()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_DEPRECIATION_ENTRIES] ADD  CONSTRAINT [DF_AUDIT_DEPR_ENTRIES_TS]  DEFAULT (sysutcdatetime()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_DEPRECIATION_RUNS] ADD  CONSTRAINT [DF_AUDIT_DEPR_RUNS_TS]  DEFAULT (sysutcdatetime()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_MOVEMENTS] ADD  DEFAULT (getdate()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_REGISTER] ADD  CONSTRAINT [DF__AUDIT_ASS__Audit__2C538F61]  DEFAULT (getdate()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_REGISTER] ADD  CONSTRAINT [DF__AUDIT_ASS__IsDep__2D47B39A]  DEFAULT ((1)) FOR [IsDepreciable]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_REGISTER] ADD  CONSTRAINT [DF__AUDIT_ASS__Books__2E3BD7D3]  DEFAULT ((1)) FOR [BooksProrationModeId]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_REGISTER] ADD  CONSTRAINT [DF__AUDIT_ASS__Books__2F2FFC0C]  DEFAULT ((0)) FOR [BooksIsDepBlocked]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_REGISTER] ADD  CONSTRAINT [DF__AUDIT_ASS__Exclu__30242045]  DEFAULT ((0)) FOR [ExcludeFromQuickVerification]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_REGISTER] ADD  CONSTRAINT [DF__AUDIT_ASS__Exclu__3118447E]  DEFAULT ((0)) FOR [ExcludeFromComprehensiveVerification]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_REGISTER] ADD  CONSTRAINT [DF__AUDIT_ASS__IsDel__320C68B7]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS] ADD  CONSTRAINT [DF_AUDIT_AURA_AuditSource]  DEFAULT ('Self') FOR [AuditSource]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_UNREGISTERED_REPORT_ATTACHMENTS] ADD  CONSTRAINT [DF_AUDIT_AURA_AuditTimestamp]  DEFAULT (getdate()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_UNREGISTERED_REPORTS] ADD  DEFAULT ('Self') FOR [AuditSource]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_UNREGISTERED_REPORTS] ADD  DEFAULT (getdate()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_VERIFICATION_DRIVE] ADD  CONSTRAINT [DF_AUDIT_AVD_AuditTimestamp]  DEFAULT (getdate()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[AUDIT_ASSET_VERIFICATION_LINES] ADD  CONSTRAINT [DF_AUDIT_AVL_AuditTimestamp]  DEFAULT (getdate()) FOR [AuditTimestamp]
GO
ALTER TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS] ADD  CONSTRAINT [DF__LU_MAP_MO__IsAct__6501FCD8]  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS] ADD  CONSTRAINT [DF__LU_MAP_MO__SortO__65F62111]  DEFAULT ((1)) FOR [SortOrder]
GO
ALTER TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS] ADD  CONSTRAINT [DF__LU_MAP_MO__Creat__66EA454A]  DEFAULT (sysutcdatetime()) FOR [CreatedOn]
GO
ALTER TABLE [dbo].[MAS_TAX_BLOCK] ADD  CONSTRAINT [DF_TAX_BLOCK_CreatedOn]  DEFAULT (sysutcdatetime()) FOR [CreatedOn]
GO
ALTER TABLE [dbo].[USER_SESSIONS] ADD  CONSTRAINT [DF_USER_SESSIONS_StartedOn]  DEFAULT (sysutcdatetime()) FOR [StartedOn]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE]  WITH CHECK ADD  CONSTRAINT [FK_BOOKS_LineAsset] FOREIGN KEY([AssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE] CHECK CONSTRAINT [FK_BOOKS_LineAsset]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE]  WITH CHECK ADD  CONSTRAINT [FK_BOOKS_LineRun] FOREIGN KEY([RunId])
REFERENCES [dbo].[ASSET_DEPRECIATION_RUNS] ([RunId])
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE] CHECK CONSTRAINT [FK_BOOKS_LineRun]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE]  WITH CHECK ADD  CONSTRAINT [FK_TAX_LineBlock] FOREIGN KEY([TaxBlockId])
REFERENCES [dbo].[MAS_TAX_BLOCK] ([TaxBlockId])
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] CHECK CONSTRAINT [FK_TAX_LineBlock]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE]  WITH CHECK ADD  CONSTRAINT [FK_TAX_LineRun] FOREIGN KEY([RunId])
REFERENCES [dbo].[ASSET_DEPRECIATION_RUNS] ([RunId])
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] CHECK CONSTRAINT [FK_TAX_LineRun]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_Asset] FOREIGN KEY([AssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_Asset]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_AuthorizedBy] FOREIGN KEY([AuthorizedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_AuthorizedBy]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_CreatedBy] FOREIGN KEY([CreatedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_CreatedBy]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_FromCustodian] FOREIGN KEY([FromCustodianId])
REFERENCES [dbo].[MAS_CUSTODIANS] ([CustodianId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_FromCustodian]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_FromParentAsset] FOREIGN KEY([FromParentAssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_FromParentAsset]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_MovementBy] FOREIGN KEY([MovementById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_MovementBy]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_MovementReason] FOREIGN KEY([MovementReasonId])
REFERENCES [dbo].[LU_DETAILS] ([LUID])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_MovementReason]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_MovementType] FOREIGN KEY([MovementTypeId])
REFERENCES [dbo].[LU_DETAILS] ([LUID])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_MovementType]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_ToCustodian] FOREIGN KEY([ToCustodianId])
REFERENCES [dbo].[MAS_CUSTODIANS] ([CustodianId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_ToCustodian]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_ToParentAsset] FOREIGN KEY([ToParentAssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_ToParentAsset]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AM_UpdatedBy] FOREIGN KEY([UpdatedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_AM_UpdatedBy]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_MOVEMENTS_MAS_LOCATIONS] FOREIGN KEY([FromLocationId])
REFERENCES [dbo].[MAS_LOCATIONS] ([LocationId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_ASSET_MOVEMENTS_MAS_LOCATIONS]
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_MOVEMENTS_MAS_LOCATIONS1] FOREIGN KEY([ToLocationId])
REFERENCES [dbo].[MAS_LOCATIONS] ([LocationId])
GO
ALTER TABLE [dbo].[ASSET_MOVEMENTS] CHECK CONSTRAINT [FK_ASSET_MOVEMENTS_MAS_LOCATIONS1]
GO
ALTER TABLE [dbo].[ASSET_REGISTER]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_ParentAsset] FOREIGN KEY([ParentAssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_REGISTER] CHECK CONSTRAINT [FK_ASSET_ParentAsset]
GO
ALTER TABLE [dbo].[ASSET_REGISTER]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_TaxBlock] FOREIGN KEY([TaxBlockId])
REFERENCES [dbo].[MAS_TAX_BLOCK] ([TaxBlockId])
GO
ALTER TABLE [dbo].[ASSET_REGISTER] CHECK CONSTRAINT [FK_ASSET_TaxBlock]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_UNREGISTERED_REPORT_ATTACHMENTS_ASSET_UNREGISTERED_REPORTS] FOREIGN KEY([ReportId])
REFERENCES [dbo].[ASSET_UNREGISTERED_REPORTS] ([ReportId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS] CHECK CONSTRAINT [FK_ASSET_UNREGISTERED_REPORT_ATTACHMENTS_ASSET_UNREGISTERED_REPORTS]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AURA_AttachmentType] FOREIGN KEY([AttachmentTypeId])
REFERENCES [dbo].[LU_DETAILS] ([LUID])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS] CHECK CONSTRAINT [FK_AURA_AttachmentType]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AURA_CreatedBy] FOREIGN KEY([CreatedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS] CHECK CONSTRAINT [FK_AURA_CreatedBy]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AURA_UpdatedBy] FOREIGN KEY([UpdatedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS] CHECK CONSTRAINT [FK_AURA_UpdatedBy]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS]  WITH CHECK ADD  CONSTRAINT [FK_AURA_UploadedBy] FOREIGN KEY([UploadedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORT_ATTACHMENTS] CHECK CONSTRAINT [FK_AURA_UploadedBy]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_UNREGISTERED_REPORTS_MAS_LOCATIONS] FOREIGN KEY([LocationId])
REFERENCES [dbo].[MAS_LOCATIONS] ([LocationId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_ASSET_UNREGISTERED_REPORTS_MAS_LOCATIONS]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_CreatedAsset] FOREIGN KEY([CreatedAssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_CreatedAsset]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_CreatedBy] FOREIGN KEY([CreatedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_CreatedBy]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_LinkedAsset] FOREIGN KEY([LinkedAssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_LinkedAsset]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_Observer] FOREIGN KEY([ObserverId])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_Observer]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_ReportStatus] FOREIGN KEY([ReportStatusId])
REFERENCES [dbo].[LU_DETAILS] ([LUID])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_ReportStatus]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_ResolutionStatus] FOREIGN KEY([ResolutionStatusId])
REFERENCES [dbo].[LU_DETAILS] ([LUID])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_ResolutionStatus]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_ResolvedBy] FOREIGN KEY([ResolvedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_ResolvedBy]
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS]  WITH CHECK ADD  CONSTRAINT [FK_AUR_UpdatedBy] FOREIGN KEY([UpdatedById])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_UNREGISTERED_REPORTS] CHECK CONSTRAINT [FK_AUR_UpdatedBy]
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_DRIVE]  WITH CHECK ADD  CONSTRAINT [FK_AVD_DriveOwner] FOREIGN KEY([DriveOwnerId])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_DRIVE] CHECK CONSTRAINT [FK_AVD_DriveOwner]
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_DRIVE]  WITH CHECK ADD  CONSTRAINT [FK_AVD_DriveReviewer] FOREIGN KEY([DriveReviewerID])
REFERENCES [dbo].[MAS_USERS] ([UserId])
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_DRIVE] CHECK CONSTRAINT [FK_AVD_DriveReviewer]
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_LINES]  WITH CHECK ADD  CONSTRAINT [FK_AVL_Asset] FOREIGN KEY([AssetId])
REFERENCES [dbo].[ASSET_REGISTER] ([AssetId])
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_LINES] CHECK CONSTRAINT [FK_AVL_Asset]
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_LINES]  WITH CHECK ADD  CONSTRAINT [FK_AVL_Drive] FOREIGN KEY([DriveId])
REFERENCES [dbo].[ASSET_VERIFICATION_DRIVE] ([DriveId])
GO
ALTER TABLE [dbo].[ASSET_VERIFICATION_LINES] CHECK CONSTRAINT [FK_AVL_Drive]
GO
ALTER TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS]  WITH CHECK ADD  CONSTRAINT [FK_MAP_MTR_REASON] FOREIGN KEY([MovementReasonId])
REFERENCES [dbo].[LU_DETAILS] ([LUID])
GO
ALTER TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS] CHECK CONSTRAINT [FK_MAP_MTR_REASON]
GO
ALTER TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS]  WITH CHECK ADD  CONSTRAINT [FK_MAP_MTR_TYPE] FOREIGN KEY([MovementTypeId])
REFERENCES [dbo].[LU_DETAILS] ([LUID])
GO
ALTER TABLE [dbo].[LU_MAP_MOVEMENT_TYPE_REASONS] CHECK CONSTRAINT [FK_MAP_MTR_TYPE]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE]  WITH CHECK ADD  CONSTRAINT [CK_BOOKS_Dates] CHECK  (([StartDateUsed]<=[EndDateUsed]))
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE] CHECK CONSTRAINT [CK_BOOKS_Dates]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE]  WITH CHECK ADD  CONSTRAINT [CK_BOOKS_Method] CHECK  (([MethodCode]='WDV' OR [MethodCode]='SLM'))
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE] CHECK CONSTRAINT [CK_BOOKS_Method]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE]  WITH CHECK ADD  CONSTRAINT [CK_BOOKS_Values] CHECK  (([OpeningNetValue]>=(0) AND [DepreciationExpense]>=(0) AND [ClosingNetValue]>=(0)))
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_BOOKS_LINE] CHECK CONSTRAINT [CK_BOOKS_Values]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_RUNS]  WITH CHECK ADD  CONSTRAINT [CK_DEPR_RUN_Book] CHECK  (([BookCode]='TAX' OR [BookCode]='BOOKS'))
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_RUNS] CHECK CONSTRAINT [CK_DEPR_RUN_Book]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_RUNS]  WITH CHECK ADD  CONSTRAINT [CK_DEPR_RUN_Period] CHECK  (([PeriodStart]<=[PeriodEnd]))
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_RUNS] CHECK CONSTRAINT [CK_DEPR_RUN_Period]
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE]  WITH CHECK ADD  CONSTRAINT [CK_TAX_Values] CHECK  (([OpeningWDV]>=(0) AND [AdditionsGE180]>=(0) AND [AdditionsLT180]>=(0) AND [SaleProceeds]>=(0) AND [DepreciationFull]>=(0) AND [DepreciationHalf]>=(0) AND [TotalDepreciation]>=(0) AND [ClosingWDV]>=(0)))
GO
ALTER TABLE [dbo].[ASSET_DEPRECIATION_TAX_BLOCK_LINE] CHECK CONSTRAINT [CK_TAX_Values]
GO
ALTER TABLE [dbo].[MAS_TAX_BLOCK]  WITH CHECK ADD  CONSTRAINT [CK_TAX_BLOCK_OpeningSeed] CHECK  (([OpeningFinancialYear] IS NULL AND [OpeningAsOfDate] IS NULL AND [OpeningWDV] IS NULL OR [OpeningFinancialYear] IS NOT NULL AND [OpeningAsOfDate] IS NOT NULL AND [OpeningWDV] IS NOT NULL AND [OpeningWDV]>=(0)))
GO
ALTER TABLE [dbo].[MAS_TAX_BLOCK] CHECK CONSTRAINT [CK_TAX_BLOCK_OpeningSeed]
GO
