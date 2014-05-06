using System;
using System.Security.Cryptography;
using System.Text;
using Microsoft.EnterpriseManagement;

namespace Foreshow.Reports.ACS.FILES.Install
{
    partial class Form1
    {
        #region [Check]

        private string CalculateMD5Hash(string input)
        {
            //http://blogs.msdn.com/b/csharpfaq/archive/2006/10/09/how-do-i-calculate-a-md5-hash-from-a-string_3f00_.aspx

            // step 1, calculate MD5 hash from input
            MD5 md5 = System.Security.Cryptography.MD5.Create();
            byte[] inputBytes = System.Text.Encoding.ASCII.GetBytes(input);
            byte[] hash = md5.ComputeHash(inputBytes);

            // step 2, convert byte array to hex string
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < hash.Length; i++)
            {
                if ((i % 2) == 0 && sb.Length > 0) sb.Append("-");
                sb.Append(hash[i].ToString("X2"));
            }
            return sb.ToString();
        }

        private void Checkserial()
        {
            if (_error) return;
            string mgname = getMGName();
            if (mgname.Length > 0)
            {
                string domainName = System.Net.NetworkInformation.IPGlobalProperties.GetIPGlobalProperties().DomainName;

                string thismp = String.Empty;

                foreach (string t in thismps)
                {
                    if (thismp.Length > 1) thismp += ":";
                    thismp += t;
                }

                string thiskey = CalculateMD5Hash(thismp.ToUpper() + "!" + mgname.ToUpper() + "@" + domainName.ToUpper() + "@Reports");

                if (thiskey == serialno.Text)
                    _serialpass = true;
                else
                {
                    _serialpass = false;
                    myLogger.Add("Serialno Wrong, Please Contact Foreshow with these info: ");
                    myLogger.Add("=====================================");
                    myLogger.Add("Management Server: " + mgServer.Text);
                    myLogger.Add("DB Server: " + DBServer.Text);
                    myLogger.Add("Management Group: " + mgname);
                    myLogger.Add("Domain: " + domainName);
                    myLogger.Add("Serial: " + serialno.Text);
                    myLogger.Add("=====================================");
                }
            }
        }

        #region [getManagementNAME]

        private string getMGName()
        {
            try
            {
                statusmsg.Text = "Connecting to Management Group....";
                myLogger.Add("Connecting to Management Group...." + mgServer.Text);
                ManagementGroup mg = new ManagementGroup(mgServer.Text);
                return mg.Name;
            }
            catch (Exception sde)
            {
                if (sde.InnerException != null)
                {
                    _errmsg += "Connect to ManagementGroup Failed.\n\n" + sde.InnerException.Message;
                    myLogger.Add("Connect to ManagementGroup Failed.\n\n" + sde.InnerException.Message);
                }
                else
                {
                    _errmsg += "Connect to ManagementGroup Failed.\n\n" + sde.Message;
                    myLogger.Add("Connect to ManagementGroup Failed.\n\n" + sde.Message);
                }

                //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                _error = true;
            }
            return "";
        }

        #endregion [getManagementNAME]

        #endregion [Check]
    }
}