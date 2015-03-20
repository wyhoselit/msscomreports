using System;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Windows.Forms;
using Foreshow.Reports.Helper;
using Foreshow.Reports.Helper.Licence;
using Foreshow.Reports.Helper.Model;

namespace FSSCOMReportKeyGen
{
    public partial class FSCOMReportKeyGen : Form
    {
        private readonly ILicence _licenceHelper = new ReportLicence();
        private LicenceModel licence = new LicenceModel();

        public FSCOMReportKeyGen()
        {
            licence.IsPassed = false;
            licence.TryAgain = true;

            InitializeComponent();
            this.Text += " ( v: " + this.GetType().Assembly.GetName().Version.ToString() + ")";
        }

        private void btn_Generate_Click(object sender, EventArgs e)
        {
            if (report_type.SelectedIndex == 0)
            {
                licence.Domain = scom_domain.Text;
                licence.MPFileName = mpname.Text;
                licence.ManagementGroup = MSGroup.Text;
            }
            else
            {
                licence.Domain = sccm_domain.Text;
                licence.MPFileName = sccm_report.Text;
                licence.ManagementGroup = sccm_dbserver.Text;
            }

            FSKeyGen.Text = MD5HashKey(licence);

            FSKeyGen.SelectAll();
            btn_Copy.Enabled = true;
            Clipboard.SetText(FSKeyGen.Text);
            MessageBox.Show("Already Paste in Clipboard...");
        }

        #region CopyFromReportLicence

        private string MD5HashKey(LicenceModel licence)
        {
            if (licence.IsNull()) return null;
            string mps = null;
            if (licence.MPFileNames.IsNotNull())
            {
                mps = licence.MPFileNames.Aggregate<string, string>(null, (current, name) => current + (name.ToUpper() + ":"));
            }
            if (!mps.IsNull())
                mps += ":" + mps;
            if (licence.ManagementGroup.IsNotNull())
            {
                mps += "!{0}".FormatString(licence.ManagementGroup.ToUpper());
            }
            else
            {
                mps += "!{0}".FormatString(licence.DBServer.ToUpper());
            }
            var licenceString = licence.MPFileName.ToUpper()
                                    + mps
                                    + "@"
                                    + licence.Domain.ToUpper()
                                    + "@Reports";
            return CalculateMD5Hash(licenceString, "-");
        }

        private string CalculateMD5Hash(string input, string append)
        {
            //http://blogs.msdn.com/b/csharpfaq/archive/2006/10/09/how-do-i-calculate-a-md5-hash-from-a-string_3f00_.aspx

            // step 1, calculate MD5 hash from input
            MD5 md5 = MD5.Create();
            byte[] inputBytes = Encoding.ASCII.GetBytes(input);
            byte[] hash = md5.ComputeHash(inputBytes);

            // step 2, convert byte array to hex string
            var sb = new StringBuilder();
            for (int i = 0; i < hash.Length; i++)
            {
                if ((i % 2) == 0 && sb.Length > 0) sb.Append(append);
                sb.Append(hash[i].ToString("X2"));
            }
            return sb.ToString();
        }

        #endregion CopyFromReportLicence

        private void Checkpasscode()
        {
            var passcodeDialog = new Form_GetPasscode();

            // Show testDialog as a modal dialog and determine if DialogResult = OK.
            if (passcodeDialog.ShowDialog(this) == DialogResult.OK)
            {
                var isPassed = _licenceHelper.CheckPasscode(passcodeDialog.passcode);
                if (isPassed.Status)
                {
                    licence.IsPassed = isPassed.Status;
                }
                else
                {
                    MessageBox.Show(isPassed.Message);
                }
            }
            else
            {
                MessageBox.Show("Please contact slowhand @ Foreshow. \n Thanks you!!!");

                licence.TryAgain = false;

                // this.txtResult.Text = "Cancelled";
            }
            passcodeDialog.Dispose();
        }

        private void FSKeyGen_OnClick(object sender, MouseEventArgs e)
        {
            FSKeyGen.SelectAll();
            Clipboard.SetText(FSKeyGen.Text);
            MessageBox.Show("Already Paste in Clipboard...");
        }

        private void FSKeyGen_OnClick(object sender, EventArgs e)
        {
            FSKeyGen.SelectAll();
            Clipboard.SetText(FSKeyGen.Text);
            MessageBox.Show("Already Paste in Clipboard...");
        }

        private void FSSCOMReportKeyGen_Load(object sender, EventArgs e)
        {
            do
            {
                Checkpasscode();
                if (!licence.TryAgain) Application.Exit();
            } while (!licence.IsPassed && licence.TryAgain);
        }

        private bool checkDataInput()
        {
            switch (report_type.SelectedIndex)
            {
                case 0:
                    return !MSGroup.Text.IsEmpty() && !mpname.Text.IsEmpty();
                case 1:
                    return !sccm_dbserver.Text.IsEmpty() && !sccm_report.Text.IsEmpty();
            }
            return false;
        }

        private void InputData_KeyDown(object sender, KeyEventArgs e)
        {
            if (checkDataInput())
            {
                btn_Generate.Enabled = true;

                if (e.KeyData == Keys.Enter)
                {
                    this.btn_Generate_Click("", new EventArgs());
                }
            }
            else
                btn_Generate.Enabled = false;
        }

        private void InputData_TextChanged(object sender, EventArgs e)
        {
            btn_Generate.Enabled = checkDataInput();
        }


        //private void MSGroup_KeyDown(object sender, EventArgs e)
        //{
        //    btn_Generate.Enabled = checkDataInput();
        //}
    }
}