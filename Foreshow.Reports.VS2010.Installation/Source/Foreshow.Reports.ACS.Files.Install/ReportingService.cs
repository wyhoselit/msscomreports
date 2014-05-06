using System;
using Foreshow.Reports.ACS.FILES.Install.ReportService2005;

namespace Foreshow.Reports.ACS.FILES.Install
{
    partial class Form1
    {
        /// <summary>
        /// Variable to hold the webservice client to access the reporting server.
        /// </summary>
        private ReportingService2005 _rs = new ReportingService2005();

        /// <summary>
        /// Variable to hold the properties of finditems.
        /// </summary>
        private CatalogItem[] _returnedItems;

        #region [Create RS DataSource]

        private void CreateDataSource(string dsName)
        {
            if (!_serialpass)
            {
                _error = true;
                return;
            }
            if (_error) return;

            if (RSServer.Text.Length == 0) return;
            else
                _rs.Url = "http://" + RSServer.Text + "/ReportServer/ReportService2005.asmx";
            myLogger.Add("Connect to Reporting Service " + "http://" + RSServer.Text + "/ReportServer/ReportService2005.asmx");

            if (RSautentication.SelectedValue.ToString() == "WEB")
            {
                myLogger.Add("使用者名稱：" + RSUser.Text + " 登入");
                _rs.Credentials = new System.Net.NetworkCredential(RSUser.Text, RSPassword.Text);
            }
            else
            {
                myLogger.Add("Windows 認證登入");
                _rs.Credentials = System.Net.CredentialCache.DefaultCredentials;
            }

            // Create datasource for the report.
            DataSource dSource = new DataSource();
            DataSourceDefinition dDefinition = new DataSourceDefinition();
            dSource.Item = dDefinition;
            dDefinition.Extension = "SQL";

            dDefinition.ImpersonateUserSpecified = true;
            dDefinition.Prompt = null;

            if (_auth == "Windows")
            {
                dDefinition.ConnectString = _connectString;

                //              dDefinition.CredentialRetrieval = CredentialRetrievalEnum.Integrated;
                //                dDefinition.WindowsCredentials = true;
                dDefinition.CredentialRetrieval = CredentialRetrievalEnum.Integrated;
            }
            else
            {
                dDefinition.ConnectString = "Data Source=" + this._serverName + "," + _dbport + "; Initial Catalog=" + _acsdb + ";Trusted_Connection=false;";
                dDefinition.CredentialRetrieval = CredentialRetrievalEnum.Store;
                dDefinition.ImpersonateUser = false;
                dDefinition.UserName = this._uid;
                dDefinition.Password = this._pwd;
                dDefinition.WindowsCredentials = false;
            }

            //dDefinition.UseOriginalConnectString = true;
            dSource.Name = dsName;
            string _parent = @"/";
            myLogger.Add("Create Datasource: " + dsName);
            try
            {
                /*
                // Create Data sources folder if not exists.
                if (this.CheckExist(ItemTypeEnum.Folder,
                    _parent, this._datasourceLocation) == false)
                {
                    _rs.CreateFolder(this._datasourceLocation, this._parent, null);
                }
                */

                //if (this.CheckExist(ItemTypeEnum.DataSource, _parent, dsName) == false)
                //{
                //deleteRSDS(dsName);
                Property[] props = new Property[1];
                Property setProp = new Property();
                setProp.Name = "Hidden";
                setProp.Value = "true";
                props[0] = setProp;
                //_rs.SetProperties(_parent + dsName, props);

                _rs.CreateDataSource(dsName, _parent, true, dDefinition, props);
                //statusmsg.Text = "建立" + dsName;

                myLogger.Add("已建立 Datasource " + _parent + dsName);

                statusmsg.Text = "已建立 Datasource " + _parent + dsName;
                //    MessageBox.Show("已建立 Datasource "+ _parent + dsName);
                //}
            }
            catch (System.Web.Services.Protocols.SoapException _exception)
            {
                _error = true;
                //MessageBox.Show("建立 Datasource Error \n\n" + _exception.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                _errmsg += "建立 Datasource Failed \n\n" + _exception.Message + "\n\n";
                // throw new Exception("Create Datasource \n\n" + _exception);
                myLogger.Add("建立 Datasource Failed \n\n" + _exception.Message + "\n\n");

                return;
            }
            catch (Exception _e)
            {
                _error = true;
                myLogger.Add("Exception in Reporting Service.\n\n" + _e.Message + "\n\n");
                return;
            }
        }

        #endregion [Create RS DataSource]

        #region Delete Datasource

        private void deleteRSDS(string dsName)
        {
            if (_error) return;

            if (RSServer.Text.Length == 0) return;
            else
                _rs.Url = "http://" + RSServer.Text + "/ReportServer/ReportService2005.asmx";
            myLogger.Add("Connect to Reporting Service " + "http://" + RSServer.Text + "/ReportServer/ReportService2005.asmx");

            if (RSautentication.SelectedValue.ToString() == "WEB")
            {
                myLogger.Add("使用者名稱：" + RSUser.Text + " 登入");
                _rs.Credentials = new System.Net.NetworkCredential(RSUser.Text, RSPassword.Text);
            }
            else
            {
                myLogger.Add("Windows 認證登入");
                _rs.Credentials = System.Net.CredentialCache.DefaultCredentials;
            }

            try
            {
                if (this.CheckExist(ItemTypeEnum.DataSource, "/", dsName))
                {
                    myLogger.Add("刪除Datasource /" + dsName);

                    _rs.DeleteItem("/" + dsName);
                    statusmsg.Text = "刪除Datasource /" + dsName;
                }
                else
                {
                    statusmsg.Text = "找不到 /" + dsName;
                    myLogger.Add("找不到 /" + dsName);
                }
            }
            catch (System.Web.Services.Protocols.SoapException _exception)
            {
                _error = true;
                //MessageBox.Show("刪除 Datasource Error \n\n" + _exception.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                _errmsg += "刪除 Datasource Error \n\n" + _exception.Message + "\n\n";
                myLogger.Add("刪除 Datasource Error \n\n" + _exception.Message + "\n\n");
                return;
                // throw new Exception("Create Datasource \n\n" + _exception);
            }
        }

        private void deleteRSResource(ItemTypeEnum RStype, string path, string reportName)
        {
            if (RSServer.Text.Length == 0) return;
            else
                _rs.Url = "http://" + RSServer.Text + "/ReportServer/ReportService2005.asmx";
            myLogger.Add("Connect to Reporting Service " + "http://" + RSServer.Text + "/ReportServer/ReportService2005.asmx");

            if (RSautentication.SelectedValue.ToString() == "WEB")
            {
                myLogger.Add("使用者名稱：" + RSUser.Text + " 登入");
                _rs.Credentials = new System.Net.NetworkCredential(RSUser.Text, RSPassword.Text);
            }
            else
            {
                myLogger.Add("Windows 認證登入");
                _rs.Credentials = System.Net.CredentialCache.DefaultCredentials;
            }

            try
            {
                if (this.CheckExist(RStype, path, reportName))
                {
                    myLogger.Add("刪除 Report " + path + reportName);

                    _rs.DeleteItem(path + reportName);
                    statusmsg.Text = "刪除 Reports " + path + reportName;
                }
                else
                {
                    statusmsg.Text = "找不到 " + path + reportName;
                    myLogger.Add("找不到 " + path + reportName);
                }
            }
            catch (System.Web.Services.Protocols.SoapException _exception)
            {
                _error = true;
                //MessageBox.Show("刪除 Datasource Error \n\n" + _exception.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                _errmsg += "刪除 Reports Error \n\n" + _exception.Message + "\n\n";
                myLogger.Add("刪除 Reports Error \n\n" + _exception.Message + "\n\n");
                return;
                // throw new Exception("Create Datasource \n\n" + _exception);
            }
            catch (Exception _e)
            {
                _error = true;
                myLogger.Add("Exception in Reporting Service.\n\n" + _e.Message + "\n\n");
                return;
            }
        }

        #endregion Delete Datasource

        #region [CheckFolder]

        /// <summary>
        /// Checks if the folder exists or not.
        /// </summary>
        /// <param name="path">Parent folder path</param>
        /// <param name="folderName">Name of the folder to search</param>
        /// <returns>True if found, else false.</returns>
        private bool CheckExist(ItemTypeEnum type, string path, string folderName)
        {
            string _path = path + folderName;

            myLogger.Add("Check Reporting service " + _path);

            // Condition criteria.
            SearchCondition[] conditions;

            // Condition criteria.
            SearchCondition condition = new SearchCondition();
            condition.Condition = ConditionEnum.Contains;
            condition.ConditionSpecified = true;
            condition.Name = "Name";
            condition.Value = "";
            conditions = new SearchCondition[1];
            conditions[0] = condition;

            this._returnedItems = _rs.FindItems(path, BooleanOperatorEnum.Or,
                conditions);

            // Iterate thro' each report properties to get the path.
            foreach (CatalogItem item in _returnedItems)
            {
                if (item.Type == type)
                {
                    if (item.Path == _path)
                    {
                        myLogger.Add("Found " + _path);
                        return true;
                    }
                }
            }
            myLogger.Add("Not Found " + _path);
            return false;
        }

        #endregion [CheckFolder]
    }
}