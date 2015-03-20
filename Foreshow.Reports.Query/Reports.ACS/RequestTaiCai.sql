


-- http://www.mssqltips.com/sqlservertip/2640/sql-server-2012-functions--firstvalue-and-lastvalue/
-- https://www.simple-talk.com/sql/t-sql-programming/solving-complex-t-sql-problems,-step-by-step/
--http://dba.stackexchange.com/questions/28482/how-to-calculate-difference-of-first-row-and-last-row-fields-value-in-each-group


select FirstRow.CreationDate as [Date], FirstRow.EventMachine, FirstRow.TargetUser as FirstUser, FirstRow.CreationTime as FirstUserLogin, LAST.TargetUser as LastUser, LAST.CreationTime as LastUserLogin from 
(

select
F.CreationDate, F.EventMachine, F.TargetUser, F.CreationTime
 from
(
select  
[RowNumber] =  ROW_Number() OVER (PARTITION BY AgentMachine, CONVERT(date, CreationTime ) ORDER BY  CreationTime)

--, [ReverseRowNumber] =  ROW_Number() OVER (PARTITION BY AgentMachine, CONVERT(date, CreationTime ) ORDER BY  CreationTime desc)
,[CreationDate] = CONVERT (date, CreationTime ) 
,* from AdtServer.dvAll5 with ( NOLOCK ) where eventid in (528, 540 ,4624) and targetUser like '%[^$]'

) F
where F.RowNumber = 1
) FirstRow
Left Join
(
select
L.CreationDate, L.EventMachine, L.TargetUser, L.CreationTime
 from
(
select  
[RowNumber] =  ROW_Number() OVER (PARTITION BY AgentMachine, CONVERT(date, CreationTime ) ORDER BY  CreationTime desc)

,[CreationDate] = CONVERT (date, CreationTime ) 
,* from AdtServer.dvAll5 with ( NOLOCK ) where eventid in (528, 540 ,4624) and targetUser like '%[^$]'

) L
where L.RowNumber = 1
) LAST on LAST.CreationDate = FirstRow.CreationDate and LAST.EventMachine = FirstRow.EventMachine

order by Last.CreationDate, last.EventMachine