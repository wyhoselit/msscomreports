
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
EXEC [dbo].[FS_SRU_PerfUsageReport]
		@StartDate = '2016/5/10'
		,@EndDate = '2014/5/30'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@UserGroup='137'
		,@Servers = '[ALL]'
		,@FilterDisk = 'ALL',
		,@MemObject ='Memory'
		,@MemCounter = 'PercentMemoryUsed'
		,@Aggregation = 'Daily'
		
*/		

-- Date:		2014/6/5
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SRU_PerfUsageReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SRU_PerfUsageReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SRU_PerfUsageReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@PerfHours nchar(100) = NULL,
	@FilterDisk nvarchar(200) = NULL,
	@MemObject nvarchar(100) = NULL,
	@MemCounter nvarchar(100) = NULL,
	@Aggregation nvarchar(10) = Daily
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

Declare @TempDisk Table
(
TopLevelHostManagedEntityRowId int
,InstanceName nvarchar(256)
,UsageMB Float
,FreePerAll float 
,FreeMBAll  float
)

declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor Information,Processor,LogicalDisk,Network Adapter, Network Interface'  +','+ @ThisMemObject;
select @CounterFilter = N'% Processor Time,% Free space,Free Megabytes,Bytes Sent/sec,Bytes Received/sec' +',' + @ThisMemCounter;

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SRU_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SRU_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SRU_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

delete from @TempPerf where (FullName not like '%Windows%' ) ;


if not (@FilterDisk is null or @FilterDisk = '' or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='LogicalDisk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SRU_ParseText2Table(@FilterDisk,',')) 
END

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


-- DEV

	
	
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError
 
  Insert into @TempDisk


		select TopLevelHostManagedEntityRowId
		,InstanceName
		, UsageMB =
						(100-  MIN(case when CounterName = '% Free Space'	THEN MinValue END) ) 
						* MIN(case when CounterName = 'Free Megabytes' THEN MinValue END) 
						/ nullif( MIN(case when CounterName = '% Free Space'	THEN MinValue END) ,0)
				, FreePerAll = MIN(case when CounterName = '% Free Space'	THEN MinValue END)
				,FreeMBAll = MIN(case when CounterName = 'Free Megabytes' THEN MinValue END)
		
		from
		 (
		select ROW_NUMBER() over 
			(
				PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName 
				ORDER BY Datetime DESC
			) as ROW
			, TopLevelHostManagedEntityRowId,InstanceName,Datetime
			,CounterName
			,AverageValue,MinValue,MaxValue
		from @TempPerf where ObjectName = 'LogicalDisk'
		) Disk
		where Disk.ROW =1
		Group by TopLevelHostManagedEntityRowId,InstanceName
	
	
	
		
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

select Report.*

	,[DISK_USAGEMB] =ISNULL( Disk.TUsageMB   ,0)  
	,[DISK_FREEMB] =ISNULL( Disk.TFreeMB  ,0)  
	,[DISK_SIZEMB] =ISNULL( Disk.TUsageMB  + Disk.TFreeMB  ,0)  
	FROM
(
select 
	h.TopHost
	,h.TopLevelHostManagedEntityRowId
	,[CPU_MIN] =  ISNULL(avg(case when ObjectName like 'Processor%' THEN MinValue END)    ,0)  
	,[CPU_MAX] =  ISNULL(avg(case when ObjectName like 'Processor%' THEN MaxValue END)   ,0)   
	,[CPU_AVG] =  ISNULL(AVG(case when ObjectName like 'Processor%' THEN AverageValue END)  ,0)    
	,[MEM_MIN] =  ISNULL(avg(case when ObjectName = 'Memory' THEN MinValue END)    ,0)  
	,[MEM_MAX] =  ISNULL(avg(case when ObjectName = 'Memory'  THEN MaxValue END)    ,0)  
	,[MEM_AVG] = ISNULL( AVG(case when ObjectName = 'Memory' THEN AverageValue END)  ,0)    
	
	,[ByteSent_MIN] = ISNULL( avg(case when ObjectName like 'Network %'  and CounterName = 'Bytes Sent/sec' THEN MinValue END)    ,0)  
	,[ByteSent_MAX] = ISNULL( avg(case when ObjectName like 'Network %'  and CounterName = 'Bytes Sent/sec'  THEN MaxValue END)   ,0)   
	,[ByteSent_AVG] = ISNULL( AVG(case when ObjectName like 'Network %'  and CounterName = 'Bytes Sent/sec'  THEN AverageValue END)   ,0)  
	
	
	,[ByteReceived_MIN] = ISNULL( avg(case when ObjectName like 'Network %'  and CounterName = 'Bytes Received/sec'  THEN MinValue END)    ,0)  
	,[ByteReceived_MAX] = ISNULL( avg(case when ObjectName like 'Network %'  and CounterName = 'Bytes Received/sec'    THEN MaxValue END)    ,0)  
	,[ByteReceived_AVG] = ISNULL(AVG(case when ObjectName like 'Network %'  and CounterName = 'Bytes Received/sec'   THEN AverageValue END)   ,0)  
	from 
@TempPerf h
Group by h.TopHost, h.TopLevelHostManagedEntityRowId
) Report
left join 
	(select TopLevelHostManagedEntityRowId
			, TUsageMB = SUM(UsageMB)
			, TFreeMB = SUM(FreeMBAll) From @TempDisk Group by TopLevelHostManagedEntityRowId)
				 Disk on Disk.TopLevelHostManagedEntityRowId = Report.TopLevelHostManagedEntityRowId

;

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SRU_PerfUsageReport] TO OpsMgrReader
GO

