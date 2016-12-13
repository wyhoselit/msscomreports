SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/25
/*

EXEC 	[dbo].[FS_SPTC_CPUReport]
		@StartDate = '2016/12/1'
		,@EndDate = '2016/12/31'
		,@PreStartDate =  '2016/11/1'
		,@PreEndDate = '2013/5/19'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@UserGroup='137'
		,@Servers = '[ALL]' --'ACS'  --
		,@Aggregation = 'Daily'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SPTC_CPUReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SPTC_CPUReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SPTC_CPUReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@PreStartDate datetime,
	@PreEndDate datetime = NULL,
	@PerfHours nchar(100) = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@Aggregation nchar(10) =NULL
WITH ENCRYPTION 
AS
BEGIN



/********SSRS Start***********/


set nocount on
	DECLARE @Error int
	DECLARE @ExecError int
	Declare @ThisAggregation nchar(10);

select @ThisAggregation = @Aggregation;
if @ThisAggregation is null or @ThisAggregation = ''
Begin 
	select @ThisAggregation = 'Daily'
End

Declare @TempPerf Table
(
   TopHost nvarchar(max)
,ManagedEntityRowId int
,ManagedEntityTypeRowId int
,TopLevelHostManagedEntityRowId int
,FullName nvarchar(max)
,Path nvarchar(max)
,Name  nvarchar(max)
,DisplayName nvarchar(max)
,ManagedEntityDefaultName nvarchar(max)
,RuleRowId int
,RuleSystemName nvarchar(256)
,RuleDefaultName nvarchar(256)
,RuleDefaultDescription nvarchar(max)
,ObjectName nvarchar(256)
,CounterName nvarchar(256)
,MultiInstanceInd bit
,LastReceivedDateTime Datetime
,InstanceName nvarchar(256)
,Datetime DateTime
,SampleCount int
,AverageValue float
,MinValue float
,MaxValue float
,StandardDeviation float
)
Declare @PreTempPerf Table
(
   TopHost nvarchar(max)
,ManagedEntityRowId int
,ManagedEntityTypeRowId int
,TopLevelHostManagedEntityRowId int
,FullName nvarchar(max)
,Path nvarchar(max)
,Name  nvarchar(max)
,DisplayName nvarchar(max)
,ManagedEntityDefaultName nvarchar(max)
,RuleRowId int
,RuleSystemName nvarchar(256)
,RuleDefaultName nvarchar(256)
,RuleDefaultDescription nvarchar(max)
,ObjectName nvarchar(256)
,CounterName nvarchar(256)
,MultiInstanceInd bit
,LastReceivedDateTime Datetime
,InstanceName nvarchar(256)
,Datetime DateTime
,SampleCount int
,AverageValue float
,MinValue float
,MaxValue float
,StandardDeviation float

)
Declare @CPUInfo TABLE
(
 TopLevelHostManagedEntityRowId int,
 Path nvarchar(max),
 Server nvarchar(max),
 [Logical Processors] int,
PropertyXml xml
)

insert into @CPUInfo
exec FS_SPTC_GetCPUInfo @Path=@Servers



declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor Information,Processor'  ;
select @CounterFilter = N'% Processor Time' ;


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SPTC_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	
	insert into @PreTempPerf 
	exec   FS_SPTC_PerfHourly  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;


	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SPTC_ParseText2Table(@PerfHours,',') )
	 delete from @PreTempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SPTC_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SPTC_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	insert into @PreTempPerf 
		exec   FS_SPTC_PerfDaily  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

delete from @TempPerf where  
					InstanceName <> '_Total' 
delete from @PreTempPerf where  
					InstanceName <> '_Total' 

 SET @Error = @@ERROR

  
select CP.TopHost
		, [CPUInfo] = cpuinfo.[Logical Processors]
		, currentMaxValue =  CP.maxValue 
		, currentAvgValue = CP.AverageValue 
		, prevMaxValue = CPP.maxValue 
		, prevAvgValue = CPP.AverageValue
	 FROM
	(select TopHost, TopLevelHostManagedEntityRowId,  maxValue = AVG(MaxValue),AverageValue = avg(AverageValue) 
			from @TempPerf
					 GROUP By TopHost, TopLevelHostManagedEntityRowId) 
	CP 
	left join 
	(select TopLevelHostManagedEntityRowId, TopHost, maxValue = AVG(MaxValue), AverageValue = AVG(AverageValue)
		from @PreTempPerf 
					Group by TopLevelHostManagedEntityRowId,TopHost) CPP
	on CPP.TopLevelHostManagedEntityRowId = CP.TopLevelHostManagedEntityRowId
	left join 
	(select TopLevelHostManagedEntityRowId, [Logical Processors] from @CPUInfo) cpuinfo
	on cpuinfo.TopLevelHostManagedEntityRowId = CP.TopLevelHostManagedEntityRowId
	
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SPTC_CPUReport] TO OpsMgrReader
GO




