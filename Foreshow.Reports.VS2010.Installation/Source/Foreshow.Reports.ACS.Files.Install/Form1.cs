using System;
using System.Collections;
using System.Net;
using System.Windows.Forms;
using Microsoft.Win32;

namespace Foreshow.Reports.ACS.FILES.Install
{
    public partial class Form1 : Form
    {
        #region [Private Variables]

        private string hostname = string.Empty;
        /// <summary>
        /// Variable to hold the ConnectionString for each report.
        /// </summary>
        ///
        private Boolean _serialpass = false;
        private string _connectString = string.Empty;
        private string _serverName = string.Empty;
        private string _uid = string.Empty;
        private string _auth = string.Empty;

        private string _pwd = string.Empty;

        private string _acsdb = string.Empty;
        private string _dbport = string.Empty;

        // private Boolean _isscomclient = false;

        private Boolean _error = false;
        private string _errmsg = string.Empty;

        private LogString myLogger = LogString.GetLogString(System.IO.Path.GetFileName(Application.ExecutablePath).Replace(".exe", ""));

        private string[] thismps = new string[] { "Foreshow.Reports.ACS.FILES.mp" };

        #endregion [Private Variables]

        public Form1()
        {
            InitializeComponent();
            this.Text += " ( version: " + this.GetType().Assembly.GetName().Version.ToString() + ")";
            myLogger.ReverseOrder = false;      // Append new items
            myLogger.Timestamp = false;         // No timestamp

            //txtLog.ScrollBars = ScrollBars.Both; // use scroll bars; no text wrapping
            txtLog.MaxLength = myLogger.MaxChars + 100;
            // Add update callback delegate
            myLogger.OnLogUpdate += new LogString.LogUpdateDelegate(this.LogUpdate);
        }

        private delegate void UpdateDelegate();

        private void LogUpdate()
        {
            Invoke(new UpdateDelegate(
                delegate
                {
                    txtLog.Text = myLogger.Log;
                    txtLog.SelectionStart = txtLog.TextLength;
                    txtLog.ScrollToCaret();
                })
            );
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            myLogger.Clear();
            //StartThreads();

            txtLog.Text = myLogger.Log;

            hostname = Dns.GetHostName();

            if (RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup", @"InstallDirectory") == null)
            {
                _error = true;
                _errmsg = "ACS Reports 安裝環境不符\n 需要在 SCOM Management Server 或 Agent 執行";
                myLogger.Add(_errmsg);
                statusmsg.Text = _errmsg;

                MessageBox.Show("需要在 SCOM Management Server 或 Agent 段執行\n\n", "ACS Reports 安裝環境不符", MessageBoxButtons.OK, MessageBoxIcon.Error);

                InstallReport.Enabled = false;
                UninstallReport.Enabled = false;
                //Application.Exit();
            }
            else
            {
                // _isscomclient = true;
            }
            try
            {
                //if Management Server get DBServerName
                string dbservername = RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup", "DatabaseServerName");
                string ReportingServerUrl = RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting", "ReportingServerUrl");
                string DefaultSDKServiceMachine = String.Empty;
                string SRSInstance = RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting", "SRSInstance");
                string _reportServer = RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting", "ReportingServerUrl");
                if (_reportServer != null)
                {
                    //sample: http://SQL2K8-W2K8SP2:80/ReportServer
                    _reportServer = _reportServer.Replace("http://", "");
                    _reportServer = _reportServer.Replace("/ReportServer", "");
                }

                DefaultSDKServiceMachine = RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting", "DefaultSDKServiceMachine");

                if (DefaultSDKServiceMachine == null)
                {
                    DefaultSDKServiceMachine = RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\MachineSettings", "DefaultSDKServiceMachine");

                    // if (DefaultSDKServiceMachine != null) myLogger.Add("This is Management Server.");
                }

                DBServer.Text = (dbservername == null) ? hostname : dbservername;

                if (SRSInstance != null)
                {
                    //myLogger.Add("This is SQL Server.");
                }

                RSServer.Text = (_reportServer == null) ? ((SRSInstance == null) ? ((dbservername == null) ? hostname : dbservername) : SRSInstance) : _reportServer;

                mgServer.Text = (DefaultSDKServiceMachine == null) ? hostname : DefaultSDKServiceMachine;

                if (!_error) statusmsg.Text = "";

                ArrayList Auth = new ArrayList();
                Auth.Add(new Auth("Windows 驗證", "Windows"));
                Auth.Add(new Auth("SQL Server 驗證", "SQL"));

                autentication.DataSource = Auth;
                autentication.DisplayMember = "Label";
                autentication.ValueMember = "Value";
                autentication.SelectedValueChanged += new EventHandler(autentication_SelectedValueChanged);

                ArrayList RSAuth = new ArrayList();
                RSAuth.Add(new Auth("Windows 驗證", "Windows"));
                RSAuth.Add(new Auth("基本驗證", "WEB"));
                RSautentication.DataSource = RSAuth;
                RSautentication.DisplayMember = "Label";
                RSautentication.ValueMember = "Value";
                RSautentication.SelectedValueChanged += new EventHandler(RSautentication_SelectedValueChanged);
            }
            catch (Exception _e)
            {
                MessageBox.Show(_e.Message);
            }
        }

        #region [Autentication]

        private class Auth
        {
            private string label;
            private string value;

            public Auth(String strLabel, string strValue)
            {
                this.label = strLabel;
                this.value = strValue;
            }

            public string Label
            {
                get
                {
                    return label;
                }
            }

            public string Value
            {
                get
                {
                    return value;
                }
            }
        }

        private void RSautentication_SelectedValueChanged(object sender, EventArgs e)
        {
            if (RSautentication.SelectedValue.ToString() == "WEB")
            {
                statusmsg.Text = "選取Rerporting Services Web 驗證 ";

                RSPassword.Enabled = true;
                RSUser.Enabled = true;
                RSPasswordLabel.Enabled = true;
                RSUserLabel.Enabled = true;
                RSUser.Select();
            }
            else
            {
                statusmsg.Text = "選取Rerporting Services Windows 驗證";
                RSUser.Text = "";
                RSPassword.Text = "";
                RSPassword.Enabled = false;
                RSUser.Enabled = false;
                RSPasswordLabel.Enabled = false;
                RSUserLabel.Enabled = false;
            }
        }

        private void autentication_SelectedValueChanged(object sender, EventArgs e)
        {
            if (autentication.SelectedValue.ToString() == "SQL")
            {
                statusmsg.Text = "選取 ACS DB SQL Server 驗證 ";

                DBPassword.Enabled = true;
                DBUser.Enabled = true;
                DBPasswordLabel.Enabled = true;
                DBUserlabel.Enabled = true;
                DBUser.Select();
            }
            else
            {
                statusmsg.Text = "選取 ACS DB Windows 驗證";
                DBUser.Text = "";
                DBPassword.Text = "";
                DBPassword.Enabled = false;
                DBUser.Enabled = false;
                DBPasswordLabel.Enabled = false;
                DBUserlabel.Enabled = false;
            }
        }

        #endregion [Autentication]

        private void InstallReport_Click(object sender, EventArgs e)
        {
            myLogger.Clear();

            _errmsg = String.Empty;
            _error = false;
            Checkserial();
            if (!_serialpass)
            {
                _error = true;

                MessageBox.Show("Serial no incorrect. Please retry");
                return;
            }

            Exit.Enabled = false;
            InstallReport.Enabled = false;
            UninstallReport.Enabled = false;

            string msg = "ACSDB:\t\t\t" + DBServer.Text;
            msg += "\nReporting Service:\t\t" + RSServer.Text;
            msg += "\nManagement Group:\t" + mgServer.Text;

            DialogResult dlgResult = MessageBox.Show(msg, "安裝 ACS 報表？", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            if (dlgResult == DialogResult.No)
            {
                Exit.Enabled = true;
                InstallReport.Enabled = true;
                UninstallReport.Enabled = true;
                return;
            }

            myLogger.Add("開始安裝...\n");

            myLogger.Add("===========================================================");

            //// get parameters for custom install of data source and report
            this._serverName = DBServer.Text;
            this._dbport = DBServerPort.Text;

            this._acsdb = ACSDB.Text;
            _auth = autentication.SelectedValue.ToString();

            this._uid = DBUser.Text;
            this._pwd = DBPassword.Text;

            myLogger.Add("ACSDB");
            myLogger.Add("\t伺服器：" + _serverName + "," + _dbport);

            myLogger.Add("\tACS資料庫:" + _acsdb);

            if (_uid.Length != 0)
                myLogger.Add("\t使用者名稱：" + _uid);
            else
                myLogger.Add("\t使用 Windows 認證.");

            statusmsg.Text = "Installing ACS DB";
            myLogger.Add("開始建立預存程序");
            myLogger.Persist();

            Install_ACS();

            myLogger.Add("預存程序建立完成 @ " + _serverName);

            myLogger.Add("===========================================================");
            myLogger.Persist();
            myLogger.Add("Create Reporting Services DataSource...");

            CreateDataSource("FSACSDB1");
            myLogger.Add("Reporting Services DataSource Created...");
            myLogger.Add("===========================================================");
            myLogger.Persist();
            try
            {
                myLogger.Add("Installing MP");
                importMPs();
                myLogger.Add("MP install complete");
                myLogger.Add("===========================================================");
            }
            catch (Exception exce)
            {
                _error = true;
                _errmsg += exce.Message + "\n";
            }
            myLogger.Persist();

            if (_error)
            {
                MessageBox.Show("安裝錯誤\n" + _errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                myLogger.Add("安裝錯誤");
            }
            else
            {
                MessageBox.Show("已完成安裝", "Installed", MessageBoxButtons.OK, MessageBoxIcon.Information);

                myLogger.Add("已完成安裝");
            }

            Exit.Enabled = true;
            InstallReport.Enabled = true;
            UninstallReport.Enabled = true;
            myLogger.Add("===========================================================");
            myLogger.Persist();
        }

        private void Exit_Click(object sender, EventArgs e)
        {
            Application.Exit();
        }

        #region [Uninstall]

        private void UninstallReport_Click(object sender, EventArgs e)
        {
            try
            {
                _errmsg = String.Empty;
                _error = false;

                Exit.Enabled = false;
                InstallReport.Enabled = false;
                UninstallReport.Enabled = false;

                string msg = "ACSDB:\t\t\t" + DBServer.Text;
                msg += "\nReporting Service:\t\t" + RSServer.Text;
                msg += "\nManagement Group:\t" + mgServer.Text;

                DialogResult dlgResult = MessageBox.Show(msg, "解除安裝 ACS 報表？", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
                if (dlgResult == DialogResult.No)
                {
                    Exit.Enabled = true;
                    InstallReport.Enabled = true;
                    UninstallReport.Enabled = true;
                    return;
                }

                myLogger.Add("===========================================================");
                statusmsg.Text = "Deleting ....";
                myLogger.Add("Remove MPs");

                uninstallMPs();
                myLogger.Add("===========================================================");
                myLogger.Persist();
                //// get parameters for custom install of data source and report
                this._serverName = DBServer.Text;
                this._dbport = DBServerPort.Text;

                this._acsdb = ACSDB.Text;

                this._uid = DBUser.Text;
                this._pwd = DBPassword.Text;

                myLogger.Add("ACSDB");
                myLogger.Add("\t伺服器：" + _serverName + "," + _dbport);

                myLogger.Add("\tACS資料庫:" + _acsdb);

                if (_uid.Length != 0)
                    myLogger.Add("\t使用者名稱：" + _uid);
                else
                    myLogger.Add("\t使用 Windows 認證.");

                statusmsg.Text = "Deleting Stored Procedure on ACS DB";
                myLogger.Add("Deleting Stored Procedure on " + _serverName);
                deleteStoredProcedure();
                myLogger.Add("===========================================================");
                myLogger.Persist();

                myLogger.Add("Deleting Datasource ");
                deleteRSDS("FSACSDB1");
                myLogger.Add("Datasource Deleted");

                myLogger.Add("===========================================================");

                myLogger.Add("FISC.Reports.ACS.FILES");
                deleteRSResource(Foreshow.Reports.ACS.FILES.Install.ReportService2005.ItemTypeEnum.Folder, "/", "FISC.Reports.ACS.FILES");

                myLogger.Add("===========================================================");
                myLogger.Persist();

                if (!_error)
                {
                    MessageBox.Show("已完成解除安裝");
                    myLogger.Add("已完成解除安裝");
                }
                else
                {
                    myLogger.Add("解除安裝錯誤");
                    MessageBox.Show("解除安裝錯誤\n\n" + _errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                myLogger.Add("===========================================================");
                Exit.Enabled = true;
                InstallReport.Enabled = true;
                UninstallReport.Enabled = true;
                myLogger.Persist();
            }
            catch (Exception exce)
            {
                _error = true;
                _errmsg += exce.Message + "\n";
                MessageBox.Show(_errmsg);
            }
        }

        #endregion [Uninstall]

        #region [UIEffect]

        private void DBServer_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 伺服器名稱變更";
        }

        private void DBServerPort_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 Port變更";
        }

        private void ACSDB_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 資料庫變更";
        }

        private void DBUser_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 使用者名稱變更";
        }

        private void DBPassword_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 密碼變更";
        }

        private void DBServer2_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 2 伺服器名稱變更";
        }

        private void DBServerPort2_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 2 Port變更";
        }

        private void ACSDB2_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 2 資料庫變更";
        }

        private void DBUser2_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 使用者名稱變更";
        }

        private void DBPassword2_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 2 密碼變更";
        }

        private void RSServer_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "Reporting Service 伺服器名稱變更";
        }

        private void RSUser_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "Reporting Service 使用者名稱變更";
        }

        private void RSPassword_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "Reporting Service 密碼變更";
        }

        private void mgServer_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ManagementGroup 變更";
        }

        #endregion [UIEffect]

        private void Form1_FormClosing(object sender, FormClosingEventArgs e)
        {
            //StopThreads();
            // Remove my update delegate
            myLogger.OnLogUpdate -= new LogString.LogUpdateDelegate(this.LogUpdate);
            // Save all logs.
            LogString.PersistAll();
        }

        private void RSServer_KeyUp(object sender, KeyEventArgs e)
        {
            rsServerText.Text = "http://" + RSServer.Text + "/Reports";
        }
    }
}