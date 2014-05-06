using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public interface ILicenceHelper
    {
        OperationStatus IsLicencePassed(LicenceModel licence);
    }
}
