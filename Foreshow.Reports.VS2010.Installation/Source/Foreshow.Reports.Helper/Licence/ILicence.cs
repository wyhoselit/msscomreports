using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper.Licence
{
    public interface ILicence
    {
        OperationStatus CheckPasscode(string passCode);

        OperationStatus CheckLicenseKey(LicenceModel checkLicence);
    }
}