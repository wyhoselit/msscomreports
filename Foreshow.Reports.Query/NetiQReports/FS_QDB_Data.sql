
    
   select  dbo.fnSQLDateTime(MIN(BiasedTime) ) mi, dbo.fnSQLDateTime(max(BiasedTime)) mx
  FROM [QDBTP].[dbo].ArchiveData
  
declare @StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null
	
declare @LegendFilter nvarchar(max)

set @LegendFilter = 'PROCESSOR Utilization - Overall CPU^^%,MemPhysUsage^^%,'

select HiddenLegend from ArchiveDataHeader
where 
	HiddenLegend like 'PROCESSOR Utilization - Overall%'
	OR HiddenLegend like 'MemPhysUsage^^%'
	OR HiddenLegend like '%bytes received/sec'
	OR HiddenLegend like '%bytes sent/sec'
	OR HiddenLegend like '% space Mbytes'
 group by HiddenLegend order by HiddenLegend

  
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


select MCMachineObjID
	,MachineName
	,Legend
	,KpName
	,AgentTime
	,Value
	  FROM(

	select ROW_NUMBER() over 
			(
				PARTITION BY MCMachineObjID, Legend
				ORDER BY BiasedTime DESC
			) as ROW
	,dh.MCMachineObjID	 
	,dh.MachineName
	,dh.Legend
  , dh.KPName
  ,dbo.fnSQLDateTime( d.BiasedTime ) as AgentTime
  ,d.Value
   from ArchiveDataHeader dh
	join ArchiveData d  on d.DataID = dh.DataID
	where
	HiddenLegend like '%Used space Mbytes'
	) Disk
	where  Disk.Row =1 
  