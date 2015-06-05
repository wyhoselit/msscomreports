
SELECT   
TopLevelHostManagedEntityRowId   
,  Path
, *
  ,p.PropertyXml 
FROM         vManagedEntity e
left join vManagedEntityProperty p on p.managedentityrowid = e.ManagedEntityRowId 

WHERE     (FullName LIKE '%v890%' ) and  todatetime is null


SELECT   
TopLevelHostManagedEntityRowId   
,  Path
    ,[Server] = p.PropertyXml.value('(/Root//Property[@Guid="5C324096-D928-76DB-E9E7-E629DCC261B1"])[1]','nvarchar(max)') 
    ,[Disk Drive] = p.PropertyXml.value('(/Root//Property[@Guid="E0B1C8BE-C004-F892-3528-D9321D185910"])[1]','nvarchar(max)') 
   ,[Disk Capacity MB] = p.PropertyXml.value('(/Root//Property[@Guid="A90BE2DA-CEB3-7F1C-4C8A-6D09A6644650"])[1]','nvarchar(max)') 

  ,[Disk TypeNumber] = p.PropertyXml.value('(/Root//Property[@Guid="D2F59577-E34B-FC94-7ABA-38229C3DC2DC"])[1]','nvarchar(max)') 
  ,[Disk Type] = p.PropertyXml.value('(/Root//Property[@Guid="5D0624B0-2899-8948-924D-3E4CB24C21F5"])[1]','nvarchar(max)') 
 ,[File System] = p.PropertyXml.value('(/Root//Property[@Guid="689ECCA5-08F6-26C3-00E1-3F656A2AD05D"])[1]','nvarchar(max)') 
  ,p.PropertyXml 
FROM         vManagedEntity e
left join vManagedEntityProperty p on p.managedentityrowid = e.ManagedEntityRowId 

WHERE     (FullName LIKE '%disk%' ) and  todatetime is null
