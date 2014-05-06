using System.Security;

namespace Foreshow.Reports.Helper.Model
{
    public class ManagementServer
    {
        public string Server { get; set; }

        public string Domain { get; set; }

        public string Username { get; set; }

        public SecureString Password { get; set; }
    }
}