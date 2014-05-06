using System;
using System.Linq;
using webAPP.Model;
using webAPP.Model.UserProfiles;

namespace webAPP.Repository
{
    public class UsersRepository : RepositoryBase<webApp>, IUsersRepository
    {
        public OperationStatus ExtenalLoginCreate(RegisterExternalLoginModel model)
        {
            var opStatus = new OperationStatus {Status = true};

            try
            {
                using (DataContext)
                {
                    UserProfile user =
                        DataContext.UserProfiles.FirstOrDefault(u => u.UserName.ToLower() == model.UserName.ToLower());
                    if (user == null)
                    {
                        DataContext.UserProfiles.Add(new UserProfile {UserName = model.UserName});
                        DataContext.SaveChanges();
                    }
                    else
                    {
                        opStatus.Message = "User name already exists. Please enter a different user name.";
                        opStatus.Status = false;
                    }
                }
            }
            catch (Exception exp)
            {
                return OperationStatus.CreateFromException("Error creating extenal login.", exp);
            }
            return opStatus;
        }
    }
}