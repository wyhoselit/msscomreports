declare @startdate datetime
declare @enddate datetime

select @startdate = DATEADD(dd,-10,getdate()), @enddate = GETDATE()


SELECT [Id]
      ,[EventId]
      ,[SequenceNo]
      ,[S/F]
      ,[Category]
      ,DATEDIFF(SECOND,[CollectionTime],[CreationTime]) as Diffsec
      ,[CreationTime]
      ,[CollectionTime]
      ,[AgentMachine]
      ,[EventMachine]
      ,[Source]
      ,[HeaderSid]
      ,[HeaderUser]
      ,[HeaderDomain]
      ,[PrimarySid]
      ,[PrimaryUser]
      ,[PrimaryDomain]
      ,[PrimaryLogonId]
      ,[ClientSid]
      ,[ClientUser]
      ,[ClientDomain]
      ,[ClientLogonId]
      ,[TargetSid]
      ,[TargetUser]
      ,[TargetDomain]
      ,[String01]
      ,[String02]
      ,[String03]
      ,[String04]
      ,[String05]
      ,[String06]
      ,[String07]
      ,[String08]
      ,[String09]
      ,[String10]
      ,[String11]
      ,[String12]
      ,[String13]
      ,[String14]
      ,[String15]
      ,[String16]
      ,[String17]
      ,[String18]
      ,[String19]
      ,[String20]
      ,[String21]
      ,[String22]
  FROM [OperationsManagerAC].[AdtServer].[dvAll]
where EventId in ( 4663,560,567) --,5145,4658,567
and [S/F] = 'S'
--AND String01 in ( 'File') 
and CreationTime between @startdate and @enddate
order by CreationTime
GO


