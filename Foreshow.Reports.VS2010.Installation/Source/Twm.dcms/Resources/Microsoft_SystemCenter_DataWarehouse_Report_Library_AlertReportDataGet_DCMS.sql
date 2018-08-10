
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet_DCMS 
	@LanguageCode=N'CHT'
	,@StartDate='2018-01-01 02:37:00'
	,@EndDate='2018-06-01 02:37:00'
	,@Severity=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
	,@Priority=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
	,@ObjectList=N'<Data><Objects><Object Use="Containment">287</Object></Objects></Data>'
	,@SiteName=NULL

exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet_DCMS
		@LanguageCode=N'CHT'
		,@StartDate='2018-01-01 07:12:00'
		,@EndDate='2018-05-31 07:12:00'
		,@Severity=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
		,@Priority=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
		,@ObjectList=N'<Data><Objects><Object Use="Self">144</Object></Objects></Data>'
		,@SiteName=NULL;
*/
/****** Object:  StoredProcedure [dbo].[Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet_DCMS]    Script Date: 05/31/2018 16:35:16 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet_DCMS')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet_DCMS] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE [dbo].[Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet_DCMS]
	@StartDate datetime,
	@EndDate datetime,
	@ObjectList xml,
	@Severity xml,
	@Priority xml,
	@SiteName nvarchar(256),
    @LanguageCode varchar(3) = 'ENU'
AS
BEGIN 
  SET NOCOUNT ON

  DECLARE @Error int
  DECLARE @ExecError int

  CREATE TABLE #ObjectList (ManagedEntityRowId int)

  SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  CREATE TABLE #SeverityList (Severity tinyint)

  SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  CREATE TABLE #PriorityList (Priority tinyint)

  SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  CREATE TABLE #TempAlert
  (
	AlertName nvarchar(256) COLLATE database_default,
	Severity tinyint,
	Priority tinyint,
	ManagedEntityRowId int,
	LastRaisedTime datetime,
	FirstRaisedTime datetime,
    AlertDescription nvarchar(max) COLLATE database_default,
	RepeatCount int,
	SiteName nvarchar(256) COLLATE database_default, 
	AlertProblemGuid uniqueidentifier
  )	

  SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  INSERT INTO #ObjectList (ManagedEntityRowId)
  EXECUTE @ExecError = [Microsoft_SystemCenter_DataWarehouse_Report_Library_ReportObjectListParse]
    @ObjectList = @ObjectList,
    @StartDate = @StartDate,
    @EndDate = @EndDate

  SET @Error = @@ERROR
  IF @Error <> 0 OR @ExecError <> 0 GOTO QuitError

  INSERT INTO #SeverityList (Severity)
  SELECT SeverityList.Severity.value('.','tinyint')
  FROM @Severity.nodes('/Data/Value') AS SeverityList(Severity)

  SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  INSERT INTO #PriorityList (Priority)
  SELECT PriorityList.Priority.value('.','tinyint') AS Priority
  FROM @Priority.nodes('/Data/Value') AS PriorityList(Priority)

  SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  INSERT INTO #TempAlert
	SELECT 
		Alert.vAlert.AlertName,Alert.vAlert.Severity,Alert.vAlert.Priority,Alert.vAlert.ManagedEntityRowId,
		MAX(Alert.vAlert.RaisedDateTime) AS LastRaisedTime,
		MIN(Alert.vAlert.RaisedDateTime) AS FirstRaisedTime,
        MIN(Alert.vAlert.AlertDescription) AS AlertDescription,
		COUNT(*) AS RepeatCount,
		Alert.vAlert.SiteName, 
		Alert.vAlert.AlertProblemGuid
	FROM 
		Alert.vAlert
        INNER JOIN #ObjectList ON #ObjectList.ManagedEntityRowId = Alert.vAlert.ManagedEntityRowId
        INNER JOIN #SeverityList ON #SeverityList.Severity = Alert.vAlert.Severity
        INNER JOIN #PriorityList ON #PriorityList.Priority = Alert.vAlert.Priority
	WHERE 
		Alert.vAlert.RaisedDateTime >= @StartDate AND
		Alert.vAlert.RaisedDateTime < @EndDate AND 
		(@SiteName IS NULL OR Alert.vAlert.SiteName = @SiteName)
	GROUP BY
		Alert.vAlert.AlertName,Alert.vAlert.Severity,Alert.vAlert.Priority,Alert.vAlert.ManagedEntityRowId,
		Alert.vAlert.SiteName, Alert.vAlert.AlertProblemGuid

  SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

/* ------------------------------ */

SELECT 
	TempAlert.AlertName, TempAlert.Severity,TempAlert.Priority, TempAlert.ManagedEntityRowId,
	TempAlert.LastRaisedTime, TempAlert.FirstRaisedTime,
    TempAlert.AlertDescription,	TempAlert.RepeatCount,
	TempAlert.SiteName, TempAlert.AlertProblemGuid,

	vManagedEntity.ManagedEntityDefaultName,vManagedEntity.ManagedEntityGuid,
	vManagedEntity.Path, 
    ISNULL(vDisplayString.Name,vManagedEntityType.ManagedEntityTypeDefaultName)AS DisplayName,
	vManagementGroup.ManagementGroupDefaultName,vManagementGroup.ManagementGroupGuid,
	vManagedEntityTypeImage.Image
	,Admin = dbo.FS_Twm_Dcms_Admin(vManagedEntity.Path, vManagedEntity.ManagedEntityDefaultName, vDisplayString.Name)
FROM
	#TempAlert AS TempAlert INNER JOIN
    vManagedEntity ON TempAlert.ManagedEntityRowId = vManagedEntity.ManagedEntityRowId INNER JOIN 
    vManagedEntityType ON vManagedEntityType.ManagedEntityTypeRowId = vManagedEntity.ManagedEntityTypeRowId INNER JOIN
    vManagementGroup ON vManagementGroup.ManagementGroupRowId = vManagedEntity.ManagementGroupRowId LEFT OUTER JOIN
	vManagedEntityTypeImage ON vManagedEntityTypeImage.ManagedEntityTypeRowId = vManagedEntity.ManagedEntityTypeRowId AND
    vManagedEntityTypeImage.ImageCategory ='u16x16Icon' LEFT OUTER JOIN 
    vDisplayString ON vManagedEntityType.ManagedEntityTypeGuid = vDisplayString.ElementGuid AND 
	vDisplayString.LanguageCode = @LanguageCode
  SET @Error = @@ERROR

QuitError:
  DROP TABLE #ObjectList
  DROP TABLE #SeverityList
  DROP TABLE #PriorityList
  DROP TABLE #TempAlert
  RETURN @Error
END

GO


