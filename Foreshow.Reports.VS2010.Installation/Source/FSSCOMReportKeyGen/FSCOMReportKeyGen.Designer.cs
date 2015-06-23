namespace FSSCOMReportKeyGen
{
    partial class FSCOMReportKeyGen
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
            this.components = new System.ComponentModel.Container();
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(FSCOMReportKeyGen));
            this.MSInfo = new System.Windows.Forms.GroupBox();
            this.mpname = new System.Windows.Forms.ComboBox();
            this.scom_domain = new System.Windows.Forms.TextBox();
            this.MSGroup = new System.Windows.Forms.TextBox();
            this.label3 = new System.Windows.Forms.Label();
            this.label2 = new System.Windows.Forms.Label();
            this.label1 = new System.Windows.Forms.Label();
            this.tableLayoutPanel1 = new System.Windows.Forms.TableLayoutPanel();
            this.btn_Generate = new System.Windows.Forms.Button();
            this.panel1 = new System.Windows.Forms.Panel();
            this.FSKeyGen = new System.Windows.Forms.RichTextBox();
            this.btn_Copy = new System.Windows.Forms.Button();
            this.report_type = new System.Windows.Forms.TabControl();
            this.tabPage1 = new System.Windows.Forms.TabPage();
            this.tabPage2 = new System.Windows.Forms.TabPage();
            this.groupBox1 = new System.Windows.Forms.GroupBox();
            this.sccm_report = new System.Windows.Forms.ComboBox();
            this.sccm_domain = new System.Windows.Forms.TextBox();
            this.sccm_dbserver = new System.Windows.Forms.TextBox();
            this.label4 = new System.Windows.Forms.Label();
            this.label5 = new System.Windows.Forms.Label();
            this.label6 = new System.Windows.Forms.Label();
            this.tip_help = new System.Windows.Forms.ToolTip(this.components);
            this.MSInfo.SuspendLayout();
            this.tableLayoutPanel1.SuspendLayout();
            this.panel1.SuspendLayout();
            this.report_type.SuspendLayout();
            this.tabPage1.SuspendLayout();
            this.tabPage2.SuspendLayout();
            this.groupBox1.SuspendLayout();
            this.SuspendLayout();
            // 
            // MSInfo
            // 
            this.MSInfo.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.MSInfo.AutoSize = true;
            this.MSInfo.Controls.Add(this.mpname);
            this.MSInfo.Controls.Add(this.scom_domain);
            this.MSInfo.Controls.Add(this.MSGroup);
            this.MSInfo.Controls.Add(this.label3);
            this.MSInfo.Controls.Add(this.label2);
            this.MSInfo.Controls.Add(this.label1);
            this.MSInfo.Location = new System.Drawing.Point(6, 6);
            this.MSInfo.Name = "MSInfo";
            this.MSInfo.Size = new System.Drawing.Size(562, 128);
            this.MSInfo.TabIndex = 1000;
            this.MSInfo.TabStop = false;
            this.MSInfo.Text = "MS Information";
            // 
            // mpname
            // 
            this.mpname.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.mpname.FormattingEnabled = true;
            this.mpname.Items.AddRange(new object[] {
            "Foreshow.Reports.ACS.mp",
            "Foreshow.Reports.System.Resource.Usage.mp",
            "Foreshow.Reports.System.Resource.Performance.mp",
            "Foreshow.Reports.System.Performance.TrendComparation.mp",
            "Foreshow.Reports.System.Event.mp",
            "Foreshow.Reports.SQL.Resource.mp",
            "Foreshow.Reports.Unix.Resource.Usage.mp",
            "Foreshow.Reports.System.Nix.Resource.Usage.mp",
            "Foreshow.Reports.System.Nix.Resource.Performance.mp",
            "Foreshow.Reports.System.Nix.Performance.TrendComparation.mp"});
            this.mpname.Location = new System.Drawing.Point(123, 88);
            this.mpname.Name = "mpname";
            this.mpname.Size = new System.Drawing.Size(433, 21);
            this.mpname.TabIndex = 3;
            this.tip_help.SetToolTip(this.mpname, "If not exist, you can enter new mp name");
            this.mpname.TextChanged += new System.EventHandler(this.InputData_TextChanged);
            this.mpname.KeyDown += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            // 
            // scom_domain
            // 
            this.scom_domain.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.scom_domain.Location = new System.Drawing.Point(123, 56);
            this.scom_domain.Name = "scom_domain";
            this.scom_domain.Size = new System.Drawing.Size(433, 20);
            this.scom_domain.TabIndex = 2;
            this.tip_help.SetToolTip(this.scom_domain, "can empty.");
            this.scom_domain.TextChanged += new System.EventHandler(this.InputData_TextChanged);
            this.scom_domain.KeyDown += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            this.scom_domain.KeyUp += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            // 
            // MSGroup
            // 
            this.MSGroup.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.MSGroup.Location = new System.Drawing.Point(123, 27);
            this.MSGroup.Name = "MSGroup";
            this.MSGroup.Size = new System.Drawing.Size(433, 20);
            this.MSGroup.TabIndex = 1;
            this.MSGroup.TextChanged += new System.EventHandler(this.InputData_TextChanged);
            this.MSGroup.KeyDown += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            this.MSGroup.KeyUp += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Location = new System.Drawing.Point(6, 90);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(29, 13);
            this.label3.TabIndex = 0;
            this.label3.Text = "MP: ";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Location = new System.Drawing.Point(6, 58);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(49, 13);
            this.label2.TabIndex = 0;
            this.label2.Text = "Domain: ";
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Location = new System.Drawing.Point(7, 29);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(61, 13);
            this.label1.TabIndex = 0;
            this.label1.Text = "MS Group: ";
            // 
            // tableLayoutPanel1
            // 
            this.tableLayoutPanel1.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.tableLayoutPanel1.ColumnCount = 1;
            this.tableLayoutPanel1.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel1.Controls.Add(this.btn_Generate, 0, 1);
            this.tableLayoutPanel1.Controls.Add(this.panel1, 0, 2);
            this.tableLayoutPanel1.Controls.Add(this.report_type, 0, 0);
            this.tableLayoutPanel1.Location = new System.Drawing.Point(2, 2);
            this.tableLayoutPanel1.Name = "tableLayoutPanel1";
            this.tableLayoutPanel1.RowCount = 3;
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 165F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 44F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 20F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 20F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 20F));
            this.tableLayoutPanel1.Size = new System.Drawing.Size(585, 464);
            this.tableLayoutPanel1.TabIndex = 1001;
            // 
            // btn_Generate
            // 
            this.btn_Generate.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.btn_Generate.Enabled = false;
            this.btn_Generate.Location = new System.Drawing.Point(3, 168);
            this.btn_Generate.Name = "btn_Generate";
            this.btn_Generate.Size = new System.Drawing.Size(579, 38);
            this.btn_Generate.TabIndex = 5;
            this.btn_Generate.Text = "Key Gen";
            this.btn_Generate.UseVisualStyleBackColor = true;
            this.btn_Generate.Click += new System.EventHandler(this.btn_Generate_Click);
            // 
            // panel1
            // 
            this.panel1.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.panel1.Controls.Add(this.FSKeyGen);
            this.panel1.Controls.Add(this.btn_Copy);
            this.panel1.Location = new System.Drawing.Point(3, 212);
            this.panel1.Name = "panel1";
            this.panel1.Size = new System.Drawing.Size(579, 249);
            this.panel1.TabIndex = 6;
            // 
            // FSKeyGen
            // 
            this.FSKeyGen.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.FSKeyGen.Cursor = System.Windows.Forms.Cursors.Hand;
            this.FSKeyGen.Location = new System.Drawing.Point(7, 3);
            this.FSKeyGen.Name = "FSKeyGen";
            this.FSKeyGen.ReadOnly = true;
            this.FSKeyGen.Size = new System.Drawing.Size(569, 193);
            this.FSKeyGen.TabIndex = 102;
            this.FSKeyGen.Text = "";
            this.tip_help.SetToolTip(this.FSKeyGen, "Click Here to copy serial no. to clipboard");
            // 
            // btn_Copy
            // 
            this.btn_Copy.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.btn_Copy.Enabled = false;
            this.btn_Copy.Location = new System.Drawing.Point(7, 202);
            this.btn_Copy.Name = "btn_Copy";
            this.btn_Copy.Size = new System.Drawing.Size(569, 44);
            this.btn_Copy.TabIndex = 101;
            this.btn_Copy.Text = "Copy";
            this.btn_Copy.UseVisualStyleBackColor = true;
            // 
            // report_type
            // 
            this.report_type.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.report_type.Controls.Add(this.tabPage1);
            this.report_type.Controls.Add(this.tabPage2);
            this.report_type.Location = new System.Drawing.Point(3, 3);
            this.report_type.Name = "report_type";
            this.report_type.SelectedIndex = 0;
            this.report_type.Size = new System.Drawing.Size(579, 159);
            this.report_type.TabIndex = 7;
            // 
            // tabPage1
            // 
            this.tabPage1.Controls.Add(this.MSInfo);
            this.tabPage1.Location = new System.Drawing.Point(4, 22);
            this.tabPage1.Name = "tabPage1";
            this.tabPage1.Padding = new System.Windows.Forms.Padding(3);
            this.tabPage1.Size = new System.Drawing.Size(571, 133);
            this.tabPage1.TabIndex = 0;
            this.tabPage1.Text = "SCOM Reports";
            this.tabPage1.UseVisualStyleBackColor = true;
            // 
            // tabPage2
            // 
            this.tabPage2.Controls.Add(this.groupBox1);
            this.tabPage2.Location = new System.Drawing.Point(4, 22);
            this.tabPage2.Name = "tabPage2";
            this.tabPage2.Padding = new System.Windows.Forms.Padding(3);
            this.tabPage2.Size = new System.Drawing.Size(571, 133);
            this.tabPage2.TabIndex = 1;
            this.tabPage2.Text = "SCCM Reports";
            this.tabPage2.UseVisualStyleBackColor = true;
            // 
            // groupBox1
            // 
            this.groupBox1.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.groupBox1.AutoSize = true;
            this.groupBox1.Controls.Add(this.sccm_report);
            this.groupBox1.Controls.Add(this.sccm_domain);
            this.groupBox1.Controls.Add(this.sccm_dbserver);
            this.groupBox1.Controls.Add(this.label4);
            this.groupBox1.Controls.Add(this.label5);
            this.groupBox1.Controls.Add(this.label6);
            this.groupBox1.Location = new System.Drawing.Point(5, 6);
            this.groupBox1.Name = "groupBox1";
            this.groupBox1.Size = new System.Drawing.Size(563, 128);
            this.groupBox1.TabIndex = 1001;
            this.groupBox1.TabStop = false;
            this.groupBox1.Text = "SCCM Information";
            // 
            // sccm_report
            // 
            this.sccm_report.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.sccm_report.FormattingEnabled = true;
            this.sccm_report.Items.AddRange(new object[] {
            "TWGCB 政府組態基準"});
            this.sccm_report.Location = new System.Drawing.Point(123, 88);
            this.sccm_report.Name = "sccm_report";
            this.sccm_report.Size = new System.Drawing.Size(434, 21);
            this.sccm_report.TabIndex = 3;
            this.tip_help.SetToolTip(this.sccm_report, "If not exist, you can enter  Report name.");
            this.sccm_report.TextChanged += new System.EventHandler(this.InputData_TextChanged);
            this.sccm_report.KeyDown += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            // 
            // sccm_domain
            // 
            this.sccm_domain.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.sccm_domain.Location = new System.Drawing.Point(123, 56);
            this.sccm_domain.Name = "sccm_domain";
            this.sccm_domain.Size = new System.Drawing.Size(434, 20);
            this.sccm_domain.TabIndex = 2;
            this.tip_help.SetToolTip(this.sccm_domain, "can empty");
            this.sccm_domain.TextChanged += new System.EventHandler(this.InputData_TextChanged);
            this.sccm_domain.KeyUp += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            // 
            // sccm_dbserver
            // 
            this.sccm_dbserver.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.sccm_dbserver.Location = new System.Drawing.Point(123, 27);
            this.sccm_dbserver.Name = "sccm_dbserver";
            this.sccm_dbserver.Size = new System.Drawing.Size(434, 20);
            this.sccm_dbserver.TabIndex = 1;
            this.sccm_dbserver.TextChanged += new System.EventHandler(this.InputData_TextChanged);
            this.sccm_dbserver.KeyUp += new System.Windows.Forms.KeyEventHandler(this.InputData_KeyDown);
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Location = new System.Drawing.Point(6, 90);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(76, 13);
            this.label4.TabIndex = 0;
            this.label4.Text = "Report Name: ";
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.Location = new System.Drawing.Point(6, 58);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(49, 13);
            this.label5.TabIndex = 0;
            this.label5.Text = "Domain: ";
            // 
            // label6
            // 
            this.label6.AutoSize = true;
            this.label6.Location = new System.Drawing.Point(7, 29);
            this.label6.Name = "label6";
            this.label6.Size = new System.Drawing.Size(60, 13);
            this.label6.TabIndex = 0;
            this.label6.Text = "DB server: ";
            // 
            // tip_help
            // 
            this.tip_help.ToolTipTitle = "Tips";
            // 
            // FSCOMReportKeyGen
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(592, 469);
            this.Controls.Add(this.tableLayoutPanel1);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "FSCOMReportKeyGen";
            this.Text = "FS Report KeyGen";
            this.Load += new System.EventHandler(this.FSSCOMReportKeyGen_Load);
            this.MSInfo.ResumeLayout(false);
            this.MSInfo.PerformLayout();
            this.tableLayoutPanel1.ResumeLayout(false);
            this.panel1.ResumeLayout(false);
            this.report_type.ResumeLayout(false);
            this.tabPage1.ResumeLayout(false);
            this.tabPage1.PerformLayout();
            this.tabPage2.ResumeLayout(false);
            this.tabPage2.PerformLayout();
            this.groupBox1.ResumeLayout(false);
            this.groupBox1.PerformLayout();
            this.ResumeLayout(false);

        }

        #endregion

        private System.Windows.Forms.GroupBox MSInfo;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.TableLayoutPanel tableLayoutPanel1;
        private System.Windows.Forms.Button btn_Generate;
        private System.Windows.Forms.Panel panel1;
        private System.Windows.Forms.RichTextBox FSKeyGen;
        private System.Windows.Forms.Button btn_Copy;
        private System.Windows.Forms.ComboBox mpname;
        private System.Windows.Forms.TextBox scom_domain;
        private System.Windows.Forms.TextBox MSGroup;
        private System.Windows.Forms.TabControl report_type;
        private System.Windows.Forms.TabPage tabPage1;
        private System.Windows.Forms.TabPage tabPage2;
        private System.Windows.Forms.GroupBox groupBox1;
        private System.Windows.Forms.ComboBox sccm_report;
        private System.Windows.Forms.TextBox sccm_domain;
        private System.Windows.Forms.TextBox sccm_dbserver;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.Label label5;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.ToolTip tip_help;
    }
}

