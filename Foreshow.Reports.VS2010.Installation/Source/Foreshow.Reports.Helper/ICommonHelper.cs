using System.IO;

namespace Foreshow.Reports.Helper
{
    public interface ICommonHelper
    {
        void CopyStream(Stream input, Stream output);
    }
}