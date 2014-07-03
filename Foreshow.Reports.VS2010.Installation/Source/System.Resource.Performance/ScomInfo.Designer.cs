namespace Foreshow.Reports.Install
{
    partial class ScomInfo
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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(ScomInfo));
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
            this.mgServerGroup = new System.Windows.Forms.GroupBox();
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
            this.serialno = new System.Windows.Forms.MaskedTextBox();
            this.SampleView = new System.Windows.Forms.GroupBox();
            this.slideshow = new System.Windows.Forms.PictureBox();
            this.tableLayoutPanel1 = new System.Windows.Forms.TableLayoutPanel();
            this.panel1 = new System.Windows.Forms.Panel();
            this.DBSetting.SuspendLayout();
            this.authBox.SuspendLayout();
            this.statusStrip1.SuspendLayout();
            this.mgServerGroup.SuspendLayout();
            this.groupBox4.SuspendLayout();
            this.SampleView.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.slideshow)).BeginInit();
            this.tableLayoutPanel1.SuspendLayout();
            this.panel1.SuspendLayout();
            this.SuspendLayout();
            // 
            // DBSetting
            // 
            this.DBSetting.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.DBSetting.AutoSize = true;
            this.DBSetting.Controls.Add(this.authBox);
            this.DBSetting.Controls.Add(this.DB);
            this.DBSetting.Controls.Add(this.DBServerPort);
            this.DBSetting.Controls.Add(this.DBServer);
            this.DBSetting.Controls.Add(this.label3);
            this.DBSetting.Controls.Add(this.label2);
            this.DBSetting.Controls.Add(this.label1);
            this.DBSetting.Location = new System.Drawing.Point(3, 3);
            this.DBSetting.Name = "DBSetting";
            this.DBSetting.Size = new System.Drawing.Size(294, 247);
            this.DBSetting.TabIndex = 50;
            this.DBSetting.TabStop = false;
            this.DBSetting.Text = "OperationsManagerDW 資訊";
            // 
            // authBox
            // 
            this.authBox.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left)));
            this.authBox.Controls.Add(this.label6);
            this.authBox.Controls.Add(this.DBUser);
            this.authBox.Controls.Add(this.DBPasswordLabel);
            this.authBox.Controls.Add(this.DBPassword);
            this.authBox.Controls.Add(this.DBUserlabel);
            this.authBox.Controls.Add(this.authWindowsRadio);
            this.authBox.Controls.Add(this.authSQLRadio);
            this.authBox.Location = new System.Drawing.Point(9, 119);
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
            this.DBUser.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.DBUser.Enabled = false;
            this.DBUser.Location = new System.Drawing.Point(86, 36);
            this.DBUser.Name = "DBUser";
            this.DBUser.Size = new System.Drawing.Size(178, 20);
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
            this.DBPassword.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.DBPassword.Enabled = false;
            this.DBPassword.Location = new System.Drawing.Point(86, 66);
            this.DBPassword.Name = "DBPassword";
            this.DBPassword.PasswordChar = '*';
            this.DBPassword.Size = new System.Drawing.Size(178, 20);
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
            this.Exit.Location = new System.Drawing.Point(3, 220);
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
            this.InstallReport.Location = new System.Drawing.Point(7, 188);
            this.InstallReport.Name = "InstallReport";
            this.InstallReport.Size = new System.Drawing.Size(113, 25);
            this.InstallReport.TabIndex = 10;
            this.InstallReport.Text = "安裝試用版";
            this.InstallReport.UseVisualStyleBackColor = true;
            this.InstallReport.Click += new System.EventHandler(this.InstallReport_Click);
            // 
            // UninstallReport
            // 
            this.UninstallReport.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left)));
            this.UninstallReport.Location = new System.Drawing.Point(162, 188);
            this.UninstallReport.Name = "UninstallReport";
            this.UninstallReport.Size = new System.Drawing.Size(113, 25);
            this.UninstallReport.TabIndex = 11;
            this.UninstallReport.Text = "解除安裝";
            this.UninstallReport.UseVisualStyleBackColor = true;
            this.UninstallReport.Click += new System.EventHandler(this.UninstallReport_Click);
            // 
            // statusStrip1
            // 
            this.statusStrip1.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.statusmsg});
            this.statusStrip1.Location = new System.Drawing.Point(0, 512);
            this.statusStrip1.Name = "statusStrip1";
            this.statusStrip1.Size = new System.Drawing.Size(645, 22);
            this.statusStrip1.TabIndex = 9;
            this.statusStrip1.Text = "statusStrip1";
            // 
            // statusmsg
            // 
            this.statusmsg.Name = "statusmsg";
            this.statusmsg.Size = new System.Drawing.Size(0, 17);
            // 
            // mgServerGroup
            // 
            this.mgServerGroup.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.mgServerGroup.AutoSize = true;
            this.mgServerGroup.Controls.Add(this.mgDomain);
            this.mgServerGroup.Controls.Add(this.mgUsername);
            this.mgServerGroup.Controls.Add(this.mgUserPassword);
            this.mgServerGroup.Controls.Add(this.label13);
            this.mgServerGroup.Controls.Add(this.label15);
            this.mgServerGroup.Controls.Add(this.label14);
            this.mgServerGroup.Controls.Add(this.mgServer);
            this.mgServerGroup.Controls.Add(this.label7);
            this.mgServerGroup.Location = new System.Drawing.Point(3, 10);
            this.mgServerGroup.Name = "mgServerGroup";
            this.mgServerGroup.Size = new System.Drawing.Size(292, 133);
            this.mgServerGroup.TabIndex = 60;
            this.mgServerGroup.TabStop = false;
            this.mgServerGroup.Text = "ManagementGroup 資訊";
            // 
            // mgDomain
            // 
            this.mgDomain.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.mgDomain.Location = new System.Drawing.Point(92, 44);
            this.mgDomain.Name = "mgDomain";
            this.mgDomain.Size = new System.Drawing.Size(187, 20);
            this.mgDomain.TabIndex = 15;
            // 
            // mgUsername
            // 
            this.mgUsername.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.mgUsername.Location = new System.Drawing.Point(92, 70);
            this.mgUsername.Name = "mgUsername";
            this.mgUsername.Size = new System.Drawing.Size(187, 20);
            this.mgUsername.TabIndex = 16;
            // 
            // mgUserPassword
            // 
            this.mgUserPassword.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.mgUserPassword.Location = new System.Drawing.Point(92, 95);
            this.mgUserPassword.Name = "mgUserPassword";
            this.mgUserPassword.PasswordChar = '*';
            this.mgUserPassword.Size = new System.Drawing.Size(187, 20);
            this.mgUserPassword.TabIndex = 17;
            // 
            // label13
            // 
            this.label13.AutoSize = true;
            this.label13.Enabled = false;
            this.label13.Location = new System.Drawing.Point(47, 97);
            this.label13.Name = "label13";
            this.label13.Size = new System.Drawing.Size(43, 13);
            this.label13.TabIndex = 9;
            this.label13.Text = "密碼：";
            // 
            // label15
            // 
            this.label15.AutoSize = true;
            this.label15.Enabled = false;
            this.label15.Location = new System.Drawing.Point(46, 47);
            this.label15.Name = "label15";
            this.label15.Size = new System.Drawing.Size(43, 13);
            this.label15.TabIndex = 8;
            this.label15.Text = "網域：";
            // 
            // label14
            // 
            this.label14.AutoSize = true;
            this.label14.Enabled = false;
            this.label14.Location = new System.Drawing.Point(11, 72);
            this.label14.Name = "label14";
            this.label14.Size = new System.Drawing.Size(79, 13);
            this.label14.TabIndex = 7;
            this.label14.Text = "使用者名稱：";
            // 
            // mgServer
            // 
            this.mgServer.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.mgServer.Location = new System.Drawing.Point(92, 16);
            this.mgServer.Name = "mgServer";
            this.mgServer.Size = new System.Drawing.Size(188, 20);
            this.mgServer.TabIndex = 6;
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
            this.groupBox4.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.groupBox4.AutoSize = true;
            this.groupBox4.Controls.Add(this.txtLog);
            this.groupBox4.Location = new System.Drawing.Point(303, 256);
            this.groupBox4.Name = "groupBox4";
            this.groupBox4.Size = new System.Drawing.Size(339, 247);
            this.groupBox4.TabIndex = 70;
            this.groupBox4.TabStop = false;
            this.groupBox4.Text = "Log";
            // 
            // txtLog
            // 
            this.txtLog.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtLog.BackColor = System.Drawing.SystemColors.InactiveCaption;
            this.txtLog.ForeColor = System.Drawing.SystemColors.InactiveCaptionText;
            this.txtLog.Location = new System.Drawing.Point(6, 20);
            this.txtLog.Name = "txtLog";
            this.txtLog.ReadOnly = true;
            this.txtLog.Size = new System.Drawing.Size(328, 225);
            this.txtLog.TabIndex = 20;
            this.txtLog.Text = "";
            this.txtLog.WordWrap = false;
            this.txtLog.DoubleClick += new System.EventHandler(this.txtLog_Click);
            // 
            // serialno
            // 
            this.serialno.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left)));
            this.serialno.Location = new System.Drawing.Point(3, 156);
            this.serialno.Mask = "AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA";
            this.serialno.Name = "serialno";
            this.serialno.Size = new System.Drawing.Size(288, 20);
            this.serialno.TabIndex = 7;
            this.serialno.Click += new System.EventHandler(this.serialno_Click);
            this.serialno.TextChanged += new System.EventHandler(this.serialno_TextChanged);
            // 
            // SampleView
            // 
            this.SampleView.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.SampleView.AutoSize = true;
            this.SampleView.Controls.Add(this.slideshow);
            this.SampleView.Location = new System.Drawing.Point(303, 3);
            this.SampleView.Name = "SampleView";
            this.SampleView.Size = new System.Drawing.Size(339, 247);
            this.SampleView.TabIndex = 71;
            this.SampleView.TabStop = false;
            this.SampleView.Text = "Sample";
            // 
            // slideshow
            // 
            this.slideshow.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.slideshow.Location = new System.Drawing.Point(6, 15);
            this.slideshow.Name = "slideshow";
            this.slideshow.Size = new System.Drawing.Size(324, 218);
            this.slideshow.SizeMode = System.Windows.Forms.PictureBoxSizeMode.StretchImage;
            this.slideshow.TabIndex = 0;
            this.slideshow.TabStop = false;
            this.slideshow.Click += new System.EventHandler(this.slideshow_Click);
            // 
            // tableLayoutPanel1
            // 
            this.tableLayoutPanel1.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.tableLayoutPanel1.AutoScroll = true;
            this.tableLayoutPanel1.AutoSize = true;
            this.tableLayoutPanel1.ColumnCount = 2;
            this.tableLayoutPanel1.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 300F));
            this.tableLayoutPanel1.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel1.Controls.Add(this.panel1, 0, 1);
            this.tableLayoutPanel1.Controls.Add(this.groupBox4, 1, 1);
            this.tableLayoutPanel1.Controls.Add(this.SampleView, 1, 0);
            this.tableLayoutPanel1.Controls.Add(this.DBSetting, 0, 0);
            this.tableLayoutPanel1.GrowStyle = System.Windows.Forms.TableLayoutPanelGrowStyle.FixedSize;
            this.tableLayoutPanel1.Location = new System.Drawing.Point(0, 3);
            this.tableLayoutPanel1.Name = "tableLayoutPanel1";
            this.tableLayoutPanel1.RowCount = 2;
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 50F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 50F));
            this.tableLayoutPanel1.Size = new System.Drawing.Size(645, 506);
            this.tableLayoutPanel1.TabIndex = 72;
            // 
            // panel1
            // 
            this.panel1.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.panel1.Controls.Add(this.mgServerGroup);
            this.panel1.Controls.Add(this.serialno);
            this.panel1.Controls.Add(this.Exit);
            this.panel1.Controls.Add(this.UninstallReport);
            this.panel1.Controls.Add(this.InstallReport);
            this.panel1.Location = new System.Drawing.Point(3, 256);
            this.panel1.Name = "panel1";
            this.panel1.Size = new System.Drawing.Size(294, 247);
            this.panel1.TabIndex = 73;
            // 
            // ScomInfo
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(645, 534);
            this.Controls.Add(this.tableLayoutPanel1);
            this.Controls.Add(this.statusStrip1);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "ScomInfo";
            this.Text = "安裝 Windows 效能分析客制化報表";
            this.FormClosing += new System.Windows.Forms.FormClosingEventHandler(this.Form1_FormClosing);
            this.Load += new System.EventHandler(this.Form1_Load);
            this.DBSetting.ResumeLayout(false);
            this.DBSetting.PerformLayout();
            this.authBox.ResumeLayout(false);
            this.authBox.PerformLayout();
            this.statusStrip1.ResumeLayout(false);
            this.statusStrip1.PerformLayout();
            this.mgServerGroup.ResumeLayout(false);
            this.mgServerGroup.PerformLayout();
            this.groupBox4.ResumeLayout(false);
            this.SampleView.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.slideshow)).EndInit();
            this.tableLayoutPanel1.ResumeLayout(false);
            this.tableLayoutPanel1.PerformLayout();
            this.panel1.ResumeLayout(false);
            this.panel1.PerformLayout();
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
        private System.Windows.Forms.GroupBox mgServerGroup;
        private System.Windows.Forms.TextBox mgServer;
        private System.Windows.Forms.Label label7;
        private System.Windows.Forms.GroupBox groupBox4;
        private System.Windows.Forms.RichTextBox txtLog;
        private System.Windows.Forms.MaskedTextBox serialno;
        private System.Windows.Forms.Label label13;
        private System.Windows.Forms.Label label15;
        private System.Windows.Forms.Label label14;
        private System.Windows.Forms.TextBox mgDomain;
        private System.Windows.Forms.TextBox mgUsername;
        private System.Windows.Forms.MaskedTextBox mgUserPassword;
        private System.Windows.Forms.GroupBox authBox;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.TextBox DBUser;
        private System.Windows.Forms.Label DBPasswordLabel;
        private System.Windows.Forms.MaskedTextBox DBPassword;
        private System.Windows.Forms.Label DBUserlabel;
        private System.Windows.Forms.RadioButton authWindowsRadio;
        private System.Windows.Forms.RadioButton authSQLRadio;
        private System.Windows.Forms.GroupBox SampleView;
        private System.Windows.Forms.PictureBox slideshow;
        private System.Windows.Forms.TableLayoutPanel tableLayoutPanel1;
        private System.Windows.Forms.Panel panel1;
    }
}

