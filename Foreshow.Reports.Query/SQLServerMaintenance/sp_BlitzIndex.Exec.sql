Use master;
GO
exec sp_BlitzIndex @database_name = 'OperationsManager';
GO

exec sp_BlitzIndex @database_name = 'OperationsManagerDW';
GO

exec sp_BlitzIndex @database_name = 'OperationsManagerAC';
GO

EXEC dbo.sp_BlitzIndex @database_name='OperationsManagerDW', @schema_name='dbo', @table_name='AemApplication';
