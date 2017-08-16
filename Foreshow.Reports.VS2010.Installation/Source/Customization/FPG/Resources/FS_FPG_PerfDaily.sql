
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
	exec   FS_FPG_PerfDaily 
		@StartDate = '2016/5/1'
		--,@EndDate = '2013/5/30'
		--,@UserGroup='137'
		--,@Path = '[ALL]'
		--,@Path='RD-SQL01.FSRD.Foreshow'
		--,@ObjectName = N'LogicalDisk' 
		,@ObjectName = N'Processor Information,Processor,LogicalDisk,memory' 
		,@countername =N'% Processor Time,% Free space,% idle Time,PercentMemoryUsed,' 
*/
-- Date:		2016/11/25
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_FPG_PerfDaily', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_FPG_PerfDaily;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_FPG_PerfDaily')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_FPG_PerfDaily] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_FPG_PerfDaily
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

 /*convert to local datetime*/
select 
TopHost =  (select Name from vmanagedEntity TLH WITH(NOLOCK)  where TLH.managedEntityRowID = vME.TopLevelHostManagedEntityRowID)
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
 FROM     Perf.vPerfDaily as vPerf  WITH(NOLOCK)
INNER JOIN  
			   vPerformanceRuleInstance  WITH(NOLOCK) ON vPerformanceRuleInstance.PerformanceRuleInstanceRowId =  vPerf.PerformanceRuleInstanceRowId   
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vPerf.ManagedEntityRowId = vME.ManagedEntityRowId  
and ( @Path = '[ALL]' OR @Path is NULL OR ( Path in (select txt_value from dbo.FS_FPG_ParseText2Table(@Path,',')) OR Name in (select txt_value from dbo.FS_FPG_ParseText2Table(@Path,',')) ))
and (@UserGroup is NULL OR
	 @UserGroup = '-1' OR
	(
	TopLevelHostManagedEntityRowID IN  ( 
	select TopLevelHostManagedEntityRowId FROM   FS_FPG_GetComputerList(@UserGroup)  )    
	)

)
INNER JOIN  
			   vRule  WITH(NOLOCK) ON vRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
 INNER JOIN  
			   vPerformanceRule WITH(NOLOCK) ON vPerformanceRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
and (@CounterName is NULL OR countername in (select txt_value  from dbo.FS_FPG_ParseText2Table(@CounterName,',')))
and (@ObjectName is NULL OR isnull(objectname,vME.DisplayName) in( (select txt_value  from dbo.FS_FPG_ParseText2Table(@ObjectName,',')) ) )
where 
(DATEADD(dd, 0, DATEDIFF(dd, 0,  Dateadd(minute,@localZoneOffset ,vPerf.Datetime)  )) between @StartDate and @EndDate) 

 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_FPG_PerfDaily] TO OpsMgrReader
GO

