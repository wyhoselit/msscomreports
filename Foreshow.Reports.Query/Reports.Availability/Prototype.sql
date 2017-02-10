declare @GroupList Table
(
 ManagedEntityRowID int,
ManagedEntityTypeRowID int,
FullName nvarchar(max),
DisplayName nvarchar(max)
)

insert into @GroupList
exec FS_SEA_getGrouplist


select  ManagedEntityRowID,DisplayName from @GroupList
where FullName like '%.Windows.%' 
or fullname like 'Group_%'
or fullname like '%.Group'
or FullName = 'Microsoft.SystemCenter.AllComputersGroup'
order by DisplayName


Declare @Usergroup nvarchar(100)


Declare @Protype Table
(
 Name nvarchar(max)
,SLA float
,Username nvarchar(max)
)

insert into @Protype
select  Name 
,  100- CRYPT_GEN_RANDOM(2) %10 *0.999
, lower(substring(Name, 1,3))+  '_admin'
FROM  dbo.FS_SEA_GetComputerList(@UserGroup)


select * from @Protype
