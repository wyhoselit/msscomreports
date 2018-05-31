using System;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Globalization;
using System.Linq;
using System.Net;
using System.Resources;
using System.Threading;
using System.Windows.Forms;
using Foreshow.Reports.Helper;
using Foreshow.Reports.Helper.Model;
using Foreshow.Reports.Helper.ReportingService;
using Foreshow.Reports.Install.Properties;
using Microsoft.Win32;
using Task = System.Threading.Tasks.Task;

namespace Foreshow.Reports.Install
{
    public partial class ReportInfo : Form
    {
        #region [Private Variables]

        private const string Trialsn = "FORE-SHOW-TRIA-LFS0-FORE-SHOW-TRIA-LFS0";
        private static readonly string LogName = Process.GetCurrentProcess().ProcessName;
        //private static readonly string tpReport = "台北";
        //private static readonly string cnReport = "其他";
        private readonly LogString _myLogger = LogString.GetLogString(LogName);

        /// <summary>
        ///     Variable to hold the ConnectionString for each report.
        /// </summary>
        private readonly Dictionary<RadioButton, LoginType> radioButtonToLoginType;

        private readonly List<String> samples = new List<string>();
        private int _currentSample;

        private LoginType _db2LoginType = LoginType.WindowsUser;
        private LoginType _dbLoginType = LoginType.WindowsUser;

        private OperationStatus _installationStatus;
        private LoginType _rsLoginType = LoginType.WindowsUser;
        private volatile bool _stopThread;
        private OperationStatus _trialVersion;

        private OperationStatus _unstallationStatus;

        //http://stackoverflow.com/questions/1481569/how-to-start-thread-if-button-pressed-and-stop-it-if-pressed-again

        private Thread _workThread;
        //private Dictionary<RadioButton, LoginType> rsradioButtonToLoginType;

        #endregion [Private Variables]

        public ReportInfo()

        {
            InitializeComponent();
            _installationStatus = new OperationStatus {Status = true};
            Text += " ( V: " + GetType().Assembly.GetName().Version + ")";

            radioButtonToLoginType = new Dictionary<RadioButton, LoginType>
                {
                    {authWindowsRadio, LoginType.WindowsUser},
                    {authSQLRadio, LoginType.SqlLogin},
                    {auth2WindowsRadio, LoginType.WindowsUser},
                    {auth2SQLRadio, LoginType.SqlLogin},
                    {authRSWindowsRadio, LoginType.WindowsUser},
                    {authRSWebRadio, LoginType.WebForm}
                };
            //rsradioButtonToLoginType = new Dictionary<RadioButton, LoginType>
            //    {
            //        {authRSWindowsRadio, LoginType.WindowsUser},
            //        {authRSWebRadio, LoginType.WebForm}
            //    };
            _myLogger.ReverseOrder = false; // Append new items
            _myLogger.Timestamp = true; // No timestamp

            //txtLog.ScrollBars = ScrollBars.Both; // use scroll bars; no text wrapping
            txtLog.MaxLength = _myLogger.MaxChars + 100;

            // Add update callback delegate
            _myLogger.OnLogUpdate += LogUpdate;
        }

        #region Sildeshow

        private void RunSlideshow()
        {
            if (_workThread == null)
            {
                StartSlide();
            }
            else
            {
                StopSlide();
            }
        }

        private void StartSlide()
        {
            if (_workThread == null)
            {
                _stopThread = false;
                _workThread = new Thread(ShowSample);
                _workThread.Start();
            }
        }

        private void StopSlide()
        {
            if (_workThread != null)
            {
                _stopThread = true;
                _workThread.Join(); // This makes the code here pause until the Thread exits.
                _workThread = null;
            }
        }

        private void GetSample()
        {
            //http://stackoverflow.com/questions/13592150/load-image-from-resources

            ResourceSet list = Resources.ResourceManager.GetResourceSet(CultureInfo.CurrentUICulture, true, true);

            foreach (DictionaryEntry img in list)
            {
                //System.Diagnostics.Debug.WriteLine(img.Value.GetType());
                //http://stackoverflow.com/questions/983030/type-checking-typeof-gettype-or-is

                if (img.Value is Bitmap)
                {
                    samples.Add(img.Key.ToString());
                }
                //use img.Value to get the bitmap
            }
        }

        private void ShowSample()
        {
            if (samples.Count == 0) return;
            while (!_stopThread)
            {
                string nextimg = samples.ToArray()[_currentSample];
                Debug.Print(nextimg);
                object image = Resources.ResourceManager.GetObject(nextimg);
                if (image is Image)
                {
                    slideshow.Image = image as Image;
                    Thread.Sleep(2000);
                }
                _currentSample++;
                if (samples.ToArray().Length == _currentSample) _currentSample = 0;
            }
            //http://www.codeproject.com/Articles/21097/PictureBox-Zoom
            //http://stackoverflow.com/questions/10915958/how-to-zoom-inout-an-image-in-c-sharp
            //Size newSize = new Size((int)(originalBitmap.Width * zoomFactor), (int)(originalBitmap.Height * zoomFactor));
            //Bitmap bmp = new Bitmap(originalBitmap, newSize);
        }

        #endregion Sildeshow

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
            GetSample();
            RunSlideshow();
        }

        private void InstallReport_Click(object sender, EventArgs e)
        {
            scomSampleLogTab.SelectedTab = LogTab;
            Task.Factory.StartNew(StartInstallReport);
        }

        private void StartInstallReport()
        {
            ProcessRunning();

            //reset _installationStatus;
            _installationStatus = new OperationStatus();

            string header = "安裝 Foreshow 客制報表？";
            string message = "tw DB:\t\t" + DBServer.Text
                             + "\ntw Database:\t" + DB.Text
                             + "\n\ncn DB:\t\t" + DB2Server.Text
                             + "\ncn Database:\t" + DB2.Text
                             + "\nReporting Service:\t" + RSServer.Text;
            //message += "\nSerial no: \t" + serialno.Text;

            if (ComfrimFormError(header, message)) return;

            // CheckLicence(GetManagementServer(), ReportFolder + ".mp");
            if (!_installationStatus.Status)
            {
                return;
            }
            else
            {
                #region InstallDB

                InstallStoreProcedure();
                InstallStoreProcedure2();

                //DBSetting DB = GetDBsetting();

                #endregion InstallDB

                #region Install RS Resource

                InstallRSResource();
                InstallRS2Resource();
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    Uninstall();
                    return;
                }

                #endregion Install RS Resource
            }
            _installationStatus.Message += "Install Complete.";
            ProcessCompleted();
        }

        private void Form1_FormClosing(object sender, FormClosingEventArgs e)
        {
            StopSlide();
            //StopThreads();
            // Remove my update delegate
            _myLogger.OnLogUpdate -= LogUpdate;
            // Save all logs.
            LogString.PersistAll();
        }

        private void serialno_TextChanged(object sender, EventArgs e)
        {
            if (!serialno.Text.Equals("    -    -    -    -    -    -    -"))
            {
                InstallReport.Text = "安裝報表";
                //InstallReport.Text = serialno.Text.Equals(Trialsn) ? "安裝測試版本" : "安裝報表";
            }
            else
            {
                InstallReport.Text = "收集相關資訊及序號";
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

        private void serialno_Click(object sender, EventArgs e)
        {
            serialno.Text = "";
        }

        private void slideshow_Click(object sender, EventArgs e)
        {
            RunSlideshow();
        }

        #region [Uninstall]

        private void UninstallReport_Click(object sender, EventArgs e)
        {
            scomSampleLogTab.SelectedTab = LogTab;
            Task.Factory.StartNew(StartUninstallReport);
        }

        private void StartUninstallReport()
        {
            ProcessRunning();
            string msg = " tw Server:\t\t\t {0}".FormatString(DBServer.Text);
            msg += "\n cn Server: \t\t\t {0}".FormatString(DB2Server.Text);
            msg += "\n RS Server: \t\t\t {0}".FormatString(RSServer.Text);

            DialogResult dlgResult = MessageBox.Show(msg, "解除安裝 FPG 報表？", MessageBoxButtons.YesNo,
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

        private DBSetting GetDBsetting()
        {
            var dbSetting = new DBSetting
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

        private DBSetting GetDB2Setting()
        {
            var dbSetting = new DBSetting
                {
                    DataSource = DB2Server.Text + ((DB2ServerPort.Text.IsEmpty()) ? "" : "," + DB2ServerPort.Text),
                    Database = DB2.Text
                };

            if (_db2LoginType == LoginType.SqlLogin)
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

        private ReportingServiceSetting GetRSsetting()
        {
            var rsSetting = new ReportingServiceSetting
                {
                    ServerPort = RSServer.Text
                };

            if (_rsLoginType == LoginType.WebForm)
            {
                rsSetting.Auth = LoginType.WebForm;
                rsSetting.UserName = RSUser.Text;
                rsSetting.Password = RSPassword.Text;
                if (rsSetting.UserName.IsEmpty() || rsSetting.Password.IsEmpty())
                {
                    //must have value
                    _installationStatus.Status = false;
                    _installationStatus.Message += "\nWeb Form 認證方式必須要填入 Web Form 使用者名稱及密碼";
                }
            }
            else
            {
                rsSetting.Auth = LoginType.WindowsUser;
            }
            return rsSetting;
        }

        private static List<string> GetSPNames()
        {
            var spName = new List<string>();
            spName.Add("FS_FPG_GetGroupList");
            spName.Add("FS_FPG_PerfDaily");
            spName.Add("FS_FPG_PerfHourly");
            spName.Add("FS_FPG_PerfUsageReport");
            spName.Add("FS_FPG_PerfUsageDailyReport");
            spName.Add("FS_FPG_PerfUsageHourlyReport");

            return spName;
        }

        private static List<string> GetFunctionNames()
        {
            var functionName = new List<string>();
            functionName.Add("FS_FPG_ParseText2Table");
            functionName.Add("FS_FPG_GetComputerList");
            return functionName;
        }

        #endregion GetConfig

        #region OperationFunctions

        private void ProcessRunning()
        {
            try
            {
                _installationStatus = new OperationStatus {Status = true};
                _unstallationStatus = new OperationStatus {Status = true};
                Exit.Enabled = false;
                InstallReport.Enabled = false;
                UninstallReport.Enabled = false;
            }
            catch (Exception ex)
            {
                _myLogger.Add("Error ProcessRunning");
                _myLogger.Add("Exception: " + ex.Message);
                _myLogger.AddLine();
            }
        }

        private void ProcessCompleted()
        {
            LogString.PersistAll();
            if (_installationStatus.IsNotNull() && !_installationStatus.Message.IsEmpty())
            {
                if (_installationStatus.Status)
                    MessageBox.Show("已完成 安裝....\n {0}".FormatString(_installationStatus.Message), "Installed",
                                    MessageBoxButtons.OK,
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

            if (_unstallationStatus.IsNotNull() && !_unstallationStatus.Message.IsEmpty())
            {
                if (_unstallationStatus.Status)
                    MessageBox.Show("已完成 解除安裝...\n {0}".FormatString(_unstallationStatus.Message), "Uninstalled",
                                    MessageBoxButtons.OK,
                                    MessageBoxIcon.Information);
            }


            try
            {
                Exit.Enabled = true;
                InstallReport.Enabled = true;
                UninstallReport.Enabled = true;
                _installationStatus = new OperationStatus {Status = true};
                _unstallationStatus = new OperationStatus {Status = true};
            }
            catch (Exception)
            {
            }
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
                    _myLogger.Add(
                        "Exception Inner Message: {0}".FormatString(optStatus.ExceptionInnerMessage.ChangeNewLine()));
            }
            else
            {
                _myLogger.Add("Operation passed.");
            }

            _myLogger.AddLine();
        }

        private bool ComfrimFormError()
        {
            string msg = "DB:\t\t" + DBServer.Text;

            msg += "\n QDB: \t" + DB.Text;
            msg += "\n\nDB2:\t\t" + DB2Server.Text;

            msg += "\n QDB2: \t" + DB2.Text;
            msg += "\n\n Reporting Server: \t" + RSServer.Text;

            string msgTitle = "安裝 Foreshow 客制報表？";
            //if (serialno.Text.Equals("    -    -    -    -    -    -    -"))
            //{
            //    msgTitle = "收集 SCOM 相關資訊 並取得序號?";
            //}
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
            if (serialno.Text.Equals(Trialsn))
            {
                _installationStatus = new OperationStatus();
                _installationStatus.Status = true;
                _installationStatus.Message = "Trial Version.";
                _trialVersion.Status = true;
            }
            else
            {
                _installationStatus = licenceHelper.IsLicencePassed(currentLicence);
                _trialVersion.Status = false;
            }
            if (_installationStatus.Status) return;
            ErrorOperation(_installationStatus);
            return;
        }

        private void InstallRSResource()
        {
            if (_installationStatus.Status)
            {
                _myLogger.AddLine();

                DBSetting qdb = GetDBsetting();
                _myLogger.Add("Start Install for Reporting Service.");
                ReportingServiceSetting RSSetting = GetRSsetting();
                IReportingServiceHelper reportingServiceHelper = new ReportingServiceHelper(RSSetting);
                //Create Folder.
                //reportingServiceHelper.CreateFolder("/FPG/");

                //Create Datasource.

                _myLogger.Add("Start Create Datasource for taipei.");
                var dataSource = new DataSourceSetting {DbSetting = qdb};
                dataSource.Name = "tpDataWarehouse";
                dataSource.Parent = "/FPG";
                _installationStatus = reportingServiceHelper.CreateDataSource(dataSource);

                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }
                _myLogger.Add("Create Datasource - Done");
                _myLogger.AddLine();

                _myLogger.Add("Start install Report.");

                var rm = new Reportmodel();
                rm.Folder = dataSource.Parent;
                rm.Hidden = true;
                rm.ItemType = ItemTypeEnum.Report;
                rm.ReportDefinition = Resources.Fpg_Report_tw;
                rm.ReportName = "Fpg_Report_tw";
                rm.Reference = dataSource.Parent + "/" + dataSource.Name;
                _installationStatus = reportingServiceHelper.DeployReport(rm);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }

                _myLogger.Add("Create /FPG/台北 Report.");

                _myLogger.Add("Install Daily Tw.");
                rm.ReportDefinition = Resources.Fpg_Report_Daily_tw;
                rm.ReportName = "Fpg_Report_Daily_tw";
                rm.Reference = dataSource.Parent + "/" + dataSource.Name;
                _installationStatus = reportingServiceHelper.DeployReport(rm);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }

                _myLogger.Add("Install Hourly Tw.");
                rm.ReportDefinition = Resources.Fpg_Report_Hourly_tw;
                rm.ReportName = "Fpg_Report_Hourly_tw";
                rm.Reference = dataSource.Parent + "/" + dataSource.Name;
                _installationStatus = reportingServiceHelper.DeployReport(rm);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }
                CreateLinkedReport("/FPG/台北", "/FPG/Fpg_Report_tw", "/FPG/Fpg_Report_Daily_tw", "/FPG/Fpg_Report_Hourly_tw");

                _myLogger.Add("install tw Report - Done");
                _myLogger.AddLine();
            }
        }
        private void CreateLinkedReport(LinkedReport linkedReport)
        {

            IReportingServiceHelper reportingServiceHelper = new ReportingServiceHelper(GetRSsetting());
            _installationStatus = reportingServiceHelper.CreateLinkedReport(linkedReport);

            if (!_installationStatus.Status)
            {
                ErrorOperation(_installationStatus);
                //return;
            }
        }

        private void CreateLinkedReport(string parent = "/FPG/台北"
                                        , string link = "/FPG/Fpg_Report_tw"
                                        , string dailyLink = "/FPG/Fpg_Report_Daily_tw"
                                        , string hourlyLink = "/FPG/Fpg_Report_Hourly_tw")
        {
            if (_installationStatus.Status)
            {
                //https://msdn.microsoft.com/en-us/library/reportservice2010.reportingservice2010.createlinkeditem.aspx
                //https://msdn.microsoft.com/en-us/library/reportservice2005.reportingservice2005.createlinkedreport.aspx
                _myLogger.AddLine();
                _myLogger.Add("Start Create for " + parent + " Linked Reporting");

                IReportingServiceHelper reportingServiceHelper = new ReportingServiceHelper(GetRSsetting());

                var linkReport = new LinkedReport
                    {
                        Link = link,
                        Parent = parent
                    };
                var dailyReport = new LinkedReport
                    {
                        Link = dailyLink,
                        Parent = parent
                    };
                var hourlyReport = new LinkedReport
                    {
                        Link = hourlyLink,
                        Parent = parent
                    };
                //https://blogs.msdn.microsoft.com/sqlforum/2010/12/21/faq-how-do-i-pass-a-multi-value-parameter-into-a-report-with-sql-server-reporting-services-ssrs-web-services-api/
                var prop = new Property();
                prop.Name = "Description";
                //https://goo.gl/ae6Sa9
                var parameter = new ReportParameter();
                parameter.Name = "UserGroup";
                parameter.Prompt = "作業分類";
                parameter.PromptUser = true;
                parameter.PromptUserSpecified = true;
                //set Default Parameter
                parameter.DefaultValues = new[] { "E-Business_FSDashboard" };

                //E-Business_FSDashboard
                linkReport.Parameters = new[] { parameter };
                prop.Value = "對外網站(年月週報)";
                linkReport.Report = "對外網站(年月週報)";
                linkReport.Properties = new []{prop};
                CreateLinkedReport(linkReport);


                dailyReport.Parameters = new[] { parameter };
                prop.Value = "對外網站(日報)";
                dailyReport.Report = "對外網站(日報)";
                dailyReport.Properties = new[] { prop };
                CreateLinkedReport(dailyReport);


                hourlyReport.Parameters = new[] { parameter };
                prop.Value = "對外網站(日報)";
                hourlyReport.Report = "對外網站(時報)";
                hourlyReport.Properties = new[] { prop };
                CreateLinkedReport(hourlyReport);

                //OA
                //set Default Parameter
                parameter.DefaultValues = new[] { "Notes_FSDashboard" };
                
                linkReport.Parameters = new[] { parameter };
                prop.Value = "OA作業(年月週報)";
                linkReport.Report = "OA作業(年月週報)";
                linkReport.Properties = new[] { prop };
                CreateLinkedReport(linkReport);

                dailyReport.Parameters = new[] { parameter };
                prop.Value = "OA作業(日報)";
                dailyReport.Report = "OA作業(日報)";
                dailyReport.Properties = new[] { prop };
                CreateLinkedReport(dailyReport);


                hourlyReport.Parameters = new[] { parameter };
                prop.Value = "OA作業(日報)";
                hourlyReport.Report = "OA作業(時報)";
                hourlyReport.Properties = new[] { prop };
                CreateLinkedReport(hourlyReport);

                //郵件作業
                //set Default Parameter
                parameter.DefaultValues = new[] { "Exchange_FSDashboard" };

                prop.Value = "郵件作業(年月週報)";
                linkReport.Report = "郵件作業(年月週報)";
                linkReport.Properties = new[] { prop };
                linkReport.Parameters = new[] { parameter };
                CreateLinkedReport(linkReport);

                dailyReport.Parameters = new[] { parameter };
                prop.Value = "郵件作業(日報)";
                dailyReport.Report = "郵件作業(日報)";
                dailyReport.Properties = new[] { prop };
                CreateLinkedReport(dailyReport);


                hourlyReport.Parameters = new[] { parameter };
                prop.Value = "郵件作業(日報)";
                hourlyReport.Report = "郵件作業(時報)";
                hourlyReport.Properties = new[] { prop };
                CreateLinkedReport(hourlyReport);

                //ERP作業
                //set Default Parameter
                parameter.DefaultValues = new[] { "ERP_FSDashboard" };
                prop.Value = "ERP作業(年月週報)";
                linkReport.Report = "ERP作業(年月週報)";
                linkReport.Properties = new[] { prop };
                linkReport.Parameters = new[] { parameter };
                CreateLinkedReport(linkReport);

                dailyReport.Parameters = new[] { parameter };
                prop.Value = "ERP作業(日報)";
                dailyReport.Report = "ERP作業(日報)";
                dailyReport.Properties = new[] { prop };
                CreateLinkedReport(dailyReport);


                hourlyReport.Parameters = new[] { parameter };
                prop.Value = "ERP作業(日報)";
                hourlyReport.Report = "ERP作業(時報)";
                hourlyReport.Properties = new[] { prop };
                CreateLinkedReport(hourlyReport);

                //對外網站
                //set Default Parameter
                parameter.DefaultValues = new[] { "TPEIS_FADashboard" };
                prop.Value = "搜尋平台(年月週報)";
                linkReport.Report = "搜尋平台(年月週報)";
                linkReport.Properties = new[] { prop };
                linkReport.Parameters = new[] { parameter };
                CreateLinkedReport(linkReport);

                dailyReport.Parameters = new[] { parameter };
                prop.Value = "搜尋平台(日報)";
                dailyReport.Report = "搜尋平台(日報)";
                dailyReport.Properties = new[] { prop };
                CreateLinkedReport(dailyReport);


                hourlyReport.Parameters = new[] { parameter };
                prop.Value = "搜尋平台(日報)";
                hourlyReport.Report = "搜尋平台(時報)";
                hourlyReport.Properties = new[] { prop };
                CreateLinkedReport(hourlyReport);
            }
        }

        private void InstallRS2Resource()
        {
            if (_installationStatus.Status)
            {
                _myLogger.AddLine();

                DBSetting omdwtw = GetDB2Setting();
                _myLogger.Add("Start Install for Reporting Service for cn.");
                ReportingServiceSetting RSSetting = GetRSsetting();
                IReportingServiceHelper reportingServiceHelper = new ReportingServiceHelper(RSSetting);
                //Create Folder.
                //reportingServiceHelper.CreateFolder("/FPG/");

                //Create Datasource.

                _myLogger.Add("Start Create Datasource for cn.");
                var dataSource = new DataSourceSetting {DbSetting = omdwtw};
                dataSource.Name = "cnDataWarehouse";
                dataSource.Parent = "/FPG";
                _installationStatus = reportingServiceHelper.CreateDataSource(dataSource);

                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }
                _myLogger.Add("Create Datasource for cn - Done");
                _myLogger.AddLine();

                _myLogger.Add("Start install Report for cn.");
                var rm = new Reportmodel();
                rm.Folder = dataSource.Parent;
                rm.Hidden = true;
                rm.ItemType = ItemTypeEnum.Report;
                rm.ReportDefinition = Resources.Fpg_Report_cn;
                rm.ReportName = "Fpg_Report_cn";
                rm.Reference = dataSource.Parent + "/" + dataSource.Name;
                _installationStatus = reportingServiceHelper.DeployReport(rm);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }



                _myLogger.Add("Install Daily cn.");
                rm.ReportDefinition = Resources.Fpg_Report_Daily_cn;
                rm.ReportName = "Fpg_Report_Daily_cn";
                rm.Reference = dataSource.Parent + "/" + dataSource.Name;
                _installationStatus = reportingServiceHelper.DeployReport(rm);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }

                _myLogger.Add("Install Hourly cn.");
                rm.ReportDefinition = Resources.Fpg_Report_Hourly_cn;
                rm.ReportName = "Fpg_Report_Hourly_cn";
                rm.Reference = dataSource.Parent + "/" + dataSource.Name;
                _installationStatus = reportingServiceHelper.DeployReport(rm);
                if (!_installationStatus.Status)
                {
                    ErrorOperation(_installationStatus);
                    return;
                }


                CreateLinkedReport("/FPG/大陸", "/FPG/Fpg_Report_cn", "/FPG/Fpg_Report_Daily_cn", "/FPG/Fpg_Report_Hourly_cn");

                _myLogger.Add("install Report for cn - Done");
                _myLogger.AddLine();
            }
        }

        private void InstallStoreProcedure()
        {
            DBSetting databaseSetting = GetDBsetting();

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

                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_ParseText2Table);

                List<string> spNames = GetSPNames();

                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_GetComputerList);
                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_GetGroupList);

                // If Trial
                if (!(_trialVersion.Status || serialno.Text.Equals(Trialsn)))
                {
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfDaily_Trial);
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfHourly_Trial);
                }
                else
                {
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfHourly);
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfDaily);
                }

                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfUsageReport);
                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfUsageDailyReport);
                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfUsageHourlyReport);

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

        private void InstallStoreProcedure2()
        {
            DBSetting databaseSetting = GetDB2Setting();

            if (SameDB())
            {
                _myLogger.AddLine();
                _myLogger.Add("\tSame DB：{0} not need to create.".FormatString(databaseSetting.DataSource));
                return;
            }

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

                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_ParseText2Table);

                List<string> spNames = GetSPNames();

                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_GetComputerList);
                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_GetGroupList);

                // If Trial
                if (!(_trialVersion.Status || serialno.Text.Equals(Trialsn)))
                {
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfDaily_Trial);
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfHourly_Trial);
                }
                else
                {
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfHourly);
                    sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfDaily);
                }

                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfUsageReport);
                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfUsageDailyReport);
                sqlHelper.CreateStoreProcedure(Resources.FS_FPG_PerfUsageHourlyReport);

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

        private bool SameDB()
        {
            return GetDBsetting().DataSource == GetDB2Setting().DataSource &&
                   GetDBsetting().Database == GetDB2Setting().Database;
        }

        private void Uninstall()
        {
            _myLogger.AddLine();
            statusmsg.Text = "Deleting ....";

            _myLogger.Add("Delete Datasource");
            IReportingServiceHelper reportingServiceHelper = new ReportingServiceHelper(GetRSsetting());
            var report = new Reportmodel();
            report.Folder = "/";

            ////Delete Resource
            //report.ReportName = "tpDataWarehouse";
            //report.ItemType = Foreshow.Reports.Helper.ReportingService.ItemTypeEnum.DataSource;
            //_unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            //if (!_unstallationStatus.Status)
            //{
            //    _myLogger.Add(
            //        "Uninstall Resource " + ReportFolder + report.ReportName + " Error: {0}".FormatString(_unstallationStatus.Message));
            //    if (_unstallationStatus.ExceptionMessage.IsNotNull())
            //    {
            //        _myLogger.Add(
            //            "Uninstall Resource " + ReportFolder + report.ReportName + " Exception:\n {0}".FormatString(
            //                _unstallationStatus.ExceptionMessage));
            //    }
            //}
            //else
            //{
            //    _myLogger.Add(_unstallationStatus.Message.IsNull()
            //                      ? ReportFolder + report.ReportName +  " Resource Remove Sucessfully."
            //                      : _unstallationStatus.Message);
            //}


            //////Delete Resource 2 
            //report.ReportName = "cnDataWarehouse";
            //report.ItemType = Foreshow.Reports.Helper.ReportingService.ItemTypeEnum.DataSource;
            //_unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            //if (!_unstallationStatus.Status)
            //{
            //    _myLogger.Add(
            //        "Uninstall Resource " + ReportFolder + report.ReportName + " Error: {0}".FormatString(_unstallationStatus.Message));
            //    if (_unstallationStatus.ExceptionMessage.IsNotNull())
            //    {
            //        _myLogger.Add(
            //            "Uninstall Resource " + ReportFolder + report.ReportName + " Exception:\n {0}".FormatString(
            //                _unstallationStatus.ExceptionMessage));
            //    }
            //}
            //else
            //{
            //    _myLogger.Add(_unstallationStatus.Message.IsNull()
            //                      ? ReportFolder +report.ReportName + " Resource Remove Sucessfully."
            //                      : _unstallationStatus.Message);
            //}

            //remove ReportFolder.
            report.ReportName = "/FPG";

            report.ItemType = ItemTypeEnum.Folder;
            _unstallationStatus = reportingServiceHelper.DeleteRsResource(report);
            if (!_unstallationStatus.Status)
            {
                _myLogger.Add(
                    "Uninstall Resource /FPG Error: {0}".FormatString(_unstallationStatus.Message));
                if (_unstallationStatus.ExceptionMessage.IsNotNull())
                {
                    _myLogger.Add(
                        "Uninstall Resource /FPG Exception:\n {0}".FormatString(
                            _unstallationStatus.ExceptionMessage));
                }
            }
            else
            {
                _myLogger.Add(_unstallationStatus.Message.IsNull()
                                  ? "/FPG File Remove Sucessfully."
                                  : _unstallationStatus.Message);
            }


            _myLogger.Add(_unstallationStatus.Message);

            _myLogger.AddLine();

            //uninstall storeprocedure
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
                    _myLogger.Add("Uninstall DB Exception:\n {0}".FormatString(_unstallationStatus.ExceptionMessage));
                }
            }
            else
            {
                _myLogger.Add(_unstallationStatus.Message.IsNull()
                                  ? "Functions Remove Sucessfully."
                                  : _unstallationStatus.Message);
            }

            if (!SameDB())
            {
                //uninstall storeprocedure
                _myLogger.AddLine();
                _myLogger.Add("Remove StoreProcedure For cn....");
                sqlHelper = new SqlHelper(GetDB2Setting());
                _unstallationStatus = sqlHelper.DropStoreProcedure(GetSPNames());
                if (!_unstallationStatus.Status)
                {
                    _myLogger.Add("Uninstall StoreProcedure For cn Error: {0}".FormatString(_unstallationStatus.Message));
                    if (_unstallationStatus.ExceptionMessage.IsNotNull())
                    {
                        _myLogger.Add("Uninstall cn Exception:\n {0}".FormatString(_unstallationStatus.ExceptionMessage));
                    }
                }
                else
                {
                    _myLogger.Add(_unstallationStatus.Message.IsNull()
                                      ? "StoreProcedure For cn Remove Sucessfully."
                                      : _unstallationStatus.Message);
                }

                _myLogger.AddLine();
                _myLogger.Add("Remove Functions For cn....");
                _unstallationStatus = sqlHelper.DropFunctions(GetFunctionNames());
                if (!_unstallationStatus.Status)
                {
                    _myLogger.Add("Uninstall Function For cn Error: {0}".FormatString(_unstallationStatus.Message));
                    if (_unstallationStatus.ExceptionMessage.IsNotNull())
                    {
                        _myLogger.Add(
                            "Uninstall DB 2 Exception:\n {0}".FormatString(_unstallationStatus.ExceptionMessage));
                    }
                }
                else
                {
                    _myLogger.Add(_unstallationStatus.Message.IsNull()
                                      ? "Functions Remove For cn Sucessfully."
                                      : _unstallationStatus.Message);
                }
            }


            _unstallationStatus.Message += "Uninstall Complete.";
        }

        #endregion OperationFunctions

        #region DefaultValue

        private void FillDefaultValue()
        {
            serialno.Text = Trialsn;
            _trialVersion = new OperationStatus();
            _trialVersion.Status = true;

            string hostname = Dns.GetHostName();

            IRegistryHelper registryHelper = new RegistryHelper();

            //try
            //{
            //var operationManagerVersion = registryHelper.RegistryRead(Registry.LocalMachine,
            //                                               @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup"
            //                                               , @"CurrentVersion");

            //if (!operationManagerVersion.Status)
            //{
            //    operationManagerVersion.Message = "Reports 安裝環境不符\n 需要在 SCOM Management Server 或 Agent 執行";
            //    ErrorOperation(operationManagerVersion);
            //    //return;
            //}
            //else
            //{
            //    //mgServerGroup.Text += " : ver {0}".FormatString((string)operationManagerVersion.OperationID);
            //}

            //if Management Server get DBServerName
            var dbservername = (string) registryHelper.RegistryRead(Registry.LocalMachine,
                                                                    @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Setup",
                                                                    "DataWarehouseDBServerName").OperationID;
            //string reportingServerUrl = registryHelper.RegistryRead(Registry.LocalMachine, @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting", "ReportingServerUrl").OperationID.ToString();
            var srsInstance =
                (string)
                registryHelper.RegistryRead(Registry.LocalMachine,
                                            @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting",
                                            "SRSInstance").OperationID;

            //var defaultSdkServiceMachine =
            //    (string)
            //    registryHelper.RegistryRead(Registry.LocalMachine,
            //                                @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\Reporting",
            //                                "DefaultSDKServiceMachine").OperationID ??
            //    (string)
            //    registryHelper.RegistryRead(Registry.LocalMachine,
            //                                @"SOFTWARE\Microsoft\Microsoft Operations Manager\3.0\MachineSettings",
            //                                "DefaultSDKServiceMachine").OperationID;

            DBServer.Text = dbservername ?? hostname;
            DB2Server.Text = dbservername ?? hostname;

            RSServer.Text = srsInstance ?? hostname;
            //DB.Text = qdb;
            //mgServer.Text = defaultSdkServiceMachine ?? hostname;
        }

        #endregion DefaultValue

        #region UserInputAction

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

        private void switchLoginType2()
        {
            Debug.WriteLine("From Dictionary: " + _dbLoginType.ToString());

            if (_db2LoginType == LoginType.SqlLogin)
            {
                DB2Userlabel.Enabled = true;
                DB2PasswordLabel.Enabled = true;
                DB2Password.Enabled = true;
                DB2User.Enabled = true;
                DB2User.Select();
            }
            else
            {
                DB2Userlabel.Enabled = false;
                DB2PasswordLabel.Enabled = false;
                DB2Password.Enabled = false;
                DB2User.Enabled = false;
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

        private void auth2Buttons_CheckedChanged(object sender, EventArgs e)
        {
            var radioButton = sender as RadioButton;
            if (radioButton.IsNull()) return; //Not a radio button
            if (!radioButton.Checked) return; //Radio button isn't checked

            _db2LoginType = GetLoginTypeUsingDictionary(radioButton);
            switchLoginType2();
        }

        private void rsauthButtons_CheckedChanged(object sender, EventArgs e)
        {
            var radioButton = sender as RadioButton;
            if (radioButton.IsNull()) return; //Not a radio button
            if (!radioButton.Checked) return; //Radio button isn't checked

            _rsLoginType = GetLoginTypeUsingDictionary(radioButton);
            switchRsLoginType();
        }

        private void switchRsLoginType()
        {
            Debug.WriteLine("From Dictionary: " + _dbLoginType.ToString());

            if (_rsLoginType == LoginType.WebForm)
            {
                rsUserLabel.Enabled = true;
                rsPasswordLabel.Enabled = true;
                RSPassword.Enabled = true;
                RSUser.Enabled = true;
                RSUser.Select();
            }
            else
            {
                rsUserLabel.Enabled = false;
                rsPasswordLabel.Enabled = false;
                RSPassword.Enabled = false;
                RSUser.Enabled = false;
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
            StopSlide();

            Application.Exit();
        }

        #endregion UserInputAction

        private delegate void UpdateDelegate();
    }
}