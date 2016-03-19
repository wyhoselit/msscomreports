
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
EXEC FS_SRP_GetGroupList

EXEC [dbo].[FS_SRP_SystemAnalysisReport]
		@StartDate = '2015/12/1',
		@EndDate = '2015/12/30',
		@PerfHours = '8,9,10,11,12,13,14,15,16,17,18',
		@UserGroup='142',
--		@UserGroup='137', 
--		@UserGroup='4970', 
--		@UserGroup='4970,4972', 
		@Servers = '[ALL]',
		@Aggregation = 'Daily'
	
	EXEC [dbo].[FS_SRP_SystemAnalysisReport]
		@StartDate = '2013/12/1',
		@EndDate = '2013/12/30',
		@PerfHours = '8,9,10,11,12,13,14,15,16,17,18',
		@UserGroup='133', 
		@Servers = '[ALL]',
		@Aggregation = 'Daily'
			
*/		

-- Date:		2014/3/13
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SRP_SystemAnalysisReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SRP_SystemAnalysisReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SRP_SystemAnalysisReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@FilterDisk nvarchar(200) = NULL,
	@PerfHours nchar(100) = NULL,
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
   TopHost nvarchar(max),
TopLevelHostManagedEntityRowId int
,InstanceName nvarchar(256)
,UsageMB Float
,FreePerAll float 
,FreeMBAll  float
)
declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor Information,Processor,memory,LogicalDisk,System,Network Adapter';
select @CounterFilter = N'% Processor Time,PercentMemoryUsed,% Free Space,Free MegaBytes,PercentBandwidthUsedTotal'



 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SRP_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SRP_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SRP_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

--select * from @TempPerf;

delete from @TempPerf where 
	(FullName not like '%Windows%'  
	)
delete from @TempPerf where 	 ObjectName like 'Processor%' and InstanceName != '_Total'
	
--select * from @TempPerf;

if not (@FilterDisk is null or @FilterDisk = '' or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='LogicalDisk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SRP_ParseText2Table(@FilterDisk,',')) 
END

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


-- DEV

	
	
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError
 
  Insert into @TempDisk

		select TopHost, TopLevelHostManagedEntityRowId
		,InstanceName
		, UsageMB = (100-  MIN(case when CounterName = '% Free Space'	THEN MinValue END) )* MIN(case when CounterName = 'Free Megabytes' THEN MinValue END) / MIN(case when CounterName = '% Free Space'	THEN MinValue END) 
				, FreePerAll = MIN(case when CounterName = '% Free Space'	THEN MinValue END)
				,FreeMBAll = MIN(case when CounterName = 'Free Megabytes' THEN MinValue END)
		
		from
		 (
		select ROW_NUMBER() over 
			(
				PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName 
				ORDER BY Datetime DESC
			) as ROW,
			TopHost, TopLevelHostManagedEntityRowId,InstanceName,Datetime
			,CounterName
			,AverageValue,MinValue,MaxValue
		from @TempPerf where ObjectName = 'LogicalDisk'
		) Disk
		where Disk.ROW =1
		Group by TopHost, TopLevelHostManagedEntityRowId,InstanceName
	

		
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError
  
  
select 
TopHost as Server,
TopLevelHostManagedEntityRowId ,
OrderName = case ObjectName
		when  'Processor Information' then 'A'
		when 'Processor' then 'A'
		when 'Memory' then 'B'
		when 'LogicalDisk' then 'C'
		when 'Network Adapter' then 'D'
		end,
ObjectName = case ObjectName 
			when 'Processor Information' then 'Processor' 
			when 'System' then 'Processor' 
			else ObjectName end,
CounterName,
InstanceName,
sum(SampleCount) as SampleCount,
avg(AverageValue) as Value
from @TempPerf
Where ObjectName <> 'LogicalDisk' 
group by TopHost,TopLevelHostManagedEntityRowId,
ObjectName,CounterName,InstanceName

Union All

select 
TopHost as Server,
TopLevelHostManagedEntityRowId ,
OrderName = 'CC',
ObjectName  = N'LogicalDisk ' +InstanceName,
CounterName = N'FreeMB',
InstanceName,
SampleCount = 1,
FreeMBAll as Value
from @TempDisk


Union All

select 
TopHost as Server,
TopLevelHostManagedEntityRowId ,
OrderName = 'CA',
ObjectName  = N'LogicalDisk ' +InstanceName,
CounterName = N'Usage%',
InstanceName,
SampleCount = 1,
Value = 100- FreePerAll
from @TempDisk


Union All

select 
TopHost as Server,
TopLevelHostManagedEntityRowId ,
OrderName = 'CB',
ObjectName  = N'LogicalDisk ' +InstanceName,
CounterName = N'UsageMB',
InstanceName,
SampleCount = 1,
Value = UsageMB
from @TempDisk


Order by Server, OrderName
;

  

 
  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SRP_SystemAnalysisReport] TO OpsMgrReader
GO
