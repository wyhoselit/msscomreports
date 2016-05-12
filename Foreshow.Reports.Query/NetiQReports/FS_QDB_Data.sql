
    
   select  dbo.fnSQLDateTime(MIN(BiasedTime) ) mi, dbo.fnSQLDateTime(max(BiasedTime)) mx
  FROM [QDBTP].[dbo].ArchiveData
  
declare @StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null
	
declare @LegendFilter nvarchar(max)

set @LegendFilter = 'PROCESSOR Utilization - Overall CPU^^%,MemPhysUsage^^%,'

select Legend from ArchiveDataHeader
where 
	Legend like 'proces%'
	OR Legend like '%mem%'
	OR Legend like '%net%'
	OR Legend like '%disk%'
 group by Legend order by legend

  
  select top 1000
	dh.MachineName
	,dh.Legend
  , dh.KPName
  ,dbo.fnSQLDateTime( d.BiasedTime ) as AgentTime
  ,d.Value
   from ArchiveDataHeader dh
	join ArchiveData d  on d.DataID = dh.DataID
	where 1=1 
	and ( @LegendFilter = '[ALL]' 
				OR @LegendFilter is NULL 
				OR ( dh.Legend  in (select txt_value from dbo.FS_QDB_ParseText2Table(@LegendFilter,','))) 
				)
	
	 
  