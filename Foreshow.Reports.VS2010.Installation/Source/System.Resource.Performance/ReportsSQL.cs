using System.Data.SqlClient;
using System.Drawing;

namespace Foreshow.Reports.Install
{
    partial class Form1
    {
        #region [Install_SP]

        private void Install_SP()
        {
            if (!_serialpass)
            {
                _error = true;
                return;
            }
            if (_serverName.Length == 0 && _db.Length == 0) return;

            if (_auth == "Windows")
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _db + ";Integrated Security=SSPI;Trusted_Connection=true;";
            }
            else
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _db + ";User ID=" + _uid + ";Password=" + _pwd + ";Trusted_Connection=false;";
            }
            myLogger.Add("Connecting to " + _serverName);

            statusmsg.Text = "Connecting to " + _serverName;

            sqlserverconnect();

            if (!_error)
            {
                myLogger.Add("----------------------------------------");
                myLogger.Add("Created Procedure and Function.");

                myLogger.Add("\tcreate fn_DelimitedSplit8K");
                sqlCmd(Properties.Resources.fn_DelimitedSplit8K);

                myLogger.Add("\tcreate fn_ParseText2Table");
                sqlCmd(Properties.Resources.fn_ParseText2Table);

                myLogger.Add("\tcreate FS_GetGroupList");
                sqlCmd(Properties.Resources.FS_GetGroupList);

                myLogger.Add("\tcreate FS_PerfDaily");
                sqlCmd(Properties.Resources.FS_PerfDaily);

                myLogger.Add("\tcreate FS_PerfHourly");
                sqlCmd(Properties.Resources.FS_PerfHourly);

                myLogger.Add("\tcreate FS_GetLDInfo");
                sqlCmd(Properties.Resources.FS_GetLDInfo);
            }
            if (!_error)
            {
                myLogger.Add("Check Created Procedure.");

                SqlCommand cmd = new SqlCommand(@"SELECT name,Type FROM sysobjects
                                                     WHERE
														(type = 'P' AND name in ('FS_GetGroupList','FS_PerfDaily','FS_PerfHourly','FS_GetLDInfo'))
														or
															(
																(Type='TF' or Type='FN' or Type = 'IF')
																and (
																	name = 'fn_DelimitedSplit8K'
																	or name = 'fn_ParseText2Table'  )
															 )
                                            ", _sqlconn);

                SqlDataReader rdr = cmd.ExecuteReader();
                int num = 0;
                string msg = string.Empty;
                while (rdr.Read())
                {
                    msg += "\t" + rdr[0] + "\n";
                    num++;
                    myLogger.Add("\t " + rdr[0]);
                }
                if (num == 6)
                {
                    statusmsg.Text = "預存程序建立完成 @ " + _serverName;
                    statusmsg.ForeColor = Color.CadetBlue;
                    // MessageBox.Show("預存程序建立完成\n\n" + _serverName +"\n\n" + msg);
                    myLogger.Add("預存程序建立完成 @ " + _serverName);
                }
                else
                {
                    myLogger.Add("預存程序建立不完整 @ " + _serverName);

                    statusmsg.Text = "預存程序建立不完整 @ " + _serverName;
                    statusmsg.ForeColor = Color.DarkRed;
                    //MessageBox.Show("預存程序建立不完整\n" + _serverName + "\n\n" + msg);
                }
                rdr.Close();

                myLogger.Add("----------------------------------------");
            }
            //statusmsg.Text = "Disconnect: " + _serverName;
            if (_sqlconn != null)
                _sqlconn.Close();
            myLogger.Add("Disconnected:  " + _serverName);
            //statusmsg.Text = "Connection State: " + _sqlconn.State.ToString();
        }

        #endregion [Install_SP]

        #region Uninstall_SP

        private void deleteStoredProcedure()
        {
            if (_serverName.Length == 0 && _db.Length == 0) return;

            if (autentication.SelectedValue.ToString() == "Windows")
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _db + ";Integrated Security=SSPI;Trusted_Connection=true;";
            }
            else
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _db + ";User ID=" + _uid + ";Password=" + _pwd + ";Trusted_Connection=false;";
            }
            statusmsg.Text = "Connecting to " + _serverName;
            myLogger.Add("Connecting to " + _serverName);

            sqlserverconnect();
            myLogger.Add("Connected to " + _serverName);
            if (!_error)
            {
                myLogger.Add("Delete FS_GetLDInfo");
                sqlCmd(@"
                IF OBJECT_ID ( 'dbo.FS_GetLDInfo', 'P' ) IS NOT NULL
                    DROP PROCEDURE dbo.FS_GetLDInfo;
                ");
                myLogger.Add("Delete FS_PerfDaily");
                sqlCmd(@"
                IF OBJECT_ID ( 'dbo.FS_PerfDaily', 'P' ) IS NOT NULL
                    DROP PROCEDURE dbo.FS_PerfDaily;
                ");

                myLogger.Add("Delete FS_PerfHourly");
                sqlCmd(@"
                IF OBJECT_ID ( 'dbo.FS_PerfHourly', 'P' ) IS NOT NULL
                    DROP PROCEDURE dbo.FS_PerfHourly;
                ");
                /*
                myLogger.Add("Delete FS_GetGroupList");
                sqlCmd(@"
                IF OBJECT_ID ( 'dbo.FS_GetGroupList', 'P' ) IS NOT NULL
                    DROP PROCEDURE dbo.FS_GetGroupList;
                ");

                myLogger.Add("Delete fn_DelimitedSplit8K");
                sqlCmd(@"
                 IF OBJECT_ID('dbo.fn_DelimitedSplit8K') IS NOT NULL
	                DROP FUNCTION dbo.fn_DelimitedSplit8K
                ");

                myLogger.Add("Delete fn_ParseText2Table");
                sqlCmd(@"
                 IF OBJECT_ID('dbo.fn_ParseText2Table') IS NOT NULL
	                DROP FUNCTION dbo.fn_ParseText2Table
                ");
                 *
                 */
            }
            //statusmsg.Text = "Disconnect: " + _serverName;
            if (_sqlconn != null)
                this._sqlconn.Close();

            myLogger.Add("Disconnect: " + _serverName);
        }

        #endregion Uninstall_SP
    }
}