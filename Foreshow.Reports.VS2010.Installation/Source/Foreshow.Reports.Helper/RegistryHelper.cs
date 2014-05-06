using System;
using Foreshow.Reports.Helper.Model;
using Microsoft.Win32;

namespace Foreshow.Reports.Helper
{
    public class RegistryHelper : IRegistryHelper
    {
        /**
         * RegistryRead function

            * input: the key name (string)
            * output: value of the key (string
         *

         */

        public OperationStatus RegistryRead(RegistryKey rk, string subKey, string keyName)
        {
            var optStatus = new OperationStatus() { Status = true };

            // Open a subKey as read-only
            try
            {
                var rkSubKey = rk.OpenSubKey(subKey);
                // If the RegistrySubKey doesn't exist -> (null)

                if (rkSubKey.IsNull())
                {
                    optStatus.Status = false;
                    return optStatus;
                }
                else
                {
                    // If the RegistryKey exists I get its value
                    if (rkSubKey.GetValue(keyName.ToUpper()).IsNull())
                    {
                        // or null is returned.
                        optStatus.Status = false;
                        optStatus.Message = "{0} Key is null".FormatString(keyName.ToUpper());
                    }
                    else
                    {
                        optStatus.OperationID = (string)rkSubKey.GetValue(keyName.ToUpper());
                    }

                    return optStatus;
                }
            }
            catch (Exception e)
            {
                return OperationStatus.CreateFromException(
                    "Reading registry Fail: {0}".FormatString(keyName.ToUpper())
                    , e);
            }
        }
    }
}