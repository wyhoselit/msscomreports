using System.IO;

namespace Foreshow.Reports.Helper
{
    public class CommonHelper : ICommonHelper
    {
        public void CopyStream(Stream input, Stream output)
        {
            //http://stackoverflow.com/questions/864140/write-file-from-assembly-resource-stream-to-disk

            // Insert null checking here for production
            var buffer = new byte[8192];

            int bytesRead;
            while ((bytesRead = input.Read(buffer, 0, buffer.Length)) > 0)
            {
                output.Write(buffer, 0, bytesRead);
            }
        }
    }
}