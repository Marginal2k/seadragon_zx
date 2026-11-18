using System;
using System.Collections.Generic;
using System.Text;
using System.IO;

namespace DeltaEncode
{
    class Program
    {
        static void Main(string[] args)
        {
            byte b;
            byte t = 0;
            //Open the stream and read it back.
            if (args.Length > 0)
                using (FileStream fsIn = File.OpenRead(args[0]))
                {
                    string OutputFilename;
                    if (args.Length > 1)
                        OutputFilename = args[1];
                    else
                        OutputFilename = System.IO.Path.GetFileNameWithoutExtension(args[0]) + ".dta";
                    Console.WriteLine(OutputFilename);
                    using (FileStream fsOut = File.Create(OutputFilename))
                    {
                        while (fsIn.Position < fsIn.Length)
                        {
                            b = (byte)fsIn.ReadByte() ;
                            fsOut.WriteByte((byte) (b - t));
                            t = b;
                        }

                    }
                }
            else
                Console.WriteLine("DeltaEncode <input filename> [<output filname>]");

        }
    }
}
