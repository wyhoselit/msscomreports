namespace Foreshow.Reports.Install
{
    partial class ReportInfo
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(ReportInfo));
            this.DBSetting = new System.Windows.Forms.GroupBox();
            this.authBox = new System.Windows.Forms.GroupBox();
            this.label6 = new System.Windows.Forms.Label();
            this.DBUser = new System.Windows.Forms.TextBox();
            this.DBPasswordLabel = new System.Windows.Forms.Label();
            this.DBPassword = new System.Windows.Forms.MaskedTextBox();
            this.DBUserlabel = new System.Windows.Forms.Label();
            this.authWindowsRadio = new System.Windows.Forms.RadioButton();
            this.authSQLRadio = new System.Windows.Forms.RadioButton();
            this.DB = new System.Windows.Forms.TextBox();
            this.DBServerPort = new System.Windows.Forms.TextBox();
            this.DBServer = new System.Windows.Forms.TextBox();
            this.label3 = new System.Windows.Forms.Label();
            this.label2 = new System.Windows.Forms.Label();
            this.label1 = new System.Windows.Forms.Label();
            this.Exit = new System.Windows.Forms.Button();
            this.InstallReport = new System.Windows.Forms.Button();
            this.UninstallReport = new System.Windows.Forms.Button();
            this.statusStrip1 = new System.Windows.Forms.StatusStrip();
            this.statusmsg = new System.Windows.Forms.ToolStripStatusLabel();
            this.txtLog = new System.Windows.Forms.RichTextBox();
            this.serialno = new System.Windows.Forms.MaskedTextBox();
            this.slideshow = new System.Windows.Forms.PictureBox();
            this.scomSampleLogTab = new System.Windows.Forms.TabControl();
            this.sampleTab = new System.Windows.Forms.TabPage();
            this.LogTab = new System.Windows.Forms.TabPage();
            this.groupBox1 = new System.Windows.Forms.GroupBox();
            this.groupBox2 = new System.Windows.Forms.GroupBox();
            this.RSUser = new System.Windows.Forms.TextBox();
            this.rsPasswordLabel = new System.Windows.Forms.Label();
            this.RSPassword = new System.Windows.Forms.MaskedTextBox();
            this.rsUserLabel = new System.Windows.Forms.Label();
            this.authRSWindowsRadio = new System.Windows.Forms.RadioButton();
            this.authRSWebRadio = new System.Windows.Forms.RadioButton();
            this.RSServer = new System.Windows.Forms.TextBox();
            this.label11 = new System.Windows.Forms.Label();
            this.groupBox3 = new System.Windows.Forms.GroupBox();
            this.panel1 = new System.Windows.Forms.Panel();
            this.tableLayoutPanel2 = new System.Windows.Forms.TableLayoutPanel();
            this.tableLayoutPanel4 = new System.Windows.Forms.TableLayoutPanel();
            this.tableLayoutPanel3 = new System.Windows.Forms.TableLayoutPanel();
            this.tabControl1 = new System.Windows.Forms.TabControl();
            this.tabPage1 = new System.Windows.Forms.TabPage();
            this.tabPage2 = new System.Windows.Forms.TabPage();
            this.groupBox4 = new System.Windows.Forms.GroupBox();
            this.groupBox5 = new System.Windows.Forms.GroupBox();
            this.label4 = new System.Windows.Forms.Label();
            this.DB2User = new System.Windows.Forms.TextBox();
            this.DB2PasswordLabel = new System.Windows.Forms.Label();
            this.DB2Password = new System.Windows.Forms.MaskedTextBox();
            this.DB2Userlabel = new System.Windows.Forms.Label();
            this.auth2WindowsRadio = new System.Windows.Forms.RadioButton();
            this.auth2SQLRadio = new System.Windows.Forms.RadioButton();
            this.DB2 = new System.Windows.Forms.TextBox();
            this.DB2ServerPort = new System.Windows.Forms.TextBox();
            this.DB2Server = new System.Windows.Forms.TextBox();
            this.label8 = new System.Windows.Forms.Label();
            this.label9 = new System.Windows.Forms.Label();
            this.label10 = new System.Windows.Forms.Label();
            this.DBSetting.SuspendLayout();
            this.authBox.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.slideshow)).BeginInit();
            this.scomSampleLogTab.SuspendLayout();
            this.sampleTab.SuspendLayout();
            this.LogTab.SuspendLayout();
            this.groupBox1.SuspendLayout();
            this.groupBox2.SuspendLayout();
            this.groupBox3.SuspendLayout();
            this.panel1.SuspendLayout();
            this.tableLayoutPanel2.SuspendLayout();
            this.tableLayoutPanel4.SuspendLayout();
            this.tableLayoutPanel3.SuspendLayout();
            this.tabControl1.SuspendLayout();
            this.tabPage1.SuspendLayout();
            this.tabPage2.SuspendLayout();
            this.groupBox4.SuspendLayout();
            this.groupBox5.SuspendLayout();
            this.SuspendLayout();
            // 
            // DBSetting
            // 
            this.DBSetting.Controls.Add(this.authBox);
            this.DBSetting.Controls.Add(this.DB);
            this.DBSetting.Controls.Add(this.DBServerPort);
            this.DBSetting.Controls.Add(this.DBServer);
            this.DBSetting.Controls.Add(this.label3);
            this.DBSetting.Controls.Add(this.label2);
            this.DBSetting.Controls.Add(this.label1);
            this.DBSetting.Location = new System.Drawing.Point(3, 6);
            this.DBSetting.Name = "DBSetting";
            this.DBSetting.Size = new System.Drawing.Size(286, 225);
            this.DBSetting.TabIndex = 50;
            this.DBSetting.TabStop = false;
            this.DBSetting.Text = "Scom DW DB 資訊";
            // 
            // authBox
            // 
            this.authBox.Anchor = System.Windows.Forms.AnchorStyles.Bottom;
            this.authBox.Controls.Add(this.label6);
            this.authBox.Controls.Add(this.DBUser);
            this.authBox.Controls.Add(this.DBPasswordLabel);
            this.authBox.Controls.Add(this.DBPassword);
            this.authBox.Controls.Add(this.DBUserlabel);
            this.authBox.Controls.Add(this.authWindowsRadio);
            this.authBox.Controls.Add(this.authSQLRadio);
            this.authBox.Location = new System.Drawing.Point(6, 102);
            this.authBox.Name = "authBox";
            this.authBox.Size = new System.Drawing.Size(270, 114);
            this.authBox.TabIndex = 71;
            this.authBox.TabStop = false;
            this.authBox.Text = "驗證方式";
            // 
            // label6
            // 
            this.label6.AutoSize = true;
            this.label6.ForeColor = System.Drawing.SystemColors.GrayText;
            this.label6.Location = new System.Drawing.Point(7, 98);
            this.label6.Name = "label6";
            this.label6.Size = new System.Drawing.Size(230, 13);
            this.label6.TabIndex = 9;
            this.label6.Text = "* 使用者帳號必須要有建立預存程序的權限";
            // 
            // DBUser
            // 
            this.DBUser.Enabled = false;
            this.DBUser.Location = new System.Drawing.Point(86, 36);
            this.DBUser.Name = "DBUser";
            this.DBUser.Size = new System.Drawing.Size(160, 20);
            this.DBUser.TabIndex = 10;
            // 
            // DBPasswordLabel
            // 
            this.DBPasswordLabel.AutoSize = true;
            this.DBPasswordLabel.Enabled = false;
            this.DBPasswordLabel.Location = new System.Drawing.Point(43, 69);
            this.DBPasswordLabel.Name = "DBPasswordLabel";
            this.DBPasswordLabel.Size = new System.Drawing.Size(43, 13);
            this.DBPasswordLabel.TabIndex = 8;
            this.DBPasswordLabel.Text = "密碼：";
            // 
            // DBPassword
            // 
            this.DBPassword.Enabled = false;
            this.DBPassword.Location = new System.Drawing.Point(86, 66);
            this.DBPassword.Name = "DBPassword";
            this.DBPassword.PasswordChar = '*';
            this.DBPassword.Size = new System.Drawing.Size(160, 20);
            this.DBPassword.TabIndex = 11;
            // 
            // DBUserlabel
            // 
            this.DBUserlabel.AutoSize = true;
            this.DBUserlabel.Enabled = false;
            this.DBUserlabel.Location = new System.Drawing.Point(7, 39);
            this.DBUserlabel.Name = "DBUserlabel";
            this.DBUserlabel.Size = new System.Drawing.Size(79, 13);
            this.DBUserlabel.TabIndex = 7;
            this.DBUserlabel.Text = "使用者名稱：";
            // 
            // authWindowsRadio
            // 
            this.authWindowsRadio.AutoSize = true;
            this.authWindowsRadio.Checked = true;
            this.authWindowsRadio.Location = new System.Drawing.Point(67, 17);
            this.authWindowsRadio.Name = "authWindowsRadio";
            this.authWindowsRadio.Size = new System.Drawing.Size(69, 17);
            this.authWindowsRadio.TabIndex = 6;
            this.authWindowsRadio.TabStop = true;
            this.authWindowsRadio.Text = "Windows";
            this.authWindowsRadio.UseVisualStyleBackColor = true;
            this.authWindowsRadio.CheckedChanged += new System.EventHandler(this.authButtons_CheckedChanged);
            // 
            // authSQLRadio
            // 
            this.authSQLRadio.AutoSize = true;
            this.authSQLRadio.Location = new System.Drawing.Point(158, 17);
            this.authSQLRadio.Name = "authSQLRadio";
            this.authSQLRadio.Size = new System.Drawing.Size(46, 17);
            this.authSQLRadio.TabIndex = 6;
            this.authSQLRadio.Text = "SQL";
            this.authSQLRadio.UseVisualStyleBackColor = true;
            this.authSQLRadio.CheckedChanged += new System.EventHandler(this.authButtons_CheckedChanged);
            // 
            // DB
            // 
            this.DB.Location = new System.Drawing.Point(86, 77);
            this.DB.Name = "DB";
            this.DB.Size = new System.Drawing.Size(160, 20);
            this.DB.TabIndex = 2;
            this.DB.Text = "OperationsManagerDW";
            this.DB.TextChanged += new System.EventHandler(this.DB_TextChanged);
            // 
            // DBServerPort
            // 
            this.DBServerPort.Location = new System.Drawing.Point(86, 49);
            this.DBServerPort.Name = "DBServerPort";
            this.DBServerPort.Size = new System.Drawing.Size(51, 20);
            this.DBServerPort.TabIndex = 1;
            this.DBServerPort.Text = "1433";
            this.DBServerPort.TextChanged += new System.EventHandler(this.DBServerPort_TextChanged);
            // 
            // DBServer
            // 
            this.DBServer.Location = new System.Drawing.Point(86, 21);
            this.DBServer.Name = "DBServer";
            this.DBServer.Size = new System.Drawing.Size(160, 20);
            this.DBServer.TabIndex = 0;
            this.DBServer.Text = "localhost";
            this.DBServer.TextChanged += new System.EventHandler(this.DBServer_TextChanged);
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Location = new System.Drawing.Point(9, 80);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(74, 13);
            this.label3.TabIndex = 0;
            this.label3.Text = "DW資料庫：";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Location = new System.Drawing.Point(48, 52);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(38, 13);
            this.label2.TabIndex = 0;
            this.label2.Text = "Port：";
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Location = new System.Drawing.Point(7, 24);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(79, 13);
            this.label1.TabIndex = 0;
            this.label1.Text = "伺服器名稱：";
            // 
            // Exit
            // 
            this.Exit.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left)));
            this.Exit.Location = new System.Drawing.Point(-1, 194);
            this.Exit.Name = "Exit";
            this.Exit.Size = new System.Drawing.Size(292, 25);
            this.Exit.TabIndex = 12;
            this.Exit.Text = "結束";
            this.Exit.UseVisualStyleBackColor = true;
            this.Exit.Click += new System.EventHandler(this.Exit_Click);
            // 
            // InstallReport
            // 
            this.InstallReport.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left)));
            this.InstallReport.Location = new System.Drawing.Point(3, 162);
            this.InstallReport.Name = "InstallReport";
            this.InstallReport.Size = new System.Drawing.Size(113, 25);
            this.InstallReport.TabIndex = 10;
            this.InstallReport.Text = "安裝";
            this.InstallReport.UseVisualStyleBackColor = true;
            this.InstallReport.Click += new System.EventHandler(this.InstallReport_Click);
            // 
            // UninstallReport
            // 
            this.UninstallReport.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left)));
            this.UninstallReport.Location = new System.Drawing.Point(158, 162);
            this.UninstallReport.Name = "UninstallReport";
            this.UninstallReport.Size = new System.Drawing.Size(113, 25);
            this.UninstallReport.TabIndex = 11;
            this.UninstallReport.Text = "解除安裝";
            this.UninstallReport.UseVisualStyleBackColor = true;
            this.UninstallReport.Click += new System.EventHandler(this.UninstallReport_Click);
            // 
            // statusStrip1
            // 
            this.statusStrip1.Location = new System.Drawing.Point(0, 511);
            this.statusStrip1.Name = "statusStrip1";
            this.statusStrip1.Size = new System.Drawing.Size(792, 22);
            this.statusStrip1.TabIndex = 9;
            this.statusStrip1.Text = "statusStrip1";
            // 
            // statusmsg
            // 
            this.statusmsg.Name = "statusmsg";
            this.statusmsg.Size = new System.Drawing.Size(0, 17);
            // 
            // txtLog
            // 
            this.txtLog.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtLog.BackColor = System.Drawing.SystemColors.InactiveCaption;
            this.txtLog.ForeColor = System.Drawing.SystemColors.InactiveCaptionText;
            this.txtLog.Location = new System.Drawing.Point(2, 2);
            this.txtLog.Name = "txtLog";
            this.txtLog.ReadOnly = true;
            this.txtLog.Size = new System.Drawing.Size(462, 306);
            this.txtLog.TabIndex = 20;
            this.txtLog.Text = "";
            this.txtLog.WordWrap = false;
            this.txtLog.DoubleClick += new System.EventHandler(this.txtLog_Click);
            // 
            // serialno
            // 
            this.serialno.Location = new System.Drawing.Point(2, 19);
            this.serialno.Mask = "AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA";
            this.serialno.Name = "serialno";
            this.serialno.Size = new System.Drawing.Size(278, 20);
            this.serialno.TabIndex = 7;
            this.serialno.Click += new System.EventHandler(this.serialno_Click);
            this.serialno.TextChanged += new System.EventHandler(this.serialno_TextChanged);
            // 
            // slideshow
            // 
            this.slideshow.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.slideshow.Location = new System.Drawing.Point(1, 3);
            this.slideshow.Name = "slideshow";
            this.slideshow.Size = new System.Drawing.Size(461, 305);
            this.slideshow.SizeMode = System.Windows.Forms.PictureBoxSizeMode.StretchImage;
            this.slideshow.TabIndex = 0;
            this.slideshow.TabStop = false;
            this.slideshow.Click += new System.EventHandler(this.slideshow_Click);
            // 
            // scomSampleLogTab
            // 
            this.scomSampleLogTab.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.scomSampleLogTab.Controls.Add(this.sampleTab);
            this.scomSampleLogTab.Controls.Add(this.LogTab);
            this.scomSampleLogTab.Location = new System.Drawing.Point(3, 162);
            this.scomSampleLogTab.Name = "scomSampleLogTab";
            this.scomSampleLogTab.SelectedIndex = 0;
            this.scomSampleLogTab.Size = new System.Drawing.Size(475, 335);
            this.scomSampleLogTab.TabIndex = 72;
            // 
            // sampleTab
            // 
            this.sampleTab.Controls.Add(this.slideshow);
            this.sampleTab.Location = new System.Drawing.Point(4, 22);
            this.sampleTab.Name = "sampleTab";
            this.sampleTab.Padding = new System.Windows.Forms.Padding(3);
            this.sampleTab.Size = new System.Drawing.Size(467, 309);
            this.sampleTab.TabIndex = 0;
            this.sampleTab.Text = "Report Sample";
            this.sampleTab.UseVisualStyleBackColor = true;
            // 
            // LogTab
            // 
            this.LogTab.Controls.Add(this.txtLog);
            this.LogTab.Location = new System.Drawing.Point(4, 22);
            this.LogTab.Name = "LogTab";
            this.LogTab.Padding = new System.Windows.Forms.Padding(3);
            this.LogTab.Size = new System.Drawing.Size(467, 309);
            this.LogTab.TabIndex = 1;
            this.LogTab.Text = "Installation Log";
            this.LogTab.UseVisualStyleBackColor = true;
            // 
            // groupBox1
            // 
            this.groupBox1.Controls.Add(this.groupBox2);
            this.groupBox1.Controls.Add(this.RSServer);
            this.groupBox1.Controls.Add(this.label11);
            this.groupBox1.Location = new System.Drawing.Point(3, 3);
            this.groupBox1.Name = "groupBox1";
            this.groupBox1.Size = new System.Drawing.Size(371, 153);
            this.groupBox1.TabIndex = 72;
            this.groupBox1.TabStop = false;
            this.groupBox1.Text = "Reporting Service 資訊";
            // 
            // groupBox2
            // 
            this.groupBox2.Controls.Add(this.RSUser);
            this.groupBox2.Controls.Add(this.rsPasswordLabel);
            this.groupBox2.Controls.Add(this.RSPassword);
            this.groupBox2.Controls.Add(this.rsUserLabel);
            this.groupBox2.Controls.Add(this.authRSWindowsRadio);
            this.groupBox2.Controls.Add(this.authRSWebRadio);
            this.groupBox2.Location = new System.Drawing.Point(9, 49);
            this.groupBox2.Name = "groupBox2";
            this.groupBox2.Size = new System.Drawing.Size(355, 99);
            this.groupBox2.TabIndex = 71;
            this.groupBox2.TabStop = false;
            this.groupBox2.Text = "驗證方式";
            // 
            // RSUser
            // 
            this.RSUser.Enabled = false;
            this.RSUser.Location = new System.Drawing.Point(86, 36);
            this.RSUser.Name = "RSUser";
            this.RSUser.Size = new System.Drawing.Size(227, 20);
            this.RSUser.TabIndex = 10;
            // 
            // rsPasswordLabel
            // 
            this.rsPasswordLabel.AutoSize = true;
            this.rsPasswordLabel.Enabled = false;
            this.rsPasswordLabel.Location = new System.Drawing.Point(43, 69);
            this.rsPasswordLabel.Name = "rsPasswordLabel";
            this.rsPasswordLabel.Size = new System.Drawing.Size(43, 13);
            this.rsPasswordLabel.TabIndex = 8;
            this.rsPasswordLabel.Text = "密碼：";
            // 
            // RSPassword
            // 
            this.RSPassword.Enabled = false;
            this.RSPassword.Location = new System.Drawing.Point(86, 66);
            this.RSPassword.Name = "RSPassword";
            this.RSPassword.PasswordChar = '*';
            this.RSPassword.Size = new System.Drawing.Size(227, 20);
            this.RSPassword.TabIndex = 11;
            // 
            // rsUserLabel
            // 
            this.rsUserLabel.AutoSize = true;
            this.rsUserLabel.Enabled = false;
            this.rsUserLabel.Location = new System.Drawing.Point(7, 39);
            this.rsUserLabel.Name = "rsUserLabel";
            this.rsUserLabel.Size = new System.Drawing.Size(79, 13);
            this.rsUserLabel.TabIndex = 7;
            this.rsUserLabel.Text = "使用者名稱：";
            // 
            // authRSWindowsRadio
            // 
            this.authRSWindowsRadio.AutoSize = true;
            this.authRSWindowsRadio.Checked = true;
            this.authRSWindowsRadio.Location = new System.Drawing.Point(88, 17);
            this.authRSWindowsRadio.Name = "authRSWindowsRadio";
            this.authRSWindowsRadio.Size = new System.Drawing.Size(94, 17);
            this.authRSWindowsRadio.TabIndex = 6;
            this.authRSWindowsRadio.TabStop = true;
            this.authRSWindowsRadio.Text = "Windows Auth";
            this.authRSWindowsRadio.UseVisualStyleBackColor = true;
            this.authRSWindowsRadio.CheckedChanged += new System.EventHandler(this.rsauthButtons_CheckedChanged);
            // 
            // authRSWebRadio
            // 
            this.authRSWebRadio.AutoSize = true;
            this.authRSWebRadio.Location = new System.Drawing.Point(214, 17);
            this.authRSWebRadio.Name = "authRSWebRadio";
            this.authRSWebRadio.Size = new System.Drawing.Size(99, 17);
            this.authRSWebRadio.TabIndex = 6;
            this.authRSWebRadio.Text = "Web Form Auth";
            this.authRSWebRadio.UseVisualStyleBackColor = true;
            this.authRSWebRadio.CheckedChanged += new System.EventHandler(this.rsauthButtons_CheckedChanged);
            // 
            // RSServer
            // 
            this.RSServer.Location = new System.Drawing.Point(86, 22);
            this.RSServer.Name = "RSServer";
            this.RSServer.Size = new System.Drawing.Size(237, 20);
            this.RSServer.TabIndex = 0;
            this.RSServer.Text = "localhost";
            // 
            // label11
            // 
            this.label11.AutoSize = true;
            this.label11.Location = new System.Drawing.Point(7, 25);
            this.label11.Name = "label11";
            this.label11.Size = new System.Drawing.Size(79, 13);
            this.label11.TabIndex = 0;
            this.label11.Text = "伺服器名稱：";
            // 
            // groupBox3
            // 
            this.groupBox3.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left)));
            this.groupBox3.Controls.Add(this.serialno);
            this.groupBox3.Location = new System.Drawing.Point(1, 3);
            this.groupBox3.Name = "groupBox3";
            this.groupBox3.Size = new System.Drawing.Size(292, 70);
            this.groupBox3.TabIndex = 73;
            this.groupBox3.TabStop = false;
            this.groupBox3.Text = "安裝序號";
            this.groupBox3.Visible = false;
            // 
            // panel1
            // 
            this.panel1.Controls.Add(this.groupBox3);
            this.panel1.Controls.Add(this.InstallReport);
            this.panel1.Controls.Add(this.Exit);
            this.panel1.Controls.Add(this.UninstallReport);
            this.panel1.Location = new System.Drawing.Point(3, 269);
            this.panel1.Name = "panel1";
            this.panel1.Size = new System.Drawing.Size(293, 224);
            this.panel1.TabIndex = 75;
            // 
            // tableLayoutPanel2
            // 
            this.tableLayoutPanel2.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.tableLayoutPanel2.AutoScroll = true;
            this.tableLayoutPanel2.ColumnCount = 2;
            this.tableLayoutPanel2.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 305F));
            this.tableLayoutPanel2.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel2.Controls.Add(this.tableLayoutPanel4, 1, 0);
            this.tableLayoutPanel2.Controls.Add(this.tableLayoutPanel3, 0, 0);
            this.tableLayoutPanel2.Location = new System.Drawing.Point(0, 2);
            this.tableLayoutPanel2.Name = "tableLayoutPanel2";
            this.tableLayoutPanel2.RowCount = 1;
            this.tableLayoutPanel2.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel2.Size = new System.Drawing.Size(792, 506);
            this.tableLayoutPanel2.TabIndex = 75;
            // 
            // tableLayoutPanel4
            // 
            this.tableLayoutPanel4.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.tableLayoutPanel4.ColumnCount = 1;
            this.tableLayoutPanel4.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel4.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 20F));
            this.tableLayoutPanel4.Controls.Add(this.scomSampleLogTab, 0, 1);
            this.tableLayoutPanel4.Controls.Add(this.groupBox1, 0, 0);
            this.tableLayoutPanel4.Location = new System.Drawing.Point(308, 3);
            this.tableLayoutPanel4.Name = "tableLayoutPanel4";
            this.tableLayoutPanel4.RowCount = 2;
            this.tableLayoutPanel4.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 31.82711F));
            this.tableLayoutPanel4.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 68.17289F));
            this.tableLayoutPanel4.Size = new System.Drawing.Size(481, 500);
            this.tableLayoutPanel4.TabIndex = 1;
            // 
            // tableLayoutPanel3
            // 
            this.tableLayoutPanel3.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom)));
            this.tableLayoutPanel3.ColumnCount = 1;
            this.tableLayoutPanel3.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel3.Controls.Add(this.tabControl1, 0, 0);
            this.tableLayoutPanel3.Controls.Add(this.panel1, 0, 1);
            this.tableLayoutPanel3.Location = new System.Drawing.Point(3, 3);
            this.tableLayoutPanel3.Name = "tableLayoutPanel3";
            this.tableLayoutPanel3.RowCount = 2;
            this.tableLayoutPanel3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 53.2F));
            this.tableLayoutPanel3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 46.8F));
            this.tableLayoutPanel3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 20F));
            this.tableLayoutPanel3.Size = new System.Drawing.Size(299, 500);
            this.tableLayoutPanel3.TabIndex = 0;
            // 
            // tabControl1
            // 
            this.tabControl1.Controls.Add(this.tabPage1);
            this.tabControl1.Controls.Add(this.tabPage2);
            this.tabControl1.Location = new System.Drawing.Point(3, 3);
            this.tabControl1.Name = "tabControl1";
            this.tabControl1.SelectedIndex = 0;
            this.tabControl1.Size = new System.Drawing.Size(291, 260);
            this.tabControl1.TabIndex = 72;
            // 
            // tabPage1
            // 
            this.tabPage1.Controls.Add(this.DBSetting);
            this.tabPage1.Location = new System.Drawing.Point(4, 22);
            this.tabPage1.Name = "tabPage1";
            this.tabPage1.Padding = new System.Windows.Forms.Padding(3);
            this.tabPage1.Size = new System.Drawing.Size(283, 234);
            this.tabPage1.TabIndex = 0;
            this.tabPage1.Text = "台北DB";
            this.tabPage1.UseVisualStyleBackColor = true;
            // 
            // tabPage2
            // 
            this.tabPage2.Controls.Add(this.groupBox4);
            this.tabPage2.Location = new System.Drawing.Point(4, 22);
            this.tabPage2.Name = "tabPage2";
            this.tabPage2.Padding = new System.Windows.Forms.Padding(3);
            this.tabPage2.Size = new System.Drawing.Size(283, 234);
            this.tabPage2.TabIndex = 1;
            this.tabPage2.Text = "大陸DB";
            this.tabPage2.UseVisualStyleBackColor = true;
            // 
            // groupBox4
            // 
            this.groupBox4.Controls.Add(this.groupBox5);
            this.groupBox4.Controls.Add(this.DB2);
            this.groupBox4.Controls.Add(this.DB2ServerPort);
            this.groupBox4.Controls.Add(this.DB2Server);
            this.groupBox4.Controls.Add(this.label8);
            this.groupBox4.Controls.Add(this.label9);
            this.groupBox4.Controls.Add(this.label10);
            this.groupBox4.Location = new System.Drawing.Point(2, 6);
            this.groupBox4.Name = "groupBox4";
            this.groupBox4.Size = new System.Drawing.Size(286, 225);
            this.groupBox4.TabIndex = 51;
            this.groupBox4.TabStop = false;
            this.groupBox4.Text = "Scom DW DB 資訊";
            // 
            // groupBox5
            // 
            this.groupBox5.Anchor = System.Windows.Forms.AnchorStyles.Bottom;
            this.groupBox5.Controls.Add(this.label4);
            this.groupBox5.Controls.Add(this.DB2User);
            this.groupBox5.Controls.Add(this.DB2PasswordLabel);
            this.groupBox5.Controls.Add(this.DB2Password);
            this.groupBox5.Controls.Add(this.DB2Userlabel);
            this.groupBox5.Controls.Add(this.auth2WindowsRadio);
            this.groupBox5.Controls.Add(this.auth2SQLRadio);
            this.groupBox5.Location = new System.Drawing.Point(6, 102);
            this.groupBox5.Name = "groupBox5";
            this.groupBox5.Size = new System.Drawing.Size(270, 114);
            this.groupBox5.TabIndex = 71;
            this.groupBox5.TabStop = false;
            this.groupBox5.Text = "驗證方式";
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.ForeColor = System.Drawing.SystemColors.GrayText;
            this.label4.Location = new System.Drawing.Point(7, 98);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(230, 13);
            this.label4.TabIndex = 9;
            this.label4.Text = "* 使用者帳號必須要有建立預存程序的權限";
            // 
            // DB2User
            // 
            this.DB2User.Enabled = false;
            this.DB2User.Location = new System.Drawing.Point(86, 36);
            this.DB2User.Name = "DB2User";
            this.DB2User.Size = new System.Drawing.Size(160, 20);
            this.DB2User.TabIndex = 10;
            // 
            // DB2PasswordLabel
            // 
            this.DB2PasswordLabel.AutoSize = true;
            this.DB2PasswordLabel.Enabled = false;
            this.DB2PasswordLabel.Location = new System.Drawing.Point(43, 69);
            this.DB2PasswordLabel.Name = "DB2PasswordLabel";
            this.DB2PasswordLabel.Size = new System.Drawing.Size(43, 13);
            this.DB2PasswordLabel.TabIndex = 8;
            this.DB2PasswordLabel.Text = "密碼：";
            // 
            // DB2Password
            // 
            this.DB2Password.Enabled = false;
            this.DB2Password.Location = new System.Drawing.Point(86, 66);
            this.DB2Password.Name = "DB2Password";
            this.DB2Password.PasswordChar = '*';
            this.DB2Password.Size = new System.Drawing.Size(160, 20);
            this.DB2Password.TabIndex = 11;
            // 
            // DB2Userlabel
            // 
            this.DB2Userlabel.AutoSize = true;
            this.DB2Userlabel.Enabled = false;
            this.DB2Userlabel.Location = new System.Drawing.Point(7, 39);
            this.DB2Userlabel.Name = "DB2Userlabel";
            this.DB2Userlabel.Size = new System.Drawing.Size(79, 13);
            this.DB2Userlabel.TabIndex = 7;
            this.DB2Userlabel.Text = "使用者名稱：";
            // 
            // auth2WindowsRadio
            // 
            this.auth2WindowsRadio.AutoSize = true;
            this.auth2WindowsRadio.Checked = true;
            this.auth2WindowsRadio.Location = new System.Drawing.Point(67, 17);
            this.auth2WindowsRadio.Name = "auth2WindowsRadio";
            this.auth2WindowsRadio.Size = new System.Drawing.Size(69, 17);
            this.auth2WindowsRadio.TabIndex = 6;
            this.auth2WindowsRadio.TabStop = true;
            this.auth2WindowsRadio.Text = "Windows";
            this.auth2WindowsRadio.UseVisualStyleBackColor = true;
            this.auth2WindowsRadio.CheckedChanged += new System.EventHandler(this.auth2Buttons_CheckedChanged);
            // 
            // auth2SQLRadio
            // 
            this.auth2SQLRadio.AutoSize = true;
            this.auth2SQLRadio.Location = new System.Drawing.Point(158, 17);
            this.auth2SQLRadio.Name = "auth2SQLRadio";
            this.auth2SQLRadio.Size = new System.Drawing.Size(46, 17);
            this.auth2SQLRadio.TabIndex = 6;
            this.auth2SQLRadio.Text = "SQL";
            this.auth2SQLRadio.UseVisualStyleBackColor = true;
            this.auth2SQLRadio.CheckedChanged += new System.EventHandler(this.auth2Buttons_CheckedChanged);
            // 
            // DB2
            // 
            this.DB2.Location = new System.Drawing.Point(86, 77);
            this.DB2.Name = "DB2";
            this.DB2.Size = new System.Drawing.Size(160, 20);
            this.DB2.TabIndex = 2;
            this.DB2.Text = "OperationsManagerDW";
            // 
            // DB2ServerPort
            // 
            this.DB2ServerPort.Location = new System.Drawing.Point(86, 49);
            this.DB2ServerPort.Name = "DB2ServerPort";
            this.DB2ServerPort.Size = new System.Drawing.Size(51, 20);
            this.DB2ServerPort.TabIndex = 1;
            this.DB2ServerPort.Text = "1433";
            // 
            // DB2Server
            // 
            this.DB2Server.Location = new System.Drawing.Point(86, 21);
            this.DB2Server.Name = "DB2Server";
            this.DB2Server.Size = new System.Drawing.Size(160, 20);
            this.DB2Server.TabIndex = 0;
            this.DB2Server.Text = "localhost";
            // 
            // label8
            // 
            this.label8.AutoSize = true;
            this.label8.Location = new System.Drawing.Point(9, 80);
            this.label8.Name = "label8";
            this.label8.Size = new System.Drawing.Size(74, 13);
            this.label8.TabIndex = 0;
            this.label8.Text = "DW資料庫：";
            // 
            // label9
            // 
            this.label9.AutoSize = true;
            this.label9.Location = new System.Drawing.Point(48, 52);
            this.label9.Name = "label9";
            this.label9.Size = new System.Drawing.Size(38, 13);
            this.label9.TabIndex = 0;
            this.label9.Text = "Port：";
            // 
            // label10
            // 
            this.label10.AutoSize = true;
            this.label10.Location = new System.Drawing.Point(7, 24);
            this.label10.Name = "label10";
            this.label10.Size = new System.Drawing.Size(79, 13);
            this.label10.TabIndex = 0;
            this.label10.Text = "伺服器名稱：";
            // 
            // ReportInfo
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(792, 533);
            this.Controls.Add(this.tableLayoutPanel2);
            this.Controls.Add(this.statusStrip1);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "ReportInfo";
            this.Text = "安裝 FPG 報表";
            this.FormClosing += new System.Windows.Forms.FormClosingEventHandler(this.Form1_FormClosing);
            this.Load += new System.EventHandler(this.Form1_Load);
            this.DBSetting.ResumeLayout(false);
            this.DBSetting.PerformLayout();
            this.authBox.ResumeLayout(false);
            this.authBox.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)(this.slideshow)).EndInit();
            this.scomSampleLogTab.ResumeLayout(false);
            this.sampleTab.ResumeLayout(false);
            this.LogTab.ResumeLayout(false);
            this.groupBox1.ResumeLayout(false);
            this.groupBox1.PerformLayout();
            this.groupBox2.ResumeLayout(false);
            this.groupBox2.PerformLayout();
            this.groupBox3.ResumeLayout(false);
            this.groupBox3.PerformLayout();
            this.panel1.ResumeLayout(false);
            this.tableLayoutPanel2.ResumeLayout(false);
            this.tableLayoutPanel4.ResumeLayout(false);
            this.tableLayoutPanel3.ResumeLayout(false);
            this.tabControl1.ResumeLayout(false);
            this.tabPage1.ResumeLayout(false);
            this.tabPage2.ResumeLayout(false);
            this.groupBox4.ResumeLayout(false);
            this.groupBox4.PerformLayout();
            this.groupBox5.ResumeLayout(false);
            this.groupBox5.PerformLayout();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.GroupBox DBSetting;
        private System.Windows.Forms.TextBox DB;
        private System.Windows.Forms.TextBox DBServerPort;
        private System.Windows.Forms.TextBox DBServer;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.Button Exit;
        private System.Windows.Forms.Button InstallReport;
        private System.Windows.Forms.Button UninstallReport;
        private System.Windows.Forms.StatusStrip statusStrip1;
        private System.Windows.Forms.ToolStripStatusLabel statusmsg;
        private System.Windows.Forms.RichTextBox txtLog;
        private System.Windows.Forms.MaskedTextBox serialno;
        private System.Windows.Forms.GroupBox authBox;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.TextBox DBUser;
        private System.Windows.Forms.Label DBPasswordLabel;
        private System.Windows.Forms.MaskedTextBox DBPassword;
        private System.Windows.Forms.Label DBUserlabel;
        private System.Windows.Forms.RadioButton authWindowsRadio;
        private System.Windows.Forms.RadioButton authSQLRadio;
        private System.Windows.Forms.PictureBox slideshow;
        private System.Windows.Forms.TabControl scomSampleLogTab;
        private System.Windows.Forms.TabPage sampleTab;
        private System.Windows.Forms.TabPage LogTab;
        private System.Windows.Forms.GroupBox groupBox1;
        private System.Windows.Forms.GroupBox groupBox2;
        private System.Windows.Forms.TextBox RSUser;
        private System.Windows.Forms.Label rsPasswordLabel;
        private System.Windows.Forms.MaskedTextBox RSPassword;
        private System.Windows.Forms.Label rsUserLabel;
        private System.Windows.Forms.RadioButton authRSWindowsRadio;
        private System.Windows.Forms.RadioButton authRSWebRadio;
        private System.Windows.Forms.TextBox RSServer;
        private System.Windows.Forms.Label label11;
        private System.Windows.Forms.GroupBox groupBox3;
        private System.Windows.Forms.Panel panel1;
        private System.Windows.Forms.TableLayoutPanel tableLayoutPanel2;
        private System.Windows.Forms.TableLayoutPanel tableLayoutPanel4;
        private System.Windows.Forms.TableLayoutPanel tableLayoutPanel3;
        private System.Windows.Forms.TabControl tabControl1;
        private System.Windows.Forms.TabPage tabPage1;
        private System.Windows.Forms.TabPage tabPage2;
        private System.Windows.Forms.GroupBox groupBox4;
        private System.Windows.Forms.GroupBox groupBox5;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.TextBox DB2User;
        private System.Windows.Forms.Label DB2PasswordLabel;
        private System.Windows.Forms.MaskedTextBox DB2Password;
        private System.Windows.Forms.Label DB2Userlabel;
        private System.Windows.Forms.RadioButton auth2WindowsRadio;
        private System.Windows.Forms.RadioButton auth2SQLRadio;
        private System.Windows.Forms.TextBox DB2;
        private System.Windows.Forms.TextBox DB2ServerPort;
        private System.Windows.Forms.TextBox DB2Server;
        private System.Windows.Forms.Label label8;
        private System.Windows.Forms.Label label9;
        private System.Windows.Forms.Label label10;
    }
}

