using System;
using System.Windows.Forms;

namespace FSSCOMReportKeyGen
{
    public partial class Form_GetPasscode : Form
    {
        public string passcode = "Enter Passcode";

        public Form_GetPasscode()
        {
            InitializeComponent();
            userpasscode.Focus();
        }

        private void button_ok_Click(object sender, System.EventArgs e)
        {
            passcode = userpasscode.Text;
            this.DialogResult = DialogResult.OK;
            this.Close();
        }

        private void button_Exit_Click(object sender, System.EventArgs e)
        {
            this.DialogResult = DialogResult.Cancel;
            Close();
        }

        private void userpasscode_MouseClick(object sender, MouseEventArgs e)
        {
            userpasscode.Text = "";
            userpasscode.PasswordChar = '*';
        }

        private void userpasscode_KeyDown(object sender, KeyEventArgs e)
        {
            userpasscode.PasswordChar = '*';

            if (userpasscode.Text.Length > 0)
            {
                button_ok.Enabled = true;
                if (e.KeyData == Keys.Enter)
                {
                    this.button_ok_Click("", new EventArgs());
                    //button_ok.Click += new System.EventHandler(this.button_ok);
                }
            }
            if (e.KeyData == Keys.Escape)
            {
                Close();
            }
        }

        private void Form_GetPasscode_Enter(object sender, System.EventArgs e)
        {
            passcode = userpasscode.Text;
            Close();
        }

        private void Form_GetPasscode_Load(object sender, EventArgs e)
        {
        }
    }
}