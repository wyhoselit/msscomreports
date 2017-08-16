using System;
using System.Linq;
using System.Net;
using System.Web.Services.Protocols;
using Foreshow.Reports.Helper.Model;
using Foreshow.Reports.Helper.ReportingService;

namespace Foreshow.Reports.Helper
{
    public class ReportingServiceHelper : IReportingServiceHelper
    {
        /// <summary>
        /// Variable to hold the webservice client to access the reporting server.
        /// </summary>
        private readonly ReportingService2005 _reportingService = new ReportingService2005();

        private ReportingServiceSetting _reportingreportingSetting = new ReportingServiceSetting();

        public ReportingServiceHelper(ReportingServiceSetting reportingServiceSetting)
        {
            _reportingreportingSetting = reportingServiceSetting;
            _reportingService.Url =
                "http://{0}/ReportServer/ReportService2005.asmx".FormatString(_reportingreportingSetting.ServerPort);

            _reportingService.Credentials = reportingServiceSetting.Auth == LoginType.WindowsUser ? CredentialCache.DefaultCredentials : new NetworkCredential(reportingServiceSetting.UserName, reportingServiceSetting.Password);
        }

        public OperationStatus CreateDataSource(DataSourceSetting dataSourceSetting)
        {
        //https://msdn.microsoft.com/en-us/library/reportservice2005.reportingservice2005.createdatasource.aspx
            var optStatus = new OperationStatus() { Status = true };
            try
            {

                optStatus = CreateFolder(dataSourceSetting.Parent);
                if (!optStatus.Status) return optStatus;


                var dataSource = new DataSource { Name = dataSourceSetting.Name };

                var dataSourceDefinition = new DataSourceDefinition();

                dataSource.Item = dataSourceDefinition;
                dataSourceDefinition.Extension = "SQL";
                dataSourceDefinition.ImpersonateUserSpecified = true;
                dataSourceDefinition.Prompt = null;
                dataSourceDefinition.ConnectString =
                    "Data Source={0}; Initial Catalog={1};".FormatString(dataSourceSetting.DbSetting.DataSource,
                                                                         dataSourceSetting.DbSetting.Database);

                switch (dataSourceSetting.DbSetting.Auth)
                {
                    case LoginType.SqlLogin:
                        dataSourceDefinition.CredentialRetrieval = CredentialRetrievalEnum.Store;
                        dataSourceDefinition.ImpersonateUser = false;
                        dataSourceDefinition.UserName = dataSourceSetting.DbSetting.UserName;
                        dataSourceDefinition.Password = dataSourceSetting.DbSetting.Password;
                        dataSourceDefinition.WindowsCredentials = false;
                        break;

                    case LoginType.WindowsUser:
                        dataSourceDefinition.ConnectString += "Integrated Security=SSPI;";
                        dataSourceDefinition.CredentialRetrieval = CredentialRetrievalEnum.Integrated;
                        break;

                    case LoginType.None:
                    default:
                        dataSourceDefinition.ConnectString += "Integrated Security=SSPI;";
                        dataSourceDefinition.CredentialRetrieval = CredentialRetrievalEnum.None;
                        break;
                }

                //Hide Datasource
                var properties = new Property[1];
                var property = new Property { Name = "Hidden", Value = "true" };
                
                properties[0] = property;
                _reportingService.CreateDataSource(dataSourceSetting.Name, dataSourceSetting.Parent.TrimEnd('/'), true,
                                                   dataSourceDefinition, properties);
                return optStatus;
            }
            catch (SoapException soapEx)
            {
                return OperationStatus.CreateFromException("Create Datasource Web Exception.", soapEx);
            }
            catch (Exception ex)
            {
                return OperationStatus.CreateFromException("Create Datasource Exception.", ex);
            }
        }


        public OperationStatus CreateLinkedReport(LinkedReport linkReport)
        {
            var optStatus = new OperationStatus() { Status = true,Message = "CreateLinkedReport"};
            try
            {
                optStatus = CreateFolder(linkReport.Parent);
                if (!optStatus.Status)
                {
                    return optStatus;
                }

                var report = linkReport.Parent.TrimEnd('/') + "/" + linkReport.Report;
                if (CheckPathExist(report))
                {
                    //delete 
                    _reportingService.DeleteItem(report);
                }
                
                _reportingService.CreateLinkedReport(linkReport.Report, linkReport.Parent, linkReport.Link, linkReport.Properties);
                if (linkReport.Parameters.Any())
                {
                   
                    _reportingService.SetReportParameters(report, linkReport.Parameters);
                    
                }

            }
            catch (SoapException soapEx)
            {
                return OperationStatus.CreateFromException("CreateLinkedReport Web Exception.", soapEx);
            }
            catch (Exception exp)
            {
                return OperationStatus.CreateFromException("CreateLinkedReport Exception.", exp);
            }
            return optStatus;
        }


        public OperationStatus DeployReport(Reportmodel report)
        {
            var optStatus = new OperationStatus() { Status = true };

            try
            {
                var properties = new Property[1];
                var setProperty = new Property();
                setProperty.Name = "Hidden";
                setProperty.Value = (report.Hidden) ? "true" : "false";
                properties[0] = setProperty;
                if (!report.Folder.StartsWith("/"))
                {
                    report.Folder = @"/" + report.Folder;
                }

                optStatus = CreateFolder(report.Folder);
                if (!optStatus.Status)
                {
                    return optStatus;
                }
                report.Folder = report.Folder.TrimEnd('/');
                var warnings = new Warning[] { };
                switch (report.ItemType)
                {
                    //case ItemTypeEnum.LinkedReport:
                    //    warnings = (Warning[])_reportingService.CreateLinkedReport(report.ReportName, report.Folder, report.ReportDefinition, properties);
                        
                    //break;
                    case ItemTypeEnum.Model:
                        //cant overwrite, Delete It.
                        DeleteRsResource(report);
                        warnings = (Warning[])_reportingService.CreateModel(report.ReportName, report.Folder, report.ReportDefinition, properties);
                        SetDataSource(report);
                        break;

                    case ItemTypeEnum.Report:
                        warnings = (Warning[])_reportingService.CreateReport(report.ReportName, report.Folder, true, report.ReportDefinition, properties);
                        SetDataSource(report);
                        break;

                    case ItemTypeEnum.Resource:
                        _reportingService.CreateResource(report.ReportName, report.Folder, true, report.ReportDefinition, report.MimeType, properties);
                        break;
                }

                optStatus.OperationID = warnings;

                //http://weblogs.sqlteam.com/tarad/archive/2005/01/05/3944.aspx
            }
            catch (SoapException soapEx)
            {
                return OperationStatus.CreateFromException("Deploy Report Web Exception.", soapEx);
            }
            catch (Exception exp)
            {
                return OperationStatus.CreateFromException("Exception when Deploy report.", exp);
            }

            return optStatus;
        }

        private void SetDataSource(Reportmodel report)
        {
            // Report and Datasource created, now fix up datasource reference to
            // make sure report points at correct dataset.

            var reference = new DataSourceReference();
            DataSource ds;
            reference.Reference = report.Reference;
            var reportPath = report.Path.Replace(@"\", @"/");

            var dsarray = _reportingService.GetItemDataSources(reportPath);
            ds = dsarray[0];
            ds.Item = (DataSourceReference)reference;
            _reportingService.SetItemDataSources(reportPath, dsarray);
        }

        public OperationStatus CreateFolder(string path)
        {
            var optStatus = new OperationStatus() { Status = true, Message = "CreateFolder: "+ path };
            if (path == "/") return optStatus;

            if (CheckFolderExist(path)) return optStatus;

            if (path.StartsWith("/"))
            {
                path = path.Substring(1);
            }
            return CreateReportFolder(path);
        }

        public OperationStatus CreateReportFolder(string folderPath)
        {
            //https://github.com/PaulStovell/reporting-services-automation/blob/master/CreateFolder.rss
            var optStatus = new OperationStatus() { Status = true,Message = "CreateReportFolder: "+folderPath};
            string parentDirectoryName = System.IO.Path.GetDirectoryName(folderPath).Replace(@"\", @"/");
            string directoryName = System.IO.Path.GetFileName(folderPath);
            if (!parentDirectoryName.IsEmpty())
            {
                CreateReportFolder(parentDirectoryName);
            }


            bool exists = CheckFolderExist(folderPath);

            try
            {
                if (directoryName.IsEmpty())
                {
                    optStatus.Message = "directory Empty: {0}\n Parent Directory: {1}"
                        .FormatString(directoryName,
                        parentDirectoryName);
                    return optStatus;
                }
                if (exists == false)
                {
                    _reportingService.CreateFolder(directoryName, "/" + parentDirectoryName, null);

                    optStatus.Message = "Create Folder {0} in {1}".FormatString(directoryName, parentDirectoryName);
                }
                return optStatus;
            }
            catch (SoapException soapException)
            {
                return OperationStatus.CreateFromException("CreateReportFolder: {0} Error \n\n".FormatString(folderPath), soapException);
            }
            catch (Exception exception)
            {
                return OperationStatus.CreateFromException("Exception in Create Folder:  {0}".FormatString(folderPath), exception);
            }
        }

        public OperationStatus DeleteRsResource(Reportmodel report)
        {
            var optStatus = new OperationStatus() { Status = true };
            try
            {
                if (CheckExist(report))
                {
                    var path = report.Path.Replace(@"\", @"/");
                    _reportingService.DeleteItem(path);
                }
                else
                {
                    optStatus.Message = "Cant Find {0}".FormatString(report.Folder + report.ReportName);
                }
                return optStatus;
            }
            catch (SoapException soapException)
            {
                return OperationStatus.CreateFromException("刪除 Reports {0}/{1} Error \n\n".FormatString(report.Folder, report.ReportName), soapException);
            }
            catch (Exception exception)
            {
                return OperationStatus.CreateFromException("Exception in Delete Reports", exception);
            }
        }

        private bool CheckFolderExist(string path)
        {
            bool exists = false;

            if (!path.StartsWith("/")) path = "/" + path;

            try
            {
                if (_reportingService.GetItemType(path) == ItemTypeEnum.Folder)
                {
                    exists = true;
                }
            }
            catch (Exception)
            {
            }
            return exists;
        }


        private bool CheckPathExist(string path)
        {
            bool exists = false;

            if (!path.StartsWith("/")) path = "/" + path;
            try
            {
                if (_reportingService
                    .GetItemType(path)
                    .In(
                        ItemTypeEnum.Folder,
                        ItemTypeEnum.DataSource,
                        ItemTypeEnum.LinkedReport,
                        ItemTypeEnum.Model,
                        ItemTypeEnum.Report,
                        ItemTypeEnum.Resource)
                    )
                {
                    exists = true;
                }
            }
            catch (Exception)
            {
            }
            return exists;
        }

        /// <summary>
        /// Checks if the folder exists or not.
        /// </summary>
        /// <param name="path">Parent folder path</param>
        /// <param name="folderName">Name of the folder to search</param>
        /// <returns>True if found, else false.</returns>
        private bool CheckExist(Reportmodel report)
        {
            var currentPath = report.Folder;

            // Condition criteria.

            var conditions = new SearchCondition[1];

            // Condition criteria.
            var condition = new SearchCondition();
            condition.Condition = ConditionEnum.Contains;
            condition.ConditionSpecified = true;
            condition.Name = "Name";

            condition.Value = ""; //report.ReportName ??

            conditions[0] = condition;

            // Variable to hold the properties of finditems.

            var returnedItems = _reportingService.FindItems(report.Folder, BooleanOperatorEnum.Or,
                                                                       conditions);
            var path = report.Path.Replace(@"\", @"/");
            return returnedItems.Where(item => item.Type == report.ItemType).Any(item => item.Path == path);
        }

        //public bool FindItems()
        //{
        //    CatalogItem[] items = null;
        //    var condition = new SearchCondition();
        //    condition.Condition = ConditionEnum.Contains;
        //    condition.ConditionSpecified = true;
        //    condition.Name = "Name";
        //    condition.Value = "Sales";

        //    var conditions = new SearchCondition[1];
        //    conditions[0] = condition;

        //    try
        //    {
        //        items = rs.FindItems("/", BooleanOperatorEnum.Or, conditions);

        //        if (items != null)
        //        {
        //            foreach (CatalogItem ci in items)
        //            {
        //                Console.WriteLine("Item {0} found at {1}", ci.Name, ci.Path);
        //            }
        //        }
        //    }

        //    catch (SoapException e)
        //    {
        //        Console.WriteLine(e.Detail.InnerXml.ToString());
        //    }

        //}
    }
}