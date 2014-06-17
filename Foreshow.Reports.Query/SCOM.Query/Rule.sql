--Retrieve a list of all Rules in SCOM:

select r.RuleDefaultName,r.RuleSystemName from vRule r
inner join vPerformanceRule pr on pr.RuleRowId=r.RuleRowId
where r.RuleDefaultName like '%network%'
order by r.RuleDefaultName asc

-- Retrieve a list of all Rules in a management pack in SCOM:

select r.RuleDefaultName,r.RuleSystemName from vRule r
inner join vPerformanceRule pr on pr.RuleRowId=r.RuleRowId
inner join vManagementPack mp on mp.ManagementPackRowId=r.ManagementPackRowId
where mp.ManagementPackSystemName='<MANAGEMENT PACK NAME>'
order by r.RuleDefaultName asc

