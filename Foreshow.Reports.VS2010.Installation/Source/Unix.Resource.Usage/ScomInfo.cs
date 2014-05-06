using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Net;
using System.Reflection;
using System.Windows.Forms;
using Foreshow.Reports.Helper;
using Foreshow.Reports.Helper.Model;
using Foreshow.Reports.Install.Properties;
using Microsoft.Win32;

namespace Foreshow.Reports.Install
{
    public partial class ScomInfo : Form
    {
        #region [Private Variables]

        private static readonly string LogName = Process.GetCurrentProcess().ProcessName;
        private readonly LogString _myLogger = LogString.GetLogString(LogName);

        /// <summary>
        ///     Variable to hold the ConnectionString for each report.
        /// </summary>
        ///
        private Dictionary<RadioButton, LoginType> radioButtonToLoginType;

        private LoginType _dbLoginType = LoginType.WindowsUser;

        private OperationStatus _installationStatus;

        private OperationStatus _unstallationStatus;

        #endregion [Private Variables]

        public ScomInfo()

        {
            InitializeComponent();
            Text += " ( V: " + GetType().Assembly.GetName().Version + ")";

            radioButtonToLoginType = new Dictionary<RadioButton, LoginType>
                {
                    {authWindowsRadio, LoginType.WindowsUser},
                    {authSQLRadio, LoginType.SqlLogin}
                };

            _myLogger.ReverseOrder = false; // Append new items
            _myLogger.Timestamp = false; // No timestamp

            //txtLog.ScrollBars = ScrollBars.Both; // use scroll bars; no text wrapping
            txtLog.MaxLength = _myLogger.MaxChars + 100;

            // Add update callback delegate
            _myLogger.OnLogUpdate += LogUpdate;
        }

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

        private void Form1_Load(object sender, EventArgs e)
        {
            _myLogger.Clear();

            //StartThreads();

            txtLog.Text = _myLogger.Log;
            FillDefaultValue();
        }

        private void InstallReport_Click(object sender, EventArgs e)
        {
            ProcessRunning();

            var header = "安裝 Foreshow 客制報表？";
            string message = "DB:\t\t\t" + DBServer.Text;
            message += "\nManagement Group:\t" + mgServer.Text;
            message += "\nSerial no: \t" + serialno.Text;

            if (ComfrimFormError(header, message)) return;

            CheckLicence(GetManagementServer(), "Foreshow.Reports.Unix.Resource.Usage.mp");
            if (!_installationStatus.Status)
            {
                return;
            }
            else
            {
                #region InstallDB

                DBSetting DB = GetDBsetting();
                InstallStoreProcedure(DB);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    Uninstall();
                    return;
                }

                #endregion InstallDB

                IMPHelper mpHelper = new MpHelper(GetManagementServer());
                _installationStatus = mpHelper.ImportAssemblyMP(Assembly.GetExecutingAssembly());
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }
                else
                {
                    _myLogger.Add("Install MP Message\n\t{0}".FormatString(_installationStatus.Message));
                    _installationStatus.Message = "";
                }
                if (_installationStatus.Status)
                    _installationStatus.Message = "Installed Complete and no error.";
            }

            ProcessCompleted();
        }

        #region UserInputAction

        private void switchLoginType()
        {
            Debug.WriteLine("From Dictionary: " + _dbLoginType.ToString());

            if (_dbLoginType == LoginType.SqlLogin)
            {
                DBUserlabel.Enabled = true;
                DBPasswordLabel.Enabled = true;
                DBPassword.Enabled = true;
                DBUser.Enabled = true;
                DBUser.Select();
            }
            else
            {
                DBUserlabel.Enabled = false;
                DBPasswordLabel.Enabled = false;
                DBPassword.Enabled = false;
                DBUser.Enabled = false;
            }
        }

        private void authButtons_CheckedChanged(object sender, EventArgs e)
        {
            var radioButton = sender as RadioButton;
            if (radioButton.IsNull()) return; //Not a radio button
            if (!radioButton.Checked) return; //Radio button isn't checked

            _dbLoginType = GetLoginTypeUsingDictionary(radioButton);
            switchLoginType();
        }

        private LoginType SelectedLoginType
        {
            //http://stackoverflow.com/questions/9283142/return-enum-value-based-on-selection

            get
            {
                RadioButton selectedRadioButton =
                    authBox.Controls
                           .OfType<RadioButton>().SingleOrDefault(radioButton => radioButton.Checked);
                return GetLoginTypeUsingDictionary(selectedRadioButton);
            }
        }

        private LoginType GetLoginTypeUsingDictionary(RadioButton selectedRadioButton)
        {
            if (selectedRadioButton.IsNull()) return LoginType.WindowsUser;

            LoginType loginTypeFromDictionary;
            return
                radioButtonToLoginType.TryGetValue(selectedRadioButton, out loginTypeFromDictionary)
                    ? loginTypeFromDictionary
                    : LoginType.WindowsUser;
        }

        private void Exit_Click(object sender, EventArgs e)
        {
            Application.Exit();
        }

        #endregion UserInputAction

        private void Form1_FormClosing(object sender, FormClosingEventArgs e)
        {
            //StopThreads();
            // Remove my update delegate
            _myLogger.OnLogUpdate -= LogUpdate;
            // Save all logs.
            LogString.PersistAll();
        }

        #region [Uninstall]

        private void UninstallReport_Click(object sender, EventArgs e)
        {
            ProcessRunning();
            string msg = "OperationManagerDW:\t\t\t {0}".FormatString(DBServer.Text);
            msg += "\nManagement Group:\t {0}".FormatString(mgServer.Text);

            DialogResult dlgResult = MessageBox.Show(msg, "解除安裝 Unix.Resource.Usage 報表？", MessageBoxButtons.YesNo,
                                                     MessageBoxIcon.Question);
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

        #endregion [Uninstall]

        #region [UIEffect]

        private void DBServer_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "DB 伺服器名稱變更";
        }

        private void DBServerPort_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "DB Port變更";
        }

        private void DB_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "資料庫變更";
        }

        private void DBUser_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "使用者名稱變更";
        }

        private void DBPassword_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "密碼變更";
        }

        private void DBServer2_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "伺服器名稱變更";
        }

        private void DBServerPort2_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "Port變更";
        }

        private void mgServer_TextChanged(object sender, EventArgs e)
        {
            statusmsg.Text = "ManagementGroup 變更";
        }

        #endregion [UIEffect]

        #region [Autentication]

        private void autentication_SelectedValueChanged(object sender, EventArgs e)
        {
        }

        private class Auth
        {
            private readonly string label;
            private readonly int value;

            public Auth(String strLabel, int strValue)
            {
                label = strLabel;
                value = strValue;
            }

            public string Label
            {
                get { return label; }
            }

            public int Value
            {
                get { return value; }
            }
        }

        #endregion [Autentication]

        #region GetConfig

        private ManagementServer GetManagementServer()
        {
            var managementServer = new ManagementServer
                {
                    Server = mgServer.Text,
                    Domain = mgDomain.Text,
                    Username = mgUsername.Text,
                    Password = mgUserPassword.Text.ToSecure()
                };
            return managementServer;
        }

        private DBSetting GetDBsetting()
        {
            var dbSetting = new DBSetting()
            {
                DataSource = DBServer.Text + ((DBServerPort.Text.IsEmpty()) ? "" : "," + DBServerPort.Text),
                Database = DB.Text
            };

            if (_dbLoginType == LoginType.SqlLogin)
            {
                dbSetting.Auth = LoginType.SqlLogin;
                dbSetting.UserName = DBUser.Text;
                dbSetting.Password = DBPassword.Text;
                if (dbSetting.UserName.IsEmpty() || dbSetting.Password.IsEmpty())
                {
                    //must have value
                    _installationStatus.Status = false;
                    _installationStatus.Message += "\nSQL 認證方式必須要填入 SQL 使用者名稱及密碼";
                }
            }
            else
            {
                dbSetting.Auth = LoginType.WindowsUser;
            }
            return dbSetting;
        }

        private static List<string> GetSPNames()
        {
            var spName = new List<string>();
            spName.Add("FS_GetGroupList_Unix");
            spName.Add("FS_PerfDaily_Unix");
            spName.Add("FS_PerfHourly_Unix");
            return spName;
        }

        private static List<string> GetFunctionNames()
        {
            var functionName = new List<string>();
            functionName.Add("fS_ParseText2Table_Unix");
            return functionName;
        }

        #endregion GetConfig

        #region OperationFunctions

        private void ProcessRunning()
        {
            Exit.Enabled = false;
            InstallReport.Enabled = false;
            UninstallReport.Enabled = false;
        }

        private void ProcessCompleted()
        {
            LogString.PersistAll();
            if (_installationStatus.IsNotNull())
            {
                if (_installationStatus.Status)
                    MessageBox.Show("已完成 安裝....\n {0}".FormatString(_installationStatus.Message), "Installed", MessageBoxButtons.OK,
                                   MessageBoxIcon.Information);
                else
                {
                    if (serialno.Text.Equals("    -    -    -    -    -    -    -"))
                    {
                        LogString.PersistAll();
                        Process.Start(@"notepad.exe", LogName + ".log");
                    }
                }
            }

            if (_unstallationStatus.IsNotNull())
                if (_unstallationStatus.Status)
                    MessageBox.Show("已完成 解除安裝...\n {0}".FormatString(_unstallationStatus.Message), "Uninstalled", MessageBoxButtons.OK,
                                    MessageBoxIcon.Information);
            Exit.Enabled = true;
            InstallReport.Enabled = true;
            UninstallReport.Enabled = true;
        }

        private void ErrorOperation(OperationStatus optStatus)
        {
            PrintOperationStatus(_installationStatus);
            if (!serialno.Text.Equals("    -    -    -    -    -    -    -"))
            {
                MessageBox.Show("安裝錯誤\n Error Message: {0}\n".FormatString(optStatus.Message), "Error",
                                MessageBoxButtons.OK,
                                MessageBoxIcon.Error);
            }

            _myLogger.AddLine();
            _myLogger.Add("請將這些資訊轉寄給福秀資訊.. 我們會儘快跟您聯絡.. 謝謝!!");
            _myLogger.AddLine();
            ProcessCompleted();
        }

        private bool ComfrimFormError(string header, string message)
        {
            DialogResult dlgResult = MessageBox.Show(message, header, MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            if (dlgResult == DialogResult.No)
            {
                ProcessCompleted();
                return true;
            }
            return false;
        }

        private void PrintOperationStatus(OperationStatus optStatus)
        {
            _myLogger.AddLine();
            if (!optStatus.Status)
            {
                _myLogger.Add("Error Status");
                _myLogger.Add("Message: {0}".FormatString(optStatus.Message.ChangeNewLine()));
                if (optStatus.ExceptionMessage.IsNotNull())
                    _myLogger.Add("Exception Message: {0}".FormatString(optStatus.ExceptionMessage.ChangeNewLine()));
                if (optStatus.ExceptionInnerMessage.IsNotNull())
                    _myLogger.Add("Exception Inner Message: {0}".FormatString(optStatus.ExceptionInnerMessage.ChangeNewLine()));
            }
            else
            {
                _myLogger.Add("Operation passed.");
            }

            _myLogger.AddLine();
        }

        private bool ComfrimFormError()
        {
            string msg = "DB:\t\t\t" + DBServer.Text;
            msg += "\nManagement Group:\t" + mgServer.Text;
            msg += "\nSerial no: \t" + serialno.Text;
            string msgTitle = "安裝 Foreshow 客制報表？";
            if (serialno.Text.Equals("    -    -    -    -    -    -    -"))
            {
                msgTitle = "收集 SCOM 相關資訊 並取得序號?";
            }
            DialogResult dlgResult = MessageBox.Show(msg, msgTitle, MessageBoxButtons.YesNo,
                                                     MessageBoxIcon.Question);
            if (dlgResult == DialogResult.No)
            {
                ProcessCompleted();
                return true;
            }
            return false;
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

        private void InstallStoreProcedure(DBSetting databaseSetting)
        {
            if (_installationStatus.Status)
            {
                _myLogger.AddLine();
                _myLogger.Add("\t伺服器：{0} ".FormatString(databaseSetting.DataSource));
                _myLogger.Add("\t資料庫:{0} ".FormatString(databaseSetting.Database));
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
                List<string> functionNames = GetFunctionNames();

                sqlHelper.CreateStoreProcedure(Resources.fS_ParseText2Table_Unix);

                List<string> spNames = GetSPNames();

                sqlHelper.CreateStoreProcedure(Resources.FS_GetGroupList_Unix);

                sqlHelper.CreateStoreProcedure(Resources.FS_PerfDaily_Unix);

                sqlHelper.CreateStoreProcedure(Resources.FS_PerfHourly_Unix);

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

        private void Uninstall()
        {
            _myLogger.AddLine();
            statusmsg.Text = "Deleting ....";
            _myLogger.Add("Remove MPs");
            ManagementServer managementServer = GetManagementServer();
            IMPHelper mpHelper = new MpHelper(managementServer);
            _unstallationStatus = mpHelper.UninstallMP("Foreshow.Reports.Unix.Resource.Usage");
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall MP Error: {0}".FormatString(_unstallationStatus.Message));
                if (_unstallationStatus.ExceptionMessage.IsNotNull())
                {
                    _myLogger.Add("Uninstall MP Exception:\n {0}".FormatString(_unstallationStatus.ExceptionMessage));
                }
            }
            else
            {
                _myLogger.Add(_unstallationStatus.Message.IsNull()
                                     ? "MP Remove Sucessfully."
                                     : _unstallationStatus.Message);
            }

            _myLogger.AddLine();
            _myLogger.Add("Remove StoreProcedure....");
            ISQLHelper sqlHelper = new SqlHelper(GetDBsetting());
            _unstallationStatus = sqlHelper.DropStoreProcedure(GetSPNames());
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall StoreProcedure Error: {0}".FormatString(_unstallationStatus.Message));
                if (_unstallationStatus.ExceptionMessage.IsNotNull())
                {
                    _myLogger.Add("Uninstall MP Exception:\n {0}".FormatString(_unstallationStatus.ExceptionMessage));
                }
            }
            else
            {
                _myLogger.Add(_unstallationStatus.Message.IsNull()
                                  ? "StoreProcedure Remove Sucessfully."
                                  : _unstallationStatus.Message);
            }

            _myLogger.AddLine();
            _myLogger.Add("Remove Functions....");
            _unstallationStatus = sqlHelper.DropFunctions(GetFunctionNames());
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add("Uninstall Function Error: {0}".FormatString(_unstallationStatus.Message));
                if (_unstallationStatus.ExceptionMessage.IsNotNull())
                {
                    _myLogger.Add("Uninstall MP Exception:\n {0}".FormatString(_unstallationStatus.ExceptionMessage));
                }
            }
            else
            {
                _myLogger.Add(_unstallationStatus.Message.IsNull()
                                  ? "Functions Remove Sucessfully."
                                  : _unstallationStatus.Message);
            }
        }

        #endregion OperationFunctions

        #region DefaultValue

        private void FillDefaultValue()
        {
            string hostname = Dns.GetHostName();

            IRegistryHelper registryHelper = new RegistryHelper();

            //try
            //{
            var operationManagerVersion = registryHelper.RegistryRead(Registry.LocalMachine,
                                                           @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup"
                                                           , @"CurrentVersion");

            if (!operationManagerVersion.Status)
            {
                operationManagerVersion.Message = "Reports 安裝環境不符\n 需要在 SCOM Management Server 或 Agent 執行";
                ErrorOperation(operationManagerVersion);
                //return;
            }
            else
            {
                mgServerGroup.Text += " : ver {0}".FormatString((string)operationManagerVersion.OperationID);
            }

            //if Management Server get DBServerName
            var dbservername = (string)registryHelper.RegistryRead(Registry.LocalMachine,
                                                                    @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup",
                                                                    "DataWarehouseDBServerName").OperationID;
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

            mgServer.Text = defaultSdkServiceMachine ?? hostname;
        }

        #endregion DefaultValue

        private delegate void UpdateDelegate();

        private void serialno_TextChanged(object sender, EventArgs e)
        {
            if (!serialno.Text.Equals("    -    -    -    -    -    -    -"))
            {
                InstallReport.Text = "安裝報表";
            }
        }

        private void txtLog_Click(object sender, EventArgs e)
        {
            copyTxtLog();
        }

        private void copyTxtLog()
        {
            if (txtLog.Text.Length > 0)
            {
                txtLog.SelectAll();
                Clipboard.SetText(txtLog.Text);
                MessageBox.Show("已經將訊息複製到剪貼簿.");
            }
        }
    }
}