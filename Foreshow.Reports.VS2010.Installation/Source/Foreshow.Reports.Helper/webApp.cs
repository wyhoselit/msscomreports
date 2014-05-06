using System.Data.Entity;
using webAPP.Model.UserProfiles;

namespace webAPP.Repository
{
    public class webApp : DbContext
    {
        public DbSet<UserProfile> UserProfiles { get; set; }
    }
}