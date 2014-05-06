using System;
using System.Linq;
using System.Text;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper.Licence
{
    public class ReportLicence : ILicence
    {
        private static string passcodeFix = "(&$!7849 ";

        public OperationStatus CheckPasscode(string passCode)
        {
            var optStatus = new OperationStatus() { Status = true };
            string mypasscode = passcodeFix + DateTime.Today.ToString("MMdd");

            if (!passCode.Equals(mypasscode))
            {
                optStatus.Status = false;
                optStatus.Message = "Sorry!!! Wrong passcode, Try Again!!\n\n";
                optStatus.Message += " or Please contact slowhand @ Foreshow. \n Thanks you!!!";
            }

            return optStatus;
        }

        private string CalculateMD5Hash(string input, string append)
        {
            //http://blogs.msdn.com/b/csharpfaq/archive/2006/10/09/how-do-i-calculate-a-md5-hash-from-a-string_3f00_.aspx

            // step 1, calculate MD5 hash from input
            var md5 = System.Security.Cryptography.MD5.Create();
            byte[] inputBytes = System.Text.Encoding.ASCII.GetBytes(input);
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

        public LicenceModel GetLicenseKey(LicenceModel licence)
        {
            licence.LicenceKey = MD5HashKey(licence);

            return licence;
        }

        private string MD5HashKey(LicenceModel licence)
        {
            if (licence.IsNull()) return null;
            string mps = null;
            if (!licence.MPFileNames.IsNull())
            {
                mps = licence.MPFileNames.Aggregate<string, string>(null, (current, name) => current + (name.ToUpper() + ":"));
            }
            if (!mps.IsNull())
                mps += ":" + mps;
            var licenceString = licence.MPFileName.ToUpper()
                                    + mps
                                    + "!"
                                    + licence.ManagementGroup.ToUpper()
                                    + "@"
                                    + licence.Domain.ToUpper()
                                    + "@Reports";
            return CalculateMD5Hash(licenceString, "-");
        }

        public OperationStatus CheckLicenseKey(LicenceModel checkLicence)
        {
            var optStatus = new OperationStatus() { Status = false };
            if (checkLicence.IsNull()) return optStatus;
            if (MD5HashKey(checkLicence) == checkLicence.LicenceKey)
            {
                optStatus.Status = true;
                optStatus.Message = "Licence Key Passed";
            }
            else
            {
                optStatus.Message = "Serialno Wrong, Please Contact Foreshow with these info: \n"
                                                + "=====================================\n";

                optStatus.Message += ("Management Server: {0}\n"
                                     + "DB Server: {1}\n"
                                     + "Management Group: {2}\n"
                                     + "Domain: {3}\n"
                                     + "ManagementPack: {4}\n"
                                     + "Serial: {5}\n").FormatString(
                                         checkLicence.ManagementServer.Server
                                         , checkLicence.DBServer
                                         , checkLicence.ManagementGroup
                                         , checkLicence.Domain
                                         , checkLicence.MPFileName
                                         , checkLicence.LicenceKey);

                optStatus.Message += ("=====================================\n");
            }
            return optStatus;
        }
    }
}