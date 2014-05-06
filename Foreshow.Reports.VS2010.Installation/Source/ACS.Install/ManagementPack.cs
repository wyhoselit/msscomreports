using System;
using System.Collections.ObjectModel;
using System.IO;
using System.Reflection;
using System.Text;
using System.Windows.Forms;
using Microsoft.EnterpriseManagement;
using Microsoft.EnterpriseManagement.Configuration;

namespace Foreshow.Reports.Install
{
    partial class Form1
    {
        #region [Import MP]

        private void importMPs(string importthis)
        {
            if (!_serialpass)
            {
                _error = true;
                return;
            }
            if (_error) return;
            if (mgServer.Text.Length == 0)
            {
                statusmsg.Text = "No Management Group Information";
                myLogger.Add("No Management Group Information");
                return;
            }

            statusmsg.Text = "Import MP";
            myLogger.Add("Start Import MP ");

            try
            {
                statusmsg.Text = "Connecting to Management Group....";
                myLogger.Add("Connecting to Management Group...." + mgServer.Text);
                ManagementGroup mg = new ManagementGroup(mgServer.Text);
                ImportResourceMP(mg, importthis);
                // ImportMP(mg, "FISC.Reports.ACS.Domain.xml");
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
                return;
            }
        }

        private void ImportMP(ManagementGroup mg, string mpFile)
        {
            if (!_serialpass)
            {
                _error = true;
                return;
            }
            if (_error) return;
            try
            {
                string mpDir = Application.StartupPath + @"\MP\";

                if (!Directory.Exists(mpDir))
                {
                    mpDir = Application.StartupPath + @"\";

                    myLogger.Add("No MP Directory in " + mpDir);
                    statusmsg.Text = "No MP Directory in " + mpDir;
                    return;
                }
                //string[] mpList = Directory.GetFiles(mpDir, "*.mp");
                //mpList += Directory.GetFiles(mpDir, "*.xml");

                if (File.Exists(mpDir + mpFile))
                {
                    ManagementPack mp = new ManagementPack(mpDir + mpFile);
                    myLogger.Add("Import " + mp.DisplayName + "Version: " + mp.Version.ToString());

                    statusmsg.Text = "Import " + mp.DisplayName;

                    //Check Server MP version
                    string query = "Name='" + mp.Name + "'";
                    ManagementPackCriteria mpCriteria = new ManagementPackCriteria(query);
                    ReadOnlyCollection<ManagementPack> mpCollection = mg.GetManagementPacks(mpCriteria);

                    if (mpCollection.Count == 0)
                    {
                        myLogger.Add(mp.DisplayName + " not found on Server");

                        mg.ImportManagementPack(mp);
                        statusmsg.Text = mp.DisplayName + " 쨢쫤맷";
                        myLogger.Add(mp.DisplayName + " 쨢쫤맷");
                    }
                    else
                    {
                        myLogger.Add("Imported MP Current Version: " + mpCollection[0].Version.ToString());

                        if (mpCollection[0].Version.ToString() != mp.Version.ToString())
                        {
                            myLogger.Add(mp.DisplayName + " Version Different, reimport MP");
                            mg.ImportManagementPack(mp);
                        }
                        myLogger.Add(mp.DisplayName + " 쨢쫤맷");
                        statusmsg.Text = mp.DisplayName + " 쨢쫤맷";
                    }
                    File.Delete(mpDir + mpFile);
                }
            }
            catch (Exception mpe)
            {
                if (mpe.InnerException != null)
                {
                    _errmsg += "Import MP Failed\n\n" + mpe.InnerException.Message;
                    //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    myLogger.Add("Import MP Failed\n\n" + mpe.InnerException.Message);
                }
                else
                {
                    _errmsg += "Import MP Failed\n\n" + mpe.Message;
                    //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    myLogger.Add("Import MP Failed\n\n" + mpe.Message);
                }

                _error = true;
                return;
            }
        }

        public static void CopyStream(Stream input, Stream output)
        {
            //http://stackoverflow.com/questions/864140/write-file-from-assembly-resource-stream-to-disk

            // Insert null checking here for production
            byte[] buffer = new byte[8192];

            int bytesRead;
            while ((bytesRead = input.Read(buffer, 0, buffer.Length)) > 0)
            {
                output.Write(buffer, 0, bytesRead);
            }
        }

        /// <summary>
        /// Generates a random string with the given length
        /// </summary>
        /// <param name="size">Size of the string</param>
        /// <param name="lowerCase">If true, generate lowercase string</param>
        /// <returns>Random string</returns>
        private string RandomString(int size, bool lowerCase)
        {
            StringBuilder builder = new StringBuilder();
            Random random = new Random();
            char ch;
            for (int i = 0; i < size; i++)
            {
                ch = Convert.ToChar(Convert.ToInt32(Math.Floor(26 * random.NextDouble() + 65)));
                builder.Append(ch);
            }
            if (lowerCase)
                return builder.ToString().ToLower();
            return builder.ToString();
        }

        private void ImportResourceMP(ManagementGroup mg, string mpfile)
        {
            if (!_serialpass)
            {
                _error = true;
                return;
            }
            if (_error) return;
            try
            {
                //http://goo.gl/DE3lR
                //http://www.dotblogs.com.tw/puma/archive/2008/10/28/5813.aspx

                //http://edndoc.esri.com/arcobjects/9.1/ArcGISDevHelp/DevelopmentEnvs/DotNet/WorkingWithResources.htm
                //http://stackoverflow.com/questions/96317/how-do-you-get-the-root-namespace-of-an-assembly

                string resourcesFolderName = "Resources";
                string manifestResourceName = this.GetType().Namespace
                                                                            + "." + resourcesFolderName
                                                                            + "." + mpfile;

                Assembly asm = Assembly.GetExecutingAssembly();

                //string mpDir = Application.StartupPath + @"\MP\";
                //string mpDir = Path.GetTempPath() + @"\MP\";
                string mpDir = System.Environment.GetEnvironmentVariable("TEMP") + @"\" + RandomString(5, true) + @"\";

                if (!Directory.Exists(mpDir))
                {
                    Directory.CreateDirectory(mpDir);
                }
                Stream thismp = asm.GetManifestResourceStream(manifestResourceName);
                string thismpfile = RandomString(20, true) + ".mp";
                //string thismpfile = mpfile;

                using (Stream output = File.Create(mpDir + thismpfile))
                {
                    CopyStream(thismp, output);
                }
                //http://msdn.microsoft.com/en-us/library/microsoft.enterprisemanagement.managementgroup.importmanagementpack.aspx
                //http://msdn.microsoft.com/en-us/library/bb423593.aspx
                //http://msdn.microsoft.com/en-us/library/bb437626.aspx
                //http://msdn.microsoft.com/en-us/library/bb437623.aspx  How to Import a New Management Pack
                // Create a Management Pack store to indicate one or more directories where
                // referenced Management Packs are stored.

                //  Stream readmp = Assembly.GetExecutingAssembly().GetManifestResourceStream(thismp);

                // ManagementPack mp = new ManagementPack(new StreamReader(thismp,false), mpStore);
                if (!File.Exists(mpDir + thismpfile))
                {
                    _errmsg += "Cant Find MP file" + "(" + mpDir + thismpfile + ")";
                    myLogger.Add("Cant Find MP file" + "(" + mpDir + thismpfile + ")");
                    _error = true;
                    return;
                }
                //http://msdn.microsoft.com/en-us/library/bb439308.aspx
                //http://msdn.microsoft.com/en-us/library/microsoft.enterprisemanagement.configuration.managementpack.managementpack.aspx
                ManagementPack mp = new ManagementPack(mpDir + thismpfile);

                myLogger.Add("Import " + mp.DisplayName + "Version: " + mp.Version.ToString());

                statusmsg.Text = "Import " + mp.DisplayName;

                //Check Server MP version
                string query = "Name='" + mp.Name + "'";
                ManagementPackCriteria mpCriteria = new ManagementPackCriteria(query);
                ReadOnlyCollection<ManagementPack> mpCollection = mg.GetManagementPacks(mpCriteria);

                if (mpCollection.Count == 0)
                {
                    myLogger.Add(mp.DisplayName + " not found on Server");

                    mg.ImportManagementPack(mp);
                    statusmsg.Text = mp.DisplayName + " 쨢쫤맷";
                    myLogger.Add(mp.DisplayName + " 쨢쫤맷");
                }
                else
                {
                    myLogger.Add("Imported MP Current Version: " + mpCollection[0].Version.ToString());

                    if (mpCollection[0].Version.ToString() != mp.Version.ToString())
                    {
                        myLogger.Add(mp.DisplayName + " Version Different, reimport MP");
                        mg.ImportManagementPack(mp);
                    }
                    myLogger.Add(mp.DisplayName + " 쨢쫤맷");
                    statusmsg.Text = mp.DisplayName + " 쨢쫤맷";
                }
                // }
                Directory.Delete(mpDir, true); //clean mp
            }
            catch (Exception mpe)
            {
                if (mpe.InnerException != null)
                {
                    _errmsg += "Import MP Failed\n\n" + mpe.InnerException.Message;
                    //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    myLogger.Add("Import MP Failed\n\n" + mpe.InnerException.Message);
                }
                else
                {
                    _errmsg += "Import MP Failed\n\n" + mpe.Message;
                    //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    myLogger.Add("Import MP Failed\n\n" + mpe.Message);
                }

                _error = true;
                return;
            }
        }

        #endregion [Import MP]

        #region [Uninstall MP]

        private void uninstallMPs(string importthis)
        {
            if (_error) return;
            if (mgServer.Text.Length == 0)
            {
                myLogger.Add("No Management Group Information");
                statusmsg.Text = "No Management Group Information";

                return;
            }

            statusmsg.Text = "Uninstall MPs";
            myLogger.Add("Uninstall MPs");

            try
            {
                statusmsg.Text = "Connecting to Management Group....";
                myLogger.Add("Connecting to Management Group...." + mgServer.Text);
                ManagementGroup mg = new ManagementGroup(mgServer.Text);

                //removeMP(mg, "FISC.Reports.ACS.Domain");

                removeMP(mg, importthis.Replace(".mp", ""));
            }
            catch (Exception sde)
            {
                _errmsg += "Connect to ManagementGroup Failed.\n\n" + sde.Message;

                //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                myLogger.Add("Connect to ManagementGroup Failed " + mgServer.Text + "\n\n" + sde.Message);

                _error = true;
                return;
            }
        }

        private void removeMP(ManagementGroup mg, string mpName)
        {
            if (_error) return;
            try
            {
                //Check Server MP version
                string query = "Name='" + mpName + "'";
                ManagementPackCriteria mpCriteria = new ManagementPackCriteria(query);
                ReadOnlyCollection<ManagementPack> mpCollection = mg.GetManagementPacks(mpCriteria);

                if (mpCollection.Count == 0)
                {
                    statusmsg.Text = mpName + " �샷w맷";
                    myLogger.Add(mpName + " �샷w맷");
                }
                else
                {
                    mg.UninstallManagementPack(mpCollection[0]);
                    myLogger.Add(mpName + " 쨢먈간쫤맷");
                    statusmsg.Text = mpName + " 쨢먈간쫤맷";
                }
            }
            catch (Exception mpe)
            {
                if (mpe.InnerException != null)
                {
                    _errmsg += "Uninstall MP Failed\n\n" + mpe.InnerException.Message;
                    //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    myLogger.Add("Uninstall MP Failed\n\n" + mpe.InnerException.Message);
                }
                else
                {
                    _errmsg += "Uninstall MP Failed\n\n" + mpe.Message;
                    //MessageBox.Show(_errmsg, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    myLogger.Add("Uninstall MP Failed\n\n" + mpe.Message);
                }

                _error = true;
                return;
            }
        }

        #endregion [Uninstall MP]
    }
}