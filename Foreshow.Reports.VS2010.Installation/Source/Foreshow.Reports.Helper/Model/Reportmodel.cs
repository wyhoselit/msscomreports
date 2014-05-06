using Foreshow.Reports.Helper.ReportingService;

namespace Foreshow.Reports.Helper.Model
{
    public class Reportmodel
    {
        private string _reportName;
        private ItemTypeEnum _itemType;

        public string ReportName
        {
            get { return _reportName; }
            set { _reportName = value; }
        }

        public byte[] ReportDefinition { get; set; }

        public string Folder { get; set; }

        public string Reference { get; set; }

        public bool Hidden { get; set; }

        public string Path
        {
            get
            {
                return this.Folder.PathCombine(_reportName);
            }
        }

        public string MimeType
        {
            get { return _reportName.MimeType(); }
        }

        public ItemTypeEnum ItemType
        {
            get
            {
                //Unknown	An item not associated with any known type
                //Folder	A folder
                //Report	A report
                //Resource	A resource
                //LinkedReport	A linked report
                //DataSource	A data source
                //http://msdn.microsoft.com/en-us/library/aa275459(v=sql.80).aspx

                if (!_itemType.IsNull()) return _itemType;
                var extension = _reportName.Extension();

                switch (extension)
                {
                    case "rdl":
                        return ItemTypeEnum.Report;
                    case "smdl":
                        return ItemTypeEnum.Model;
                    case "rds":
                        return ItemTypeEnum.DataSource;
                    default:
                        if (_reportName.MimeType().IsNull())
                        {
                            return ItemTypeEnum.Unknown;
                        }
                        else
                        {
                            return ItemTypeEnum.Resource;
                        }
                }
            }
            set { _itemType = value; }
        }
    }
}