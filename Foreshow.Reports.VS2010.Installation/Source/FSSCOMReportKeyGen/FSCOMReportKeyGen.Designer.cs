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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(FSCOMReportKeyGen));
            this.MSInfo = new System.Windows.Forms.GroupBox();
            this.mpname = new System.Windows.Forms.ComboBox();
            this.FSKeyGen = new System.Windows.Forms.RichTextBox();
            this.btn_Copy = new System.Windows.Forms.Button();
            this.btn_Generate = new System.Windows.Forms.Button();
            this.txt_domain = new System.Windows.Forms.TextBox();
            this.MSGroup = new System.Windows.Forms.TextBox();
            this.label3 = new System.Windows.Forms.Label();
            this.label2 = new System.Windows.Forms.Label();
            this.label1 = new System.Windows.Forms.Label();
            this.MSInfo.SuspendLayout();
            this.SuspendLayout();
            // 
            // MSInfo
            // 
            this.MSInfo.AutoSize = true;
            this.MSInfo.Controls.Add(this.mpname);
            this.MSInfo.Controls.Add(this.FSKeyGen);
            this.MSInfo.Controls.Add(this.btn_Copy);
            this.MSInfo.Controls.Add(this.btn_Generate);
            this.MSInfo.Controls.Add(this.txt_domain);
            this.MSInfo.Controls.Add(this.MSGroup);
            this.MSInfo.Controls.Add(this.label3);
            this.MSInfo.Controls.Add(this.label2);
            this.MSInfo.Controls.Add(this.label1);
            this.MSInfo.Location = new System.Drawing.Point(2, 12);
            this.MSInfo.Name = "MSInfo";
            this.MSInfo.Size = new System.Drawing.Size(531, 272);
            this.MSInfo.TabIndex = 1000;
            this.MSInfo.TabStop = false;
            this.MSInfo.Text = "MS Information";
            // 
            // mpname
            // 
            this.mpname.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.mpname.FormattingEnabled = true;
            this.mpname.Items.AddRange(new object[] {
            "Foreshow.Reports.ACS.mp",
            "Foreshow.Reports.System.Resource.Usage.mp",
            "Foreshow.Reports.System.Resource.Performance.mp",
            "Foreshow.Reports.System.Performance.TrendComparation.mp",
            "Foreshow.Reports.System.Event.mp",
            "Foreshow.Reports.SQL.Resource.mp",
            "Foreshow.Reports.Unix.Resource.Usage.mp"});
            this.mpname.Location = new System.Drawing.Point(123, 82);
            this.mpname.Name = "mpname";
            this.mpname.Size = new System.Drawing.Size(381, 21);
            this.mpname.TabIndex = 3;
            this.mpname.SelectedIndexChanged += new System.EventHandler(this.MSGroup_KeyDown);
            this.mpname.SelectionChangeCommitted += new System.EventHandler(this.MSGroup_KeyDown);
            this.mpname.TextUpdate += new System.EventHandler(this.MSGroup_KeyDown);
            this.mpname.DropDownClosed += new System.EventHandler(this.MSGroup_KeyDown);
            this.mpname.KeyDown += new System.Windows.Forms.KeyEventHandler(this.MSGroup_KeyDown);
            // 
            // FSKeyGen
            // 
            this.FSKeyGen.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.FSKeyGen.Location = new System.Drawing.Point(6, 138);
            this.FSKeyGen.Name = "FSKeyGen";
            this.FSKeyGen.ReadOnly = true;
            this.FSKeyGen.Size = new System.Drawing.Size(515, 84);
            this.FSKeyGen.TabIndex = 100;
            this.FSKeyGen.Text = "";
            this.FSKeyGen.MouseDown += new System.Windows.Forms.MouseEventHandler(this.FSKeyGen_OnClick);
            // 
            // btn_Copy
            // 
            this.btn_Copy.Enabled = false;
            this.btn_Copy.Location = new System.Drawing.Point(223, 228);
            this.btn_Copy.Name = "btn_Copy";
            this.btn_Copy.Size = new System.Drawing.Size(75, 25);
            this.btn_Copy.TabIndex = 5;
            this.btn_Copy.Text = "Copy";
            this.btn_Copy.UseVisualStyleBackColor = true;
            this.btn_Copy.Click += new System.EventHandler(this.FSKeyGen_OnClick);
            // 
            // btn_Generate
            // 
            this.btn_Generate.Enabled = false;
            this.btn_Generate.Location = new System.Drawing.Point(223, 110);
            this.btn_Generate.Name = "btn_Generate";
            this.btn_Generate.Size = new System.Drawing.Size(75, 25);
            this.btn_Generate.TabIndex = 4;
            this.btn_Generate.Text = "Key Gen";
            this.btn_Generate.UseVisualStyleBackColor = true;
            this.btn_Generate.Click += new System.EventHandler(this.btn_Generate_Click);
            // 
            // txt_domain
            // 
            this.txt_domain.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.txt_domain.Location = new System.Drawing.Point(123, 50);
            this.txt_domain.Name = "txt_domain";
            this.txt_domain.Size = new System.Drawing.Size(381, 20);
            this.txt_domain.TabIndex = 2;
            this.txt_domain.KeyDown += new System.Windows.Forms.KeyEventHandler(this.MSGroup_KeyDown);
            this.txt_domain.KeyUp += new System.Windows.Forms.KeyEventHandler(this.MSGroup_KeyDown);
            // 
            // MSGroup
            // 
            this.MSGroup.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Left | System.Windows.Forms.AnchorStyles.Right)));
            this.MSGroup.Location = new System.Drawing.Point(123, 21);
            this.MSGroup.Name = "MSGroup";
            this.MSGroup.Size = new System.Drawing.Size(381, 20);
            this.MSGroup.TabIndex = 1;
            this.MSGroup.KeyDown += new System.Windows.Forms.KeyEventHandler(this.MSGroup_KeyDown);
            this.MSGroup.KeyUp += new System.Windows.Forms.KeyEventHandler(this.MSGroup_KeyDown);
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Location = new System.Drawing.Point(6, 85);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(78, 13);
            this.label3.TabIndex = 0;
            this.label3.Text = "MP/FileName: ";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Location = new System.Drawing.Point(6, 53);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(49, 13);
            this.label2.TabIndex = 0;
            this.label2.Text = "Domain: ";
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Location = new System.Drawing.Point(7, 24);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(113, 13);
            this.label1.TabIndex = 0;
            this.label1.Text = "MS Group/DB server: ";
            // 
            // FSCOMReportKeyGen
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(542, 288);
            this.Controls.Add(this.MSInfo);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "FSCOMReportKeyGen";
            this.Text = "FS Report KeyGen";
            this.Load += new System.EventHandler(this.FSSCOMReportKeyGen_Load);
            this.MSInfo.ResumeLayout(false);
            this.MSInfo.PerformLayout();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.GroupBox MSInfo;
        private System.Windows.Forms.TextBox MSGroup;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.RichTextBox FSKeyGen;
        private System.Windows.Forms.Button btn_Generate;
        private System.Windows.Forms.Button btn_Copy;
        private System.Windows.Forms.TextBox txt_domain;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.ComboBox mpname;
        private System.Windows.Forms.Label label3;
    }
}

