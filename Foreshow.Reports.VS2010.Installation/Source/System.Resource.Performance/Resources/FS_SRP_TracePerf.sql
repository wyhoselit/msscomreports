SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/6
/*

EXEC 	[dbo].[FS_SRP_TracePerf]
		@StartDate = '2015/12/1',
		@EndDate = '2015/12/30',
		@UserGroup='142', 
		@Servers = '[ALL]',
		@Aggregation = 'Daily'
		
		
EXEC 	[dbo].[FS_SRP_TracePerf]
		@StartDate = '2013/5/20',
		@EndDate = '2013/5/27',
		@UserGroup='137', 
		@Servers = '[ALL]',
		@Aggregation = 'Daily'

EXEC 	[dbo].[FS_SRP_TracePerf]
		@StartDate = '2013/5/20',
		@EndDate = '2013/5/23',
		@UserGroup='137', 
		@Servers = '[ALL]',
		@Aggregation = 'Hourly'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SRP_TracePerf')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SRP_TracePerf] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SRP_TracePerf
	@StartDate datetime,
	@EndDate datetime = NULL,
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
	Declare @ThisMemObject nchar(100);
	Declare @ThisMemCounter nchar(100);
	Declare @ThisAggregation nchar(10);
	DECLARE @t1 DATETIME;
	DECLARE @t2 DATETIME;
	DECLARE @QueryTime float;
	
select @ThisAggregation = @Aggregation;
if @ThisAggregation is null or @ThisAggregation = ''
Begin 
	select @ThisAggregation = 'Daily'
End

	select @ThisMemObject = 'memory'
	select @ThisMemCounter = 'PercentMemoryUsed,% Committed Bytes In Use'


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
select @ObjectFilter = N'Processor Information,Processor,LogicalDisk,Network Adapter, Network Interface'  +','+ @ThisMemObject;
select @CounterFilter = N'% Processor Time,% Free Space,Free Megabytes,Bytes Sent/sec,Bytes Received/sec' +',' + @ThisMemCounter;


if @ThisAggregation = 'Hourly'
Begin 
	SET @t1 = GETDATE();
	insert into @TempPerf 
	exec   FS_SRP_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	SET @t2 = GETDATE();
End
Else
Begin
	SET @t1 = GETDATE();
 	insert into @TempPerf 
		exec   FS_SRP_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	SET @t2 = GETDATE();
End

SELECT @QueryTime = DATEDIFF(millisecond,@t1,@t2) ;

	select 
		  TopHost 
		,Path 
		,DisplayName 
		,RuleDefaultName 
		,ObjectName 
		,CounterName 
		,InstanceName 
		,LastReceivedDateTime 
		,Datetime 
		,SampleCount 
		,AverageValue 
		,MinValue 
		,MaxValue 
		,StandardDeviation
		,Query_Elapsed_MS = @QueryTime
		,Query_Elapsed = CONVERT(TIME,DATEADD (ms, @QueryTime, 0)) 
	 from @TempPerf;


 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SRP_TracePerf] TO OpsMgrReader
GO


GRANT VIEW Database STATE TO OpsMgrReader
GO
