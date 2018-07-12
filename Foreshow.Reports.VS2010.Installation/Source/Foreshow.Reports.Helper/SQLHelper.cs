using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public class SqlHelper : ISQLHelper
    {
        private readonly DBSetting _dbsetting;
        private SqlConnection _sqlconn;

        public SqlHelper()
        {
            _dbsetting = new DBSetting
            {
                Database = "OperationsManager",
                DataSource = "localhost",
                Auth = LoginType.WindowsUser
            };
        }

        public SqlHelper(DBSetting dbsetting)
        {
            _dbsetting = dbsetting;
        }

        public OperationStatus CheckSPFunctionsExist(List<string> spNames)
        {
            var optStatus = new OperationStatus { Status = true };
            var existingSP = new List<string>();
            try
            {
                ConnectDataBase();
                _sqlconn.Open();
                var namelist = "'" + string.Join<string>("','", spNames) + "'";

                var sqlcmd = String.Format(@"SELECT Name,Type FROM sysobjects
                                                     WHERE
                                                        type in ('P', 'TF','FN','IF')
                                                        and name in ({0})
                                            ", namelist);
                var cmd = new SqlCommand(sqlcmd, _sqlconn);
                using (var reader = cmd.ExecuteReader())
                    while (reader.Read())
                        existingSP.Add(reader.GetString(0));
                _sqlconn.Close();
                //IEnumerable<string> difference = spNames.Except(existingSP);
                //if (!difference.Any()) { }

                if (existingSP.Count != spNames.Count)
                {
                    optStatus.Status = false;
                    optStatus.Message = String.Format("Number of search SP({0}) not match Database SP({1})"
                                                            , spNames.Count
                                                            , existingSP.Count);
                    optStatus.Message += "\n Search \n" + String.Join("\n", spNames.ToArray());
                    optStatus.Message += "\n Return \n" + String.Join("\n ", existingSP.ToArray());
                }
                optStatus.OperationID = existingSP.Count;

                return optStatus;
            }
            catch (SqlException se)
            {
                return OperationStatus.CreateFromException("Check Store Procedure/Functions Error", se);
            }
            catch (Exception ex)
            {
                return OperationStatus.CreateFromException("Check Store Procedure/Functions Exception", ex);
            }
        }

        public OperationStatus CreateStoreProcedure(string storeProcedure)
        {
            ConnectDataBase();
            return ExecuteNonQuery(storeProcedure);
        }

        public OperationStatus DropStoreProcedure(List<string> spNames)
        {
            var optStatus = new OperationStatus { Status = true };
            try
            {
                optStatus.Traces.Add("Connect Database.");
                ConnectDataBase();
                optStatus.Traces.Add("DB Open.");

                foreach (var spName in spNames)
                {
                    var deleteQuery = @"IF OBJECT_ID('{0}') IS NOT NULL
                                            DROP PROCEDURE {0}
                                        ".FormatString(spName);
                    optStatus.Traces.Add("Execute: {0}".FormatString(deleteQuery));
                    var executeNonQuery = ExecuteNonQuery(deleteQuery);
                    if (!executeNonQuery.Status)
                        executeNonQuery.DebugPrint();
                }

                optStatus.Traces.Add("Call CheckSPFunctionsExist");
                var existingStoreProcedure = CheckSPFunctionsExist(spNames);

                optStatus.DebugPrint();
                if (existingStoreProcedure.OperationID.IsNotNull())
                {
                    if ((int)existingStoreProcedure.OperationID == 0)
                    {
                        return optStatus;
                    }
                    else
                    {
                        optStatus.Status = false;
                        optStatus.Message =
                            "Drop Stored Procedure Error. {0} Left in Database.".FormatString((int)existingStoreProcedure.OperationID);
                    }
                }
                else
                {
                    optStatus = existingStoreProcedure; //pass error.
                    optStatus.Status = false;
                    optStatus.Message =
                        "Can't get Store Procedure Information.";
                }
            }
            catch (SqlException se)
            {
                return OperationStatus.CreateFromException("Check Store Procedure/Functions Error", se);
            }
            catch (Exception ex)
            {
                return OperationStatus.CreateFromException("Check Store Procedure/Functions Exception", ex);
            }

            return optStatus;
        }

        public OperationStatus DropFunctions(List<string> functionNames)
        {
            var optStatus = new OperationStatus { Status = true };
            try
            {
                ConnectDataBase();
                optStatus.Traces.Add("Try to Connect to Database.");
                var connectDataBase = ConnectDataBase();
                //_sqlconn.Open();
                optStatus.Traces.Add("SQL Connection Open.");

                foreach (var function in functionNames)
                {
                    var deleteQuery = @"IF OBJECT_ID('{0}') IS NOT NULL
                                            DROP FUNCTION {0}
                                        ".FormatString(function);
                    optStatus.Traces.Add("Execute: {0}".FormatString(deleteQuery));
                    ExecuteNonQuery(deleteQuery);
                }
                //_sqlconn.Close();
                optStatus.Traces.Add("SQL Connection Closed.");
                optStatus.Traces.Add("Call CheckSPFunctionsExist.");
                var existingFunction = CheckSPFunctionsExist(functionNames);

                optStatus.DebugPrint();
                if (existingFunction.OperationID.IsNotNull())
                {
                    if ((int)existingFunction.OperationID == 0)
                    {
                        return optStatus;
                    }
                    else
                    {
                        optStatus.Status = false;
                        optStatus.Message =
                            "Drop Stored Procedure Error. {0} Left in Database.".FormatString((int)existingFunction.OperationID);
                    }
                }
                else
                {
                    optStatus = existingFunction; //pass error.
                    optStatus.Message += "\nCan't get Function list.";
                }
            }
            catch (SqlException se)
            {
                return OperationStatus.CreateFromException("Drop Function Error", se);
            }
            catch (Exception ex)
            {
                return OperationStatus.CreateFromException("Drop Function Exception", ex);
            }

            return optStatus;
        }

        private OperationStatus ConnectDataBase()
        {
            var optStatus = new OperationStatus { Status = true };

            try
            {
                if (_sqlconn != null && _sqlconn.State == System.Data.ConnectionState.Open)
                {
                    optStatus.Traces.Add("Sql State is open.");
                    return optStatus;
                }

                //Compose and use a connection string
                //http://blogs.msdn.com/b/cbowen/archive/2007/03/05/sqlconnectionstringbuilder.aspx
                var csb = new SqlConnectionStringBuilder();

                csb.DataSource = _dbsetting.DataSource;
                csb.InitialCatalog = _dbsetting.Database;
                if (_dbsetting.Auth == LoginType.WindowsUser)
                {
                    csb.IntegratedSecurity = true;
                }
                else
                {
                    csb.UserID = _dbsetting.UserName;
                    csb.Password = _dbsetting.Password;
                }
                optStatus.Traces.Add("Create New Sql Connection: {0}".FormatString(csb.ConnectionString));
                _sqlconn = new SqlConnection(csb.ConnectionString);
            }
            catch (SqlException se)
            {
                return OperationStatus.CreateFromException(
                       "SQl Connection Error",
                       se);
            }
            catch (Exception ex)
            {
                return OperationStatus.CreateFromException(
                        "SQl Connection Error",
                        ex);
            }

            return optStatus;
        }

        private OperationStatus ExecuteNonQuery(string tsql)
        {
            var optStatus = new OperationStatus { Status = true };

            string[] sqlCmds = Regex.Split(tsql, @"GO\r\n|GO\n|GO\s+\n|GO\s+\r\n");
            foreach (var thiscmd in sqlCmds)
            {
                try
                {
                    if (thiscmd.Trim().Length > 0)
                    {
                        if (_sqlconn.State != System.Data.ConnectionState.Open) _sqlconn.Open();
                        var sqlcmd = new SqlCommand();
                        sqlcmd.CommandText = thiscmd;
                        sqlcmd.Connection = _sqlconn;
                        sqlcmd.ExecuteNonQuery();
                        if (_sqlconn.State != System.Data.ConnectionState.Closed) _sqlconn.Close();
                    }
                }
                catch (SqlException se)
                {
                    if (_sqlconn.State != System.Data.ConnectionState.Closed) _sqlconn.Close();
                    return OperationStatus.CreateFromException("Excute Query Error " + thiscmd , se);
                }
                catch (Exception e)
                {
                    if (_sqlconn.State != System.Data.ConnectionState.Closed) _sqlconn.Close();
                    return OperationStatus.CreateFromException("Excute Non Query Error", e);
                }
            }

            return optStatus;
        }
    }
}