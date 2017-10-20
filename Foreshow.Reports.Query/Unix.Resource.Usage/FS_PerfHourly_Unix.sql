
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2013/11/6
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_PerfHourly_Unix')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_PerfHourly_Unix] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_PerfHourly_Unix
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
  
	-- comment: sp_password 
if @EndDate is null set @EndDate = GETDATE()

Declare @TimeZoneOffset int
SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
Declare @localZoneOffset int
SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());

--Convert to UTC Time
--set @StartDate = Dateadd(minute,@TimeZoneOffset ,@StartDate)
--set @EndDate = Dateadd(minute,@TimeZoneOffset,@EndDate)
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  
;WITH toplevelhost (toplevelhostmanagedentityrowid)
AS 
(
select toplevelhostmanagedentityrowid from vmanagedentity where 
 managedentityrowid in (
	select  targetmanagedentityrowid from vRelationship 
		where( 
		sourcemanagedentityrowid in (select int_value from dbo.FS_ParseText2Table_Unix(@UserGroup,',')) 
		OR 
		( @UserGroup='-1' or @UserGroup is null )
	)
	)
)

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
 FROM     Perf.vPerfHourly as vPerf  
INNER JOIN  
			   vPerformanceRuleInstance ON vPerformanceRuleInstance.PerformanceRuleInstanceRowId =  vPerf.PerformanceRuleInstanceRowId   
 INNER JOIN  
			   vManagedEntity vME ON vPerf.ManagedEntityRowId = vME.ManagedEntityRowId  
and ( @Path = '[ALL]' OR @Path is NULL OR ( Path in (select txt_value from dbo.FS_ParseText2Table_Unix(@Path,',')) OR Name in (select txt_value from dbo.FS_ParseText2Table_Unix(@Path,',')) ))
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
and (@CounterName is NULL OR countername in (select txt_value  from dbo.FS_ParseText2Table_Unix(@CounterName,',')))
and (@ObjectName is NULL OR isnull(objectname,vME.DisplayName) in( (select txt_value  from dbo.FS_ParseText2Table_Unix(@ObjectName,',')) ) )
where 
( Dateadd(minute,@localZoneOffset , Datetime)  >= @StartDate and Dateadd(minute,@localZoneOffset , Datetime) < @EndDate) 

 SET @Error = @@ERROR
  
  
QuitError:
  RETURN @Error  


END
GO


GRANT EXECUTE ON dbo.[FS_PerfHourly_Unix] TO OpsMgrReader
GO

