using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public interface ILicenceHelper
    {
        OperationStatus IsLicencePassed(LicenceModel licence);
    }
}