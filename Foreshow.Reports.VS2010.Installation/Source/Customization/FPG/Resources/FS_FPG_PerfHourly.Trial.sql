
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
	exec   FS_FPG_PerfHourly 
		@StartDate = '2016/11/1'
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

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_FPG_PerfHourly')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_FPG_PerfHourly] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_FPG_PerfHourly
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
  DECLARE @maxview int
  DECLARE @hostview int
  
  select @maxview = 12 , @hostview = 10
  
  
  
	-- comment: sp_password 
  if @EndDate is null 
	begin set @EndDate =  CONVERT(DATETIME, CONVERT(varchar(11),GETDATE(), 111 ) + ' 23:59:59', 111)
	end
	Else
	begin
		set @EndDate = CONVERT(DATETIME, CONVERT(varchar(11),@EndDate, 111 ) + ' 23:59:59', 111)
	end

Declare @TimeZoneOffset int
SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
Declare @localZoneOffset int
SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());

--Convert to UTC Time
--set @StartDate = Dateadd(minute,@TimeZoneOffset ,@StartDate)
--set @EndDate = Dateadd(minute,@TimeZoneOffset,@EndDate)
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  select 	TopHost = 
	CASE
		when  DR <= @hostview then
	   TopHost
	   ELSE
		case  when  CHARINDEX('.',  TopHost  )>0 then LEFT(TopHost,CHARINDEX('.',  TopHost  ) -1) + '@Foreshow.trial'
				 else TopHost  + '@Foreshow.trial'
		end
		
	END
,PF.ManagedEntityRowId
,PF.ManagedEntityTypeRowId
,PF.TopLevelHostManagedEntityRowId
,PF.FullName
,PF.Path
,PF.Name
,PF.DisplayName
,PF.ManagedEntityDefaultName
,PF.RuleRowId
,PF.RuleSystemName
,PF.RuleDefaultName
,PF.RuleDefaultDescription
,PF.ObjectName
,PF.CounterName
,PF.MultiInstanceInd
,PF.LastReceivedDateTime 
,PF.InstanceName
,PF.Datetime 
,PF.SampleCount
,PF.AverageValue
,PF.MinValue
,PF.MaxValue
,PF.StandardDeviation
  from 
(
select 
		DR = DENSE_RANK()  over 	(ORDER by (select ''+Name from vmanagedEntity TLH where TLH.managedEntityRowID = vME.TopLevelHostManagedEntityRowID  FOR XML PATH('')  )   ) 
		, TopHost = (select ''+Name from vmanagedEntity TLH where TLH.managedEntityRowID = vME.TopLevelHostManagedEntityRowID  FOR XML PATH('')  )  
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
		and ( @Path = '[ALL]' OR @Path is NULL OR ( Path in (select txt_value from dbo.FS_FPG_ParseText2Table(@Path,',')) OR Name in (select txt_value from dbo.FS_FPG_ParseText2Table(@Path,',')) ))
		and (@UserGroup is NULL OR
			 @UserGroup = '-1' OR
			(
			TopLevelHostManagedEntityRowID IN  ( 
			select TopLevelHostManagedEntityRowId FROM   FS_FPG_GetComputerList(@UserGroup)   )    
			)

		)
		INNER JOIN  
					   vRule ON vRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
		 INNER JOIN  
					   vPerformanceRule ON vPerformanceRule.RuleRowId = vPerformanceRuleInstance.RuleRowId 
		and (@CounterName is NULL OR countername in (select txt_value  from dbo.FS_FPG_ParseText2Table(@CounterName,',')))
		and (@ObjectName is NULL OR isnull(objectname,vME.DisplayName) in( (select txt_value  from dbo.FS_FPG_ParseText2Table(@ObjectName,',')) ) )
		where 
		( Dateadd(minute,@localZoneOffset , Datetime)  >= @StartDate and Dateadd(minute,@localZoneOffset , Datetime) < @EndDate) 

) as PF
where PF.DR <= @maxview


 SET @Error = @@ERROR
  
  
QuitError:
  RETURN @Error  


END
GO


GRANT EXECUTE ON dbo.[FS_FPG_PerfHourly] TO OpsMgrReader
GO

