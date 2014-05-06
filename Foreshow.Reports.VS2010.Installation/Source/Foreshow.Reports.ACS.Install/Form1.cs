using System;
using System.Collections.Generic;
using System.Net;
using System.Reflection;
using System.Windows.Forms;
using ACS.Install.Properties;
using Foreshow.Reports.ACS.Install;
using Foreshow.Reports.Helper;
using Foreshow.Reports.Helper.Model;
using Foreshow.Reports.Helper.ReportingService;
using Microsoft.Win32;

namespace ACS.Install
{
    public partial class Form1 : Form
    {
        #region [Private Variables]

        private OperationStatus _installationStatus;

        private OperationStatus _unstallationStatus;

        private static string LogName = System.Diagnostics.Process.GetCurrentProcess().ProcessName;
        private readonly LogString _myLogger = LogString.GetLogString(LogName);

        #endregion [Private Variables]

        public Form1()

        {
            InitializeComponent();
            _myLogger.ReverseOrder = false;      // Append new items
            _myLogger.Timestamp = false;         // No timestamp

            //txtLog.ScrollBars = ScrollBars.Both; // use scroll bars; no text wrapping
            txtLog.MaxLength = _myLogger.MaxChars + 100;

            // Add update callback delegate
            _myLogger.OnLogUpdate += new LogString.LogUpdateDelegate(this.LogUpdate);
        }

        #region LogFill

        private delegate void UpdateDelegate();

        private void LogUpdate()
        {
            Invoke(new UpdateDelegate(
                       delegate
                       {
                           txtLog.Text = _myLogger.Log;
                           txtLog.SelectionStart = txtLog.TextLength;
                           txtLog.ScrollToCaret();
                       })
                );
        }

        #endregion LogFill

        #region DefaultValue

        private void FillDefaultValue()
        {
            var hostname = Dns.GetHostName();
            IRegistryHelper registryHelper = new RegistryHelper();

            if (!registryHelper.RegistryRead(Registry.LocalMachine,
                                             @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup"
                                             , @"InstallDirectory").Status)
            {
                _installationStatus.Status = false;
                _installationStatus.Message = "ACS Reports 安裝環境不符\n 需要在 SCOM Management Server 或 Agent 執行";
                ErrorOperation(_installationStatus);
                return;
            }
            else
            {
            }

            //if Management Server get DBServerName
            var dbservername = (string)registryHelper.RegistryRead(Registry.LocalMachine,
                                                                    @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup",
                                                                    "DatabaseServerName").OperationID;
            //string reportingServerUrl = registryHelper.RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting", "ReportingServerUrl").OperationID.ToString();
            var srsInstance =
                (string)
                registryHelper.RegistryRead(Registry.LocalMachine,
                                            @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting",
                                            "SRSInstance").OperationID;

            var defaultSdkServiceMachine =
                (string)
                registryHelper.RegistryRead(Registry.LocalMachine,
                                            @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting",
                                            "DefaultSDKServiceMachine").OperationID ??
                (string)
                registryHelper.RegistryRead(Registry.LocalMachine,
                                            @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\MachineSettings",
                                            "DefaultSDKServiceMachine").OperationID;

            DBServer.Text = dbservername ?? hostname;
            DBServer2.Text = DBServer.Text;

            RSServer.Text = srsInstance ?? (dbservername ?? hostname);

            mgServer.Text = defaultSdkServiceMachine ?? hostname;

            var auth = new List<Auth>
                {
                    new Auth("Windows Authentication", (int) LoginType.WindowsUser),
                    new Auth("SQL Server Authentication", (int) LoginType.SqlLogin)
                };

            autentication.DataSource = auth;
            autentication.DisplayMember = "Label";
            autentication.ValueMember = "Value";
            autentication.SelectedValueChanged += new EventHandler(autentication_SelectedValueChanged);

            var auth2 = new List<Auth>
                {
                    new Auth("Windows Authentication", (int) LoginType.WindowsUser),
                    new Auth("SQL Server Authentication", (int) LoginType.SqlLogin)
                };

            autentication2.DataSource = auth2;
            autentication2.DisplayMember = "Label";
            autentication2.ValueMember = "Value";
            autentication2.SelectedValueChanged += new EventHandler(autentication2_SelectedValueChanged);

            var rsAuth = new List<Auth>
                {
                    new Auth("Windows Authentication", (int) LoginType.WindowsUser),
                    new Auth("Web Form Authentication", (int) LoginType.WebForm)
                };
            RSautentication.DataSource = rsAuth;
            RSautentication.DisplayMember = "Label";
            RSautentication.ValueMember = "Value";
            RSautentication.SelectedValueChanged += new EventHandler(RSautentication_SelectedValueChanged);
        }

        #endregion DefaultValue

        private void Form1_Load(object sender, EventArgs e)
        {
            _myLogger.Clear();

            //StartThreads();

            txtLog.Text = _myLogger.Log;
            FillDefaultValue();
        }

        #region GetConfig

        private ManagementServer GetManagementServer()
        {
            var managementServer = new ManagementServer()
                {
                    Server = mgServer.Text,
                    Domain = mgDomain.Text,
                    Username = mgUsername.Text,
                    Password = mgUserPassword.Text.ToSecure()
                };
            return managementServer;
        }

        private DBSetting GetacsDB2Setting()
        {
            var acsDB2 = new DBSetting()
                {
                    DataSource = DBServer2.Text + "," + DBServerPort2.Text,
                    Database = ACSDB2.Text
                };

            if ((int)autentication2.SelectedValue == (int)LoginType.SqlLogin)
            {
                acsDB2.Auth = LoginType.SqlLogin;
                acsDB2.UserName = DBUser2.Text;
                acsDB2.Password = DBPassword2.Text;
            }
            else
            {
                acsDB2.Auth = LoginType.WindowsUser;
            }
            return acsDB2;
        }

        private DBSetting GetAcsDBsetting()
        {
            var acsDB = new DBSetting()
                {
                    DataSource = DBServer.Text + "," + DBServerPort.Text,
                    Database = ACSDB.Text
                };

            if ((int)autentication.SelectedValue == (int)LoginType.SqlLogin)
            {
                acsDB.Auth = LoginType.SqlLogin;
                acsDB.UserName = DBUser.Text;
                acsDB.Password = DBPassword.Text;
            }
            else
            {
                acsDB.Auth = LoginType.WindowsUser;
            }
            return acsDB;
        }

        private ReportingServiceSetting GetReportingServiceSetting()
        {
            var reportingServiceSetting = new ReportingServiceSetting { ServerPort = RSServer.Text };
            if ((int)LoginType.WindowsUser == (int)RSautentication.SelectedValue)
            {
                reportingServiceSetting.Auth = LoginType.WindowsUser;
                ;
            }
            else
            {
                reportingServiceSetting.Auth = LoginType.WebForm;
                reportingServiceSetting.UserName = RSUser.Text;
                reportingServiceSetting.Password = RSPassword.Text;
            }
            return reportingServiceSetting;
        }

        private static List<string> GetSPNames()
        {
            var spName = new List<string>();
            spName.Add("FS_Domain_Access_Fail");
            spName.Add("FS_Domain_Authorization_Changed");
            spName.Add("FS_Domain_LoginFail");
            spName.Add("FS_Domain_LoginLogout");
            spName.Add("FS_Domain_Tracking");

            return spName;
        }

        private static List<string> GetFunctionNames()
        {
            var functionName = new List<string>();
            functionName.Add("fn_DelimitedSplit8K");
            functionName.Add("fn_ParseText2Table");
            functionName.Add("FS_WellKnownSID");
            functionName.Add("FS_EVENTDESCRIPTION");
            return functionName;
        }

        #endregion GetConfig

        #region [Autentication]

        private class Auth
        {
            private readonly string label;
            private readonly int value;

            public Auth(String strLabel, int strValue)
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

            public int Value
            {
                get
                {
                    return value;
                }
            }
        }

        private void RSautentication_SelectedValueChanged(object sender, EventArgs e)
        {
            if (Convert.ToInt16(RSautentication.SelectedValue) == (int)LoginType.WebForm)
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
            if (Convert.ToInt16(autentication.SelectedValue) == (int)LoginType.SqlLogin)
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

        private void autentication2_SelectedValueChanged(object sender, EventArgs e)
        {
            if (Convert.ToInt16(autentication2.SelectedValue) == (int)LoginType.SqlLogin)
            {
                statusmsg.Text = "選取 ACS DB 2 SQL Server 驗證 ";

                DBPassword2.Enabled = true;
                DBUser2.Enabled = true;
                DBPasswordLabel2.Enabled = true;
                DBUserLabel2.Enabled = true;
                DBUser2.Select();
            }
            else
            {
                statusmsg.Text = "選取 ACS DB 2 Windows 驗證";
                DBUser2.Text = "";
                DBPassword2.Text = "";
                DBPassword2.Enabled = false;
                DBUser2.Enabled = false;
                DBPasswordLabel2.Enabled = false;
                DBUserLabel2.Enabled = false;
            }
        }

        #endregion [Autentication]

        #region CommonFunction

        private void ProcessRunning()
        {
            Exit.Enabled = false;
            InstallReport.Enabled = false;
            UninstallReport.Enabled = false;
        }

        private void ProcessCompleted()
        {
            if (_installationStatus.IsNotNull())
                MessageBox.Show("已完成\n {0}".FormatString(_installationStatus.Message), "Installed", MessageBoxButtons.OK, MessageBoxIcon.Information);

            Exit.Enabled = true;
            InstallReport.Enabled = true;
            UninstallReport.Enabled = true;
        }

        private void PrintOperationStatus(OperationStatus optStatus)
        {
            _myLogger.AddLine();
            if (!optStatus.Status)
            {
                _myLogger.Add("Error Status");
                _myLogger.Add("Message: {0}".FormatString(optStatus.Message));
                if (optStatus.ExceptionMessage.IsNotNull())
                    _myLogger.Add("Exception Message: {0}".FormatString(optStatus.ExceptionMessage));
                if (optStatus.ExceptionInnerMessage.IsNotNull())
                    _myLogger.Add("Exception Inner Message: {0}".FormatString(optStatus.ExceptionInnerMessage));
            }
            else
            {
                _myLogger.Add("Operation passed.");
            }

            _myLogger.AddLine();
        }

        #endregion CommonFunction

        private void InstallReport_Click(object sender, EventArgs e)
        {
            ProcessRunning();
            var managementServer = GetManagementServer();

            if (ComfrimFormError()) return;
            _myLogger.Clear();

            CheckLicence(managementServer, "Foreshow.Reports.ACS.mp");
            if (!_installationStatus.Status)
            {
                return;
            }
            _myLogger.Add("開始安裝...\n");

            _myLogger.AddLine();

            #region InstallACSDB1

            var acsDB = GetAcsDBsetting();
            InstallStoreProcedure(acsDB);
            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                Uninstall();
                return;
            }

            #endregion InstallACSDB1

            #region InstallACSDB2

            var acsDB2 = GetacsDB2Setting();
            if (acsDB.DataSource != acsDB2.DataSource)
            {
                InstallStoreProcedure(acsDB2);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    Uninstall();
                    return;
                }
            }
            else
            {
                _myLogger.Add("DB設定相同，不需安裝DMZ。\n");
            }

            #endregion InstallACSDB2

            _myLogger.AddLine();

            _myLogger.Add("Create Reporting Services DataSource...");

            CreateReportingService(acsDB, "FSACSDB", "FSAudit", "FSAudit5");
            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                Uninstall();
                return;
            }

            CreateReportingService(acsDB2, "FSACSDB2", "FSAudit_2", "FSAudit5_2");
            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                Uninstall();
                return;
            }

            IMPHelper mpHelper = new MpHelper(managementServer);
            _installationStatus = mpHelper.ImportAssemblyMP(Assembly.GetExecutingAssembly());

            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                Uninstall();
                return;
            }
            else
            {
                _myLogger.Add("Install MP Message\n\t{0}".FormatString(_installationStatus.Message));
                _installationStatus.Message = "";
            }
            if (_installationStatus.Status)
                _installationStatus.Message = "Installed Complete and no error.";

            ProcessCompleted();
            _myLogger.AddLine();
        }

        private void CreateReportingService(DBSetting acsDB, string datasourceName, string auditName, string audit5Name)
        {
            if (!_installationStatus.Status) return;
            _myLogger.AddLine();

            _myLogger.Add("Start Install for Reporting Service.");
            var reportingServiceSetting = GetReportingServiceSetting();
            IReportingServiceHelper reportingServiceHelper = new ReportingServiceHelper(reportingServiceSetting);
            //Create Datasource.

            _myLogger.Add("Start Create Datasource.");
            var acsDBdataSource = new DataSourceSetting { DbSetting = acsDB };
            acsDBdataSource.Name = datasourceName;
            acsDBdataSource.Parent = "/";
            _installationStatus = reportingServiceHelper.CreateDataSource(acsDBdataSource);

            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                return;
            }

            _myLogger.AddLine();

            _myLogger.Add("Start Create Report Audit Model.");
            var report = new Reportmodel();
            report.Folder = "/";
            report.Hidden = true;
            report.ItemType = ItemTypeEnum.Model;
            report.ReportDefinition = Properties.Resources.Audit;
            report.ReportName = auditName;
            report.Reference = acsDBdataSource.Parent + acsDBdataSource.Name;
            _installationStatus = reportingServiceHelper.DeployReport(report);
            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                return;
            }
            _myLogger.AddLine();

            _myLogger.Add("Start Create Report Audit5 Model.");
            report = new Reportmodel();
            report.Folder = "/";
            report.Hidden = true;
            report.ItemType = ItemTypeEnum.Model;
            report.ReportDefinition = Properties.Resources.Audit5;
            report.ReportName = audit5Name;
            report.Reference = acsDBdataSource.Parent + acsDBdataSource.Name;
            _installationStatus = reportingServiceHelper.DeployReport(report);
            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                return;
            }
        }

        private void ErrorOperation(OperationStatus optStatus)
        {
            PrintOperationStatus(_installationStatus);
            MessageBox.Show("安裝錯誤\n Error Message: {0}\n".FormatString(optStatus.Message), "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            ProcessCompleted();
        }

        private void InstallStoreProcedure(DBSetting databaseSetting)
        {
            if (_installationStatus.Status)
            {
                _myLogger.AddLine();
                _myLogger.Add("\t伺服器：{0} ".FormatString(databaseSetting.DataSource));
                _myLogger.Add("\tACS資料庫:{0} ".FormatString(databaseSetting.Database));
                if (databaseSetting.Auth == LoginType.SqlLogin)
                    _myLogger.Add("\t使用者名稱：{0}".FormatString(databaseSetting.UserName));
                else
                {
                    _myLogger.Add("\t使用 Windows 認證.");
                }
                statusmsg.Text = "Installing {0}".FormatString(databaseSetting.DataSource);
                _myLogger.Add("開始建立預存程序");
                _myLogger.Persist();

                _myLogger.AddLine();
                ISQLHelper sqlHelper = new SqlHelper(databaseSetting);
                var functionNames = GetFunctionNames();
                sqlHelper.CreateStoreProcedure(Resources.fn_DelimitedSplit8K);

                sqlHelper.CreateStoreProcedure(Resources.fn_ParseText2Table);

                sqlHelper.CreateStoreProcedure(Resources.FS_WellKnownSID);

                sqlHelper.CreateStoreProcedure(Resources.FS_EventDescription);

                var spNames = GetSPNames();

                sqlHelper.CreateStoreProcedure(Resources.FS_Domain_Access_Fail);

                sqlHelper.CreateStoreProcedure(Resources.FS_Domain_Authorization_Changed);

                sqlHelper.CreateStoreProcedure(Resources.FS_Domain_LoginFail);

                sqlHelper.CreateStoreProcedure(Resources.FS_Domain_LoginLogout);

                sqlHelper.CreateStoreProcedure(Resources.FS_Domain_Tracking);

                _installationStatus = sqlHelper.CheckSPFunctionsExist(spNames);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }
                _installationStatus = sqlHelper.CheckSPFunctionsExist(functionNames);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }
                _myLogger.Add("預存程序建立完成 @ " + databaseSetting.DataSource);
                _myLogger.AddLine();
            }
        }

        private void CheckLicence(ManagementServer managementServer, string mpFileName)
        {
            ILicenceHelper licenceHelper = new LicenceHelper();

            var currentLicence = new LicenceModel
                {
                    DBServer = DBServer.Text,
                    LicenceKey = serialno.Text,
                    MPFileName = mpFileName,
                    ManagementServer = managementServer
                };

            _installationStatus = licenceHelper.IsLicencePassed(currentLicence);
            if (_installationStatus.Status) return;
            ErrorOperation(_installationStatus);
            return;
        }

        private bool ComfrimFormError()
        {
            string msg = "ACSDB:\t\t\t" + DBServer.Text;
            msg += "\nACSDB2(DMZ):\t\t" + DBServer2.Text;
            msg += "\nReporting Service:\t\t" + RSServer.Text;
            msg += "\nManagement Group:\t" + mgServer.Text;
            msg += "\nSerial no: \t" + serialno.Text;

            DialogResult dlgResult = MessageBox.Show(msg, "安裝 ACS 報表？", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            if (dlgResult == DialogResult.No)
            {
                ProcessCompleted();
                return true;
            }
            return false;
        }

        private void Exit_Click(object sender, EventArgs e)
        {
            Application.Exit();
        }

        #region [Uninstall]

        private void UninstallReport_Click(object sender, EventArgs e)
        {
            ProcessRunning();
            string msg = "ACSDB:\t\t\t {0}".FormatString(DBServer.Text);
            msg += "\nACSDB2(DMZ):\t\t {0}".FormatString(DBServer2.Text);
            msg += "\nReporting Service:\t\t {0}".FormatString(RSServer.Text);
            msg += "\nManagement Group:\t {0}".FormatString(mgServer.Text);

            DialogResult dlgResult = MessageBox.Show(msg, "解除安裝 ACS 報表？", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            if (dlgResult == DialogResult.No)
            {
                Exit.Enabled = true;
                InstallReport.Enabled = true;
                UninstallReport.Enabled = true;
                return;
            }

            Uninstall();
            _myLogger.AddLine();
            ProcessCompleted();
        }

        private void Uninstall()
        {
            _myLogger.AddLine();
            statusmsg.Text = "Deleting ....";
            _myLogger.Add("Remove MPs");
            var managementServer = GetManagementServer();
            IMPHelper mpHelper = new MpHelper(managementServer);
            _unstallationStatus = mpHelper.UninstallMP("Foreshow.Reports.ACS");
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall MP Error: {0}".FormatString(_unstallationStatus.Message));
            }
            _myLogger.Add(_unstallationStatus.Message);
            _myLogger.AddLine();

            _myLogger.Add("Delete Datasource");
            IReportingServiceHelper reportingServiceHelper = new ReportingServiceHelper(GetReportingServiceSetting());
            var report = new Reportmodel();
            report.Folder = "/";
            report.ReportName = "FSAudit";
            report.ItemType = ItemTypeEnum.Model;
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Resource Audit Error: {0}".FormatString(_unstallationStatus.Message));
            }
            _myLogger.Add(_installationStatus.Message);

            report.ReportName = "FSAudit5";
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Resource Audit5 Error: {0}".FormatString(_unstallationStatus.Message));
            }
            _myLogger.Add(_unstallationStatus.Message);

            report.ReportName = "FSAudit_2";
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Resource Audit_2 Error: {0}".FormatString(_unstallationStatus.Message));
            }

            _myLogger.Add(_installationStatus.Message);

            report.ReportName = "FSAudit5_2";
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Resource Audit5_2 Error: {0}".FormatString(_unstallationStatus.Message));
            }

            _myLogger.Add(_unstallationStatus.Message);

            report.ReportName = "FSACSDB";

            report.ItemType = ItemTypeEnum.DataSource;
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Resource ACSDB Error: {0}".FormatString(_unstallationStatus.Message));
            }

            _myLogger.Add(_unstallationStatus.Message);

            report.ReportName = "FSACSDB2";
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Resource ACSDB2 Error: {0}".FormatString(_unstallationStatus.Message));
            }

            _myLogger.Add(_unstallationStatus.Message);

            report.ReportName = "Foreshow.Reports.ACS";

            report.ItemType = ItemTypeEnum.Folder;
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Resource Foreshow.Reports.ACS Error: {0}".FormatString(_unstallationStatus.Message));
            }

            _myLogger.Add(_unstallationStatus.Message);

            _myLogger.AddLine();

            _myLogger.Add("Remove StoreProcedure....");
            ISQLHelper sqlHelper = new SqlHelper(GetAcsDBsetting());
            _unstallationStatus = sqlHelper.DropStoreProcedure(GetSPNames());
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall StoreProcedure Error: {0}".FormatString(_unstallationStatus.Message));
            }

            _myLogger.Add(_installationStatus.Message);

            _unstallationStatus = sqlHelper.DropFunctions(GetFunctionNames());
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Function Error: {0}".FormatString(_unstallationStatus.Message));
            }

            _myLogger.Add(_unstallationStatus.Message);
        }

        #endregion [Uninstall]

        #region [UIEffect]

        private void DBServer_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 伺服器名稱變更";
            DBServer2.Text = DBServer.Text;
        }

        private void DBServerPort_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 Port變更";
            DBServerPort2.Text = DBServerPort.Text;
        }

        private void ACSDB_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 資料庫變更";
            ACSDB2.Text = ACSDB.Text;
        }

        private void DBUser_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 使用者名稱變更";
            DBUser2.Text = DBUser.Text;
        }

        private void DBPassword_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ACS DB 1 密碼變更";
            DBPassword2.Text = DBPassword.Text;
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
            _myLogger.OnLogUpdate -= new LogString.LogUpdateDelegate(this.LogUpdate);

            // Save all logs.
            LogString.PersistAll();
        }
    }
}