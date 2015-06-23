
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
EXEC FS_SNRP_GetGroupList

EXEC [dbo].[FS_SNRP_AnalysisReport]
		@startDate = '2015/1/1'
		,@UserGroup = '187'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@Servers = '[ALL]'
		,@Aggregation = 'Daily'
	
			
*/		

-- Date:		2014/3/13
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNRP_AnalysisReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNRP_AnalysisReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNRP_AnalysisReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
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
declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor,Memory,Logical Disk';
select @CounterFilter = N'% Processor Time,% Used Memory,Available MBytes Memory,Pages/sec,% Free Space,Disk Writes/sec,Disk Reads/sec'



 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SNRP_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNRP_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SNRP_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

--select * from @TempPerf;

delete from @TempPerf where 
	(FullName like '%Windows%'  
	)
delete from @TempPerf where 	 ObjectName like 'Processor%' and InstanceName != '_Total'
	
--select * from @TempPerf;

select 
TopHost as Server,
TopLevelHostManagedEntityRowId ,
ObjectName =ObjectName ,
CounterName,
InstanceName,
sum(SampleCount) as SampleCount,
avg(AverageValue) as AverageValue,
MinValue = case CounterName when '% Free Space' then  min(MinValue) else avg(MinValue) end,
MaxValue = case CounterName when '% Free Space' then  max(MaxValue) else  avg(MaxValue)  end
 from @TempPerf
group by TopHost,TopLevelHostManagedEntityRowId,ObjectName,CounterName,InstanceName
 ;


 
  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SNRP_AnalysisReport] TO OpsMgrReader
GO
