using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public interface IEventHelper
    {
        OperationStatus EventsRead
            (
            string logName
            , DateTime fromTime
            , DateTime endtime
            , string[] eventIds
            );
    }
}
