--Retrieve a list of all Performance Objects in SCOM:

select distinct ObjectName from vPerformanceRule pr
Order by ObjectName asc

--Retrieve a list of all Performance Objects in a specific management pack in SCOM:

select distinct ObjectName from vPerformanceRule pr
join vRule r on r.RuleRowId=pr.RuleRowId
join vManagementPack mp on mp.ManagementPackRowId=r.ManagementPackRowId
where mp.ManagementPackSystemName='<MANAGEMENT PACK NAME>'
Order by ObjectName asc

--Retrieve a list of all Performance Objects for a specific rule in SCOM:

select distinct ObjectName from vPerformanceRule pr
join vRule r on r.RuleRowId=pr.RuleRowId
where r.RuleSystemName='<RULE NAME>'
Order by ObjectName asc

--Retrieve a list of all Performance Objects for a specific rule in a specific management pack in SCOM:

select distinct objectname from vPerformanceRule pr
join vRule r on r.RuleRowId=pr.RuleRowId
join vManagementPack mp on mp.ManagementPackRowId=r.ManagementPackRowId
where mp.ManagementPackSystemName='<MANAGEMENT PACK NAME>'
and r.RuleSystemName='<RULE NAME>'
Order by ObjectName asc

--Retrieve a list of all Performance Counters in SCOM:

select distinct CounterName from vPerformanceRule pr
Order by CounterName asc

--Retrieve a list of all Performance Counters in a specific management pack in SCOM:

select distinct CounterName from vPerformanceRule pr
join vRule r on r.RuleRowId=pr.RuleRowId
join vManagementPack mp on mp.ManagementPackRowId=r.ManagementPackRowId
where mp.ManagementPackSystemName='<MANAGEMENT PACK NAME>'
Order by CounterName asc

--Retrieve a list of all Performance Counters for a specific rule in SCOM:

select distinct CounterName from vPerformanceRule pr
join vRule r on r.RuleRowId=pr.RuleRowId
where r.RuleSystemName='<RULE NAME>'
Order by CounterName asc

--Retrieve a list of all Performance Counters for a specific rule in a specific management pack in SCOM:

select distinct Countername from vPerformanceRule pr
join vRule r on r.RuleRowId=pr.RuleRowId
join vManagementPack mp on mp.ManagementPackRowId=r.ManagementPackRowId
where mp.ManagementPackSystemName='<MANAGEMENT PACK NAME>'
and r.RuleSystemName='<RULE NAME>'
Order by CounterName asc

--Retrieve a list of all Performance Instances in SCOM:

select distinct InstanceName
from vPerformanceRuleInstance pri
inner join vPerformanceRule pr on pr.RuleRowId=pri.RuleRowId
inner join vRule r on r.RuleRowId=pri.RuleRowId
where len (InstanceName)>0

--Retrieve a list of all Performance Instances for a specific performance counter in SCOM:

select distinct InstanceName
from vPerformanceRuleInstance pri
inner join vPerformanceRule pr on pr.RuleRowId=pri.RuleRowId
inner join vRule r on r.RuleRowId=pri.RuleRowId
where pr.CounterName='<PERFORMANCE COUNTER>'
and len (InstanceName)>0

--Retrieve a list of all Performance Instances for a specific performance rule in SCOM:

select distinct InstanceName
from vPerformanceRuleInstance pri
inner join vPerformanceRule pr on pr.RuleRowId=pri.RuleRowId
inner join vRule r on r.RuleRowId=pri.RuleRowId
where r.RuleSystemName ='<RULE NAME>'
and len (InstanceName)>0