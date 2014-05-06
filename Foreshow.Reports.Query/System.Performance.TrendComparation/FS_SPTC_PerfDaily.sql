
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/17
Exec FS_SPTC_PerfDaily
		@StartDate = '2013/5/20',
		@EndDate = '2013/5/21',
		@UserGroup = '137',
		@Path ='[ALL]',
		@ObjectName =NULL ,
		@countername =NULL;

-- =============================================
--IF OBJECT_ID ( 'dbo.FS_SPTC_PerfDaily', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_SPTC_PerfDaily;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SPTC_PerfDaily')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SPTC_PerfDaily] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SPTC_PerfDaily
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Path nvarchar(max) = NULL,
	@ObjectName nvarchar(max) = NULL,
	@countername nvarchar(max) = NULL
WITH ENCRYPTION 
AS
BEGIN
set nocount on
  DECLARE @Error int
  DECLARE @ExecError int
  
--remove hour min sec....
  
if @StartDate is not null set @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, @StartDate ))
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  
--remove hour min sec....
if @EndDate is not null set @EndDate = DATEADD(dd, 0, DATEDIFF(dd, 0, @EndDate ))
else
	set @EndDate = GETDATE()
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  
	-- comment: sp_password 
 
Declare @TimeZoneOffset int
SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());

Declare @localZoneOffset int
SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());

--Convert to UTC Time
-- set @StartDate = Dateadd(minute,@TimeZoneOffset ,@StartDate)
-- set @EndDate = Dateadd(minute,@TimeZoneOffset,@EndDate)

--Print @StartDate
--Print @EndDate

;WITH toplevelhost (toplevelhostmanagedentityrowid)
AS 
(
select toplevelhostmanagedentityrowid from vmanagedentity where 
 managedentityrowid in (
	select  targetmanagedentityrowid from vRelationship 
		where( 
		sourcemanagedentityrowid in (select int_value from dbo.FS_SPTC_ParseText2Table(@UserGroup,',')) 
		OR 
		( @UserGroup='-1' or @UserGroup is null	)
	)
	)
)
 /*convert to local datetime*/
select 
TopHost =  (select Name from vmanagedEntity TLH where TLH.managedEntityRowID = vME.TopLevelHostManagedEntityRowID)
,vME.ManagedEntityRowId
,vME.ManagedEntityTypeRowId
,vME.TopLevelHostManagedEntityRowId
,vME.FullName
,vMe.Path
,vME.Name
,vMe.DisplayName
,vMe.ManagedEntityDefaultName
,vRule.RuleRowId
,vRule.RuleSystemName
,vRule.RuleDefaultName
,vRule.RuleDefaultDescription
,vPerformanceRule.ObjectName
,vPerformanceRule.CounterName
,vPerformanceRule.MultiInstanceInd
,LastReceivedDateTime = Dateadd(minute,@localZoneOffset ,vPerformanceRule.LastReceivedDateTime)
,vPerformanceRuleInstance.InstanceName
,Datetime = Dateadd(minute,@localZoneOffset ,vPerf.Datetime) 
,vPerf.SampleCount
,vPerf.AverageValue
,vPerf.MinValue
,vPerf.MaxValue
,vPerf.StandardDeviation
 FROM     Perf.vPerfDaily as vPerf  
INNER JOIN  
			   vPerformanceRuleInstance ON vPerformanceRuleInstance.PerformanceRuleInstanceRowId =  vPerf.PerformanceRuleInstanceRowId   
 INNER JOIN  
			   vManagedEntity vME ON vPerf.ManagedEntityRowId = vME.ManagedEntityRowId  
and ( @Path = '[ALL]' OR @Path is NULL OR ( Path in (select txt_value from dbo.FS_SPTC_ParseText2Table(@Path,',')) OR Name in (select txt_value from dbo.FS_SRU_ParseText2Table(@Path,',')) ))
and (@UserGroup is NULL OR
	 @UserGroup = '-1' OR
	(
	TopLevelHostManagedEntityRowID IN  ( 
	select TopLevelHostManagedEntityRowId FROM   toplevelhost  )    
	)

)
INNER JOIN  
			   vRule ON vRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
 INNER JOIN  
			   vPerformanceRule ON vPerformanceRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
and (@CounterName is NULL OR countername in (select txt_value  from dbo.FS_SRU_ParseText2Table(@CounterName,',')))
and (@ObjectName is NULL OR isnull(objectname,vME.DisplayName) in( (select txt_value  from dbo.FS_SRU_ParseText2Table(@ObjectName,',')) ) )
where 
(DATEADD(dd, 0, DATEDIFF(dd, 0,  Dateadd(minute,@localZoneOffset ,vPerf.Datetime)  )) between @StartDate and @EndDate) 

 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SRU_PerfDaily] TO OpsMgrReader
GO

