--http://techordian.com/2013/02/22/scom-2007r2-2012-useful-data-warehouse-queries/
--http://blogs.technet.com/b/kevinholman/archive/2007/10/18/useful-operations-manager-2007-sql-queries.aspx

-- Retrieve a list of all Groups in SCOM:

select distinct DisplayName from vManagedEntity
inner join vRelationship on vManagedEntity.ManagedEntityRowId=vRelationship.SourceManagedEntityRowId
inner join vRelationshipType on vRelationship.RelationshipTypeRowId=vRelationshipType.RelationshipTypeRowId
inner join vRelationshipManagementGroup on vRelationshipManagementGroup.RelationshipRowId=vRelationship.RelationshipRowId
where (vRelationshipType.RelationshipTypeSystemName='Microsoft.SystemCenter.ComputerGroupContainsComputer'
or vRelationshipType.RelationshipTypeSystemName like '%InstanceGroup%')
and vRelationshipManagementGroup.ToDateTime is null
order by DisplayName asc


--Retrieve a list of all Management Packs in SCOM:

select distinct mp.ManagementPackSystemName,ManagementPackDefaultName from vManagementPack mp
inner join vRule r on r.ManagementPackRowId=mp.ManagementPackRowId
inner join vPerformanceRule pr on pr.RuleRowId=r.RuleRowId
UNION ALL
select '<ALL>','<ALL>'
Order by mp.ManagementPackDefaultName asc
