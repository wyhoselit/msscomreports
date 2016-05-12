
    
   select  dbo.fnSQLDateTime(MIN(BiasedTime) ) mi, dbo.fnSQLDateTime(max(BiasedTime)) mx
  FROM [QDBTP].[dbo].ArchiveData
  