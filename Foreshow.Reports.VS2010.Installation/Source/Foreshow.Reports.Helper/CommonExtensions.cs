using System.Linq;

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

        public static bool In<T>(this T val, params T[] values) where T : struct
        {
        //https://stackoverflow.com/questions/5320592/value-is-in-enum-list
            return values.ToList().Contains(val);
        }
    }
}