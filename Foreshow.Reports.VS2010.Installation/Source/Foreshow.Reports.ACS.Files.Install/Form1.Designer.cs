namespace Foreshow.Reports.ACS.FILES.Install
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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(Form1));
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
            this.rsServerText = new System.Windows.Forms.LinkLabel();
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
            this.mgServer = new System.Windows.Forms.TextBox();
            this.label7 = new System.Windows.Forms.Label();
            this.groupBox4 = new System.Windows.Forms.GroupBox();
            this.txtLog = new System.Windows.Forms.RichTextBox();
            this.serialno = new System.Windows.Forms.MaskedTextBox();
            this.DBSetting.SuspendLayout();
            this.groupBox1.SuspendLayout();
            this.statusStrip1.SuspendLayout();
            this.groupBox3.SuspendLayout();
            this.groupBox4.SuspendLayout();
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
            this.DBSetting.Location = new System.Drawing.Point(12, 13);
            this.DBSetting.Name = "DBSetting";
            this.DBSetting.Size = new System.Drawing.Size(292, 226);
            this.DBSetting.TabIndex = 1;
            this.DBSetting.TabStop = false;
            this.DBSetting.Text = "ACS DB 資訊";
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.ForeColor = System.Drawing.SystemColors.GrayText;
            this.label5.Location = new System.Drawing.Point(7, 187);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(230, 12);
            this.label5.TabIndex = 4;
            this.label5.Text = "* 使用者帳號必須要有建立預存程序的權限";
            // 
            // autentication
            // 
            this.autentication.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
            this.autentication.FormattingEnabled = true;
            this.autentication.Location = new System.Drawing.Point(86, 101);
            this.autentication.Name = "autentication";
            this.autentication.Size = new System.Drawing.Size(160, 20);
            this.autentication.TabIndex = 4;
            // 
            // ACSDB
            // 
            this.ACSDB.Location = new System.Drawing.Point(86, 71);
            this.ACSDB.Name = "ACSDB";
            this.ACSDB.Size = new System.Drawing.Size(160, 22);
            this.ACSDB.TabIndex = 3;
            this.ACSDB.Text = "OperationsManagerAC";
            this.ACSDB.TextChanged += new System.EventHandler(this.ACSDB_TextChanged);
            // 
            // DBUser
            // 
            this.DBUser.Enabled = false;
            this.DBUser.Location = new System.Drawing.Point(86, 128);
            this.DBUser.Name = "DBUser";
            this.DBUser.Size = new System.Drawing.Size(160, 22);
            this.DBUser.TabIndex = 5;
            this.DBUser.TextChanged += new System.EventHandler(this.DBUser_TextChanged);
            // 
            // DBServerPort
            // 
            this.DBServerPort.Location = new System.Drawing.Point(86, 45);
            this.DBServerPort.Name = "DBServerPort";
            this.DBServerPort.Size = new System.Drawing.Size(51, 22);
            this.DBServerPort.TabIndex = 2;
            this.DBServerPort.Text = "1433";
            this.DBServerPort.TextChanged += new System.EventHandler(this.DBServerPort_TextChanged);
            // 
            // DBServer
            // 
            this.DBServer.Location = new System.Drawing.Point(86, 19);
            this.DBServer.Name = "DBServer";
            this.DBServer.Size = new System.Drawing.Size(160, 22);
            this.DBServer.TabIndex = 1;
            this.DBServer.Text = "localhost";
            this.DBServer.TextChanged += new System.EventHandler(this.DBServer_TextChanged);
            // 
            // DBPasswordLabel
            // 
            this.DBPasswordLabel.AutoSize = true;
            this.DBPasswordLabel.Enabled = false;
            this.DBPasswordLabel.Location = new System.Drawing.Point(43, 159);
            this.DBPasswordLabel.Name = "DBPasswordLabel";
            this.DBPasswordLabel.Size = new System.Drawing.Size(41, 12);
            this.DBPasswordLabel.TabIndex = 0;
            this.DBPasswordLabel.Text = "密碼：";
            // 
            // DBPassword
            // 
            this.DBPassword.Enabled = false;
            this.DBPassword.Location = new System.Drawing.Point(86, 156);
            this.DBPassword.Name = "DBPassword";
            this.DBPassword.PasswordChar = '*';
            this.DBPassword.Size = new System.Drawing.Size(160, 22);
            this.DBPassword.TabIndex = 6;
            this.DBPassword.TextChanged += new System.EventHandler(this.DBPassword_TextChanged);
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Location = new System.Drawing.Point(9, 74);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(75, 12);
            this.label3.TabIndex = 0;
            this.label3.Text = "ACS資料庫：";
            // 
            // DBUserlabel
            // 
            this.DBUserlabel.AutoSize = true;
            this.DBUserlabel.Enabled = false;
            this.DBUserlabel.Location = new System.Drawing.Point(7, 131);
            this.DBUserlabel.Name = "DBUserlabel";
            this.DBUserlabel.Size = new System.Drawing.Size(77, 12);
            this.DBUserlabel.TabIndex = 0;
            this.DBUserlabel.Text = "使用者名稱：";
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Location = new System.Drawing.Point(40, 104);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(44, 12);
            this.label4.TabIndex = 0;
            this.label4.Text = "驗證 ：";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Location = new System.Drawing.Point(48, 48);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(36, 12);
            this.label2.TabIndex = 0;
            this.label2.Text = "Port：";
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Location = new System.Drawing.Point(7, 22);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(77, 12);
            this.label1.TabIndex = 0;
            this.label1.Text = "伺服器名稱：";
            // 
            // Exit
            // 
            this.Exit.Location = new System.Drawing.Point(12, 519);
            this.Exit.Name = "Exit";
            this.Exit.Size = new System.Drawing.Size(292, 23);
            this.Exit.TabIndex = 13;
            this.Exit.Text = "結束";
            this.Exit.UseVisualStyleBackColor = true;
            this.Exit.Click += new System.EventHandler(this.Exit_Click);
            // 
            // groupBox1
            // 
            this.groupBox1.Controls.Add(this.rsServerText);
            this.groupBox1.Controls.Add(this.RSautentication);
            this.groupBox1.Controls.Add(this.RSUser);
            this.groupBox1.Controls.Add(this.RSServer);
            this.groupBox1.Controls.Add(this.RSPasswordLabel);
            this.groupBox1.Controls.Add(this.RSPassword);
            this.groupBox1.Controls.Add(this.RSUserLabel);
            this.groupBox1.Controls.Add(this.label17);
            this.groupBox1.Controls.Add(this.label19);
            this.groupBox1.Location = new System.Drawing.Point(12, 245);
            this.groupBox1.Name = "groupBox1";
            this.groupBox1.Size = new System.Drawing.Size(292, 150);
            this.groupBox1.TabIndex = 6;
            this.groupBox1.TabStop = false;
            this.groupBox1.Text = "Reporting Service 資訊";
            // 
            // rsServerText
            // 
            this.rsServerText.AutoSize = true;
            this.rsServerText.Font = new System.Drawing.Font("PMingLiU", 8.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(136)));
            this.rsServerText.LinkColor = System.Drawing.Color.DimGray;
            this.rsServerText.Location = new System.Drawing.Point(12, 46);
            this.rsServerText.Name = "rsServerText";
            this.rsServerText.Size = new System.Drawing.Size(0, 11);
            this.rsServerText.TabIndex = 200;
            this.rsServerText.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
            // 
            // RSautentication
            // 
            this.RSautentication.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
            this.RSautentication.FormattingEnabled = true;
            this.RSautentication.Location = new System.Drawing.Point(96, 64);
            this.RSautentication.Name = "RSautentication";
            this.RSautentication.Size = new System.Drawing.Size(160, 20);
            this.RSautentication.TabIndex = 8;
            // 
            // RSUser
            // 
            this.RSUser.Enabled = false;
            this.RSUser.Location = new System.Drawing.Point(96, 91);
            this.RSUser.Name = "RSUser";
            this.RSUser.Size = new System.Drawing.Size(160, 22);
            this.RSUser.TabIndex = 9;
            this.RSUser.TextChanged += new System.EventHandler(this.RSUser_TextChanged);
            // 
            // RSServer
            // 
            this.RSServer.Location = new System.Drawing.Point(96, 19);
            this.RSServer.Name = "RSServer";
            this.RSServer.Size = new System.Drawing.Size(160, 22);
            this.RSServer.TabIndex = 7;
            this.RSServer.Text = "localhost";
            this.RSServer.TextChanged += new System.EventHandler(this.RSServer_TextChanged);
            this.RSServer.KeyUp += new System.Windows.Forms.KeyEventHandler(this.RSServer_KeyUp);
            // 
            // RSPasswordLabel
            // 
            this.RSPasswordLabel.AutoSize = true;
            this.RSPasswordLabel.Enabled = false;
            this.RSPasswordLabel.Location = new System.Drawing.Point(43, 122);
            this.RSPasswordLabel.Name = "RSPasswordLabel";
            this.RSPasswordLabel.Size = new System.Drawing.Size(41, 12);
            this.RSPasswordLabel.TabIndex = 0;
            this.RSPasswordLabel.Text = "密碼：";
            // 
            // RSPassword
            // 
            this.RSPassword.Enabled = false;
            this.RSPassword.Location = new System.Drawing.Point(96, 119);
            this.RSPassword.Name = "RSPassword";
            this.RSPassword.PasswordChar = '*';
            this.RSPassword.Size = new System.Drawing.Size(160, 22);
            this.RSPassword.TabIndex = 10;
            this.RSPassword.TextChanged += new System.EventHandler(this.RSPassword_TextChanged);
            // 
            // RSUserLabel
            // 
            this.RSUserLabel.AutoSize = true;
            this.RSUserLabel.Enabled = false;
            this.RSUserLabel.Location = new System.Drawing.Point(7, 94);
            this.RSUserLabel.Name = "RSUserLabel";
            this.RSUserLabel.Size = new System.Drawing.Size(77, 12);
            this.RSUserLabel.TabIndex = 0;
            this.RSUserLabel.Text = "使用者名稱：";
            // 
            // label17
            // 
            this.label17.AutoSize = true;
            this.label17.Location = new System.Drawing.Point(40, 67);
            this.label17.Name = "label17";
            this.label17.Size = new System.Drawing.Size(44, 12);
            this.label17.TabIndex = 0;
            this.label17.Text = "驗證 ：";
            // 
            // label19
            // 
            this.label19.AutoSize = true;
            this.label19.Location = new System.Drawing.Point(7, 22);
            this.label19.Name = "label19";
            this.label19.Size = new System.Drawing.Size(77, 12);
            this.label19.TabIndex = 0;
            this.label19.Text = "伺服器名稱：";
            // 
            // InstallReport
            // 
            this.InstallReport.Location = new System.Drawing.Point(16, 490);
            this.InstallReport.Name = "InstallReport";
            this.InstallReport.Size = new System.Drawing.Size(113, 23);
            this.InstallReport.TabIndex = 12;
            this.InstallReport.Text = "安裝";
            this.InstallReport.UseVisualStyleBackColor = true;
            this.InstallReport.Click += new System.EventHandler(this.InstallReport_Click);
            // 
            // UninstallReport
            // 
            this.UninstallReport.Location = new System.Drawing.Point(171, 490);
            this.UninstallReport.Name = "UninstallReport";
            this.UninstallReport.Size = new System.Drawing.Size(113, 23);
            this.UninstallReport.TabIndex = 14;
            this.UninstallReport.Text = "解除安裝";
            this.UninstallReport.UseVisualStyleBackColor = true;
            this.UninstallReport.Click += new System.EventHandler(this.UninstallReport_Click);
            // 
            // statusStrip1
            // 
            this.statusStrip1.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.statusmsg});
            this.statusStrip1.Location = new System.Drawing.Point(0, 548);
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
            this.groupBox3.Controls.Add(this.mgServer);
            this.groupBox3.Controls.Add(this.label7);
            this.groupBox3.Location = new System.Drawing.Point(12, 401);
            this.groupBox3.Name = "groupBox3";
            this.groupBox3.Size = new System.Drawing.Size(292, 46);
            this.groupBox3.TabIndex = 10;
            this.groupBox3.TabStop = false;
            this.groupBox3.Text = "ManagementGroup 資訊";
            // 
            // mgServer
            // 
            this.mgServer.Location = new System.Drawing.Point(120, 15);
            this.mgServer.Name = "mgServer";
            this.mgServer.Size = new System.Drawing.Size(160, 22);
            this.mgServer.TabIndex = 11;
            this.mgServer.Text = "localhost";
            this.mgServer.TextChanged += new System.EventHandler(this.mgServer_TextChanged);
            // 
            // label7
            // 
            this.label7.AutoSize = true;
            this.label7.Location = new System.Drawing.Point(7, 18);
            this.label7.Name = "label7";
            this.label7.Size = new System.Drawing.Size(82, 12);
            this.label7.TabIndex = 3;
            this.label7.Text = "SCOM Server：";
            // 
            // groupBox4
            // 
            this.groupBox4.Controls.Add(this.txtLog);
            this.groupBox4.Location = new System.Drawing.Point(311, 13);
            this.groupBox4.Name = "groupBox4";
            this.groupBox4.Size = new System.Drawing.Size(372, 532);
            this.groupBox4.TabIndex = 11;
            this.groupBox4.TabStop = false;
            this.groupBox4.Text = "Log";
            // 
            // txtLog
            // 
            this.txtLog.BackColor = System.Drawing.SystemColors.InactiveCaption;
            this.txtLog.ForeColor = System.Drawing.SystemColors.InactiveCaptionText;
            this.txtLog.Location = new System.Drawing.Point(6, 20);
            this.txtLog.Name = "txtLog";
            this.txtLog.ReadOnly = true;
            this.txtLog.Size = new System.Drawing.Size(360, 506);
            this.txtLog.TabIndex = 0;
            this.txtLog.Text = "";
            this.txtLog.WordWrap = false;
            // 
            // serialno
            // 
            this.serialno.Location = new System.Drawing.Point(12, 460);
            this.serialno.Mask = "AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA-AAAA";
            this.serialno.Name = "serialno";
            this.serialno.Size = new System.Drawing.Size(292, 22);
            this.serialno.TabIndex = 15;
            // 
            // Form1
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 12F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(695, 570);
            this.Controls.Add(this.serialno);
            this.Controls.Add(this.DBSetting);
            this.Controls.Add(this.groupBox4);
            this.Controls.Add(this.groupBox3);
            this.Controls.Add(this.statusStrip1);
            this.Controls.Add(this.InstallReport);
            this.Controls.Add(this.UninstallReport);
            this.Controls.Add(this.groupBox1);
            this.Controls.Add(this.Exit);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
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
        private System.Windows.Forms.LinkLabel rsServerText;
        private System.Windows.Forms.MaskedTextBox serialno;
    }
}

