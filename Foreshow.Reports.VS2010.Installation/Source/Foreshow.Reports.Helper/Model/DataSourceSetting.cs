namespace Foreshow.Reports.Helper.Model
{
    public class DataSourceSetting
    {
        private string _ssrsFolder;
        public string Name { get; set; }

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

        public DBSetting DbSetting { get; set; }
    }
}