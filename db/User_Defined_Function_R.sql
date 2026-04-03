USE [AssetMangementSusystem_IISPL]
GO
/****** Object:  UserDefinedFunction [dbo].[fn_tax_180day_classify]    Script Date: 24/03/2026 4:55:41 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   FUNCTION [dbo].[fn_tax_180day_classify]
(
    @PutToUseDate date,
    @FYStart      date,
    @FYEnd        date
)
RETURNS TABLE
AS
RETURN
SELECT
    CutOffDate = DATEADD(day, -179, @FYEnd),  -- Put-to-use on/before this => >=180 days (typically around 3-Oct)
    DaysUsed =
        CASE
            WHEN @PutToUseDate IS NULL THEN 0
            WHEN @PutToUseDate > @FYEnd THEN 0
            WHEN @PutToUseDate < @FYStart THEN DATEDIFF(day, @FYStart, DATEADD(day,1,@FYEnd))
            ELSE DATEDIFF(day, @PutToUseDate, DATEADD(day,1,@FYEnd))
        END,
    IsEligible =
        CASE
            WHEN @PutToUseDate IS NULL THEN 0
            WHEN @PutToUseDate > @FYEnd THEN 0
            ELSE 1
        END,
    IsHalfRate =
        CASE
            WHEN @PutToUseDate IS NULL THEN 1
            WHEN @PutToUseDate > @FYEnd THEN 1
            WHEN
                CASE
                    WHEN @PutToUseDate < @FYStart THEN DATEDIFF(day, @FYStart, DATEADD(day,1,@FYEnd))
                    ELSE DATEDIFF(day, @PutToUseDate, DATEADD(day,1,@FYEnd))
                END < 180
            THEN 1 ELSE 0
        END;
GO
/****** Object:  UserDefinedFunction [dbo].[fn_depr_tax_block_lines]    Script Date: 24/03/2026 4:55:41 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[fn_depr_tax_block_lines]
(
    @FinancialYear smallint,
    @PeriodStart date,
    @PeriodEnd date
)
RETURNS TABLE
AS
RETURN
(
    WITH FY AS
    (
        SELECT
            FYStart = DATEFROMPARTS(@FinancialYear, 4, 1),
            FYEnd = DATEADD(DAY, -1, DATEADD(YEAR, 1, DATEFROMPARTS(@FinancialYear, 4, 1)))
    ),
    PrevPosted AS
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
    ),
    Openings AS
    (
        SELECT
            B.TaxBlockId,
            RateAnnual = CAST(CASE WHEN B.RateAnnual > 1 THEN (B.RateAnnual / 100.0) ELSE B.RateAnnual END AS decimal(9,6)),
            OpeningWDV = CAST(COALESCE(P.ClosingWDV, CASE WHEN B.OpeningFinancialYear = @FinancialYear THEN B.OpeningWDV END, 0) AS decimal(18,2))
        FROM dbo.MAS_TAX_BLOCK B
        LEFT JOIN PrevPosted P ON P.TaxBlockId = B.TaxBlockId AND P.rn = 1
    ),
    AdditionsRaw AS
    (
        SELECT
            A.TaxBlockId,
            A.TaxCapitalizedCost,
            C.IsHalfRate,
            C.IsEligible
        FROM dbo.ASSET_REGISTER A
        CROSS JOIN FY
        CROSS APPLY dbo.fn_tax_180day_classify(A.PutToUseDate, FY.FYStart, FY.FYEnd) C
        WHERE A.TaxBlockId IS NOT NULL
          AND ISNULL(A.IsDeleted, 0) = 0
          AND ISNULL(A.IsDepreciable, 0) = 1
          AND ISNULL(A.TaxCapitalizedCost, 0) > 0
          AND A.PutToUseDate IS NOT NULL
          AND A.PutToUseDate >= FY.FYStart
          AND A.PutToUseDate <= FY.FYEnd
    ),
    Additions AS
    (
        SELECT
            AR.TaxBlockId,
            AdditionsGE180 = CAST(SUM(CASE WHEN AR.IsEligible = 1 AND AR.IsHalfRate = 0 THEN AR.TaxCapitalizedCost ELSE 0 END) AS decimal(18,2)),
            AdditionsLT180 = CAST(SUM(CASE WHEN AR.IsEligible = 1 AND AR.IsHalfRate = 1 THEN AR.TaxCapitalizedCost ELSE 0 END) AS decimal(18,2))
        FROM AdditionsRaw AR
        GROUP BY AR.TaxBlockId
    ),
    Sales AS
    (
        SELECT
            A.TaxBlockId,
            SaleProceeds = CAST(SUM(COALESCE(A.DisposalProceeds, 0)) AS decimal(18,2))
        FROM dbo.ASSET_REGISTER A
        CROSS JOIN FY
        WHERE A.TaxBlockId IS NOT NULL
          AND ISNULL(A.IsDeleted, 0) = 0
          AND A.DisposalDate >= FY.FYStart
          AND A.DisposalDate <= FY.FYEnd
        GROUP BY A.TaxBlockId
    ),
    Final AS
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
    ),
    Calc AS
    (
        SELECT
            F.*,
            FullBase = CAST(F.OpeningWDV + F.AdditionsGE180 AS decimal(18,2)),
            SaleToFull = CAST(CASE WHEN F.SaleProceeds <= F.OpeningWDV + F.AdditionsGE180 THEN F.SaleProceeds ELSE F.OpeningWDV + F.AdditionsGE180 END AS decimal(18,2))
        FROM Final F
    ),
    Calc2 AS
    (
        SELECT
            C.TaxBlockId,
            C.OpeningWDV,
            C.AdditionsGE180,
            C.AdditionsLT180,
            C.SaleProceeds,
            FullBaseAfterSale = CAST(C.FullBase - C.SaleToFull AS decimal(18,2)),
            HalfBaseAfterSale = CAST(
                CASE
                    WHEN C.SaleProceeds > C.SaleToFull AND C.AdditionsLT180 > (C.SaleProceeds - C.SaleToFull) THEN C.AdditionsLT180 - (C.SaleProceeds - C.SaleToFull)
                    WHEN C.SaleProceeds > C.SaleToFull THEN 0
                    ELSE C.AdditionsLT180
                END AS decimal(18,2)),
            C.RateAnnual
        FROM Calc C
    )
    SELECT
        C2.TaxBlockId,
        C2.OpeningWDV,
        C2.AdditionsGE180,
        C2.AdditionsLT180,
        C2.SaleProceeds,
        DepreciationFull = CAST(ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) AS decimal(18,2)),
        DepreciationHalf = CAST(ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2) AS decimal(18,2)),
        TotalDepreciation = CAST(ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) + ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2) AS decimal(18,2)),
        ClosingWDV = CAST(
            CASE
                WHEN C2.FullBaseAfterSale + C2.HalfBaseAfterSale - (ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) + ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2)) < 0
                    THEN 0
                ELSE C2.FullBaseAfterSale + C2.HalfBaseAfterSale - (ROUND(C2.FullBaseAfterSale * C2.RateAnnual, 2) + ROUND(C2.HalfBaseAfterSale * C2.RateAnnual * 0.5, 2))
            END AS decimal(18,2))
    FROM Calc2 C2
    CROSS JOIN FY
    WHERE (@PeriodStart = FY.FYStart AND @PeriodEnd = FY.FYEnd)
      AND (C2.OpeningWDV <> 0 OR C2.AdditionsGE180 <> 0 OR C2.AdditionsLT180 <> 0 OR C2.SaleProceeds <> 0)
);
GO
/****** Object:  UserDefinedFunction [dbo].[fn_depr_books_lines]    Script Date: 24/03/2026 4:55:41 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[fn_depr_books_lines]
(
    @PeriodStart date,
    @PeriodEnd date
)
RETURNS TABLE
AS
RETURN
(
    WITH Base AS
    (
        SELECT
            A.AssetId,
            MethodCode = LTRIM(RTRIM(ISNULL(A.BooksMethodId, ''))),
            MethodName = UPPER(ISNULL(LUM.LUDesc, A.BooksMethodId)),
            A.BooksUsefulLifeMonths,
            RateAnnualRaw = CAST(COALESCE(
                A.BooksRateAnnual,
                CASE WHEN A.BooksUsefulLifeMonths > 0 THEN CAST(12.0 / A.BooksUsefulLifeMonths AS decimal(18,8)) END
            ) AS decimal(18,8)),
            A.ReadyToUseDate,
            A.DisposalDate,
            NextDepDate = CASE WHEN A.BooksLastDepToDate IS NULL THEN NULL ELSE DATEADD(DAY, 1, A.BooksLastDepToDate) END,
            CostBase = CAST(COALESCE(A.BooksOpeningGrossValue, A.GrossBookValue, 0) AS decimal(18,2)),
            OpeningNetValue = CAST(COALESCE(
                A.BooksLastClosingNV,
                CASE
                    WHEN A.BooksOpeningGrossValue IS NOT NULL AND A.BooksOpeningAccumDep IS NOT NULL
                        THEN A.BooksOpeningGrossValue - A.BooksOpeningAccumDep
                    ELSE A.GrossBookValue
                END,
                0
            ) AS decimal(18,2)),
            ResidualValue = CAST(CASE
                WHEN A.BooksResidualValue IS NOT NULL THEN A.BooksResidualValue
                WHEN A.BooksResidualPercent IS NOT NULL THEN ROUND(COALESCE(A.BooksOpeningGrossValue, A.GrossBookValue, 0) * A.BooksResidualPercent / 100.0, 2)
                ELSE 0
            END AS decimal(18,2)),
            IsWdv = CASE
                WHEN UPPER(ISNULL(LUM.LUDesc, '')) LIKE '%WDV%' OR UPPER(ISNULL(A.BooksMethodId, '')) IN ('WDV','37')
                    THEN 1
                ELSE 0
            END
        FROM dbo.ASSET_REGISTER A
        LEFT JOIN dbo.LU_DETAILS LUM
            ON LUM.LUMasterID = 6
           AND LUM.LUID = TRY_CONVERT(int, A.BooksMethodId)
        WHERE ISNULL(A.IsDeleted, 0) = 0
          AND ISNULL(A.IsDepreciable, 0) = 1
          AND ISNULL(A.BooksIsDepBlocked, 0) = 0
          AND A.ReadyToUseDate IS NOT NULL
          AND A.ReadyToUseDate <= @PeriodEnd
          AND ISNULL(LTRIM(RTRIM(A.BooksMethodId)), '') <> ''
    ),
    Norm AS
    (
        SELECT
            B.*,
            RateAnnual = CAST(CASE WHEN B.RateAnnualRaw > 1 THEN (B.RateAnnualRaw / 100.0) ELSE B.RateAnnualRaw END AS decimal(9,6))
        FROM Base B
    ),
    SpanPrep AS
    (
        SELECT
            N.*,
            StartDateUsed =
                CASE
                    WHEN N.NextDepDate IS NOT NULL
                         AND N.NextDepDate > CASE WHEN N.ReadyToUseDate > @PeriodStart THEN N.ReadyToUseDate ELSE @PeriodStart END
                        THEN N.NextDepDate
                    ELSE CASE WHEN N.ReadyToUseDate > @PeriodStart THEN N.ReadyToUseDate ELSE @PeriodStart END
                END,
            EndDateUsed =
                CASE
                    WHEN N.DisposalDate IS NOT NULL AND N.DisposalDate < @PeriodEnd THEN N.DisposalDate
                    ELSE @PeriodEnd
                END
        FROM Norm N
    ),
    Calc AS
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
            RawDep =
                CASE
                    WHEN S.IsWdv = 1
                        THEN CAST(S.OpeningNetValue * S.RateAnnual * (DATEDIFF(DAY, S.StartDateUsed, S.EndDateUsed) + 1) / 365.0 AS decimal(18,6))
                    ELSE CAST(
                        CASE
                            WHEN S.CostBase > S.ResidualValue
                                THEN (S.CostBase - S.ResidualValue) * S.RateAnnual * (DATEDIFF(DAY, S.StartDateUsed, S.EndDateUsed) + 1) / 365.0
                            ELSE 0
                        END AS decimal(18,6))
                END
        FROM SpanPrep S
        WHERE S.StartDateUsed <= S.EndDateUsed
          AND S.RateAnnual IS NOT NULL
          AND S.RateAnnual > 0
          AND S.OpeningNetValue > S.ResidualValue
    )
    SELECT
        C.AssetId,
        C.MethodCode,
        UsefulLifeMonths = C.BooksUsefulLifeMonths,
        C.RateAnnual,
        C.StartDateUsed,
        C.EndDateUsed,
        C.DaysDepreciated,
        C.OpeningNetValue,
        DepreciationExpense = CAST(ROUND(
            CASE
                WHEN C.RawDep < 0 THEN 0
                WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue)
                ELSE C.RawDep
            END, 2) AS decimal(18,2)),
        ClosingNetValue = CAST(
            CASE
                WHEN C.OpeningNetValue - ROUND(
                        CASE
                            WHEN C.RawDep < 0 THEN 0
                            WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue)
                            ELSE C.RawDep
                        END, 2) < C.ResidualValue
                    THEN C.ResidualValue
                ELSE C.OpeningNetValue - ROUND(
                        CASE
                            WHEN C.RawDep < 0 THEN 0
                            WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue)
                            ELSE C.RawDep
                        END, 2)
            END AS decimal(18,2)),
        IsFullyDepAfterRun = CAST(
            CASE
                WHEN C.OpeningNetValue - ROUND(
                        CASE
                            WHEN C.RawDep < 0 THEN 0
                            WHEN C.RawDep > (C.OpeningNetValue - C.ResidualValue) THEN (C.OpeningNetValue - C.ResidualValue)
                            ELSE C.RawDep
                        END, 2) <= (C.ResidualValue + 0.01)
                    THEN 1 ELSE 0
            END AS bit)
    FROM Calc C
);
GO
/****** Object:  UserDefinedFunction [dbo].[fn_fy_bounds]    Script Date: 24/03/2026 4:55:41 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[fn_fy_bounds](@FinancialYear SMALLINT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        CAST(DATEFROMPARTS(@FinancialYear, 4, 1) AS DATE) AS FYStart,
        CAST(DATEADD(DAY, -1, DATEFROMPARTS(@FinancialYear + 1, 4, 1)) AS DATE) AS FYEnd
);
GO
