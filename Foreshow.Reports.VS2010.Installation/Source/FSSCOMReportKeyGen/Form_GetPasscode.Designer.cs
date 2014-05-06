namespace FSSCOMReportKeyGen
{
    partial class Form_GetPasscode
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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(Form_GetPasscode));
            this.button_ok = new System.Windows.Forms.Button();
            this.button_Exit = new System.Windows.Forms.Button();
            this.userpasscode = new System.Windows.Forms.MaskedTextBox();
            this.SuspendLayout();
            // 
            // button_ok
            // 
            this.button_ok.DialogResult = System.Windows.Forms.DialogResult.OK;
            this.button_ok.Enabled = false;
            this.button_ok.Location = new System.Drawing.Point(29, 69);
            this.button_ok.Name = "button_ok";
            this.button_ok.Size = new System.Drawing.Size(75, 23);
            this.button_ok.TabIndex = 1;
            this.button_ok.Text = "OK";
            this.button_ok.UseVisualStyleBackColor = true;
            this.button_ok.Click += new System.EventHandler(this.button_ok_Click);
            // 
            // button_Exit
            // 
            this.button_Exit.DialogResult = System.Windows.Forms.DialogResult.Cancel;
            this.button_Exit.Location = new System.Drawing.Point(133, 69);
            this.button_Exit.Name = "button_Exit";
            this.button_Exit.Size = new System.Drawing.Size(75, 23);
            this.button_Exit.TabIndex = 2;
            this.button_Exit.Text = "Exit";
            this.button_Exit.UseVisualStyleBackColor = true;
            this.button_Exit.Click += new System.EventHandler(this.button_Exit_Click);
            // 
            // userpasscode
            // 
            this.userpasscode.Location = new System.Drawing.Point(29, 31);
            this.userpasscode.Name = "userpasscode";
            this.userpasscode.Size = new System.Drawing.Size(179, 22);
            this.userpasscode.TabIndex = 0;
            this.userpasscode.MouseClick += new System.Windows.Forms.MouseEventHandler(this.userpasscode_MouseClick);
            this.userpasscode.KeyDown += new System.Windows.Forms.KeyEventHandler(this.userpasscode_KeyDown);
            this.userpasscode.KeyUp += new System.Windows.Forms.KeyEventHandler(this.userpasscode_KeyDown);
            // 
            // Form_GetPasscode
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 12F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(292, 112);
            this.Controls.Add(this.userpasscode);
            this.Controls.Add(this.button_Exit);
            this.Controls.Add(this.button_ok);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "Form_GetPasscode";
            this.Text = "Enter Passcode";
            this.Load += new System.EventHandler(this.Form_GetPasscode_Load);
            this.Enter += new System.EventHandler(this.Form_GetPasscode_Enter);
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.Button button_ok;
        private System.Windows.Forms.Button button_Exit;
        private System.Windows.Forms.MaskedTextBox userpasscode;
    }
}