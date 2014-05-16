using System.Collections.Generic;
using Foreshow.Reports.Helper.Model;

namespace Foreshow.Reports.Helper
{
    public interface ISQLHelper
    {
        OperationStatus CreateStoreProcedure(string storeProcedure);

        OperationStatus CheckSPFunctionsExist(List<string> spNames);

        OperationStatus DropStoreProcedure(List<string> spNames);

        OperationStatus DropFunctions(List<string> functionNames);
    }
}