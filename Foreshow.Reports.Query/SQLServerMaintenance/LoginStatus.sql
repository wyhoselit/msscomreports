SELECt l.name, l.denylogin, l.isntname, l.isntgroup, l.isntuser
	FROM master.sys.syslogins l
	WHERE l.sysadmin = 1 OR l.securityadmin = 1
	ORDER BY l.isntgroup, l.isntname, l.isntuser

