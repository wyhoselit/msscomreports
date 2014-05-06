using System.IO;
using System.Reflection;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public interface IMPHelper
    {
        OperationStatus GetManagementGroupname();
        OperationStatus ImportMPFile(string mpFilePath);
        OperationStatus ImportAssemblyMP(Assembly assembly);
        OperationStatus UninstallMP(string mpName);
    }
}