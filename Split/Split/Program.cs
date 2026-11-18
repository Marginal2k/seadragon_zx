using System;
using System.Collections.Generic;
using System.Text;
using System.IO;

namespace split
{
    class Program
    {
        static void Main(string[] args)
        {
            byte b;
            byte t = 0;
            //Open the stream and read it back.
            if (args.Length > 1)
                using (FileStream fsIn = File.OpenRead(args[0]))
                {
                    int j = 0;
                    while (fsIn.Position < fsIn.Length)
                    {
                        string OutputFilename = System.IO.Path.GetFileNameWithoutExtension(args[0]) + "_" + j + ".par";
                        int size = Convert.ToInt32(args[1]);
                        int i = 0;
                        Console.WriteLine(OutputFilename);
                        using (FileStream fsOut = File.Create(OutputFilename))
                        {
                            while ((i < size) && (fsIn.Position < fsIn.Length))
                            {
                                b = (byte)fsIn.ReadByte();
                                fsOut.WriteByte(b);
                                i++;
                            }
                            fsOut.Close();
                        }
                        j++;
                    }
                }
            else
                Console.WriteLine("split <input filename> <size>");

        }
    }
}
