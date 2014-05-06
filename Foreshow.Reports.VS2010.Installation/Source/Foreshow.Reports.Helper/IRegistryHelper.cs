using Foreshow.Reports.Helper.Model;
using Microsoft.Win32;

namespace Foreshow.Reports.Helper
{
    public interface IRegistryHelper
    {
        OperationStatus RegistryRead(RegistryKey rk, string subKey, string keyName);
    }
}