using Foreshow.Reports.Helper.ReportingService;

namespace Foreshow.Reports.Helper.Model
{
    public class LinkedReport
    {
        private string _ssrsFolder;
        
        //The name of the new linked report.
        public string Report { get; set; }
        //The fully qualified URL of the parent folder to which to add the new report.
        public string Parent
        {
            get
            {
                // Use "/" as default value
                string firstCharacter = "/";
                if (string.IsNullOrEmpty(_ssrsFolder))
                {
                    _ssrsFolder = firstCharacter;
                }
                // Report folder should start with one "/"
                _ssrsFolder = firstCharacter + _ssrsFolder.TrimStart(firstCharacter.ToCharArray());
                _ssrsFolder = _ssrsFolder.TrimEnd(firstCharacter.ToCharArray());
                return _ssrsFolder;
            }
            set { _ssrsFolder = value; }
        }
        //public string Folder { get; set; }

        //The fully qualified URL of the report that will be used for the report definition.
        public string Link { get; set; }
        //An array of Property objects that defines the property names and values to set for the linked report.
        public Property[] Properties { get; set; }
        public ReportParameter[] Parameters { get; set; }
    }
}