select top 100 vME.FullName,vME.DisplayName,  * from vStateDailyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%windows.computer:%'
						
select top 100 vME.FullName,vME.DisplayName,  * from vStateDailyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%webserver%'

select top 100 vME.FullName,vME.DisplayName,  * from vStateDailyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%Microsoft.SQLServer.DBEngine:%'
																														
select top 100 vME.FullName,vME.DisplayName,  * FROM   vStateHourlyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%windows.computer:%'
												
												
Declare @Protype Table
(
 Name nvarchar(max)
,SLA nvarchar(max)
,Username float
)
insert into @Protype



select * from @Protype
