
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2015/6/10
Exec FS_SNPTC_PerfDaily
		@StartDate = '2015/5/1'
		,@EndDate = '2015/12/21'
		,@UserGroup = '187'
		,@Path ='[ALL]'
		,@ObjectName =NULL 
		,@countername =NULL;
*/
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNPTC_PerfDaily')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNPTC_PerfDaily] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNPTC_PerfDaily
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
and ( @Path = '[ALL]' OR @Path is NULL OR ( Path in (select txt_value from dbo.FS_SNPTC_ParseText2Table(@Path,',')) OR Name in (select txt_value from dbo.FS_SNPTC_ParseText2Table(@Path,',')) ))
and (@UserGroup is NULL OR
	 @UserGroup = '-1' OR
	(
	TopLevelHostManagedEntityRowID IN  ( 
	select TopLevelHostManagedEntityRowId FROM   dbo.FS_SNPTC_GetComputerList (@UserGroup)  )    
	)

)
INNER JOIN  
			   vRule ON vRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
 INNER JOIN  
			   vPerformanceRule ON vPerformanceRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
and (@CounterName is NULL OR countername in (select txt_value  from dbo.FS_SNPTC_ParseText2Table(@CounterName,',')))
and (@ObjectName is NULL OR isnull(objectname,vME.DisplayName) in( (select txt_value  from dbo.FS_SNPTC_ParseText2Table(@ObjectName,',')) ) )
where 
(DATEADD(dd, 0, DATEDIFF(dd, 0,  Dateadd(minute,@localZoneOffset ,vPerf.Datetime)  )) between @StartDate and @EndDate) 

 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SNPTC_PerfDaily] TO OpsMgrReader
GO

