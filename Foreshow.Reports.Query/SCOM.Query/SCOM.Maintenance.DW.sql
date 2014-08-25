
-- Data Warehouse Database Section:






-- Alerts Section:

-- To get all raw alert data from the data warehouse to build reports from:

select * from Alert.vAlertResolutionState ars 
inner join Alert.vAlertDetail adt on ars.alertguid = adt.alertguid 
inner join Alert.vAlert alt on ars.alertguid = alt.alertguid

-- To view data on all alerts modified by a specific user:

select ars.alertguid, alertname, alertdescription, statesetbyuserid, resolutionstate, statesetdatetime, severity, priority, managedentityrowID, repeatcount 
from Alert.vAlertResolutionState ars 
inner join Alert.vAlert alt on ars.alertguid = alt.alertguid 
where statesetbyuserid like '%username%' 
order by statesetdatetime

-- To view a count of all alerts closed by all users:

select statesetbyuserid, count(*) as 'Number of Alerts' 
from Alert.vAlertResolutionState ars 
where resolutionstate = '255' 
group by statesetbyuserid 
order by 'Number of Alerts' DESC



-- Events Section:

-- To inspect total events in DW, and then break it down per day:  (this helps us know what we will be grooming out, and look for partitcular day event storms)

SELECT CASE WHEN(GROUPING(CONVERT(VARCHAR(20), DateTime, 101)) = 1) 
THEN 'All Days' 
ELSE CONVERT(VARCHAR(20), DateTime, 101) END AS DayAdded, 
COUNT(*) AS NumEventsPerDay 
FROM Event.vEvent 
GROUP BY CONVERT(VARCHAR(20), DateTime, 101) WITH ROLLUP 
ORDER BY DayAdded DESC

-- Most Common Events by event number:  (This helps us know which event ID's are the most common in the database)

SELECT top 50 EventDisplayNumber, COUNT(*) AS TotalEvents 
FROM Event.vEvent 
GROUP BY EventDisplayNumber 
ORDER BY TotalEvents DESC

-- Most common events by event number and raw event description (this will take a very long time to run but it shows us not only event ID - but a description of the event to help understand which MP is the generating the noise)

SELECT top 50 EventDisplayNumber, Rawdescription, COUNT(*) AS TotalEvents 
FROM Event.vEvent evt 
inner join Event.vEventDetail evtd on evt.eventoriginid = evtd.eventoriginid 
GROUP BY EventDisplayNumber, Rawdescription 
ORDER BY TotalEvents DESC

-- To view all event data in the DW for a given Event ID:

select * from Event.vEvent ev 
inner join Event.vEventDetail evd on ev.eventoriginid = evd.eventoriginid 
inner join Event.vEventParameter evp on ev.eventoriginid = evp.eventoriginid 
where eventdisplaynumber = '528'

-- To search for all computers who have NOT logged a specific event in the DW:

select distinct elc.computername from Event.vEvent ev 
inner join vEventLoggingComputer elc on elc.eventloggingcomputerrowid = ev.loggingcomputerrowid 
where NOT eventdisplaynumber = '223'



-- Performance Section:


-- Raw data ¡V core query:

select top 10 * 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId

-- Raw data - More selective of ¡§interesting¡¨ output data:

select top 10 Path, FullName, ObjectName, CounterName, InstanceName, SampleValue, DateTime 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId

-- Raw data - Scoped to a ComputerName (FQDN)

select top 10 Path, FullName, ObjectName, CounterName, InstanceName, SampleValue, DateTime 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId 
WHERE Path = 'OMDB.opsmgr.net'

-- Raw data - Scoped to a Counter:

select top 10 Path, FullName, ObjectName, CounterName, InstanceName, SampleValue, DateTime 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId 
WHERE CounterName = 'Private Bytes'

-- Raw data - Scoped to a Computer and Counter:

select top 10 Path, FullName, ObjectName, CounterName, InstanceName, SampleValue, DateTime 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId 
WHERE CounterName = 'Private Bytes' 
AND Path = 'OMDB.OPSMGR.NET'

-- Raw data - Ordered By DateTime:

select top 10 Path, FullName, ObjectName, CounterName, InstanceName, SampleValue, DateTime 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId 
WHERE CounterName = 'Private Bytes' 
AND Path = 'OMDB.OPSMGR.NET' 
Order By DateTime DESC

-- Raw data - Modified DateTime relative to Central Time zone:

select top 10 Path, FullName, ObjectName, CounterName, InstanceName, SampleValue, dateadd(hh,-5,DateTime) as 'DateTime (GMT-5)' 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId 
WHERE CounterName = 'Private Bytes' 
AND Path = 'OMDB.OPSMGR.NET' 
Order By DateTime DESC

-- Raw data - How to get all the possible optional data to modify these queries above, in a list:

Select Distinct Path 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId

Select Distinct Fullname 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId

Select Distinct ObjectName 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId

Select Distinct CounterName 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId

Select Distinct InstanceName 
from Perf.vPerfRaw pvpr 
inner join vManagedEntity vme on pvpr.ManagedEntityRowId = vme.ManagedEntityRowId 
inner join vPerformanceRuleInstance vpri on pvpr.PerformanceRuleInstanceRowId = vpri.PerformanceRuleInstanceRowId 
inner join vPerformanceRule vpr on vpr.RuleRowId = vpri.RuleRowId

 

 





-- Grooming in the DataWarehouse: 

-- Grooming no longer uses SQL agent jobs.  Grooming is handled by scheduled stored procedures, that run much more frequently, which provides less impact than in the previous version. 

-- Default grooming for the DW for each dataset, to examine Data Warehouse grooming settings:

SELECT AggregationIntervalDurationMinutes, BuildAggregationStoredProcedureName, GroomStoredProcedureName, MaxDataAgeDays, GroomingIntervalMinutes FROM StandardDatasetAggregation

The first row is the interval in minutes. 
NULL is raw data, 60 is hourly, and 1440 is daily. 
The second and third row shows what data it is 
MaxDataAgeDays has the retention period in days - this is the field to update if the administrator wants to lower the days of retention. 
RAW alert ¡V 400 days 
RAW event ¡V 100 days 
RAW perf ¡V 10 days (hourly and daily perf = 400 days) 
RAW state ¡V 180 days  (hourly and daily state = 400 days)


-- Here is a better view of the current data retention in your data warehouse:

select ds.datasetDefaultName AS 'Dataset Name', sda.AggregationTypeId AS 'Agg Type 0=raw, 20=Hourly, 30=Daily', sda.MaxDataAgeDays AS 'Retention Time in Days' 
from dataset ds, StandardDatasetAggregation sda 
WHERE ds.datasetid = sda.datasetid 
ORDER by ds.datasetDefaultName

-- To view the number of days of total data of each type in the DW:

SELECT DATEDIFF(d, MIN(DWCreatedDateTime), GETDATE()) AS [Current] FROM Alert.vAlert 
SELECT DATEDIFF(d, MIN(DateTime), GETDATE()) AS [Current] FROM Event.vEvent 
SELECT DATEDIFF(d, MIN(DateTime), GETDATE()) AS [Current] FROM Perf.vPerfRaw 
SELECT DATEDIFF(d, MIN(DateTime), GETDATE()) AS [Current] FROM Perf.vPerfHourly 
SELECT DATEDIFF(d, MIN(DateTime), GETDATE()) AS [Current] FROM Perf.vPerfDaily 
SELECT DATEDIFF(d, MIN(DateTime), GETDATE()) AS [Current] FROM State.vStateRaw 
SELECT DATEDIFF(d, MIN(DateTime), GETDATE()) AS [Current] FROM State.vStateHourly 
SELECT DATEDIFF(d, MIN(DateTime), GETDATE()) AS [Current] FROM State.vStateDaily

-- To view the oldest and newest recorded timestamps of each data type in the DW:

select min(DateTime) from Event.vEvent 
select max(DateTime) from Event.vEvent 
select min(DateTime) from Perf.vPerfRaw 
select max(DateTime) from Perf.vPerfRaw 
select min(DWCreatedDateTime) from Alert.vAlert 
select max(DWCreatedDateTime) from Alert.vAlert

 

 

-- AEM Queries (Data Warehouse):

-- Default query to return all RAW AEM data: 

select * from [CM].[vCMAemRaw] Rw 
inner join dbo.AemComputer Computer on Computer.AemComputerRowID = Rw.AemComputerRowID 
inner join dbo.AemUser Usr on Usr.AemUserRowId = Rw.AemUserRowId 
inner join dbo.AemErrorGroup EGrp on Egrp.ErrorGroupRowId = Rw.ErrorGroupRowId 
Inner join dbo.AemApplication App on App.ApplicationRowId = Egrp.ApplicationRowId

-- Count the raw crashes per day:

SELECT CONVERT(char(10), DateTime, 101) AS "Crash Date (by Day)", COUNT(*) AS "Number of Crashes" 
FROM [CM].[vCMAemRaw] 
GROUP BY CONVERT(char(10), DateTime, 101) 
ORDER BY "Crash Date (by Day)" DESC

-- Count the total number of raw crashes in the DW database:

select count(*) from CM.vCMAemRaw

-- Default grooming for the DW for the AEM dataset:  (Aggregated data kept for 400 days, RAW 30 days by default)

SELECT AggregationTypeID, BuildAggregationStoredProcedureName, GroomStoredProcedureName, MaxDataAgeDays, GroomingIntervalMinutes 
FROM StandardDatasetAggregation WHERE BuildAggregationStoredProcedureName = 'AemAggregate'



-- Misc Section:


-- Simple query to display large tables, to determine what is taking up space in the database:

SELECT so.name, 
8 * Sum(CASE WHEN si.indid IN (0, 1) THEN si.reserved END) AS data_kb, 
Coalesce(8 * Sum(CASE WHEN si.indid NOT IN (0, 1, 255) THEN si.reserved END), 0) AS index_kb, 
Coalesce(8 * Sum(CASE WHEN si.indid IN (255) THEN si.reserved END), 0) AS blob_kb 
FROM dbo.sysobjects AS so JOIN dbo.sysindexes AS si ON (si.id = so.id) 
WHERE 'U' = so.type GROUP BY so.name  ORDER BY data_kb DESC

-- Is SQL broker enabled?

SELECT is_broker_enabled FROM sys.databases WHERE name = 'OperationsManager'

-- How to identify your version of SQL server:

SELECT  SERVERPROPERTY('productversion'), SERVERPROPERTY ('productlevel'), SERVERPROPERTY ('edition')

SQL 2005: 
SQL Server 2005 RTM                    2005.90.1399 
SQL Server 2005 SP1                     2005.90.2047 
SQL Server 2005 SP1 plus 918222  2005.90.2153 
SQL Server 2005 SP2                     2005.90.3042

-- How to identify your version of OpsMgr 2007:

RTM:          6.0.5000.0

SP1-RC:     6.0.6246.0

SP1:          6.0.6278.0


-- To get better performance manually:

--Update Statistics (will help speed up reports and takes less time than a full reindex):

EXEC sp_updatestats

Show index fragmentation (to determine how badly you need a reindex ¡V logical scan frag > 10% = bad. Scan density below 80 = bad):

DBCC SHOWCONTIG

DBCC SHOWCONTIG WITH FAST (less data than above ¡V in case you don¡¦t have time)

-- Reindex the database:

-- USE OperationsManager 
go 
SET ANSI_NULLS ON 
SET ANSI_PADDING ON 
SET ANSI_WARNINGS ON 
SET ARITHABORT ON 
SET CONCAT_NULL_YIELDS_NULL ON 
SET QUOTED_IDENTIFIER ON 
SET NUMERIC_ROUNDABORT OFF 
EXEC SP_MSForEachTable "Print 'Reindexing '+'?' DBCC DBREINDEX ('?')"

-- Table by table:

DBCC DBREINDEX (¡¥TableName¡¦)

-- Query to view the index job history on domain tables in the databases:

select * 
from DomainTable dt 
inner join DomainTableIndexOptimizationHistory dti 
on dt.domaintablerowID = dti.domaintableindexrowID 
ORDER BY optimizationdurationseconds DESC

-- Query to view the update statistics job history on domain tables in the databases:

select * 
from DomainTable dt 
inner join DomainTableStatisticsUpdateHistory dti 
on dt.domaintablerowID = dti.domaintablerowID 
ORDER BY UpdateDurationSeconds DESC

-- Data Warehouse query to examine the index and statistics history - run the following query for the Alert, Event, Perf, and State tables (these are non-domain tables):

select basetablename, optimizationstartdatetime, optimizationdurationseconds, 
      beforeavgfragmentationinpercent, afteravgfragmentationinpercent, 
      optimizationmethod, onlinerebuildlastperformeddatetime 
from StandardDatasetOptimizationHistory sdoh 
inner join StandardDatasetAggregationStorageIndex sdasi 
on sdoh.StandardDatasetAggregationStorageIndexRowId = sdasi.StandardDatasetAggregationStorageIndexRowId 
inner join StandardDatasetAggregationStorage sdas 
on sdasi.StandardDatasetAggregationStorageRowId = sdas.StandardDatasetAggregationStorageRowId 
ORDER BY optimizationdurationseconds DESC