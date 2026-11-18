using System;
using System.Collections.Generic;
using System.Text;
using System.IO;

namespace DeltaDecode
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
                        OutputFilename = System.IO.Path.GetFileNameWithoutExtension(args[0]) + ".atd";
                    Console.WriteLine(OutputFilename);
                    using (FileStream fsOut = File.Create(OutputFilename))
                    {
                        while (fsIn.Position < fsIn.Length)
                        {
                            b = (byte)fsIn.ReadByte();
                            fsOut.WriteByte((byte)(b + t));
                            t = (byte) (b + t);
                        }

                    }
                }
            else
                Console.WriteLine("DeltaDecode <input filename> [<output filname>]");

        }
    }
}
