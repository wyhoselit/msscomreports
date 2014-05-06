using System;
using System.Collections.Generic;
using System.Diagnostics;

namespace Foreshow.Reports.Helper.Model
{
    [DebuggerDisplay("Status: {Status}")]
    public class OperationStatus
    {
        private IList<string> _trace = new List<string>();

        public bool Status { get; set; }

        public int RecordsAffected { get; set; }

        public string Message { get; set; }

        public IList<string> Traces
        {
            get { return _trace; }
            set
            {
                if (value != null)
                {
                    _trace.Add("{0}: {1}".FormatString(DateTime.Now.ToString("MM/dd HH:mm:ss"), value.ToString()));
                }
            }
        }

        public void DebugPrint()
        {
            Debug.Print(this.Message);
            Debug.Print(this.ExceptionStackTrace);
            Debug.Print(this.ExceptionMessage);
            Debug.Print(this.ExceptionInnerMessage);
            Debug.Print(this.ExceptionInnerStackTrace);

            foreach (var trace in this.Traces)
            {
                Debug.Print(trace);
            }
        }

        public Object OperationID { get; set; }

        public string ExceptionMessage { get; set; }

        public string ExceptionStackTrace { get; set; }

        public string ExceptionInnerMessage { get; set; }

        public string ExceptionInnerStackTrace { get; set; }

        public static OperationStatus CreateFromException(string message, Exception ex)
        {
            var opStatus = new OperationStatus
                {
                    Status = false,
                    Message = message,
                    OperationID = null
                };

            if (ex != null)
            {
                opStatus.ExceptionMessage = ex.Message;
                opStatus.ExceptionStackTrace = ex.StackTrace;
                opStatus.ExceptionInnerMessage = (ex.InnerException == null) ? null : ex.InnerException.Message;
                opStatus.ExceptionInnerStackTrace = (ex.InnerException == null) ? null : ex.InnerException.StackTrace;
            }
            return opStatus;
        }
    }
}