select DBServer = CAST( SERVERPROPERTY('MachineName') as nvarchar) + ',' + CAST( local_tcp_port  as nvarchar)
, DBName = db_name()
 FROM SYS.DM_EXEC_CONNECTIONS WHERE SESSION_ID = @@SPID
 