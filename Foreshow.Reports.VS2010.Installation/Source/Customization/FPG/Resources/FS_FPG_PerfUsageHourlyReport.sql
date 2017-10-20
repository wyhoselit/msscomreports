
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
EXEC [dbo].[FS_FPG_PerfUsageHourlyReport]
		@StartDate = '2017/10/9'
		--,@EndDate = '2017/7/30'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		--,@UserGroup='137'
		--,@Servers = '[ALL]'
		,@Servers='RD-SQL01.FSRD.Foreshow'
		,@FilterDisk = 'ALL'
		--,@MemObject ='Memory'
		--,@MemCounter = 'PercentMemoryUsed'
		,@Aggregation = 'Daily'
		
*/		

-- Date:		2016/11/25
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_FPG_PerfUsageHourlyReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_FPG_PerfUsageHourlyReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_FPG_PerfUsageHourlyReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@PerfHours nchar(100) = NULL,
	@FilterDisk nvarchar(200) = NULL,
	@MemObject nvarchar(100) = NULL,
	@MemCounter nvarchar(100) = NULL,
	@Aggregation nvarchar(10) = Hourly
WITH ENCRYPTION 
AS
BEGIN
set nocount on
  DECLARE @Error int
  DECLARE @ExecError int

	Declare @ThisMemObject nchar(100);
	Declare @ThisMemCounter nchar(100);
	Declare @ThisAggregation nchar(10);
	select @ThisAggregation = @Aggregation;

	
if @ThisAggregation is null or @ThisAggregation = ''
Begin 
	set @ThisAggregation = 'Hourly'
End

	print @ThisAggregation
	
select @ThisMemObject = @MemObject
if @ThisMemObject is null or @ThisMemObject  =''
Begin
	select @ThisMemObject = 'memory'
End
else

select @ThisMemCounter = @MemCounter
if @ThisMemCounter is null or @ThisMemCounter  =''
Begin
	select @ThisMemCounter = 'PercentMemoryUsed'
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

Declare @Result Table
(
  TopHost nvarchar(max)
,TopLevelHostManagedEntityRowId int
,Datetime datetime
,DisplayName nvarchar(max)
,CounterName nvarchar(256)
,InstanceName nvarchar(256)
,SampleCount int
,AverageValue float
,MinValue float
,MaxValue float
)

declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor Information,Processor,LogicalDisk,memory' ;
select @CounterFilter =N'% Processor Time,% Free space,% idle Time,PercentMemoryUsed,' ;

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_FPG_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_FPG_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_FPG_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

delete from @TempPerf where (FullName not like '%Windows%' ) ;
delete from @TempPerf where (ObjectName ='LogicalDisk'  and  InstanceName = '_Total') ;


if not (@FilterDisk is null or @FilterDisk = '' or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='LogicalDisk'  
							and  InstanceName not in (select txt_value  from dbo.FS_FPG_ParseText2Table(@FilterDisk,',')) 
END

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


-- DEV

--select * from @TempPerf;

		
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


insert into @Result

select TopHost
			,TopLevelHostManagedEntityRowId
			,Datetime
			,DisplayName
			,CounterName
			,InstanceName
			,SUM(SampleCount)
			,AVG(averageValue)
			, AVG(MinValue)
			,AVG(MaxValue)
			from @TempPerf 
			WHERE CounterName != '% Free Space'
Group by TopLevelHostManagedEntityRowId,TopHost,DisplayName,CounterName,InstanceName,Datetime


insert into @Result
select TopHost
			,TopLevelHostManagedEntityRowId
			,Datetime
			,DisplayName
			, '% Usage'
			,InstanceName
			,1
			,100-averageValue
			, 100-MaxValue
			,100-MinValue
		from
		 (
		select ROW_NUMBER() over 
			(
				PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName,Datetime
				ORDER BY Datetime DESC
			) as ROW
			,*
		from @TempPerf WHERE CounterName = '% Free Space'
		) Disk
		where Disk.ROW =1
		
--select * from @Result;	
	
select 
	h.TopHost
	,h.TopLevelHostManagedEntityRowId
	,Datetime 
	,[CPU_MIN] =  ISNULL(avg(case when CounterName = '% Processor Time' THEN MinValue END)    ,0)  
	,[CPU_MAX] =  ISNULL(avg(case when CounterName = '% Processor Time' THEN MaxValue END)   ,0)   
	,[CPU_AVG] =  ISNULL(AVG(case when CounterName  = '% Processor Time' THEN AverageValue END)  ,0)    
	,[MEM_MIN] =  ISNULL(avg(case when CounterName = 'PercentMemoryUsed' THEN MinValue END)    ,0)  
	,[MEM_MAX] =  ISNULL(avg(case when CounterName = 'PercentMemoryUsed'  THEN MaxValue END)    ,0)  
	,[MEM_AVG] = ISNULL( AVG(case when CounterName = 'PercentMemoryUsed' THEN AverageValue END)  ,0)    
	
	, [DiskName] = MAX( case when CounterName = '% Usage' THEN DisplayName  END)
	,[DiskUsage_MIN] = ISNULL( avg(case when CounterName = '% Usage' THEN MinValue END)    ,0)  
	,[DiskUsage_MAX] = ISNULL( avg(case when CounterName= '% Usage'  THEN MaxValue END)   ,0)   
	,[DiskUsage_AVG] = ISNULL( AVG(case when CounterName= '% Usage'  THEN AverageValue END)   ,0)  
	
	
	,[DiskIO_MIN] = ISNULL( avg(case when CounterName= '% Idle Time'  THEN case when MaxValue<=100 then 100-MaxValue else 0 END END)    ,0)  
	,[DiskIO_MAX] = ISNULL( avg(case when CounterName = '% Idle Time'  THEN case when MinValue<=100 then  100-MinValue else 0 END END)    ,0)  
	,[DiskIO_AVG] = ISNULL(AVG(case when CounterName = '% Idle Time'  THEN case when AverageValue<=100 then  100-AverageValue else 0 END END)   ,0)  
	from 
@Result h
where  CounterName in ('% Processor Time','PercentMemoryUsed' ) or ( h.DisplayName = 'C:' )
Group by h.TopHost, h.TopLevelHostManagedEntityRowId,Datetime
UNION 
select 
	''
	,h.TopLevelHostManagedEntityRowId
	,Datetime
	,[CPU_MIN] =null
	,[CPU_MAX] = null  
	,[CPU_AVG] =  null
	,[MEM_MIN] =null
	,[MEM_MAX] = null
	,[MEM_AVG] =null
	, [DiskName] = DisplayName
	,[DiskUsage_MIN] = ISNULL( avg(case when CounterName = '% Usage' THEN MinValue END)    ,0)  
	,[DiskUsage_MAX] = ISNULL( avg(case when CounterName= '% Usage'  THEN MaxValue END)   ,0)   
	,[DiskUsage_AVG] = ISNULL( AVG(case when CounterName= '% Usage'  THEN AverageValue END)   ,0)  
	
	
	,[DiskIO_MIN] = ISNULL( avg(case when CounterName= '% Idle Time'  THEN case when MaxValue<=100 then 100-MaxValue else 0 END  END)    ,0)  
	,[DiskIO_MAX] = ISNULL( avg(case when CounterName = '% Idle Time'  THEN  case when MinValue<=100 then 100-MinValue else 0 END  END)    ,0)  
	,[DiskIO_AVG] = ISNULL(AVG(case when CounterName = '% Idle Time'  THEN  case when AverageValue<=100 then 100-AverageValue else 0 END  END)   ,0)  
	from 
@Result h
where h.CounterName in ('% Idle Time','% Usage') and h.DisplayName != 'C:'
Group by h.TopHost, h.TopLevelHostManagedEntityRowId,DisplayName,Datetime


  
  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_FPG_PerfUsageHourlyReport] TO OpsMgrReader
GO

