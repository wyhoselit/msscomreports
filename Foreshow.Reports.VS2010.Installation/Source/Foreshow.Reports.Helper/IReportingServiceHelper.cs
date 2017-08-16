using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public interface IReportingServiceHelper
    {
        OperationStatus CreateDataSource(DataSourceSetting dataSourceSetting);
        OperationStatus CreateLinkedReport(LinkedReport linkReport);

        OperationStatus DeployReport(Reportmodel report);

        OperationStatus DeleteRsResource(Reportmodel report);
        OperationStatus CreateFolder(string path);
    }
}