-- Unused Reports:

DECLARE @DateFrom Date

DECLARE @DateTo Date

SET @DateFrom = '2014-01-01'

SET @DateTo = '2014-06-30'

-- End debugging script ¡V
SELECT Name, Path, UserName

FROM Catalog INNER JOIN dbo.Users ON Catalog.CreatedByID = Users.UserID

WHERE Type = 2 AND

    Catalog.ItemID NOT IN

    (

        SELECT ExecutionLog.ReportID

        FROM ExecutionLog

         WHERE ExecutionLog.TimeStart BETWEEN @DateFrom AND @DateTo

    )

    ORDER BY Name