using Foreshow.Reports.Helper.Licence;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public class LicenceHelper : ILicenceHelper
    {
        public OperationStatus IsLicencePassed(LicenceModel checklicence)
        {
            var optStatus = new OperationStatus() { Status = false };
            checklicence.Domain = System.Net.NetworkInformation.IPGlobalProperties.GetIPGlobalProperties().DomainName;
            if (checklicence.ManagementServer.IsNotNull())
            {
                IMPHelper mpHelper = new MpHelper(checklicence.ManagementServer);
                var getMpName = mpHelper.GetManagementGroupname();
                if (getMpName.Status)
                {
                    checklicence.ManagementGroup = (string)getMpName.OperationID;
                }
                else
                {
                    return getMpName;
                }

            }

            ILicence reportLicence = new ReportLicence();
            var isLicencePassed = reportLicence.CheckLicenseKey(checklicence);
            return isLicencePassed;
        }
    }
}