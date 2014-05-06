using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace Foreshow.Reports.Helper
{
    //http://www.c-sharpcorner.com/uploadfile/mgold/extending-the-string-class/
    public static class DebugExtensions
    {
        public static void Print(this object anObject, string message)
        {
            Console.WriteLine(String.Format("{0} {1}", message, anObject));
        }
    }
}
