SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/25
/*

EXEC 	[dbo].[FS_SNPTC_MEMReport]
		@StartDate = '2015/5/29'
		,@EndDate = '2015/5/31'
		,@PreStartDate =  '2015/5/20'
		,@PreEndDate = '2015/5/29'
		,@UserGroup='187'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@Servers = '[ALL]' --'ACS' , --
		-- @MemObject = 'Memory,Paging File',
		-- @MemCounter = '% Used Memory',
		,@Aggregation = 'Daily'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNPTC_MEMReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNPTC_MEMReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNPTC_MEMReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@PreStartDate datetime,
	@PreEndDate datetime = NULL,
	@PerfHours nchar(100) = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@MemObject nchar(100) =NULL,
	@MemCounter nchar(100) =NULL,
	@Aggregation nchar(10) =NULL
WITH ENCRYPTION 
AS
BEGIN



/********SSRS Start***********/


set nocount on
	DECLARE @Error int
	DECLARE @ExecError int
	Declare @ThisAggregation nchar(10);
	Declare @ThisMemObject nchar(100);
	Declare @ThisMemCounter nchar(100);
	
select @ThisAggregation = @Aggregation;
if @ThisAggregation is null or @ThisAggregation = ''
Begin 
	select @ThisAggregation = 'Daily'
End

select @ThisMemObject = @MemObject
if @ThisMemObject is null or @ThisMemObject  =''
Begin
	select @ThisMemObject = 'memory'
End
else

select @ThisMemCounter = @MemCounter
if @ThisMemCounter is null or @ThisMemCounter  =''
Begin
	select @ThisMemCounter = '% Used Memory,Available MBytes Memory,Used Memory MBytes'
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
Declare @MemInfo TABLE
(
 TopLevelHostManagedEntityRowId int,
 Path nvarchar(max),
 Server nvarchar(max),
 [Physical Memory (KB)] int,
 [Physical Memory (MB)] int,
PropertyXml xml
)
/*
insert into @MemInfo
exec FS_SNPTC_GETMemInfo @Servers
*/

declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = @ThisMemObject ;
select @CounterFilter = @ThisMemCounter ;


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SNPTC_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	
	insert into @PreTempPerf 
	exec   FS_SNPTC_PerfHourly  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;


	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNPTC_ParseText2Table(@PerfHours,',') )
	 delete from @PreTempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNPTC_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SNPTC_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	insert into @PreTempPerf 
		exec   FS_SNPTC_PerfDaily  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End



 SET @Error = @@ERROR
-- known bugs only show current selected computer
  select CP.TopHost
		, [PhysicalMemoryMB] = MemInfo.[MUsed] +MemInfo.[MAvail]
		, currentMaxValue =  CP.maxValue 
		, currentAvgValue = CP.AverageValue 
		, prevMaxValue = CPP.maxValue 
		, prevAvgValue = CPP.AverageValue
	 FROM
	(select TopLevelHostManagedEntityRowId,  TopHost,maxValue = AVG(MaxValue),minValue = AVG(minValue),AverageValue = AVG(AverageValue) 
			from @TempPerf
			where CounterName= '% Used Memory'
			 GROUP By TopLevelHostManagedEntityRowId, TopHost) 
	CP 
	left join 
	(select TopLevelHostManagedEntityRowId, Path, maxValue = AVG(MaxValue), minValue = AVG(minValue), AverageValue = AVG(AverageValue)
		from @PreTempPerf 
			where CounterName= '% Used Memory'
		Group by TopLevelHostManagedEntityRowId, Path) CPP
	on CPP.TopLevelHostManagedEntityRowId = CP.TopLevelHostManagedEntityRowId
	left join
	(select TopLevelHostManagedEntityRowId,  [MUsed] = 
			AVG( case  when CounterName= 'Used Memory MBytes'  then AverageValue end),
			[MAvail] =  AVG(  case  when CounterName = 'Available MBytes Memory'  then AverageValue end)
			from @TempPerf
			where CounterName= 'Used Memory MBytes' or CounterName= 'Available MBytes Memory' 
			 GROUP By TopLevelHostManagedEntityRowId) MemInfo
		on MemInfo.TopLevelHostManagedEntityRowId = CP.TopLevelHostManagedEntityRowId
		
		


QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SNPTC_MEMReport] TO OpsMgrReader
GO




