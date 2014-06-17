-- Retrieve a list of all servers in SCOM:

select distinct vme2.displayname from vrelationship r
inner join vManagedEntity vme on vme.ManagedEntityRowId=r.TargetManagedEntityRowId
inner join vManagedEntity vme2 on vme.TopLevelHostManagedEntityRowId=vme2.ManagedEntityRowId
inner join vRelationshipManagementGroup rmg on rmg.RelationshipRowId=r.RelationshipRowId
where SourceManagedEntityRowId IN (select ManagedEntityRowId from vManagedEntity
inner join vRelationship on vManagedEntity.ManagedEntityRowId=vRelationship.SourceManagedEntityRowId
inner join vRelationshipType on vRelationship.RelationshipTypeRowId=vRelationshipType.RelationshipTypeRowId
inner join vRelationshipManagementGroup on vRelationshipManagementGroup.RelationshipRowId=vRelationship.RelationshipRowId
where (vRelationshipType.RelationshipTypeSystemName='Microsoft.SystemCenter.ComputerGroupContainsComputer'
or vRelationshipType.RelationshipTypeSystemName like '%InstanceGroup%')
and vRelationshipManagementGroup.ToDateTime is null)
and rmg.ToDateTime is null
ORDER BY vme2.displayname

--Retrieve a list of all servers in a specific group in SCOM:

select distinct vme2.displayname from vrelationship r
inner join vManagedEntity vme on vme.ManagedEntityRowId=r.TargetManagedEntityRowId
inner join vManagedEntity vme2 on vme.TopLevelHostManagedEntityRowId=vme2.ManagedEntityRowId
inner join vRelationshipManagementGroup rmg on rmg.RelationshipRowId=r.RelationshipRowId
where SourceManagedEntityRowId IN (select ManagedEntityRowId from vManagedEntity
inner join vRelationship on vManagedEntity.ManagedEntityRowId=vRelationship.SourceManagedEntityRowId
inner join vRelationshipType on vRelationship.RelationshipTypeRowId=vRelationshipType.RelationshipTypeRowId
inner join vRelationshipManagementGroup on vRelationshipManagementGroup.RelationshipRowId=vRelationship.RelationshipRowId
where (vRelationshipType.RelationshipTypeSystemName='Microsoft.SystemCenter.ComputerGroupContainsComputer'
or vRelationshipType.RelationshipTypeSystemName like '%InstanceGroup%')
and DisplayName = '<GROUP NAME>'
and vRelationshipManagementGroup.ToDateTime is null)
and rmg.ToDateTime is null
ORDER BY vme2.displayname

