namespace System.Event
{
    partial class SCOMInfo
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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(SCOMInfo));
            this.DBSetting = new System.Windows.Forms.GroupBox();
            this.authBox = new System.Windows.Forms.GroupBox();
            this.label5 = new System.Windows.Forms.Label();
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
            this.mgServerGroup = new System.Windows.Forms.GroupBox();
            this.mgDomain = new System.Windows.Forms.TextBox();
            this.mgUsername = new System.Windows.Forms.TextBox();
            this.mgUserPassword = new System.Windows.Forms.MaskedTextBox();
            this.label13 = new System.Windows.Forms.Label();
            this.label15 = new System.Windows.Forms.Label();
            this.label14 = new System.Windows.Forms.Label();
            this.mgServer = new System.Windows.Forms.TextBox();
            this.label7 = new System.Windows.Forms.Label();
            this.serialno = new System.Windows.Forms.MaskedTextBox();
            this.InstallReport = new System.Windows.Forms.Button();
            this.UninstallReport = new System.Windows.Forms.Button();
            this.Exit = new System.Windows.Forms.Button();
            this.DBSetting.SuspendLayout();
            this.authBox.SuspendLayout();
            this.mgServerGroup.SuspendLayout();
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
            this.DBSetting.Location = new System.Drawing.Point(12, 12);
            this.DBSetting.Name = "DBSetting";
            this.DBSetting.Size = new System.Drawing.Size(292, 233);
            this.DBSetting.TabIndex = 51;
            this.DBSetting.TabStop = false;
            this.DBSetting.Text = "OperationsManagerDW 資訊";
            // 
            // authBox
            // 
            this.authBox.Controls.Add(this.label5);
            this.authBox.Controls.Add(this.DBUser);
            this.authBox.Controls.Add(this.DBPasswordLabel);
            this.authBox.Controls.Add(this.DBPassword);
            this.authBox.Controls.Add(this.DBUserlabel);
            this.authBox.Controls.Add(this.authWindowsRadio);
            this.authBox.Controls.Add(this.authSQLRadio);
            this.authBox.Location = new System.Drawing.Point(10, 99);
            this.authBox.Name = "authBox";
            this.authBox.Size = new System.Drawing.Size(270, 121);
            this.authBox.TabIndex = 70;
            this.authBox.TabStop = false;
            this.authBox.Text = "驗證方式";
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.ForeColor = System.Drawing.SystemColors.GrayText;
            this.label5.Location = new System.Drawing.Point(7, 98);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(230, 13);
            this.label5.TabIndex = 9;
            this.label5.Text = "* 使用者帳號必須要有建立預存程序的權限";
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
            // 
            // DBServerPort
            // 
            this.DBServerPort.Location = new System.Drawing.Point(86, 49);
            this.DBServerPort.Name = "DBServerPort";
            this.DBServerPort.Size = new System.Drawing.Size(51, 20);
            this.DBServerPort.TabIndex = 1;
            this.DBServerPort.Text = "1433";
            // 
            // DBServer
            // 
            this.DBServer.Location = new System.Drawing.Point(86, 21);
            this.DBServer.Name = "DBServer";
            this.DBServer.Size = new System.Drawing.Size(160, 20);
            this.DBServer.TabIndex = 0;
            this.DBServer.Text = "localhost";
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
            // mgServerGroup
            // 
            this.mgServerGroup.Controls.Add(this.mgDomain);
            this.mgServerGroup.Controls.Add(this.mgUsername);
            this.mgServerGroup.Controls.Add(this.mgUserPassword);
            this.mgServerGroup.Controls.Add(this.label13);
            this.mgServerGroup.Controls.Add(this.label15);
            this.mgServerGroup.Controls.Add(this.label14);
            this.mgServerGroup.Controls.Add(this.mgServer);
            this.mgServerGroup.Controls.Add(this.label7);
            this.mgServerGroup.Location = new System.Drawing.Point(12, 251);
            this.mgServerGroup.Name = "mgServerGroup";
            this.mgServerGroup.Size = new System.Drawing.Size(292, 124);
            this.mgServerGroup.TabIndex = 61;
            this.mgServerGroup.TabStop = false;
            this.mgServerGroup.Text = "ManagementGroup 資訊";
            // 
            // mgDomain
            // 
            this.mgDomain.Location = new System.Drawing.Point(119, 44);
            this.mgDomain.Name = "mgDomain";
            this.mgDomain.Size = new System.Drawing.Size(160, 20);
            this.mgDomain.TabIndex = 7;
            // 
            // mgUsername
            // 
            this.mgUsername.Location = new System.Drawing.Point(119, 70);
            this.mgUsername.Name = "mgUsername";
            this.mgUsername.Size = new System.Drawing.Size(160, 20);
            this.mgUsername.TabIndex = 8;
            // 
            // mgUserPassword
            // 
            this.mgUserPassword.Location = new System.Drawing.Point(119, 95);
            this.mgUserPassword.Name = "mgUserPassword";
            this.mgUserPassword.PasswordChar = '*';
            this.mgUserPassword.Size = new System.Drawing.Size(160, 20);
            this.mgUserPassword.TabIndex = 9;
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
            this.mgServer.Location = new System.Drawing.Point(120, 16);
            this.mgServer.Name = "mgServer";
            this.mgServer.Size = new System.Drawing.Size(160, 20);
            this.mgServer.TabIndex = 6;
            this.mgServer.Text = "localhost";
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
            // serialno
            // 
            this.serialno.Location = new System.Drawing.Point(12, 381);
            this.serialno.Mask = "AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA";
            this.serialno.Name = "serialno";
            this.serialno.Size = new System.Drawing.Size(292, 20);
            this.serialno.TabIndex = 10;
            // 
            // InstallReport
            // 
            this.InstallReport.Location = new System.Drawing.Point(16, 427);
            this.InstallReport.Name = "InstallReport";
            this.InstallReport.Size = new System.Drawing.Size(113, 25);
            this.InstallReport.TabIndex = 11;
            this.InstallReport.Text = "安裝";
            this.InstallReport.UseVisualStyleBackColor = true;
            this.InstallReport.Click += new System.EventHandler(this.InstallReport_Click);
            // 
            // UninstallReport
            // 
            this.UninstallReport.Location = new System.Drawing.Point(171, 427);
            this.UninstallReport.Name = "UninstallReport";
            this.UninstallReport.Size = new System.Drawing.Size(113, 25);
            this.UninstallReport.TabIndex = 12;
            this.UninstallReport.Text = "解除安裝";
            this.UninstallReport.UseVisualStyleBackColor = true;
            this.UninstallReport.Click += new System.EventHandler(this.UninstallReport_Click);
            // 
            // Exit
            // 
            this.Exit.Location = new System.Drawing.Point(12, 459);
            this.Exit.Name = "Exit";
            this.Exit.Size = new System.Drawing.Size(292, 25);
            this.Exit.TabIndex = 13;
            this.Exit.Text = "結束";
            this.Exit.UseVisualStyleBackColor = true;
            this.Exit.Click += new System.EventHandler(this.Exit_Click);
            // 
            // SCOMInfo
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(320, 500);
            this.Controls.Add(this.InstallReport);
            this.Controls.Add(this.UninstallReport);
            this.Controls.Add(this.Exit);
            this.Controls.Add(this.serialno);
            this.Controls.Add(this.mgServerGroup);
            this.Controls.Add(this.DBSetting);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "SCOMInfo";
            this.Text = "Install System Event";
            this.Load += new System.EventHandler(this.ScomForm_Load);
            this.DBSetting.ResumeLayout(false);
            this.DBSetting.PerformLayout();
            this.authBox.ResumeLayout(false);
            this.authBox.PerformLayout();
            this.mgServerGroup.ResumeLayout(false);
            this.mgServerGroup.PerformLayout();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private Windows.Forms.GroupBox DBSetting;
        private Windows.Forms.TextBox DB;
        private Windows.Forms.TextBox DBServerPort;
        private Windows.Forms.TextBox DBServer;
        private Windows.Forms.Label label3;
        private Windows.Forms.Label label2;
        private Windows.Forms.Label label1;
        private Windows.Forms.GroupBox mgServerGroup;
        private Windows.Forms.TextBox mgDomain;
        private Windows.Forms.TextBox mgUsername;
        private Windows.Forms.MaskedTextBox mgUserPassword;
        private Windows.Forms.Label label13;
        private Windows.Forms.Label label15;
        private Windows.Forms.Label label14;
        private Windows.Forms.TextBox mgServer;
        private Windows.Forms.Label label7;
        private Windows.Forms.MaskedTextBox serialno;
        private Windows.Forms.Button InstallReport;
        private Windows.Forms.Button UninstallReport;
        private Windows.Forms.Button Exit;
        private Windows.Forms.RadioButton authSQLRadio;
        private Windows.Forms.RadioButton authWindowsRadio;
        private Windows.Forms.GroupBox authBox;
        private Windows.Forms.Label label5;
        private Windows.Forms.TextBox DBUser;
        private Windows.Forms.Label DBPasswordLabel;
        private Windows.Forms.MaskedTextBox DBPassword;
        private Windows.Forms.Label DBUserlabel;
    }
}

