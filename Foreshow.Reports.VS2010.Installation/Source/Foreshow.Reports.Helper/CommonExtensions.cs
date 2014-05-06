using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace Foreshow.Reports.Helper
{
    public static class CommonExtensions
    {
        //http://www.dailycoding.com/Posts/top_5_small_but_must_have_extension_methods.aspx
        public static bool IsNull(this object source)
        {
            return source == null;
        }
        public static bool IsNotNull(this object source)
        {
            return source != null;
        }

    }
}
