namespace Foreshow.Reports.Helper.Model
{
    public class DBSetting
    {
        public string DataSource { get; set; }

        public string Database { get; set; }

        public LoginType Auth { get; set; }

        public string UserName { get; set; }

        public string Password { get; set; }
    }

    public enum LoginType
    {
        //http://msdn.microsoft.com/en-us/library/ms219750.aspx
        //Microsoft.SqlServer.Smo
        WindowsUser,

        SqlLogin,
        WebForm,
        None
    }
}