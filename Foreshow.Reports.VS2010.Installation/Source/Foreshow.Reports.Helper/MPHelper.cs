using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Reflection;
using Foreshow.Reports.Helper.Model;
using Microsoft.EnterpriseManagement;
using Microsoft.EnterpriseManagement.Common;
using Microsoft.EnterpriseManagement.Configuration;

namespace Foreshow.Reports.Helper
{
    public class MpHelper : IMPHelper
    {
        private readonly ManagementGroup _managementGroup;
        private OperationStatus _mpHelperStatus;

        public MpHelper(ManagementServer managementServer)
        {
            try
            {
                if (managementServer.Username.IsNull() || String.IsNullOrEmpty(managementServer.Username))
                {
                    _managementGroup = new ManagementGroup(managementServer.Server);
                }
                else
                {
                    var mgConnectionSetting = new ManagementGroupConnectionSettings(managementServer.Server)
                    {
                        Domain = managementServer.Domain,
                        UserName = managementServer.Username,
                        Password = managementServer.Password
                    };
                    _managementGroup = new ManagementGroup(mgConnectionSetting);
                }
            }
            catch (Exception ex)
            {
                _mpHelperStatus = OperationStatus.CreateFromException("Initialize Management Group Error", ex);
            }
        }

        public MpHelper(ManagementGroupConnectionSettings managementGroupConnection)
        {
            _managementGroup = new ManagementGroup(managementGroupConnection);
        }

        public MpHelper(string managementServer)
        {
            _managementGroup =
                new ManagementGroup(managementServer);
        }

        public OperationStatus GetManagementGroupname()
        {
            var optStatus = new OperationStatus() { Status = true };
            try
            {
                optStatus.OperationID = _managementGroup.Name;
                return optStatus;
            }
            catch (ServerDisconnectedException sde)
            {
                return OperationStatus.CreateFromException("Connection Failed.", sde);

                // Call custom method to prompt the user for credentials if needed.
            }
            catch (ServiceNotRunningException snr)
            {
                return OperationStatus.CreateFromException("Management SDK Service not Running.", snr);
            }
            catch (Exception ex)
            {
                if (_managementGroup.IsNull()) return _mpHelperStatus;
                return OperationStatus.CreateFromException("Connect to Management Server Failed.", ex);
            }
        }

        public OperationStatus ImportMPFolder(string mpFolder)
        {
            var optStatus = new OperationStatus() { Status = true };
            try
            {
                if (!Directory.Exists(mpFolder))
                {
                    optStatus.Status = false;
                    optStatus.Message = "{0} dost not exist.".FormatString(mpFolder);
                    return optStatus;
                }

                return optStatus;
            }
            catch (Exception ex)
            {
                return OperationStatus.CreateFromException("Import Management Failed.", ex);
            }
        }

        public IList<ManagementPack> FindManagementPack(string mpName)
        {
            var query = "Name='{0}'".FormatString(mpName);
            var mpCriteria = new ManagementPackCriteria(query);
            var mpCollection = _managementGroup.ManagementPacks.GetManagementPacks(mpCriteria);
            return mpCollection;
        }

        public OperationStatus ImportMPFile(string mpFilePath)
        {
            var optStatus = new OperationStatus() { Status = true };
            try
            {
                //http://msdn.microsoft.com/en-us/library/bb423593.aspx
                //http://msdn.microsoft.com/en-us/library/bb437626.aspx
                //http://msdn.microsoft.com/en-us/library/bb437623.aspx
                // How to Import a New Management Pack
                // Create a Management Pack store to indicate one or more directories where
                // referenced Management Packs are stored.

                //  Stream readmp = Assembly.GetExecutingAssembly().GetManifestResourceStream(thismp);

                // ManagementPack mp = new ManagementPack(new StreamReader(thismp,false), mpStore);
                if (!File.Exists(mpFilePath))
                {
                    optStatus.Status = false;
                    optStatus.Message = "{0} File does not exist.".FormatString(mpFilePath);
                    return optStatus;
                }

                var managementPack = new ManagementPack(mpFilePath);
                optStatus.Traces.Add("Check Current installed MP.");
                var currentMP = FindManagementPack(managementPack.Name);
                if (currentMP.Count > 0)
                {
                    var currentVersion = currentMP.First().Version.ToString();
                    optStatus.Traces.Add("Found: {0}".FormatString(currentMP));
                    optStatus.Message += "Imported current MP Version: {0}\n".FormatString(currentVersion);
                    if (currentVersion == managementPack.Version.ToString())
                    {
                        optStatus.Traces.Add("Same version installed. no need to install.");
                        optStatus.Message += "{0} is Installed.\n".FormatString(managementPack.DisplayName);
                    }
                    else
                    {
                        optStatus.Traces.Add("Version difference. and import again.");
                        optStatus.Message += "MP Version Difference: Installed version-{0} vs this version- {1} ".FormatString(currentVersion, managementPack.Version.ToString());

                        _managementGroup.ManagementPacks.ImportManagementPack(managementPack);
                    }
                }
                else
                {
                    optStatus.Traces.Add("New version. import it.");
                    optStatus.Message += "{0} not found on Server, install {1}.\n".FormatString(managementPack.DisplayName, managementPack.Version.ToString());
                    _managementGroup.ManagementPacks.ImportManagementPack(managementPack);
                }
                optStatus.DebugPrint();
                return optStatus;
            }
            catch (Exception ex)
            {
                if (_managementGroup.IsNull()) return _mpHelperStatus;
                return OperationStatus.CreateFromException("Import MP File path Fail.", ex);
            }
        }

        public OperationStatus ImportAssemblyMP(Assembly assembly)
        {
            var optStatus = new OperationStatus() { Status = true };
            try
            {
                //http://goo.gl/DE3lR
                //http://www.dotblogs.com.tw/puma/archive/2008/10/28/5813.aspx

                //http://edndoc.esri.com/arcobjects/9.1/ArcGISDevHelp/DevelopmentEnvs/DotNet/WorkingWithResources.htm
                //http://stackoverflow.com/questions/96317/how-do-you-get-the-root-namespace-of-an-assembly

                var resourceNamespace = assembly.GetName().Name + ".Resources.";
                optStatus.Traces.Add("Assembly namespace: {0}".FormatString(assembly.GetName().Name));
                string[] resourceNames = assembly.GetManifestResourceNames();

                var mpTmpDirectory = Environment.GetEnvironmentVariable("TEMP") ?? @"C:\TEMP";

                Debug.Assert(mpTmpDirectory != null, "mpTmpDirectory != null");
                if (!Directory.Exists(mpTmpDirectory)) Directory.CreateDirectory(mpTmpDirectory);

                foreach (var resourceName in resourceNames)
                {
                    if (resourceName.Match(".mp"))
                    {
                        optStatus.Traces.Add("MP Found: {0}".FormatString(resourceName));
                        var mpFileName = "".Random(10) + ".mp"; //resourceName.Replace(resourceNamespace, "");
                        var mpPath = mpTmpDirectory.PathCombine(mpFileName);
                        using (Stream inputStream = assembly.GetManifestResourceStream(resourceName))
                        {
                            using (Stream outputFile = File.Create(mpPath))
                            {
                                new CommonHelper().CopyStream(inputStream, outputFile);
                            }
                            optStatus.Traces.Add("Try to Import MP.");
                            optStatus.DebugPrint();
                            optStatus = ImportMPFile(mpPath);
                        }
                        //Clean mp Delete MP
                        File.Delete(mpPath);
                        if (!optStatus.Status) return optStatus;
                    }
                    else
                    {
                        Debug.WriteLine("ResourceName: {0}".FormatString(resourceName));
                    }
                }
                optStatus.Message += "\r\n Check Windows Operation Manager Event with 31568(OK), 31567(Error)";
                optStatus.Message += "\r\n or 31500-31600... import Report MP Event.\n";
                return optStatus;
            }
            catch (Exception ex)
            {
                return OperationStatus.CreateFromException("Import Management Failed.", ex);
            }
        }

        public OperationStatus UninstallMP(string mpName)
        {
            try
            {
                var optStatus = new OperationStatus() { Status = true };
                var currentMP = FindManagementPack(mpName);
                if (currentMP.Count == 0)
                {
                    optStatus.Message = "{0} Not Installed. no need to Remove.".FormatString(mpName);
                }
                else
                {
                    _managementGroup.ManagementPacks.UninstallManagementPack(currentMP.First());
                    optStatus.Message = "{0} have been uninstall".FormatString(currentMP.First().DisplayName);
                }
                return optStatus;
            }
            catch (Exception ex)
            {
                if (_managementGroup.IsNull()) return _mpHelperStatus;
                return OperationStatus.CreateFromException("Remove Management Pack Error", ex);
            }
        }
    }
}