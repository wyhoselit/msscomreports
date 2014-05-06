using webAPP.Model;
using webAPP.Model.UserProfiles;

namespace webAPP.Repository
{
    public interface IUsersRepository
    {
        OperationStatus ExtenalLoginCreate(RegisterExternalLoginModel model);
    }
}