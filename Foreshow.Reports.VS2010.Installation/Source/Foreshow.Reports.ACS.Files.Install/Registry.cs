using System;

using Microsoft.Win32;

namespace Foreshow.Reports.ACS.FILES.Install
{
    partial class Form1
    {
        /**
         * RegistryRead function

            * input: the key name (string)
            * output: value of the key (string
         *

         */

        public string RegistryRead(RegistryKey rk, string subKey, string KeyName)
        {
            // Opening the registry key

            //RegistryKey rk = Registry.LocalMachine;
            // Open a subKey as read-only

            RegistryKey sk1 = rk.OpenSubKey(subKey);
            // If the RegistrySubKey doesn't exist -> (null)

            if (sk1 == null)
            {
                return null;
            }
            else
            {
                try
                {
                    // If the RegistryKey exists I get its value

                    // or null is returned.

                    return (string)sk1.GetValue(KeyName.ToUpper());
                }
                catch (Exception e)
                {
                    // AAAAAAAAAAARGH, an error!
                    myLogger.Add("------------------------------------------------");
                    myLogger.Add("Reading registry Fail: " + KeyName.ToUpper());
                    myLogger.Add(e.Message);
                    myLogger.Add("------------------------------------------------");

                    return null;
                }
            }
        }
    }
}