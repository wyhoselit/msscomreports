using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public interface IReportingServiceHelper
    {
        OperationStatus CreateDataSource(DataSourceSetting dataSourceSetting);
        OperationStatus DeployReport(Reportmodel report);
        OperationStatus DeleteRsResource(Reportmodel report);
    }
}
