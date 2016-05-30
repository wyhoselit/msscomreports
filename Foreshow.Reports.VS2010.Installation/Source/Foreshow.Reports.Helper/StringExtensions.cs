using System;
using System.Globalization;
using System.Linq;
using System.Security;
using System.Text.RegularExpressions;

namespace Foreshow.Reports.Helper
{
    //Extension methods must be defined in a static class
    public static class StringExtensions
    {
        public static string Random(this string str, int number)
        {
            var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
            var random = new Random();
            var result = new string(
                Enumerable.Repeat(chars, number)
                          .Select(s => s[random.Next(s.Length)])
                          .ToArray());
            return str + result;
        }

        public static SecureString ToSecure(this string current)
        {
            var secure = new SecureString();
            foreach (var c in current.ToCharArray()) secure.AppendChar(c);
            return secure;
        }

        // This is the extension method.
        // The first parameter takes the "this" modifier
        // and specifies the type for which the method is defined.
        public static string TrimAndReduce(this string str)
        {
            return ConvertWhitespacesToSingleSpaces(str).Trim();
        }

        public static string ConvertWhitespacesToSingleSpaces(this string value)
        {
            return Regex.Replace(value, @"\s+", " ");
        }

        public static string Left(this string s, int count)
        {
            return s.Substring(0, count);
        }

        public static string Right(this string s, int count)
        {
            return s.Substring(s.Length - count, count);
        }

        public static string Mid(this string s, int index, int count)
        {
            return s.Substring(index, count);
        }

        public static int ToInteger(this string s)
        {
            int integerValue = 0;
            int.TryParse(s, out integerValue);
            return integerValue;
        }

        public static bool IsInteger(this string s)
        {
            var regularExpression = new Regex("^-[0-9]+$|^[0-9]+$");
            return regularExpression.Match(s).Success;
        }

        public static bool IsEmpty(this string s)
        {
            
            return s.IsNull() || String.IsNullOrEmpty(s.Trim());
        }

        public static string ChangeNewLine(this string s)
        {
            return Regex.Replace(s, @"\n", Environment.NewLine);
        }

        public static string FormatString(this string format, params object[] args)
        {
            try
            {
                return string.Format(format, args);
            }
            catch (Exception)
            {
                return format;
            }
        }

        public static string Format(this string format, IFormatProvider provider, params object[] args)
        {
            return String.Format(provider, format, args);
        }

        public static string FormatInvariant(this string format, params object[] args)
        {
            return String.Format(CultureInfo.InvariantCulture, format, args);
        }

        public static string FormatCurrent(this string format, params object[] args)
        {
            return String.Format(CultureInfo.CurrentCulture, format, args);
        }

        public static bool Match(this string value, string pattern)
        {
            var regex = new Regex(pattern);
            return regex.IsMatch(value);
        }

        public static long ToInt16(this string value)
        {
            Int16 result = 0;

            if (!string.IsNullOrEmpty(value))
                Int16.TryParse(value, out result);

            return result;
        }

        public static long ToInt32(this string value)
        {
            Int32 result = 0;

            if (!string.IsNullOrEmpty(value))
                Int32.TryParse(value, out result);

            return result;
        }

        public static long ToInt64(this string value)
        {
            Int64 result = 0;

            if (!string.IsNullOrEmpty(value))
                Int64.TryParse(value, out result);

            return result;
        }

        public static string Extension(this string value)
        {
            var extension = System.IO.Path.GetExtension(value);
            return extension != null ? extension.ToLower() : "";
        }

        public static string PathCombine(this string path, string path2)
        {
            return System.IO.Path.Combine(path, path2);
        }

        public static string MimeType(this string value)
        {
            //http://www.csharpfriends.com/Forums/ShowPost.aspx?PostID=46068
            //http://petrocel.wordpress.com/2008/01/09/how-to-get-the-content-typemimetype-of-a-file-c/
            var mime = "application/octetstream";

            var ext = value.Extension();
            var rk = Microsoft.Win32.Registry.ClassesRoot.OpenSubKey(ext);
            if (rk != null && rk.GetValue("Content Type") != null)
                mime = rk.GetValue("Content Type").ToString();

            return mime;
        }
    }
}