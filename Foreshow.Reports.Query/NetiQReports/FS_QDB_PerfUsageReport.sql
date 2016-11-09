
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
exec FS_QDB_PerfUsageReport @StartDate=N'2016/05/20',@EndDate=N'2016/05/27',@MachineIds=N'-1'
EXEC [dbo].[FS_QDB_PerfUsageReport]
		@StartDate = '2016/5/10'
		,@MachineIds = '2413,9476'  --'[ALL]'
		,@EndDate = '2014/5/30'
*/		
-- Date:		2016/9/5
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_QDB_PerfUsageReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_QDB_PerfUsageReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_QDB_PerfUsageReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@MachineIds nvarchar(max) = NULL,
	@ExMachineIds nvarchar(max) = NULL
WITH ENCRYPTION 
AS
BEGIN
set nocount on
  DECLARE @Error int
  DECLARE @ExecError int

if @EndDate is null set @EndDate = GETDATE()

declare @startUnixTime int
declare @endUnixTime int
set @startUnixTime = DATEDIFF(second,{d '1970-01-01'},@StartDate)
set @endUnixTime = DATEDIFF(second,{d '1970-01-01'},@EndDate)
/*
PROCESSOR Utilization - Overall^^%
MemPhysUsage^^%
eth0 : bytes received/sec
eth0 : bytes sent/sec
Ldsk:  /home (/dev/mapper/vg_vm88n216-lv_home):Used space Mbytes
  select top 1000
	dh.MachineName
	,dh.MCMachineObjID
	,dh.Legend
  , dh.KPName
  ,dbo.fnSQLDateTime( d.BiasedTime ) as AgentTime
  ,d.Value
   from ArchiveDataHeader dh
	join ArchiveData d  on d.DataID = dh.DataID
	
	where 1=1 
	and ( HiddenLegend like 'PROCESSOR Utilization - Overall%'
	OR HiddenLegend like 'MemPhysUsage^^%'
	OR HiddenLegend like '%bytes received/sec'
	OR HiddenLegend like '%bytes sent/sec'
	OR HiddenLegend like '%Used space Mbytes')
	
*/


Declare @TempPerf Table
(
	 MachineName nvarchar(128)
	,MCMachineObjID int
	,Legend varchar(128)
	,KPName varchar(256)
	,AgentTime int
	,Value float
)

insert into @TempPerf 
	select
	dh.MachineName
	,dh.MCMachineObjID
	,dh.Legend
  , dh.KPName
  ,d.BiasedTime 
  ,d.Value
   from ArchiveDataHeader dh
	join ArchiveData d  on d.DataID = dh.DataID
	
	where  d.BiasedTime  BETWEEN @startUnixTime AND @endUnixTime 
	and d.Value >=0
	and ( HiddenLegend like 'PROCESSOR Utilization - Overall%'
	OR HiddenLegend like 'MemPhysUsage^^%'
	OR HiddenLegend like '%bytes received/sec'
	OR HiddenLegend like '%bytes sent/sec'
	OR HiddenLegend like '%Used space Mbytes'
	)
	and ( 
		(
		@MachineIds is null
		OR @MachineIds = ''
		OR @MachineIds = '-1'
		OR @MachineIds = '[ALL]'
		OR @MachineIds = 'ALL'
		OR 
		 dh.MCMachineObjID in (select Int_Value  from dbo.FS_QDB_ParseText2Table(@MachineIds,',') )
		 )
		and  NOT(
			 dh.MCMachineObjID in (select Int_Value  from dbo.FS_QDB_ParseText2Table(@ExMachineIds,',') )
		)
	)

Declare @TempDisk Table
(
MCMachineObjID int
,MachineName  nvarchar(128)
,Legend nvarchar(256)
,Value float
)

insert into @TempDisk
select MCMachineObjID
	,MachineName
	,Legend
	,Value
	  FROM(
			select ROW_NUMBER() over 
					(
						PARTITION BY MCMachineObjID, Legend
						ORDER BY AgentTime DESC
					) as ROW
			,tp.MCMachineObjID	 
			,tp.MachineName
			,tp.Legend
		  , tp.KPName
		  ,tp.AgentTime
		  ,tp.Value
		   from @TempPerf tp
			where tp.Legend like '%Used space Mbytes'
			) Disk
	where  Disk.Row =1 
	 
-- select * from @TempDisk


 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


select Report.*
	,[DISK_USAGEMB] =ISNULL( Disk.TUsageMB  ,0)
	FROM
(
select 
	h.MachineName
	,h.MCMachineObjID
	,[CPU_MIN] = ISNULL(min(case when Legend like 'PROCESSOR Utilization - Overall%' THEN Value END) ,0)  
	,[CPU_MAX] = ISNULL(max(case when Legend like 'PROCESSOR Utilization - Overall%' THEN Value END),0)  
	,[CPU_AVG] = ISNULL(avg(case when Legend like 'PROCESSOR Utilization - Overall%' THEN Value END) ,0)    
	,[MEM_MIN] = ISNULL(min(case when Legend = 'MemPhysUsage^^%' THEN Value END)   ,0)  
	,[MEM_MAX] =ISNULL( max(case when Legend = 'MemPhysUsage^^%'  THEN Value END) ,0)    
	,[MEM_AVG] = ISNULL(avg(case when Legend = 'MemPhysUsage^^%' THEN Value END)   ,0)  
	
	,[ByteSent_MIN] = ISNULL(min(case when Legend like '%bytes sent/sec' THEN Value END) ,0)    
	,[ByteSent_MAX] = ISNULL(max(case when Legend like '%bytes sent/sec' THEN Value END)  ,0)   
	,[ByteSent_AVG] =ISNULL( AVG(case when Legend like '%bytes sent/sec'   THEN Value END)  ,0)  
	
	
	,[ByteReceived_MIN] = ISNULL(min(case when Legend like '%bytes received/sec'   THEN Value END) ,0)    
	,[ByteReceived_MAX] = ISNULL(max(case when Legend like '%bytes received/sec'   THEN Value END)  ,0)   
	,[ByteReceived_AVG] = ISNULL(AVG(case when Legend like '%bytes received/sec'  THEN Value END)  ,0)  
	from 
@TempPerf h
where h.Legend not like '%Used space Mbytes'
Group by h.MCMachineObjID, h.MachineName
) Report
left join 
	(select MCMachineObjID
			, TUsageMB = SUM(Value)
			 From @TempDisk Group by MCMachineObjID)
				 Disk on Disk.MCMachineObjID = Report.MCMachineObjID

;

  
QuitError:
  RETURN @Error  

END
GO


