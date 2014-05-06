using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace Foreshow.Reports.Helper.Model
{
    public class DataSourceSetting
    {
        public string Name { get; set; }
        public string Parent { get; set; }
        public DBSetting DbSetting { get; set; }
    }
}
