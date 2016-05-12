
  select MIN([SQLTime] ) mi, MAX(sqltime) mx
  FROM [QDBTP].[dbo].[ArcAvgHourlyData]
  
   select MIN([SQLTime] ) mi, MAX(sqltime) mx
  FROM [QDBTP].[dbo].ArcAvgDailyData
  
    
   select  dbo.fnSQLDateTime(MIN(BiasedTime) ) mi, dbo.fnSQLDateTime(max(BiasedTime)) mx
  FROM [QDBTP].[dbo].ArchiveData
  
     select  dbo.fnSQLDateTime(MIN(BiasedTime) ) mi, dbo.fnSQLDateTime(max(BiasedTime)) mx
  FROM [QDBTP].[dbo].Data
  