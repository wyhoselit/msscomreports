SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2015/6/10
/*
EXEC 	[dbo].[FS_SNRU_DiskReport]
		@StartDate = '2015/5/1'
		,@UserGroup = '187'
		,@EndDate = '2015/12/27'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@Servers = '[ALL]'
		,@SLAOnly ='False'
		,@Aggregation = 'Hourly'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNRU_DiskReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNRU_DiskReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNRU_DiskReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@PerfHours nchar(100) = NULL,
	@Servers nvarchar(max) = NULL,
	@SLAOnly varchar(10) = 'True',
	@DISKSLA int = 95,
	@Aggregation nchar(10) ='Hourly'
WITH ENCRYPTION 
AS
BEGIN



set nocount on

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

Declare @LDInfo TABLE
(
TopLevelHostManagedEntityRowId int,
 Path nvarchar(max),
 Server nvarchar(max),
 [Disk Drive] nvarchar(max),
[Disk Capacity MB] float,
[Disk TypeNumber] int,
[Disk Type] nvarchar(max),
[File System] nvarchar(10)  ,
PropertyXml xml
)


declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter =N'Logical Disk';
select @CounterFilter = N'% Used Space ,% Free Space , Used Megabytes,Free Megabytes';
-- % Used Space ,% Free Space , Used Megabytes,Free Megabytes
if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SNRU_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNRU_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SNRU_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End



;with Result  (Server,DisplayName,[DiskUsageMB],HDDFreeMB,DiskPerFree)
AS
(
select 
D.TopHost, D.DisplayName 
,[DiskUsageMB] = SUM( Case when CounterName = 'Used Megabytes' then AverageValue end )
,HDDFreeMB = SUM(Case when CounterName = 'Free Megabytes' then AverageValue end)
,DiskPerFree =  SUM ( Case when CounterName = '% Free Space' then AverageValue end )
FROM
	(
	select ROW_NUMBER() over
						(
						PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName 
						ORDER BY Datetime DESC
						) as ROW
	 , *
	 from @TempPerf r
	) D
where D.ROW = 1
Group by D.TopHost, D.DisplayName 
)

select 
Server,DisplayName
, [DiskCapacityMB] = [DiskUsageMB]+HDDFreeMB
,HDDFreeMB
,DiskPerFree
   from  Result 
where @SLAOnly = 'false' 
or (
@SLAOnly ='true' and 
		(
			DiskPerFree >= @DISKSLA
		)
	)

END
GO

GRANT EXECUTE ON dbo.[FS_SNRU_DiskReport] TO OpsMgrReader
GO

