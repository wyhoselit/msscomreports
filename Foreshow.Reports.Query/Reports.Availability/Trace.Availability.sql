select top 100 vME.FullName,vME.DisplayName,  * from vStateDailyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%windows.computer:%'
						
select top 100 vME.FullName,vME.DisplayName,  * from vStateDailyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%Microsoft.Windows.InternetInformationServices.%.ServerRole%'
												--Microsoft.Windows.InternetInformationServices.2008.ServerRole:SCOM-MS01.SCOM.GOV.TW

select top 100 vME.FullName,vME.DisplayName,  * from vStateDailyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%Microsoft.SQLServer.DBEngine:%'


select top 1000 vME.FullName,vME.DisplayName,  * from vStateDailyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and 
												(FullName like '%Microsoft.SQLServer.DBEngine:%' --Microsoft.SQLServer.DBEngine:WSDB;MSSQLSERVER
												)
																														
select top 100 vME.FullName,vME.DisplayName,  * FROM   vStateHourlyFull vs
 INNER JOIN  
			   vManagedEntity vME  WITH(NOLOCK) ON vs.ManagedEntityRowId = vME.ManagedEntityRowId  
												and FullName like '%windows.computer:%'
												
	