using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Net;
using System.Reflection;
using System.Windows.Forms;
using Foreshow.Reports.Helper;
using Foreshow.Reports.Helper.Model;
using Microsoft.Win32;

namespace System.Event
{
    public partial class SCOMInfo : Form
    {
        private Dictionary<RadioButton, LoginType> radioButtonToLoginType;
        private LoginType _dbLoginType = LoginType.WindowsUser;
        private OperationStatus _installationStatus;
        private OperationStatus _uninstallationStatus;

        public SCOMInfo()
        {
            InitializeComponent();
            Text += " ( V: " + GetType().Assembly.GetName().Version + ")";

            radioButtonToLoginType = new Dictionary<RadioButton, LoginType>
                {
                    {authWindowsRadio, LoginType.WindowsUser},
                    {authSQLRadio, LoginType.SqlLogin}
                };
        }

        #region OperationFunctions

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
            if (_uninstallationStatus.IsNotNull())
                MessageBox.Show("已完成\n {0}".FormatString(_uninstallationStatus.Message), "Uninstalled", MessageBoxButtons.OK, MessageBoxIcon.Information);

            Exit.Enabled = true;
            InstallReport.Enabled = true;
            UninstallReport.Enabled = true;
        }

        private void ErrorOperation(OperationStatus optStatus)
        {
            MessageBox.Show("安裝錯誤\n Error Message: {0}\n".FormatString(optStatus.Message), "Error", MessageBoxButtons.OK,
                            MessageBoxIcon.Error);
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

        private void Uninstall()
        {
            var managementServer = GetManagementServer();
            IMPHelper mpHelper = new MpHelper(managementServer);
            _uninstallationStatus = mpHelper.UninstallMP("Foreshow.Reports.System.Event");
            if (!_uninstallationStatus.Status)
            {
                ErrorOperation(_uninstallationStatus);
            }
            ISQLHelper sqlHelper = new SqlHelper(GetDBsetting());
            _uninstallationStatus = sqlHelper.DropStoreProcedure(GetSPNames());
            if (!_uninstallationStatus.Status)
            {
                ErrorOperation(_uninstallationStatus);
            }
            _uninstallationStatus = sqlHelper.DropFunctions(GetFunctionNames());
            if (!_uninstallationStatus.Status)
            {
                ErrorOperation(_uninstallationStatus);
            }
        }

        #endregion OperationFunctions

        #region DefaultValue

        private void FillDefaultValue()
        {
            var hostname = Dns.GetHostName();
            IRegistryHelper registryHelper = new RegistryHelper();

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

        private List<string> GetSPNames()
        {
            var name = new List<string> { "FS_EVENTS" };
            return name;
        }

        private List<string> GetFunctionNames()
        {
            var name = new List<string> { "fn_ParseText2Table_Event" };
            return name;
        }

        #endregion GetConfig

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

        private void ScomForm_Load(object sender, EventArgs e)
        {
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

            CheckLicence(GetManagementServer(), "Foreshow.Reports.System.Event.mp");
            if (!_installationStatus.Status)
            {
                return;
            }
            else
            {
                ISQLHelper sqlHelper = new SqlHelper(GetDBsetting());
                var functionNames = GetFunctionNames();
                _installationStatus = sqlHelper.CreateStoreProcedure(Properties.Resources.fn_ParseText2Table_Event);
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

                var spNames = GetSPNames();
                _installationStatus = sqlHelper.CreateStoreProcedure(Properties.Resources.FS_EVENTS);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }

                _installationStatus = sqlHelper.CheckSPFunctionsExist(spNames);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }

                IMPHelper mpHelper = new MpHelper(GetManagementServer());
                _installationStatus = mpHelper.ImportAssemblyMP(Assembly.GetExecutingAssembly());
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }
            }
            ProcessCompleted();
        }

        private void UninstallReport_Click(object sender, EventArgs e)
        {
            ProcessRunning();
            var header = "解除安裝 Foreshow 客制報表？";
            string message = "DB:\t\t\t{0}".FormatString(DBServer.Text);
            message += "\nManagement Group:\t{0}".FormatString(mgServer.Text);

            if (ComfrimFormError(header, message))
            {
                ProcessCompleted();
                return;
            }
            Uninstall();
            ProcessCompleted();
        }
    }
}