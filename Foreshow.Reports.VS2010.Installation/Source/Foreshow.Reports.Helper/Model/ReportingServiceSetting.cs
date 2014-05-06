using System;

namespace Foreshow.Reports.Helper.Model
{
    public class ReportingServiceSetting
    {
        public String ServerPort { get; set; }

        public LoginType Auth { get; set; }

        public string UserName { get; set; }

        public string Password { get; set; }
    }
}