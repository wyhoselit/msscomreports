-- http://blogs.technet.com/b/stefan_stranger/archive/2009/08/15/everything-you-wanted-to-know-about-opsmgr-data-warehouse-grooming-but-were-afraid-to-ask.aspx
--Check.Db.Level.Permission
select
         p.class_desc as [permissionClass]
       , p.[type] as [permissionType]
       , p.[permission_name] as [permissionName]
       , p.[state_desc] as [permissionState]
       , user_name(p.grantee_principal_id) as DBUser
       , SUSER_SNAME(dp.sid) as SQLInstanceUser
 from sys.database_permissions p
           inner JOIN sys.database_principals dp
               on p.grantee_principal_id = dp.principal_id
 where p.class_desc = 'DATABASE' 

 REVOKE  VIEW Database STATE TO OpsMgrReader

select 
[AggregationType] = 
case AggregationTypeId 
	when  0 then N'Raw資料表(PerfRaw)'
	when 10 then N'Subhourly'
	when 20 then N'每小時資料表(PerfHourly)'
	when 30 then N'每天資料表(PerfDaily)'
	else convert(nvarchar,AggregationTypeId)
 end

,* FROM StandardDatasetAggregation
where BuildAggregationStoredProcedureName  = 'PerformanceAggregate'

--Current Grooming Settings 

select * FROM StandardDatasetAggregation
SELECT AggregationIntervalDurationMinutes, BuildAggregationStoredProcedureName, GroomStoredProcedureName, MaxDataAgeDays, GroomingIntervalMinutes, MaxRowsToGroom FROM StandardDatasetAggregation

SELECT so.name, 
8 * Sum(CASE WHEN si.indid IN (0, 1) THEN si.reserved END) AS data_kb, 
Coalesce(8 * Sum(CASE WHEN si.indid NOT IN (0, 1, 255) THEN si.reserved END), 0) AS index_kb, 
Coalesce(8 * Sum(CASE WHEN si.indid IN (255) THEN si.reserved END), 0) AS blob_kb 
FROM dbo.sysobjects AS so JOIN dbo.sysindexes AS si ON (si.id = so.id) 
WHERE 'U' = so.type GROUP BY so.name  ORDER BY data_kb DESC


--Last Grooming Time 
select 
min(datetime) as MinDate, 
max(datetime) as MaxDate, 
datediff(d,min(datetime),max(datetime)) AS NoOfDaysInDataSet 
from Perf.vPerfHourly



Declare @localZoneOffset int
SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());

select   DBTable=N'Raw資料表(PerfRaw)'
	, MINDateTime
	, MaxDateTime
	, DataRange = CONVERT(NVarchar,  DATEDIFF(DAY, MINDateTime,MaxDateTime)) + 'D.' + CONVERT(NVarchar(5), CONVERT(TIME,DATEADD (MI,  DATEDIFF(MI, MINDateTime,MaxDateTime), 0)) )
	, NotGather = DATEDIFF(d, MaxDateTime, GETDATE() ) 
	,[RowCount]
from 
(
	select MINDateTime = Dateadd(minute,@localZoneOffset ,MIN ( Datetime) ) 
		  ,MaxDateTime = Dateadd(minute,@localZoneOffset , MAX ( Datetime) )
		  ,COUNT(*) as [RowCount] 
		  from Perf.vPerfRaw WITH (NoWait)
) PerfRange		  

UNION

select   DBTable=N'每小時資料表(PerfHourly)'
	, MINDateTime
	, MaxDateTime
	, DataRange = CONVERT(NVarchar,  DATEDIFF(DAY, MINDateTime,MaxDateTime)) + 'D.' + CONVERT(NVarchar(5), CONVERT(TIME,DATEADD (MI,  DATEDIFF(MI, MINDateTime,MaxDateTime), 0)) )
	, NotGather = DATEDIFF(d, MaxDateTime, GETDATE() ) 
	,[RowCount]
from 
(
	select MINDateTime = Dateadd(minute,@localZoneOffset ,MIN ( Datetime) ) 
		  ,MaxDateTime = Dateadd(minute,@localZoneOffset , MAX ( Datetime) ) 
		  ,COUNT(*) as [RowCount] 
		  from Perf.vPerfHourly WITH (NoWait)
) PerfRange		  
UNION
SELECT DBTable=N'每天資料表(PerfDaily)'
	, MINDateTime
	, MaxDateTime
	, DataRange = CONVERT(NVarchar,  DATEDIFF(DAY, MINDateTime,MaxDateTime)) + 'D.' + CONVERT(NVarchar(5), CONVERT(TIME,DATEADD (MI,  DATEDIFF(MI, MINDateTime,MaxDateTime), 0)) )
	, NotGather = DATEDIFF(d, MaxDateTime, GETDATE() ) 
	,[RowCount]
from 
(
	select MINDateTime = Dateadd(minute,@localZoneOffset ,MIN ( Datetime) ) 
		  ,MaxDateTime = Dateadd(minute,@localZoneOffset , MAX ( Datetime) ) 
		  ,COUNT(*) as [RowCount] 
		  from Perf.vPerfDaily WITH (NoWait)
) PerfRange


SELECT TOP 20
	a2.name AS [tablename]
	, (a1.reserved + ISNULL(a4.reserved,0))* 8 AS TableSize --http://jeffstevenson.karamazovgroup.com/2010/07/how-large-are-my-tables.html
	,a1.rows as row_count
	, a1.data * 8 AS data
	,(CASE WHEN (a1.used + ISNULL(a4.used,0)) > a1.data THEN (a1.used + ISNULL(a4.used,0)) - a1.data ELSE 0 END) * 8 AS index_size
	,(CASE WHEN (a1.reserved + ISNULL(a4.reserved,0)) > a1.used THEN (a1.reserved + ISNULL(a4.reserved,0)) - a1.used ELSE 0 END) * 8 AS unused
	,(row_number() over(order by (a1.reserved + ISNULL(a4.reserved,0)) desc))%2 as l1
	,a3.name AS [schemaname] 
FROM 
	(
		SELECT ps.object_id
		, SUM (CASE WHEN (ps.index_id < 2) THEN row_count ELSE 0 END) AS [rows] --The approximate number of rows in the partition.
		,SUM (ps.reserved_page_count) AS reserved  --Total number of pages reserved for the partition. 
		,SUM (
			CASE WHEN (ps.index_id < 2) THEN (ps.in_row_data_page_count + ps.lob_used_page_count + ps.row_overflow_used_page_count) 
					ELSE (ps.lob_used_page_count + ps.row_overflow_used_page_count) END ) AS data
		,SUM (ps.used_page_count) AS used 
		FROM sys.dm_db_partition_stats ps  WITH(NOWAIT) --http://msdn.microsoft.com/en-us/library/ms187737.aspx
		GROUP BY ps.object_id) AS a1 
		LEFT OUTER JOIN (
			SELECT it.parent_id
						,SUM(ps.reserved_page_count) AS reserved
						,SUM(ps.used_page_count) AS used 
			FROM sys.dm_db_partition_stats ps  WITH(NOWAIT)
			INNER JOIN sys.internal_tables it ON (it.object_id = ps.object_id) 
			WHERE it.internal_type IN (202,204) 
			GROUP BY it.parent_id) AS a4 ON (a4.parent_id = a1.object_id) 
		INNER JOIN sys.all_objects a2  ON ( a1.object_id = a2.object_id ) 
		INNER JOIN sys.schemas a3 ON (a2.schema_id = a3.schema_id) 
WHERE a2.type <> N'S' and a2.type <> N'IT'



--http://thomaslarock.com/2012/03/march-madness-sql-azure-sys-dm_db_partition_stats/
/* Shows Database Size - Use in a user database */
SELECT (SUM(reserved_page_count)*8192)/1024000 AS [SizeinMB]
FROM sys.dm_db_partition_stats


/* Individual Objects - Use in a user database */
SELECT sys.objects.name, SUM(reserved_page_count) * 8.0 / 1024 as [SizeinMB]
FROM sys.dm_db_partition_stats, sys.objects
WHERE sys.dm_db_partition_stats.object_id = sys.objects.object_id
GROUP BY sys.objects.name
ORDER BY [SizeinMB] DESC




--http://stackoverflow.com/questions/18014392/select-sql-server-database-size
SELECT 
        database_name = DB_NAME(database_id)
      , log_size_mb = CAST(SUM(CASE WHEN type_desc = 'LOG' THEN size END) * 8. / 1024 AS DECIMAL(8,2))
      , row_size_mb = CAST(SUM(CASE WHEN type_desc = 'ROWS' THEN size END) * 8. / 1024 AS DECIMAL(8,2))
      , total_size_mb = CAST(SUM(size) * 8. / 1024 AS DECIMAL(8,2))
  FROM sys.master_files WITH(NOWAIT)
  GROUP BY database_id
  
-- http://dba.stackexchange.com/questions/7917/how-to-determine-used-free-space-within-sql-database-files
    SELECT RTRIM(name) AS [Segment Name], groupid AS [Group Id], filename AS [File Name],
   CAST(size/128.0 AS DECIMAL(10,2)) AS [Size in MB],
   CAST(FILEPROPERTY(name, 'SpaceUsed')/128.0 AS DECIMAL(10,2)) AS [Space Used],
   CAST(size/128.0-(FILEPROPERTY(name, 'SpaceUsed')/128.0) AS DECIMAL(10,2)) AS [Available Space],
   CAST((CAST(FILEPROPERTY(name, 'SpaceUsed')/128.0 AS DECIMAL(10,2))/CAST(size/128.0 AS DECIMAL(10,2)))*100 AS DECIMAL(10,2)) AS [Percent Used]
 FROM sysfiles WITH(NOWAIT)
ORDER BY [Available Space] 
  
  select * from sysfiles
  select * FROM sys.database_files
  
      SELECT RTRIM(name) AS [Segment Name], data_space_id AS [Group Id], physical_name AS [File Name],
   CAST(size/128.0 AS DECIMAL(10,2)) AS [Size in MB],
   CAST(FILEPROPERTY(name, 'SpaceUsed')/128.0 AS DECIMAL(10,2)) AS [Space Used],
   CAST(size/128.0-(FILEPROPERTY(name, 'SpaceUsed')/128.0) AS DECIMAL(10,2)) AS [Available Space],
   CAST((CAST(FILEPROPERTY(name, 'SpaceUsed')/128.0 AS DECIMAL(10,2))/CAST(size/128.0 AS DECIMAL(10,2)))*100 AS DECIMAL(10,2)) AS [Percent Used]
  ,Autogrow =  CASE 
        WHEN is_percent_growth = 0 
            THEN LTRIM(STR(growth * 8.0 / 1024,10,1)) + ' MB, ' 
        ELSE
            'By ' + CAST(growth AS VARCHAR) + ' percent, '
    END + 
    CASE 
        WHEN max_size = -1 THEN 'unrestricted growth'
        ELSE 'restricted growth to ' + 
            LTRIM(STR(max_size * 8.0 / 1024,10,1)) + ' MB' 
    END
 FROM sys.database_files WITH(NOWAIT)
ORDER BY [Available Space] 


  -- http://beyondrelational.com/modules/2/blogs/28/posts/10326/how-to-query-the-auto-growth-properties-of-a-sql-server-database-using-tsql.aspx
  SELECT 
    name, 
    CASE 
        WHEN is_percent_growth = 0 
            THEN LTRIM(STR(growth * 8.0 / 1024,10,1)) + ' MB, ' 
        ELSE
            'By ' + CAST(growth AS VARCHAR) + ' percent, '
    END + 
    CASE 
        WHEN max_size = -1 THEN 'unrestricted growth'
        ELSE 'restricted growth to ' + 
            LTRIM(STR(max_size * 8.0 / 1024,10,1)) + ' MB' 
    END AS Autogrow
FROM sys.database_files
