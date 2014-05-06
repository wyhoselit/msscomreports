using System;
using System.Data.SqlClient;
using System.Text.RegularExpressions;

namespace Foreshow.Reports.Install
{
    partial class Form1
    {
        private SqlConnection _sqlconn;

        #region [CreateSP]

        public void sqlserverconnect()
        {
            //  if (!_serialpass)
            //{
            //     _error = true;
            //    return;
            //}

            if (_error) return;
            try
            {
                _sqlconn = new SqlConnection(_connectString);
                _sqlconn.Open();

                statusmsg.Text = "Connection State: " + _sqlconn.State.ToString();
                //myLogger.Add("Connection State: " + _sqlconn.State.ToString());
            }
            catch (SqlException e)
            {
                _error = true;
                statusmsg.Text = "SQL Connection Error";

                //MessageBox.Show("SQL Connection Error: \n " + e.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                _errmsg += "SQL Connection Error: \n " + e.Message + "\n";

                if (e.InnerException != null)
                    myLogger.Add("SQL Connection Error: " + e.InnerException.Message);
                else
                    myLogger.Add("SQL Connection Error: " + e.Message);

                return;
            }
            catch (Exception _e)
            {
                _error = true;
                myLogger.Add("Exception in SQL Connection.\n\n" + _e.Message + "\n\n");
                return;
            }
        }

        public void sqlCmd(string _sqlcmd)
        {
            if (_error) return;

            string[] sqlcmd = Regex.Split(_sqlcmd, @"GO\r\n|GO\n|GO\s+\n|GO\s+\r\n");

            foreach (string thiscmd in sqlcmd)
            {
                if (thiscmd.Trim().Length > 0)
                {
                    try
                    {
                        // sql cmd here.

                        SqlCommand command = new SqlCommand();
                        command.CommandText = thiscmd;
                        command.Connection = _sqlconn;
                        command.ExecuteNonQuery();
                    }
                    catch (SqlException e)
                    {
                        _error = true;
                        statusmsg.Text = "Error:" + e.Message;

                        //MessageBox.Show("Stored Procedure Error \n " + e.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                        _errmsg += "Stored Procedure Error \n " + e.Message + "\n\n";

                        if (e.InnerException != null)
                            myLogger.Add("SQL Query Error: " + e.InnerException.Message);
                        else
                            myLogger.Add("SQL Query Error: " + e.Message);

                        return;
                    }
                }
            }
        }

        #endregion [CreateSP]
    }
}