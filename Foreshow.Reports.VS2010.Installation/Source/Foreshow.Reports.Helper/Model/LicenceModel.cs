using System.Collections.Generic;

namespace Foreshow.Reports.Helper.Model
{
    public class LicenceModel
    {
        public bool IsPassed { get; set; }

        public bool TryAgain { get; set; }

        public string MPFileName { get; set; }

        public List<string> MPFileNames { get; set; }

        public string Domain { get; set; }

        public string ManagementGroup { get; set; }

        public ManagementServer ManagementServer { get; set; }

        public string DBServer { get; set; }

        public string LicenceKey { get; set; }
    }
}