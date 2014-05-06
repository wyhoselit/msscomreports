declare @startdate datetime
declare @enddate datetime

select @startdate = DATEADD(dd,-1,getdate()), @enddate = GETDATE();

print @startdate
print @enddate
/*
SELECT     EventMachine AS Computer
					, String01 AS ObjectType
					, String07 AS HandleID, 
                      CASE EventId WHEN 4656 THEN '(4656) Object Open' ELSE '(4663) Object Access Attempted' END AS EventId
                      , String02 AS Path,
					 CreationTime AS DateTime, 
                      CASE ClientLogonId WHEN 0 THEN PrimaryDomain + '\' + PrimaryUser ELSE ClientDomain + '\' + ClientUser END AS [User]
                      , String04 AS Process, 
                      String05 AS Access
FROM         AdtServer.dvAll
WHERE     (EventId = 4656 OR
                      EventId = 4663)
                     and String01 = 'File'
                       AND (CreationTime >= @StartDate) AND (CreationTime <= @EndDate)
UNION
*/
SELECT     EventMachine AS Computer, CASE EventId WHEN 560 THEN String01 ELSE String03 END AS ObjectType, 
                      CASE EventId WHEN 560 THEN String07 ELSE String02 END AS HandleID, 
                      CASE EventId WHEN 560 THEN '(560) Object Open' ELSE '(567) Object Access Attempted' END AS EventId, 
                      CASE EventId WHEN 560 THEN String02 ELSE '' END AS Path, CreationTime AS DateTime, 
                      CASE ClientLogonId WHEN 0 THEN PrimaryDomain + '\' + PrimaryUser ELSE ClientDomain + '\' + ClientUser END AS [User], 
                      CASE EventId WHEN 560 THEN String04 ELSE String05 END AS Process, CASE EventId WHEN 560 THEN String05 ELSE String06 END AS Access
FROM         AdtServer.dvAll
WHERE    (
					( EventId =560 and String01 = 'File')
				--or (EventId=567 and String03 = 'File')
				)
                       AND (CreationTime >= @StartDate) AND (CreationTime <= @EndDate)
                       
                       order by HandleID, DateTime