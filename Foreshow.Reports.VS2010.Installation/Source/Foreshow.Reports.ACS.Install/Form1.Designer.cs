namespace ACS.Install
{
    partial class Form1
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
            this.DBSetting = new System.Windows.Forms.GroupBox();
            this.label5 = new System.Windows.Forms.Label();
            this.autentication = new System.Windows.Forms.ComboBox();
            this.ACSDB = new System.Windows.Forms.TextBox();
            this.DBUser = new System.Windows.Forms.TextBox();
            this.DBServerPort = new System.Windows.Forms.TextBox();
            this.DBServer = new System.Windows.Forms.TextBox();
            this.DBPasswordLabel = new System.Windows.Forms.Label();
            this.DBPassword = new System.Windows.Forms.MaskedTextBox();
            this.label3 = new System.Windows.Forms.Label();
            this.DBUserlabel = new System.Windows.Forms.Label();
            this.label4 = new System.Windows.Forms.Label();
            this.label2 = new System.Windows.Forms.Label();
            this.label1 = new System.Windows.Forms.Label();
            this.Exit = new System.Windows.Forms.Button();
            this.groupBox1 = new System.Windows.Forms.GroupBox();
            this.RSautentication = new System.Windows.Forms.ComboBox();
            this.RSUser = new System.Windows.Forms.TextBox();
            this.RSServer = new System.Windows.Forms.TextBox();
            this.RSPasswordLabel = new System.Windows.Forms.Label();
            this.RSPassword = new System.Windows.Forms.MaskedTextBox();
            this.RSUserLabel = new System.Windows.Forms.Label();
            this.label17 = new System.Windows.Forms.Label();
            this.label19 = new System.Windows.Forms.Label();
            this.InstallReport = new System.Windows.Forms.Button();
            this.UninstallReport = new System.Windows.Forms.Button();
            this.statusStrip1 = new System.Windows.Forms.StatusStrip();
            this.statusmsg = new System.Windows.Forms.ToolStripStatusLabel();
            this.groupBox3 = new System.Windows.Forms.GroupBox();
            this.mgDomain = new System.Windows.Forms.TextBox();
            this.mgUsername = new System.Windows.Forms.TextBox();
            this.mgUserPassword = new System.Windows.Forms.MaskedTextBox();
            this.label13 = new System.Windows.Forms.Label();
            this.label15 = new System.Windows.Forms.Label();
            this.label14 = new System.Windows.Forms.Label();
            this.mgServer = new System.Windows.Forms.TextBox();
            this.label7 = new System.Windows.Forms.Label();
            this.groupBox4 = new System.Windows.Forms.GroupBox();
            this.txtLog = new System.Windows.Forms.RichTextBox();
            this.tabPage2 = new System.Windows.Forms.TabPage();
            this.groupBox2 = new System.Windows.Forms.GroupBox();
            this.label6 = new System.Windows.Forms.Label();
            this.autentication2 = new System.Windows.Forms.ComboBox();
            this.ACSDB2 = new System.Windows.Forms.TextBox();
            this.DBUser2 = new System.Windows.Forms.TextBox();
            this.DBServerPort2 = new System.Windows.Forms.TextBox();
            this.DBServer2 = new System.Windows.Forms.TextBox();
            this.DBPasswordLabel2 = new System.Windows.Forms.Label();
            this.DBPassword2 = new System.Windows.Forms.MaskedTextBox();
            this.label8 = new System.Windows.Forms.Label();
            this.DBUserLabel2 = new System.Windows.Forms.Label();
            this.label10 = new System.Windows.Forms.Label();
            this.label11 = new System.Windows.Forms.Label();
            this.label12 = new System.Windows.Forms.Label();
            this.tabControl1 = new System.Windows.Forms.TabControl();
            this.tabPage1 = new System.Windows.Forms.TabPage();
            this.groupBox5 = new System.Windows.Forms.GroupBox();
            this.label9 = new System.Windows.Forms.Label();
            this.serialno = new System.Windows.Forms.MaskedTextBox();
            this.DBSetting.SuspendLayout();
            this.groupBox1.SuspendLayout();
            this.statusStrip1.SuspendLayout();
            this.groupBox3.SuspendLayout();
            this.groupBox4.SuspendLayout();
            this.tabPage2.SuspendLayout();
            this.groupBox2.SuspendLayout();
            this.tabControl1.SuspendLayout();
            this.tabPage1.SuspendLayout();
            this.groupBox5.SuspendLayout();
            this.SuspendLayout();
            // 
            // DBSetting
            // 
            this.DBSetting.Controls.Add(this.label5);
            this.DBSetting.Controls.Add(this.autentication);
            this.DBSetting.Controls.Add(this.ACSDB);
            this.DBSetting.Controls.Add(this.DBUser);
            this.DBSetting.Controls.Add(this.DBServerPort);
            this.DBSetting.Controls.Add(this.DBServer);
            this.DBSetting.Controls.Add(this.DBPasswordLabel);
            this.DBSetting.Controls.Add(this.DBPassword);
            this.DBSetting.Controls.Add(this.label3);
            this.DBSetting.Controls.Add(this.DBUserlabel);
            this.DBSetting.Controls.Add(this.label4);
            this.DBSetting.Controls.Add(this.label2);
            this.DBSetting.Controls.Add(this.label1);
            this.DBSetting.Location = new System.Drawing.Point(6, 7);
            this.DBSetting.Name = "DBSetting";
            this.DBSetting.Size = new System.Drawing.Size(268, 228);
            this.DBSetting.TabIndex = 1;
            this.DBSetting.TabStop = false;
            this.DBSetting.Text = "ACS DB 資訊";
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.ForeColor = System.Drawing.SystemColors.GrayText;
            this.label5.Location = new System.Drawing.Point(7, 203);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(230, 13);
            this.label5.TabIndex = 4;
            this.label5.Text = "* 使用者帳號必須要有建立預存程序的權限";
            // 
            // autentication
            // 
            this.autentication.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
            this.autentication.FormattingEnabled = true;
            this.autentication.Location = new System.Drawing.Point(86, 109);
            this.autentication.Name = "autentication";
            this.autentication.Size = new System.Drawing.Size(160, 21);
            this.autentication.TabIndex = 4;
            // 
            // ACSDB
            // 
            this.ACSDB.Location = new System.Drawing.Point(86, 77);
            this.ACSDB.Name = "ACSDB";
            this.ACSDB.Size = new System.Drawing.Size(160, 20);
            this.ACSDB.TabIndex = 3;
            this.ACSDB.Text = "OperationsManagerAC";
            this.ACSDB.TextChanged += new System.EventHandler(this.ACSDB_TextChanged);
            // 
            // DBUser
            // 
            this.DBUser.Enabled = false;
            this.DBUser.Location = new System.Drawing.Point(86, 139);
            this.DBUser.Name = "DBUser";
            this.DBUser.Size = new System.Drawing.Size(160, 20);
            this.DBUser.TabIndex = 5;
            this.DBUser.TextChanged += new System.EventHandler(this.DBUser_TextChanged);
            // 
            // DBServerPort
            // 
            this.DBServerPort.Location = new System.Drawing.Point(86, 49);
            this.DBServerPort.Name = "DBServerPort";
            this.DBServerPort.Size = new System.Drawing.Size(51, 20);
            this.DBServerPort.TabIndex = 2;
            this.DBServerPort.Text = "1433";
            this.DBServerPort.TextChanged += new System.EventHandler(this.DBServerPort_TextChanged);
            // 
            // DBServer
            // 
            this.DBServer.Location = new System.Drawing.Point(86, 21);
            this.DBServer.Name = "DBServer";
            this.DBServer.Size = new System.Drawing.Size(160, 20);
            this.DBServer.TabIndex = 1;
            this.DBServer.Text = "localhost";
            this.DBServer.TextChanged += new System.EventHandler(this.DBServer_TextChanged);
            // 
            // DBPasswordLabel
            // 
            this.DBPasswordLabel.AutoSize = true;
            this.DBPasswordLabel.Enabled = false;
            this.DBPasswordLabel.Location = new System.Drawing.Point(43, 172);
            this.DBPasswordLabel.Name = "DBPasswordLabel";
            this.DBPasswordLabel.Size = new System.Drawing.Size(43, 13);
            this.DBPasswordLabel.TabIndex = 0;
            this.DBPasswordLabel.Text = "密碼：";
            // 
            // DBPassword
            // 
            this.DBPassword.Enabled = false;
            this.DBPassword.Location = new System.Drawing.Point(86, 169);
            this.DBPassword.Name = "DBPassword";
            this.DBPassword.PasswordChar = '*';
            this.DBPassword.Size = new System.Drawing.Size(160, 20);
            this.DBPassword.TabIndex = 6;
            this.DBPassword.TextChanged += new System.EventHandler(this.DBPassword_TextChanged);
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Location = new System.Drawing.Point(9, 80);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(76, 13);
            this.label3.TabIndex = 0;
            this.label3.Text = "ACS資料庫：";
            // 
            // DBUserlabel
            // 
            this.DBUserlabel.AutoSize = true;
            this.DBUserlabel.Enabled = false;
            this.DBUserlabel.Location = new System.Drawing.Point(7, 142);
            this.DBUserlabel.Name = "DBUserlabel";
            this.DBUserlabel.Size = new System.Drawing.Size(79, 13);
            this.DBUserlabel.TabIndex = 0;
            this.DBUserlabel.Text = "使用者名稱：";
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Location = new System.Drawing.Point(40, 113);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(46, 13);
            this.label4.TabIndex = 0;
            this.label4.Text = "驗證 ：";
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
            this.Exit.Location = new System.Drawing.Point(256, 241);
            this.Exit.Name = "Exit";
            this.Exit.Size = new System.Drawing.Size(110, 25);
            this.Exit.TabIndex = 25;
            this.Exit.Text = "結束";
            this.Exit.UseVisualStyleBackColor = true;
            this.Exit.Click += new System.EventHandler(this.Exit_Click);
            // 
            // groupBox1
            // 
            this.groupBox1.Controls.Add(this.RSautentication);
            this.groupBox1.Controls.Add(this.RSUser);
            this.groupBox1.Controls.Add(this.RSServer);
            this.groupBox1.Controls.Add(this.RSPasswordLabel);
            this.groupBox1.Controls.Add(this.RSPassword);
            this.groupBox1.Controls.Add(this.RSUserLabel);
            this.groupBox1.Controls.Add(this.label17);
            this.groupBox1.Controls.Add(this.label19);
            this.groupBox1.Location = new System.Drawing.Point(12, 289);
            this.groupBox1.Name = "groupBox1";
            this.groupBox1.Size = new System.Drawing.Size(292, 143);
            this.groupBox1.TabIndex = 6;
            this.groupBox1.TabStop = false;
            this.groupBox1.Text = "Reporting Service 資訊";
            // 
            // RSautentication
            // 
            this.RSautentication.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
            this.RSautentication.FormattingEnabled = true;
            this.RSautentication.Location = new System.Drawing.Point(96, 51);
            this.RSautentication.Name = "RSautentication";
            this.RSautentication.Size = new System.Drawing.Size(160, 21);
            this.RSautentication.TabIndex = 8;
            // 
            // RSUser
            // 
            this.RSUser.Enabled = false;
            this.RSUser.Location = new System.Drawing.Point(96, 80);
            this.RSUser.Name = "RSUser";
            this.RSUser.Size = new System.Drawing.Size(160, 20);
            this.RSUser.TabIndex = 9;
            this.RSUser.TextChanged += new System.EventHandler(this.RSUser_TextChanged);
            // 
            // RSServer
            // 
            this.RSServer.Location = new System.Drawing.Point(96, 21);
            this.RSServer.Name = "RSServer";
            this.RSServer.Size = new System.Drawing.Size(160, 20);
            this.RSServer.TabIndex = 7;
            this.RSServer.Text = "localhost";
            this.RSServer.TextChanged += new System.EventHandler(this.RSServer_TextChanged);
            // 
            // RSPasswordLabel
            // 
            this.RSPasswordLabel.AutoSize = true;
            this.RSPasswordLabel.Enabled = false;
            this.RSPasswordLabel.Location = new System.Drawing.Point(43, 114);
            this.RSPasswordLabel.Name = "RSPasswordLabel";
            this.RSPasswordLabel.Size = new System.Drawing.Size(43, 13);
            this.RSPasswordLabel.TabIndex = 0;
            this.RSPasswordLabel.Text = "密碼：";
            // 
            // RSPassword
            // 
            this.RSPassword.Enabled = false;
            this.RSPassword.Location = new System.Drawing.Point(96, 111);
            this.RSPassword.Name = "RSPassword";
            this.RSPassword.PasswordChar = '*';
            this.RSPassword.Size = new System.Drawing.Size(160, 20);
            this.RSPassword.TabIndex = 10;
            this.RSPassword.TextChanged += new System.EventHandler(this.RSPassword_TextChanged);
            // 
            // RSUserLabel
            // 
            this.RSUserLabel.AutoSize = true;
            this.RSUserLabel.Enabled = false;
            this.RSUserLabel.Location = new System.Drawing.Point(7, 83);
            this.RSUserLabel.Name = "RSUserLabel";
            this.RSUserLabel.Size = new System.Drawing.Size(79, 13);
            this.RSUserLabel.TabIndex = 0;
            this.RSUserLabel.Text = "使用者名稱：";
            // 
            // label17
            // 
            this.label17.AutoSize = true;
            this.label17.Location = new System.Drawing.Point(40, 54);
            this.label17.Name = "label17";
            this.label17.Size = new System.Drawing.Size(46, 13);
            this.label17.TabIndex = 0;
            this.label17.Text = "驗證 ：";
            // 
            // label19
            // 
            this.label19.AutoSize = true;
            this.label19.Location = new System.Drawing.Point(7, 24);
            this.label19.Name = "label19";
            this.label19.Size = new System.Drawing.Size(79, 13);
            this.label19.TabIndex = 0;
            this.label19.Text = "伺服器名稱：";
            // 
            // InstallReport
            // 
            this.InstallReport.Location = new System.Drawing.Point(8, 241);
            this.InstallReport.Name = "InstallReport";
            this.InstallReport.Size = new System.Drawing.Size(113, 25);
            this.InstallReport.TabIndex = 23;
            this.InstallReport.Text = "安裝";
            this.InstallReport.UseVisualStyleBackColor = true;
            this.InstallReport.Click += new System.EventHandler(this.InstallReport_Click);
            // 
            // UninstallReport
            // 
            this.UninstallReport.Location = new System.Drawing.Point(134, 241);
            this.UninstallReport.Name = "UninstallReport";
            this.UninstallReport.Size = new System.Drawing.Size(113, 25);
            this.UninstallReport.TabIndex = 24;
            this.UninstallReport.Text = "解除安裝";
            this.UninstallReport.UseVisualStyleBackColor = true;
            this.UninstallReport.Click += new System.EventHandler(this.UninstallReport_Click);
            // 
            // statusStrip1
            // 
            this.statusStrip1.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.statusmsg});
            this.statusStrip1.Location = new System.Drawing.Point(0, 562);
            this.statusStrip1.Name = "statusStrip1";
            this.statusStrip1.Size = new System.Drawing.Size(695, 22);
            this.statusStrip1.TabIndex = 9;
            this.statusStrip1.Text = "statusStrip1";
            // 
            // statusmsg
            // 
            this.statusmsg.Name = "statusmsg";
            this.statusmsg.Size = new System.Drawing.Size(0, 17);
            // 
            // groupBox3
            // 
            this.groupBox3.Controls.Add(this.mgDomain);
            this.groupBox3.Controls.Add(this.mgUsername);
            this.groupBox3.Controls.Add(this.mgUserPassword);
            this.groupBox3.Controls.Add(this.label13);
            this.groupBox3.Controls.Add(this.label15);
            this.groupBox3.Controls.Add(this.label14);
            this.groupBox3.Controls.Add(this.mgServer);
            this.groupBox3.Controls.Add(this.label7);
            this.groupBox3.Location = new System.Drawing.Point(12, 438);
            this.groupBox3.Name = "groupBox3";
            this.groupBox3.Size = new System.Drawing.Size(292, 121);
            this.groupBox3.TabIndex = 10;
            this.groupBox3.TabStop = false;
            this.groupBox3.Text = "ManagementGroup 資訊";
            // 
            // mgDomain
            // 
            this.mgDomain.Location = new System.Drawing.Point(120, 43);
            this.mgDomain.Name = "mgDomain";
            this.mgDomain.Size = new System.Drawing.Size(160, 20);
            this.mgDomain.TabIndex = 12;
            // 
            // mgUsername
            // 
            this.mgUsername.Location = new System.Drawing.Point(120, 69);
            this.mgUsername.Name = "mgUsername";
            this.mgUsername.Size = new System.Drawing.Size(160, 20);
            this.mgUsername.TabIndex = 13;
            // 
            // mgUserPassword
            // 
            this.mgUserPassword.Location = new System.Drawing.Point(120, 94);
            this.mgUserPassword.Name = "mgUserPassword";
            this.mgUserPassword.PasswordChar = '*';
            this.mgUserPassword.Size = new System.Drawing.Size(160, 20);
            this.mgUserPassword.TabIndex = 14;
            // 
            // label13
            // 
            this.label13.AutoSize = true;
            this.label13.Enabled = false;
            this.label13.Location = new System.Drawing.Point(48, 97);
            this.label13.Name = "label13";
            this.label13.Size = new System.Drawing.Size(43, 13);
            this.label13.TabIndex = 6;
            this.label13.Text = "密碼：";
            // 
            // label15
            // 
            this.label15.AutoSize = true;
            this.label15.Enabled = false;
            this.label15.Location = new System.Drawing.Point(47, 47);
            this.label15.Name = "label15";
            this.label15.Size = new System.Drawing.Size(43, 13);
            this.label15.TabIndex = 5;
            this.label15.Text = "網域：";
            // 
            // label14
            // 
            this.label14.AutoSize = true;
            this.label14.Enabled = false;
            this.label14.Location = new System.Drawing.Point(12, 72);
            this.label14.Name = "label14";
            this.label14.Size = new System.Drawing.Size(79, 13);
            this.label14.TabIndex = 5;
            this.label14.Text = "使用者名稱：";
            // 
            // mgServer
            // 
            this.mgServer.Location = new System.Drawing.Point(120, 16);
            this.mgServer.Name = "mgServer";
            this.mgServer.Size = new System.Drawing.Size(160, 20);
            this.mgServer.TabIndex = 11;
            this.mgServer.Text = "localhost";
            this.mgServer.TextChanged += new System.EventHandler(this.mgServer_TextChanged);
            // 
            // label7
            // 
            this.label7.AutoSize = true;
            this.label7.Location = new System.Drawing.Point(7, 20);
            this.label7.Name = "label7";
            this.label7.Size = new System.Drawing.Size(84, 13);
            this.label7.TabIndex = 3;
            this.label7.Text = "SCOM Server：";
            // 
            // groupBox4
            // 
            this.groupBox4.Controls.Add(this.txtLog);
            this.groupBox4.Controls.Add(this.Exit);
            this.groupBox4.Controls.Add(this.UninstallReport);
            this.groupBox4.Controls.Add(this.InstallReport);
            this.groupBox4.Location = new System.Drawing.Point(311, 287);
            this.groupBox4.Name = "groupBox4";
            this.groupBox4.Size = new System.Drawing.Size(372, 272);
            this.groupBox4.TabIndex = 11;
            this.groupBox4.TabStop = false;
            this.groupBox4.Text = "Log";
            // 
            // txtLog
            // 
            this.txtLog.BackColor = System.Drawing.SystemColors.InactiveCaption;
            this.txtLog.ForeColor = System.Drawing.SystemColors.InactiveCaptionText;
            this.txtLog.Location = new System.Drawing.Point(8, 19);
            this.txtLog.Name = "txtLog";
            this.txtLog.ReadOnly = true;
            this.txtLog.Size = new System.Drawing.Size(360, 216);
            this.txtLog.TabIndex = 0;
            this.txtLog.Text = "";
            this.txtLog.WordWrap = false;
            // 
            // tabPage2
            // 
            this.tabPage2.Controls.Add(this.groupBox2);
            this.tabPage2.Location = new System.Drawing.Point(4, 22);
            this.tabPage2.Name = "tabPage2";
            this.tabPage2.Padding = new System.Windows.Forms.Padding(3);
            this.tabPage2.Size = new System.Drawing.Size(284, 242);
            this.tabPage2.TabIndex = 1;
            this.tabPage2.Text = "ACS DB 2 (DMZ)";
            this.tabPage2.UseVisualStyleBackColor = true;
            // 
            // groupBox2
            // 
            this.groupBox2.Controls.Add(this.label6);
            this.groupBox2.Controls.Add(this.autentication2);
            this.groupBox2.Controls.Add(this.ACSDB2);
            this.groupBox2.Controls.Add(this.DBUser2);
            this.groupBox2.Controls.Add(this.DBServerPort2);
            this.groupBox2.Controls.Add(this.DBServer2);
            this.groupBox2.Controls.Add(this.DBPasswordLabel2);
            this.groupBox2.Controls.Add(this.DBPassword2);
            this.groupBox2.Controls.Add(this.label8);
            this.groupBox2.Controls.Add(this.DBUserLabel2);
            this.groupBox2.Controls.Add(this.label10);
            this.groupBox2.Controls.Add(this.label11);
            this.groupBox2.Controls.Add(this.label12);
            this.groupBox2.Location = new System.Drawing.Point(6, 7);
            this.groupBox2.Name = "groupBox2";
            this.groupBox2.Size = new System.Drawing.Size(268, 228);
            this.groupBox2.TabIndex = 2;
            this.groupBox2.TabStop = false;
            this.groupBox2.Text = "ACS DB 2 (DMZ) 資訊";
            // 
            // label6
            // 
            this.label6.AutoSize = true;
            this.label6.ForeColor = System.Drawing.SystemColors.GrayText;
            this.label6.Location = new System.Drawing.Point(7, 203);
            this.label6.Name = "label6";
            this.label6.Size = new System.Drawing.Size(230, 13);
            this.label6.TabIndex = 4;
            this.label6.Text = "* 使用者帳號必須要有建立預存程序的權限";
            // 
            // autentication2
            // 
            this.autentication2.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
            this.autentication2.FormattingEnabled = true;
            this.autentication2.Location = new System.Drawing.Point(86, 109);
            this.autentication2.Name = "autentication2";
            this.autentication2.Size = new System.Drawing.Size(160, 21);
            this.autentication2.TabIndex = 20;
            // 
            // ACSDB2
            // 
            this.ACSDB2.Location = new System.Drawing.Point(86, 77);
            this.ACSDB2.Name = "ACSDB2";
            this.ACSDB2.Size = new System.Drawing.Size(160, 20);
            this.ACSDB2.TabIndex = 19;
            this.ACSDB2.Text = "OperationsManagerAC";
            this.ACSDB2.TextChanged += new System.EventHandler(this.ACSDB2_TextChanged);
            // 
            // DBUser2
            // 
            this.DBUser2.Enabled = false;
            this.DBUser2.Location = new System.Drawing.Point(86, 139);
            this.DBUser2.Name = "DBUser2";
            this.DBUser2.Size = new System.Drawing.Size(160, 20);
            this.DBUser2.TabIndex = 21;
            this.DBUser2.TextChanged += new System.EventHandler(this.DBUser2_TextChanged);
            // 
            // DBServerPort2
            // 
            this.DBServerPort2.Location = new System.Drawing.Point(86, 49);
            this.DBServerPort2.Name = "DBServerPort2";
            this.DBServerPort2.Size = new System.Drawing.Size(51, 20);
            this.DBServerPort2.TabIndex = 18;
            this.DBServerPort2.Text = "1433";
            this.DBServerPort2.TextChanged += new System.EventHandler(this.DBServerPort2_TextChanged);
            // 
            // DBServer2
            // 
            this.DBServer2.Location = new System.Drawing.Point(86, 21);
            this.DBServer2.Name = "DBServer2";
            this.DBServer2.Size = new System.Drawing.Size(160, 20);
            this.DBServer2.TabIndex = 17;
            this.DBServer2.Text = "localhost";
            this.DBServer2.TextChanged += new System.EventHandler(this.DBServer2_TextChanged);
            // 
            // DBPasswordLabel2
            // 
            this.DBPasswordLabel2.AutoSize = true;
            this.DBPasswordLabel2.Enabled = false;
            this.DBPasswordLabel2.Location = new System.Drawing.Point(43, 172);
            this.DBPasswordLabel2.Name = "DBPasswordLabel2";
            this.DBPasswordLabel2.Size = new System.Drawing.Size(43, 13);
            this.DBPasswordLabel2.TabIndex = 0;
            this.DBPasswordLabel2.Text = "密碼：";
            // 
            // DBPassword2
            // 
            this.DBPassword2.Enabled = false;
            this.DBPassword2.Location = new System.Drawing.Point(86, 169);
            this.DBPassword2.Name = "DBPassword2";
            this.DBPassword2.PasswordChar = '*';
            this.DBPassword2.Size = new System.Drawing.Size(160, 20);
            this.DBPassword2.TabIndex = 22;
            this.DBPassword2.TextChanged += new System.EventHandler(this.DBPassword2_TextChanged);
            // 
            // label8
            // 
            this.label8.AutoSize = true;
            this.label8.Location = new System.Drawing.Point(9, 80);
            this.label8.Name = "label8";
            this.label8.Size = new System.Drawing.Size(76, 13);
            this.label8.TabIndex = 0;
            this.label8.Text = "ACS資料庫：";
            // 
            // DBUserLabel2
            // 
            this.DBUserLabel2.AutoSize = true;
            this.DBUserLabel2.Enabled = false;
            this.DBUserLabel2.Location = new System.Drawing.Point(7, 142);
            this.DBUserLabel2.Name = "DBUserLabel2";
            this.DBUserLabel2.Size = new System.Drawing.Size(79, 13);
            this.DBUserLabel2.TabIndex = 0;
            this.DBUserLabel2.Text = "使用者名稱：";
            // 
            // label10
            // 
            this.label10.AutoSize = true;
            this.label10.Location = new System.Drawing.Point(40, 113);
            this.label10.Name = "label10";
            this.label10.Size = new System.Drawing.Size(46, 13);
            this.label10.TabIndex = 0;
            this.label10.Text = "驗證 ：";
            // 
            // label11
            // 
            this.label11.AutoSize = true;
            this.label11.Location = new System.Drawing.Point(48, 52);
            this.label11.Name = "label11";
            this.label11.Size = new System.Drawing.Size(38, 13);
            this.label11.TabIndex = 0;
            this.label11.Text = "Port：";
            // 
            // label12
            // 
            this.label12.AutoSize = true;
            this.label12.Location = new System.Drawing.Point(7, 24);
            this.label12.Name = "label12";
            this.label12.Size = new System.Drawing.Size(79, 13);
            this.label12.TabIndex = 0;
            this.label12.Text = "伺服器名稱：";
            // 
            // tabControl1
            // 
            this.tabControl1.Controls.Add(this.tabPage1);
            this.tabControl1.Controls.Add(this.tabPage2);
            this.tabControl1.Location = new System.Drawing.Point(12, 13);
            this.tabControl1.Name = "tabControl1";
            this.tabControl1.SelectedIndex = 0;
            this.tabControl1.Size = new System.Drawing.Size(292, 268);
            this.tabControl1.TabIndex = 16;
            // 
            // tabPage1
            // 
            this.tabPage1.Controls.Add(this.DBSetting);
            this.tabPage1.Location = new System.Drawing.Point(4, 22);
            this.tabPage1.Name = "tabPage1";
            this.tabPage1.Padding = new System.Windows.Forms.Padding(3);
            this.tabPage1.Size = new System.Drawing.Size(284, 242);
            this.tabPage1.TabIndex = 0;
            this.tabPage1.Text = "ACS DB";
            this.tabPage1.UseVisualStyleBackColor = true;
            // 
            // groupBox5
            // 
            this.groupBox5.Controls.Add(this.label9);
            this.groupBox5.Controls.Add(this.serialno);
            this.groupBox5.Location = new System.Drawing.Point(310, 35);
            this.groupBox5.Name = "groupBox5";
            this.groupBox5.Size = new System.Drawing.Size(373, 246);
            this.groupBox5.TabIndex = 17;
            this.groupBox5.TabStop = false;
            this.groupBox5.Text = "Licence Information";
            // 
            // label9
            // 
            this.label9.AutoSize = true;
            this.label9.Location = new System.Drawing.Point(6, 25);
            this.label9.Name = "label9";
            this.label9.Size = new System.Drawing.Size(91, 13);
            this.label9.TabIndex = 18;
            this.label9.Text = "輸入安裝序號：";
            // 
            // serialno
            // 
            this.serialno.Location = new System.Drawing.Point(33, 56);
            this.serialno.Mask = "AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA";
            this.serialno.Name = "serialno";
            this.serialno.Size = new System.Drawing.Size(292, 20);
            this.serialno.TabIndex = 15;
            // 
            // Form1
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(695, 584);
            this.Controls.Add(this.groupBox5);
            this.Controls.Add(this.groupBox4);
            this.Controls.Add(this.groupBox3);
            this.Controls.Add(this.statusStrip1);
            this.Controls.Add(this.groupBox1);
            this.Controls.Add(this.tabControl1);
            this.Name = "Form1";
            this.Text = "安裝 ACS 報表";
            this.FormClosing += new System.Windows.Forms.FormClosingEventHandler(this.Form1_FormClosing);
            this.Load += new System.EventHandler(this.Form1_Load);
            this.DBSetting.ResumeLayout(false);
            this.DBSetting.PerformLayout();
            this.groupBox1.ResumeLayout(false);
            this.groupBox1.PerformLayout();
            this.statusStrip1.ResumeLayout(false);
            this.statusStrip1.PerformLayout();
            this.groupBox3.ResumeLayout(false);
            this.groupBox3.PerformLayout();
            this.groupBox4.ResumeLayout(false);
            this.tabPage2.ResumeLayout(false);
            this.groupBox2.ResumeLayout(false);
            this.groupBox2.PerformLayout();
            this.tabControl1.ResumeLayout(false);
            this.tabPage1.ResumeLayout(false);
            this.groupBox5.ResumeLayout(false);
            this.groupBox5.PerformLayout();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.GroupBox DBSetting;
        private System.Windows.Forms.Label label5;
        private System.Windows.Forms.ComboBox autentication;
        private System.Windows.Forms.TextBox ACSDB;
        private System.Windows.Forms.TextBox DBUser;
        private System.Windows.Forms.TextBox DBServerPort;
        private System.Windows.Forms.TextBox DBServer;
        private System.Windows.Forms.Label DBPasswordLabel;
        private System.Windows.Forms.MaskedTextBox DBPassword;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.Label DBUserlabel;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.Button Exit;
        private System.Windows.Forms.GroupBox groupBox1;
        private System.Windows.Forms.ComboBox RSautentication;
        private System.Windows.Forms.TextBox RSUser;
        private System.Windows.Forms.TextBox RSServer;
        private System.Windows.Forms.Label RSPasswordLabel;
        private System.Windows.Forms.MaskedTextBox RSPassword;
        private System.Windows.Forms.Label RSUserLabel;
        private System.Windows.Forms.Label label17;
        private System.Windows.Forms.Label label19;
        private System.Windows.Forms.Button InstallReport;
        private System.Windows.Forms.Button UninstallReport;
        private System.Windows.Forms.StatusStrip statusStrip1;
        private System.Windows.Forms.ToolStripStatusLabel statusmsg;
        private System.Windows.Forms.GroupBox groupBox3;
        private System.Windows.Forms.TextBox mgServer;
        private System.Windows.Forms.Label label7;
        private System.Windows.Forms.GroupBox groupBox4;
        private System.Windows.Forms.RichTextBox txtLog;
        private System.Windows.Forms.TabPage tabPage2;
        private System.Windows.Forms.GroupBox groupBox2;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.ComboBox autentication2;
        private System.Windows.Forms.TextBox ACSDB2;
        private System.Windows.Forms.TextBox DBUser2;
        private System.Windows.Forms.TextBox DBServerPort2;
        private System.Windows.Forms.TextBox DBServer2;
        private System.Windows.Forms.Label DBPasswordLabel2;
        private System.Windows.Forms.MaskedTextBox DBPassword2;
        private System.Windows.Forms.Label label8;
        private System.Windows.Forms.Label DBUserLabel2;
        private System.Windows.Forms.Label label10;
        private System.Windows.Forms.Label label11;
        private System.Windows.Forms.Label label12;
        private System.Windows.Forms.TabControl tabControl1;
        private System.Windows.Forms.TabPage tabPage1;
        private System.Windows.Forms.GroupBox groupBox5;
        private System.Windows.Forms.Label label9;
        private System.Windows.Forms.MaskedTextBox serialno;
        private System.Windows.Forms.TextBox mgUsername;
        private System.Windows.Forms.MaskedTextBox mgUserPassword;
        private System.Windows.Forms.Label label13;
        private System.Windows.Forms.Label label14;
        private System.Windows.Forms.TextBox mgDomain;
        private System.Windows.Forms.Label label15;
    }
}

