using System.Data.SqlClient;
using System.Drawing;

namespace Foreshow.Reports.ACS.FILES.Install
{
    partial class Form1
    {
        #region [InstallACS_SP]

        private void Install_ACS()
        {
            if (!_serialpass)
            {
                _error = true;
                return;
            }
            if (_serverName.Length == 0 && _acsdb.Length == 0) return;

            if (_auth == "Windows")
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _acsdb + ";Integrated Security=SSPI;Trusted_Connection=true;";
            }
            else
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _acsdb + ";User ID=" + _uid + ";Password=" + _pwd + ";Trusted_Connection=false;";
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

                myLogger.Add("\tcreate_FS_WellKnownSID");
                sqlCmd(Properties.Resources.fs_WelknownSID);

                myLogger.Add("\tcreate ACS Files ACCESS");
                sqlCmd(Properties.Resources.Foreshow_reports_ACS_Files_ACCESS_Audit_PROC);
            }
            if (!_error)
            {
                myLogger.Add("Check Created Procedure.");

                SqlCommand cmd = new SqlCommand(@"SELECT name,Type FROM sysobjects
                                                     WHERE
														(type = 'P' AND name = 'FS_FILES_ACCESS')
														or
															(
																(Type='TF' or Type='FN' or Type = 'IF')
																and (
																	name = 'fn_DelimitedSplit8K'
																	or name like 'FS_%'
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
                if (num == 4)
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

        #endregion [InstallACS_SP]

        #region UninstallACS_SP

        private void deleteStoredProcedure()
        {
            if (_serverName.Length == 0 && _acsdb.Length == 0) return;

            if (autentication.SelectedValue.ToString() == "Windows")
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _acsdb + ";Integrated Security=SSPI;Trusted_Connection=true;";
            }
            else
            {
                this._connectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _acsdb + ";User ID=" + _uid + ";Password=" + _pwd + ";Trusted_Connection=false;";
            }
            statusmsg.Text = "Connecting to " + _serverName;
            myLogger.Add("Connecting to " + _serverName);

            sqlserverconnect();
            myLogger.Add("Connected to " + _serverName);
            if (!_error)
            {
                myLogger.Add("Delete FS_FILES_ACCESS");
                sqlCmd(@"
                IF OBJECT_ID ( 'dbo.FS_FILES_ACCESS', 'P' ) IS NOT NULL
                    DROP PROCEDURE dbo.FS_FILES_ACCESS;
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

                myLogger.Add("Delete FS_WellKnownSID");
                sqlCmd(@"
                        IF OBJECT_ID ( N'dbo.FS_WellKnownSID', N'TF' ) IS NOT NULL
                            DROP Function dbo.FS_WellKnownSID;
                    ");
            }
            //statusmsg.Text = "Disconnect: " + _serverName;
            if (_sqlconn != null)
                this._sqlconn.Close();

            myLogger.Add("Disconnect: " + _serverName);
        }

        #endregion UninstallACS_SP
    }
}